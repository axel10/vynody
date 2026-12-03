# 长期项目笔记

> 只留「会反复咬人的不变量」：名字 + 唯一入口。逐条全文与失败现象见
> `MEMORY-archive-2026-11-01.md`；过程见同日 `YYYY-MM-DD.md`。
> **UI / 渲染类不变量（缩放、歌词行、封面、详情页、导航）见 `MEMORY-ui.md`。**

## 单一数据源（唯一入口 / 唯一开关）

| 主题 | 规则 |
|---|---|
| Rail 宽度 | `sidebarRailWidthFor()`（`layout_constants.dart`），禁 `80.0` |
| 队列抽屉窗口宽 | `minWindowWidthForDrawer()`：窗口 ≥ 抽屉宽 + `kMinMainContentWidth`(400)，WindowOptions/退出小窗/拖拽复位/最小窗口尺寸同源派生 |
| FFmpeg 版本 | `audio_core/ffmpeg_version.env`，禁脚本硬编码；flatpak 清单与 `build-ffmpeg.yml` tag 靠手同步 |
| Android 插件构建目录 | `android/build.gradle.kts:48` 钉死 `$TMPDIR/vynody_build/${project.name}`（无 pub 版本）。升级插件后该模块 Kotlin 增量缓存串味 → 「类能解析、顶层 const val 全 Unresolved」，`--rerun-tasks` 即过。修：`rm -rf $TMPDIR/vynody_build/<name>`（`flutter clean` 清不到，自定义 clean 只删根 buildDir） |
| 远程下载落盘 | `buildLocalTrackPath()` + `RemoteDownloadRequest.batches`。层级由**页面/栏目**定（`.album` 一层 / `.artist` 目录+专辑 / `.playlist` 无专辑层 / WebDAV·SMB 照抄远端），禁按单曲或多选区分。唯一入队口 `enqueue()`；多选 `fetchSelectedBatches`；单曲走 `downloadLayout`/`downloadCollectionFolder` |
| 载荷校验 | `RemotePayloadGuard.inspect()` 必须在「有字节就算成功」之前；只读头 2048B，禁按大小阈值。`_downloadTask` 与 `downloadRemoteTrackToTempFile` 共用 |
| 跨设备同步反馈 | 结果唯一 `LanSyncOutcome` → `LanSyncReceipt`；进度唯一 `lanSyncProgressProvider`；收尾唯一 `_publishReceipt()`（写历史 + notify）。进度框关闭走 `_dismissRoute(route)`：按**路由身份**退栈（`isCurrent` 才 `pop`，否则 `removeRoute`，`isActive` 假就 no-op），**禁裸 `Navigator.pop()`** —— 弹的是栈顶，会把主页面弹空导致白屏；状态复位只能在对话框 `dispose()`，**禁靠 `showDialog().whenComplete`**（那是路由的 `popped`，`didPop` 当刻就完成，退场动画还没跑）。文件收尾只 `rescanDirectory(receivedDirectories)`，且必须先把响应回给对方再 `unawaited(_finalizeReceivedFiles)` |
| 拒绝下载 / 临时下载 | Subsonic 禁用 `download.view` 回 200+失败 JSON(50) → `isDownloadsDisabled`；Jellyfin 走 `buildStreamUrl`，401/403/404 经 `_describeHttpFailure()`。临时下载先查 `AudioStreamCacheManager`，再按 server 分派（subsonic / jellyfin / smb / 其余 WebDav），**禁只判 subsonic** |
| Apple 安全作用域 | 唯一入口 `AppleFileAccessHolder`（scanner/playback/sharing/converter/fallback）。原生唯一协调器 `SecurityScopedFileAccessCoordinator` 按 `(scope key, holder)` 分账：`end` 只减自己那份、跨 holder 是 no-op、全 holder 归零才 `stopAccessing`，`forgetPersistentAccess` 才强制清零。begin/end 必须同 holder，禁裸 `beginScopedAccess(path)`。Dart 侧已收口类型化 API（裸 `audio_core.player` 通道只剩 flutter_taglib hooks，非租约）；playback 用 `holdExclusive` + `_playbackLeaseGeneration`，stop/dispose/清队列时归还（2026-12-03 审计）。`sharing` 的 finally 只 end 真正 begin 成功的那条路径（分享目录与子文件同 scope key，两个都 end 会打掉 scanner 那份）。**「暂时拿不到」≠「没人要了」**：`refreshActiveScopes` / `forceRefreshScope` 失败只 `markScopeStaleLocked`（保留 holder 与上次 URL，下次 `retainAccess`/`syncHolderPaths` 真正重开并配对归还旧句柄），禁 `releaseAllAccessLocked`。**播放前 `songExists` 判 false 不能删库**：iOS/macOS 先 `forceRefreshScope` 再探一次；删库只归扫描器 `purgeMissingSongPaths`，`setSongMissingStateByPath` 只标内存队列 |
| 曲库数据 | `libraryCatalogProvider` 是唯一订阅 `db.watchAllSongMetadata()` 处；新视图用 `catalogDerived(ref, ...)`。`songs` 排除 external/deletedAt，`visibleSongs` 再加根目录/来源 |
| 系统媒体库 | **只有 Android 有，iOS/macOS 完全没适配**（用户确认）。`scanSystemMedia()` 开头 `if (!Platform.isAndroid) return`；不可达的 iOS 分支及其专属 `_buildScannedMetadataMap` / `_processAndSaveIosSongsBackground` 已于 2026-11-05 删除，**禁再拿旧代码当「其它平台已实现」的对照**。UI 只在 `folder_root_view.dart:485` 用 `showSystemMedia: Platform.isAndroid` 展示；`_checkPermissions` 非 Android 的 `return true` 只是假设授权。iOS/macOS 只走用户添加的根目录扫描 |
| Android 系统媒体库音轨号 | 唯一来源 `AndroidMediaLibraryEntry.trackNumber`：Kotlin 侧 MediaStore `TRACK` + API 30+ `CD_TRACK_NUMBER`（按 SDK 条件加列，`getColumnIndex >= 0` 才读），`parseTrackNumber` 把 `"3/12"` / 0 / 空收敛成正整数或 null。`musicFileFromAndroidEntry` 必须是 `resolvedMetadata?.trackNumber ?? entry.trackNumber`（DB 标签优先）。**禁只取 DB** —— 首次扫描后台元数据还没跑、DB 为空，目录树音轨号全 null → `FolderCoverResolver` 退化成纯标题排序，代表封面选错歌 |
| 跨设备匹配 | 唯一 `RemoteSongMatcher`（`player/metadata/remote_song_matcher.dart`）：全库读一次、归一化一次、建 path/文件名/标题+艺术家/标题四张索引，歌词导入与歌单第 4 级共用。artist 只在**一方为空**时才退回按标题（无条件退回会把「Home」这类同名不同艺术家的歌错配）；split 只认 feat./ft./&/,/、/×，**不拆 `/` 与 `;`**。禁 `path LIKE '%'`、禁逐首 `existsSync`（走 `LocalFileProbe` 异步缓存） |
| 歌词批量取数 | 发送端一律 `getLyricsCachesByKeys` / `getLyricsTranslationCachesByKeys`（500 一批 `IN`），禁逐首 `getLyricsCache` 循环 |
| 搜索页多选 | 键格式唯一 `<类型>:<id>`（`search_selection_utils.dart`，`selectionIdsOfKind` 反向拆）；远程搜索页整页一套 `_searchSelectedKeys`，进多选先 `_clearTypedSelections()`；页面键序列唯一来源 `RemoteLibrarySearchView.entryKeysFor()`（各段 base 索引、全选共用，禁各推一遍）；批量动作**必须累加**（`fetchSelectedBatches` / `handleBatchAddToCloudFavorites`），禁再写独占 `if/else if` 或在分支里 `return`；云端收藏传「直接勾中的曲目」而不是集合展开结果，否则勾一张专辑会把整张专辑的曲目再逐首收藏一遍。其余 5 个 tab 仍是「按类型各存一份 + 互斥」，禁合并 |
| 跨设备协议 | 常量只许在 `player/sharing/lan_sync_protocol.dart`：分块 200 条 / 2MB、body 64MB、gzip ≥512KB、会话 TTL 30s、读超时 45s。能力协商只认 mDNS TXT `sync`（`proto` 从 TLS 那版起恒为 `'2'`，**禁用**）；`supportsChunkedSync` 为假就走 v1 单请求且不压缩 |
| 待确认请求 | 唯一基类 `QueuedIncomingRequestNotifier`（队首展示、`setRequest(null)` 出队、`rejectAllPending`）。`requestTtl` 必须**小于**发送端读超时；过期只处理**队首**，乱序出队会让回调里的 `setRequest(null)` 弹错一条 |
| 标签写回 | 可写格式唯一清单 `writableMetadataExtensions`，判据是 `audio_core/flutter_taglib/src/taglib_config.h` 打开的模块（不是手写枚举）；改清单同步 `unsupportedFormat` / `unsupportedFormatSingle` 文案（9 arb）。编辑弹窗只有一个保存入口 `_save()`：能写就写回，写不了靠 `saveSelectedSongMetadata(fallbackToAppOnWriteFailure: true)` 降级成仅存 App；结果只能用 `SelectedMetadataSaveResult.wroteToFile` + `TagWriteFallback`，**禁**按「我请求了写文件」判断，提示统一走 `songTagEditResultMessage()` |
| 歌词进面板入口 | 唯一 `LyricsFetchCoordinator.ensureLyricsForSong`（队列内存 → SQLite → 分层查询；同曲 `lyricsFetchInFlightPath` 在途即忽略）。缓存键/查询**禁依赖 duration**（`lyricsCacheKeyForPath` / `readCachedLyricsRecordByPath` 只由 filePath 定）。取数顺序唯一 `LyricsResolver.providers`；展示优先级唯一 `LyricsCacheSource.displayPriority`（exhaustive switch），挑选唯一 `pickPreferredLyricsRecord`（`kLyricsSourcePreferenceOrder` 已删）；fetch 落地与 watch 同步共用 `applyLyricsRecordToCurrent`；`result == null` 禁写空 lyrics |
| 翻译缓存写入 | `insertOrUpdateLyricsTranslationCache` **必须一条原子 upsert**（`DoUpdate(target: [cacheKey, languageCode])`），禁先 delete 再 insert：中间空快照会被订阅方当成真相，把内存流式译文整份覆盖成空（每行重播淡入）。`insertOnConflictUpdate()` 冲突目标是主键 `id`，命中不了 UNIQUE，并发写抛错。回归 `test/player/lyrics_translation_cache_watch_test.dart` |
| 译文快照不倒退 | 内存译文是流式期间唯一真相：`_mergeTranslationsWithoutRegression`（DB 非空行更少就沿用内存，翻译中空快照也沿用）+ `_mergeStreamingTranslatedLines`（同长度行网格新空补旧值）；收尾 `bumpLayoutRevision: true` 那次仍整份覆盖 |
| 译文跨设备合并 | 唯一入口 `LyricsTranslationImporter.merge()`：按 `(cacheKey, languageCode)` 逐条 upsert + 比 `updatedAtMillis`，本机独有语言保留；**禁** `clearLyricsTranslationCacheByKey`（会删本机其它语言，且裸 delete 抛空快照）。歌词本体判「不覆盖」时整条终止，译文一条也不导 |
| lyrics_cache 语言字段 | `LyricsCacheRecord.languageCode` 已删（schema 49，从未被赋值；迁移手写重建表，因无 `sqlite3_flutter_libs`、系统 SQLite 可能 <3.35 不能用 `dropColumn`）。只剩 `selectedTranslationLanguage`＝设备级偏好，跨设备**不同步**，`toImported` 显式丢弃 |
| 返回键 | `MainLayout._handleBackPressed()`：Modal → 播放抽屉 → index 2 → index 0 回上级 → index 4 传输中拦 → `SystemNavigator.pop()` |
| 队列整体替换 | `PlaylistController.replaceActiveTracksAndSelect`（冷启动恢复同理），禁拆 `updatePlaylistTracks`+`playByIndex` |
| l10n / 设置项 | l10n：9 个 `app_*.arb` 同步，模板 `app_zh.arb`，改完 `flutter gen-l10n`。设置项：`settings_service.dart` 三段 → 6 处同步（key、`SettingProperty`、getter+setter、`resetXxx()`、`settings_search_registry.dart`、`sections/<组>_section.dart`） |
| 流派聚合键 | `normalizeGenreKey()`；派生 `queryKey` 与 `matchGenreAssetKey()` 同源；`_acronymDisplays` 吃 `raw.toLowerCase()` 不能跟着改；`_substringAssetRules` 连写 needle 必须留 |
| FFT 采集门 | 唯一决策点 `AudioService._updateEffectiveVisualizerState()` → `visualizer.setEnabled(_isFftCaptureAllowed)`（Pro 用缓存字段，禁热路径 `ref.read`）；采集与「画不画频谱」解耦，关开关禁 `setEnabled(false)`。Rust 侧 `setFftCaptureEnabled` no-op，靠 `get_latest_fft()` 开 1500ms 窗 |
| 常驻动效开关 | **不是独立设置分组**：两个开关以一张 `SettingsGroupCard`（`l10n.reduceMotionGroup`）放在 `SettingsSection.general` → `GeneralSection` 内，与「外观与显示」等卡片并列；`SettingsSection` 枚举里**没有** `motion`。两个 bool `isPlayingIndicatorAnimationEnabled` / `isMiniPlayerSpectrumEnabled`，默认值唯一 `_defaultAmbientMotionEnabled = true`（2026-11-06 起全平台默认开启，不再按平台分档；与 `isVisualizerEnabled` 仍按移动端/桌面端分档的口径彼此独立，禁统一）。显式关闭写 prefs 后重启保持关闭，`resetMotionEffects()` 恢复默认；回归测试见 `test/player/settings_service_test.dart` 的 `ambient motion defaults` group。搜索索引两条归 `SettingsSection.general`（id 前缀 `general.`）。**共享 widget 的开关必须收敛到组件内部**：`MiniSpectrumBackground` 有 dock 与播放页 `MiniPlayerCard` 两个调用点，只在 dock 包 `if` 会漏。关闭动画必须 `cancel()` 订阅 + 停 Ticker（只画静态帧不够，`hasListener` 仍真）。静止图标用 pause/play 语义图标，禁复用 `_kIdleHeights`（那是暂停态画法） |
| 后台 UI 通知闸 | 判据唯一 `shouldNotifyUi()`（`player/audio/ui_notify_throttle.dart`），开关唯一 `AudioService._syncBackgroundThrottle()`（lifecycle / minimize / 桌面歌词设置三处同源）。Rust `simple.rs:564 PLAYBACK_STATE_PUSH_INTERVAL=500ms` 的 statusStream **不受** Dart `_positionTick` 后台节流影响；最小化时不压住 `state = snapshot` 就是 2fps 全量 rebuild（GPU 1%+）。跳过通知必须同步 `_lastNotifiedPosition`，否则累积 2s 命中伪 seek 阈值 |
| 波形解码去重 | 播放侧 `_refreshCurrentWaveform` 正在解的曲目由 `_waveformReadingPath` 标记，经 `isWaveformReadingFor()` 传给 `PlaybackQueueProcessor(isWaveformReading:)`；`_processSongHeavyData` 两处 `needsWaveform` 都必须过这道门，禁对同一首并发整解码（抢 IO，把 +1 预热推后一整首） |

## 硬性禁止（全文见 `MEMORY-rules.md`）

iOS security scope 禁标准化后再 start（判据是可读性探测）；宿主顶栏让位走 `onHasChildRouteChanged` → `hideTopNavBar`；嵌套 `AutoHideHeaderScope` 各管各自滚动；禁持二进制、禁按字节/identity 做 key；`IndexedStack` 常驻子页禁挂 `PopScope`；多选状态禁条件切换 root；`SongSelectionMixin` 必须串联书写；禁裸 `ref.watch(scannerServiceProvider)`；`MainLayout` 是 rebuild 放大器；Riverpod 3 禁在 `initState`/`dispose`/`build` 改 provider；Android 转场必须 `allowSnapshotting: false`；逐字歌词时钟禁直接对齐 `audioPositionProvider`；曲库派生页禁把 reload 当首次加载；长列表禁 `SliverToBoxAdapter > ListView(shrinkWrap: true)`；背景模糊 key 必须含封面内容指纹；`vsync: this` 的 controller 禁声明处 `late final`；视图切换禁换根 Widget 类型；写 `songs` 表只能基于 DB 记录 `copyWith`；`TagLibMetadata` 新增列要三处同步；排序写入走 `_markSortOrderChanged()`；`Slider.onChanged` 必须回流 `value`；`mesh_flow.time` 已含 speed。

## 其它约定 / 环境

见 `MEMORY-ops.md`：右键菜单三件套、流派年份封面、远程库「只看收藏」、定位当前播放、禁整仓 `dart format`；rg/fd、flutter PATH、`flutter test` 的代理变量、CRLF。
