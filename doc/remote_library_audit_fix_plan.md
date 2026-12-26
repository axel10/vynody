# 远程媒体库问题整改计划

> 本文档基于对远程媒体库模块（`lib/player/remote/`、`lib/pages/remote/`、`lib/dialogs/`、`lib/utils/remote_*.dart`）的静态分析与人工/并行代码审计整理。
> 按**风险严重程度**和**改动耦合度**划分为 5 个批次，每项均明确「问题与现状」「理想状态」「修改方法」与「验证方式」。

---

## 已确认 / 待确认决策项

1. **凭据存储方案（P2-1）**：**已确认不走系统级安全存储**（不引入 Keychain/Keystore/libsecret）。后续仅修复全局静态 `_passwordCache` 跨实例隔离、写入成功后再更新缓存，以及异常记录/上报问题。
2. **Jellyfin/Emby 歌单移除曲目（P1-1）**：**已确认完整实现**——先拉取歌单条目获取 `PlaylistItemId`，映射 `songIndexesToRemove` 后调用 `DELETE /Playlists/{id}/Items?entryIds=...`。
3. **本地代理 `LocalStreamProxy` 会话令牌（P2-4）**：**已确认加上**——启动时生成内存随机会话 token 并经 `buildUrl` 统一附带，代理校验 token（不匹配返回 403）、移除 `Access-Control-Allow-Origin: *` 并拒绝含 `..` / `\` 的路径。
4. **12 个遗留的 1 行 `navidrome_*.dart` 导出文件（P3-4）**：**已确认直接删除**。

---

## 第一批（P0）：竞态、假成功、数据丢失与崩溃风险

本批次改动相对聚焦，直接消除用户高频可复现的严重故障。

### P0-1 下载重试/暂停恢复并发竞态导致新任务失控
- **位置**：`lib/player/remote/services/remote_download_service.dart`（`_startDownload` L832–989、`pauseTask` L992、`retryTask` L1043）
- **问题与现状**：`retryTask` 或 `pauseTask` + 立即 `resumeTask` 会取消旧 `CancelToken` 并立刻用同一个 `task.id` 启动新的 `_startDownload`、写入新 `cancelToken`。随后旧调用进入取消/完成分支时无条件执行 `_cancelTokens.remove(task.id)`、清理测速状态并再次调用 `_processQueue()`，可能覆盖新任务状态，导致新下载无法再暂停/取消/重试。
- **理想状态**：同一 `task.id` 任何时刻只有最新的下载实例有权修改 `_cancelTokens`、测速缓存、任务状态和触发队列调度；旧实例退出时不得影响新实例。
- **修改方法**：
  - 在 `_startDownload` 中保留本次局部 `cancelToken`。
  - 在 `finally` / `catch` / 状态提交前统一校验 `identical(_cancelTokens[task.id], cancelToken)`，不匹配则直接放弃清理与状态回写。
  - 若旧实例仍在收尾，确保新实例不会覆盖或被旧实例的 commit/stat 逻辑覆盖。
- **验证方式**：补充单元测试，模拟同一任务在下载中触发 `retryTask` / `pauseTask -> resumeTask`，断言新 `cancelToken` 不被移除、任务可正常暂停和取消。

### P0-2 `RemoteLibraryPage` 切换服务器时遗留旧状态
- **位置**：`lib/pages/remote/remote_library_page.dart`（`didUpdateWidget` L900–939）
- **问题与现状**：页面通过 `GlobalKey` 复用 `State`。切换服务器时未清空 `_isLoadingGenres`、`_isLoadingAlbums`、`_isLoadingMoreAlbums`、`_isLoadingArtists`、`_isLoadingSongs`、`_isLoadingMoreSongs`、`_isLoadingPlaylists`、`_isRevalidating*`、搜索词/结果/防抖、多选状态及子 Navigator 详情栈。若旧请求尚未完成，`_isLoadingGenres == true` 会导致新服务器 `_loadGenres()` 直接 `return`，流派页面永久空/卡死。
- **理想状态**：切换服务器等价于全新打开该服务器的媒体库视图；所有进行中的旧请求不再回写新服务器状态，导航栈回到根页面。
- **修改方法**：
  - 在 `didUpdateWidget` 检测到 `oldWidget.server.id != widget.server.id` 时，统一重置所有 loading/revalidating 标志、搜索控制器与结果、取消 `_searchDebounce`、递增请求代际号、调用 `_cancelSelection()`、清空 `_artistIdBySongPath`/`_selectedArtistId`/`_selectedPlaylistId`/`_playlistsError`。
  - 对 `_tabNavigatorKeys` 中存在的子 Navigator 执行 `popUntil((route) => route.isFirst)`。
  - 在所有 async loader（包括 `catch` 分支、缓存读取、`addPostFrameCallback` 写入 `activeRemoteSessionProvider` 前）捕获并校验 `requestServerId`（以及必要的 generation）。
- **验证方式**：Widget 测试模拟从服务器 A（请求未完成）切换到服务器 B，断言新服务器会正常发起加载且旧请求结果/错误不会覆盖服务器 B。

### P0-3 后台分页加载异常死循环 & 歌曲分页无去重保护
- **位置**：`lib/pages/remote/remote_library_page.dart`（`_scheduleBackgroundAlbumLoad` L1085–1121、`_scheduleBackgroundSongLoad` L1473–1504、`_loadSongs` L1721）；`lib/utils/remote_library_playback.dart`（`playAllRemoteSongs` L223–261）
- **问题与现状**：
  - `loadMore` 失败时 `_hasMore*` 保持 `true`，后台 `while` 循环每 80ms 重试一次，形成无限请求风暴。
  - `_loadSongs` 仅判断 `newParsedSongs.length >= pageSize`，缺少 ID 去重和 `addedCount > 0` 保护；若服务端忽略 `offset` 会无限膨胀。
  - `playAllRemoteSongs` 的 `while (true)` 分页同样无去重、无 `added == 0` 终止与页数上限；且调用处 `remote_library_page.dart:2962` 硬编码了 `hasMore: true`。
- **理想状态**：分页加载遇到错误能停止自动循环并等待用户刷新/滚动触发；面对异常服务端（重复页）能安全终止，不发生无限请求或列表无限膨胀。
- **修改方法**：
  - `_loadAlbums`/`_loadSongs` 的 `loadMore` 失败时暂停对应后台调度（或记录失败状态/最大重试次数）。
  - `_loadSongs` 复用 `_loadAlbums` 的去重与 `addedCount > 0` 终止逻辑。
  - `playAllRemoteSongs` 补齐 `seenIds`、`added == 0` 跳出与最大页数保护；调用方传入真实的 `_hasMoreSongs`。
- **验证方式**：单元测试覆盖“服务端忽略 offset 返回重复页”和“loadMore 连续报错”两种场景。

### P0-4 单条服务器 JSON 损坏导致全部服务器静默丢失
- **位置**：`lib/player/remote/remote_server_models.dart`（`fromJson` / `decodeList` L121–152）
- **问题与现状**：`fromJson` 中强转字段，`decodeList` 外层 `try/catch` 直接返回 `const []`。一旦任一条目损坏，整个列表变空，且下次任意增删改都会把 `[]` 写回覆盖其余正常服务器。
- **理想状态**：单条损坏数据仅被跳过并记录日志，其余正常服务器完全保留。
- **修改方法**：改为逐条 `try/catch` 解析，跳过异常项并 `debugPrint`；数值字段改用 `(json['maxBitRate'] as num?)?.toInt()` 等安全转换。
- **验证方式**：单元测试输入包含 1 条损坏 JSON + 2 条正常 JSON 的列表，断言成功解析出 2 条。

### P0-5 `LocalStreamProxy` 并发启动泄漏与 Range 解析错误
- **位置**：`lib/player/remote/proxy/local_stream_proxy.dart`（`ensureStarted` L30–46、`_handleRequest` L137–157、L244）
- **问题与现状**：
  - `ensureStarted()` 无 in-flight 去重，并发调用会多次 `HttpServer.bind` 并覆盖 `_server`，前序 server 永久泄漏。
  - 后缀 Range `bytes=-500` 被误解析为 `0-500`（读取文件尾元数据必然出错）；多段 Range `bytes=0-1, 2-3` 退化为整文件；`bytes=` 匹配区分大小写，畸形输入静默返回 206。
  - 使用 `chunkedTransferEncoding` 判断响应头是否已发送不准确。
- **理想状态**：并发 `ensureStarted()` 共享同一 `Future`；Range 解析严格符合 RFC 9110 单段语义（正确处理后缀范围、拒绝畸形/越界并返回 416）。
- **修改方法**：
  - 增加 `Future<void>? _startFuture`，失败时置空。
  - 重写 Range 解析逻辑（不区分大小写、正确计算 `start = max(0, totalSize - suffix)`、校验非负与 `start <= end < totalSize`、多段范围按策略返回首段或回退 200）。
  - 用局部 `bool headersSent` 替代 `chunkedTransferEncoding` 判断。
- **验证方式**：单元测试覆盖并发 `ensureStarted()` 只 bind 一次，以及 `bytes=0-9`、`bytes=10-`、`bytes=-50`、越界和畸形 Range。

### P0-6 `RemoteDirectoryScanner` 取消竞态、误删已索引歌曲与漏删 Emby
- **位置**：`lib/player/remote/services/remote_directory_scanner.dart`（L92–138、L204、L289–297、L329–365）
- **问题与现状**：
  - 全局 `_cancelled` 标志在并发 `scanRoot` 启动时会被重置为 `false`，且共享单一进度条相互覆盖。
  - 某子目录列取失败仅打日志后继续，最终差异对比会把该目录下暂时不可见的歌曲硬删除。
  - `removeServerFromDatabase` 的 `schemes` 为 `['webdav', 'smb', 'subsonic', 'jellyfin']`，**漏掉了 `'emby'`**。
  - `removeRootFromDatabase` 无法阻断已在途中的 `insertOrUpdateSong`，可能产生幽灵记录。
- **理想状态**：每个扫描任务独立拥有取消令牌与进度标识；列目录出错时不误删未扫描到的子树；删除 Emby 服务器能完整清理其数据库记录与队列。
- **修改方法**：
  - `schemes` 补充 `'emby'`。
  - 将全局 `_cancelled` 替换为按扫描任务/`rootId`/`serverId` 隔离的取消令牌，并追踪活跃扫描 Future。
  - 记录列目录失败标记/失败目录前缀；有失败时跳过对应范围的差异删除。
  - 写入 DB 前二次校验对应 root 仍存在且未取消。
- **验证方式**：单元测试验证删除 Emby 会清理记录、列目录异常不会误删现有歌曲。

---

## 第二批（P1）：核心功能缺陷与协议兼容性

### P1-1 `JellyfinClient.updatePlaylist` 移除曲目假报成功
- **位置**：`lib/player/remote/clients/jellyfin_client.dart`（L1456–1499）
- **问题与现状**：完全忽略 `songIndexesToRemove` 并无条件返回 `true`。
- **理想状态**：真正从服务端歌单移除对应曲目；若失败或不支持则返回 `false`。
- **修改方法**：*（待确认方案）* 若实现完整移除：先请求歌单条目获取 `PlaylistItemId`，映射 `songIndexesToRemove` 后调用 `DELETE /Playlists/{playlistId}/Items?entryIds=...`。
- **验证方式**：Mock HTTP 测试验证发出的 DELETE 请求参数与返回值。

### P1-2 `JellyfinClient.fetchLyricsResult` 将单曲 404 误判为服务端不支持歌词
- **位置**：`lib/player/remote/clients/jellyfin_client.dart`（L1689–1699）
- **问题与现状**：单曲无歌词返回 404 时，调用了 `capabilities.markUnsupported(server.id, capability)`，导致整个会话内其余有歌词的曲目也被跳过。
- **理想状态**：单曲 404 仅视为该曲目无歌词，不影响后续曲目查询。
- **修改方法**：移除凭单曲 404 标记整个服务端不支持的逻辑；改为结合服务端版本（`< 10.9` 才标记 unsupported）或保留单曲未命中状态。
- **验证方式**：单元测试先让曲目 A 返回 404，再请求曲目 B，断言仍会发起请求并成功返回歌词。

### P1-3 `JellyfinClient` 非 `_get` 接口缺少 401 刷新重试与会话缓存键缺陷
- **位置**：`lib/player/remote/clients/jellyfin_client.dart`（L38、L111–125、L191–196、L1255–1874）
- **问题与现状**：
  - `setFavorite`、`createPlaylist`、`updatePlaylist`、`movePlaylistItem`、`deletePlaylist`、`fetchLyricsResult`、`reportPlayback` 在 token 过期返回 401 时直接失败。
  - `_sessionCache` 仅以 `server.id` 为键，编辑服务器地址/用户名后仍命中旧 session。
  - `_get` 在首次 `authenticate()` 失败后会立即再次登录，造成超时翻倍。
  - `authenticate(forceRefresh: true)` 仍可能复用旧的 `_inFlightAuth`。
- **理想状态**：所有 Jellyfin/Emby 请求统一支持 401 刷新重试一次；编辑服务器配置后旧缓存立即失效。
- **修改方法**：
  - 抽取统一请求辅助方法（或 Dio Interceptor）处理 401 刷新并重试一次。
  - `_sessionCache` 键纳入 `server.id` + `baseUrl` + `username`（或提供按 `server.id` 失效的方法并在 `updateServer` 调用）。
  - 仅在确实使用了缓存 token 时才在失败后 `forceRefresh: true` 重试。

### P1-4 `JellyfinClient._getInsightAlbumsBySongs` 分页偏移错配
- **位置**：`lib/player/remote/clients/jellyfin_client.dart`（L691–738）
- **问题与现状**：把专辑分页 `offset` 直接传给单曲 `StartIndex`，且只拉取 `size * 3` 首歌。
- **理想状态**：按专辑去重后的第 `offset` 到 `offset + size` 张返回，无跨页重复。
- **修改方法**：循环递增 `StartIndex` 拉取单曲直到收集满 `offset + size` 张去重专辑（或达到最大扫描上限）后再切片返回。

### P1-5 `SmbClient.getPool` 并发竞态/泄漏 与 `SmbClient.host` IPv6/端口缺陷
- **位置**：`lib/player/remote/clients/smb_client.dart`（L51–65、L80–108）
- **问题与现状**：
  - `getPool` 无 in-flight 去重，`echo()` 失败移除时未做 `identical` 检查，`_poolKey` 不含连接参数。
  - `host` 用 `indexOf(':')` 截断导致 IPv6 地址损坏且丢弃非 445 端口。
- **理想状态**：并发 `getPool` 复用同一连接池创建过程；服务器配置变更后使用新连接池；正确解析 IPv6 与可选端口。
- **修改方法**：
  - 增加 `_inFlightPools` 去重；移除前判断 `identical(_poolCache[key], existing)`；`_poolKey` 包含主机/端口/用户名/域或配置变更时 `closeServerPools(server.id)`。
  - `host` / 端口改用 `Uri.parse` 解析（无 scheme 时补 `smb://`），并在底层库支持时透传端口。
- **验证方式**：单元测试覆盖 IPv4/IPv6/带端口 URL 解析及 `getPool` 竞态逻辑。

### P1-6 下载模块：路径穿越防护、`ignoreSsl` 支持、取消误删与哈希碰撞
- **位置**：`lib/player/remote/services/remote_download_service.dart`（L120–128、L260–345、L578、L640–815）
- **问题与现状**：
  - `_sanitize` 未拦截 `.` / `..` 路径段，未校验目标路径在 `baseFolder` 内。
  - 共享 `_dio` 未处理 `server.ignoreSsl`，且 `build()` 未注册 `ref.onDispose` 关闭 Dio/取消任务。
  - `enqueueWebDavFiles` / `enqueueSmbFiles` 取消时会误删队列里原本就存在的旧任务。
  - 使用不稳定的 `String.hashCode` 生成 `taskId`，存在碰撞风险。
- **理想状态**：所有下载路径严格限定在下载根目录内；`ignoreSsl` 生效；取消仅回滚本次新建任务；`taskId` 跨进程稳定无碰撞。
- **修改方法**：
  - `_sanitize` 拦截 `.`/`..` 及尾随点/空格，并在拼接后断言 `p.isWithin(baseFolder, resolvedPath)`。
  - 按 `task.server.ignoreSsl` 选择对应 `Dio`/adapter，并添加 `ref.onDispose`。
  - WebDAV/SMB 批量入队区分 `created` 与复用任务，`_discardEnqueued` 仅回滚 `created`。
  - 将 `taskId` 哈希改为稳定哈希（如 `sha1`/`md5`）或规范化路径键。

### P1-7 `downloadRemoteTrackToTempFile()` 异常泄漏临时目录 & 未关闭 `Dio`
- **位置**：`lib/player/remote/proxy/remote_media_resolver.dart`（L927–1047）
- **问题与现状**：下载抛异常时 `taskTempDir` 与半截文件永久残留；每次新建 `Dio` 未在 `finally` 中 `close()`。
- **理想状态**：异常/取消/校验失败均清理临时目录并释放 `Dio`。
- **修改方法**：用 `try/catch` 清理 `taskTempDir` 后 `rethrow`，在 `finally` 调用 `dio.close()`。

### P1-8 `SmbMetadataHelper` 并发写缩略图非原子 & 缺少短读保护
- **位置**：`lib/player/remote/services/smb_metadata_helper.dart`（L54–98、L252）
- **问题与现状**：并发写同一 MD5 缩略图文件会造成损坏/截断；未检查 `tagData.readError`；原图直接存为 `*_thumb.jpg`。
- **理想状态**：封面写入原子化，避免坏图长期命中；短读场景与 WebDAV 保持一致的容错标记。
- **修改方法**：优先复用 `MetadataHelper.saveArtworkAndThumbnail`（或临时文件 + `rename` 原子替换），并补齐 `tagData.readError` 检查。

### P1-9 详情页切换重置 & 收藏歌单右键/移除缺陷
- **位置**：
  - `lib/pages/remote/remote_album_detail_page.dart`（L94–105、L162–218）
  - `lib/pages/remote/remote_playlist_detail_page.dart`（L214–224、L294–356、L1647）
  - `lib/pages/remote/remote_artist_detail_page.dart`（L269–280、L380–388、L505）
  - `lib/utils/remote_context_menu_utils.dart`（L948–968）
- **问题与现状**：
  - 三个详情页在 `didUpdateWidget` 切换 ID/服务器时均未清空旧数据，会展示上一项内容或串写回调；`remote_artist_detail_page.dart:505` 写缓存用了 `widget.artistId` 而非捕获的 `targetId`。
  - `_handlePlaylistMenuSelection` 调用了不处理 `'starred_songs'` 的重复函数 `_fetchPlaylistTracks`。
  - `remote_playlist_detail_page.dart:1647` 在收藏歌单视图下仍显示“从歌单移除”。
- **理想状态**：切换详情项立即清空旧状态且旧请求不串写；收藏歌单菜单正确拉取收藏曲目且隐藏“从歌单移除”。
- **修改方法**：
  - 三个详情页 `didUpdateWidget` 重置状态与选择态，并在异步回调前校验捕获的 ID/`serverId`。
  - 删除 `_fetchPlaylistTracks`，统一调用 `fetchSubsonicPlaylistTracks`。
  - `onRemoveFromPlaylist: _isStarredView ? null : () => _removeTrackAt(index)`。

### P1-10 `clearWebDavHighlightedSongPath()` 无效 & 服务器编辑弹窗状态bug
- **位置**：
  - `lib/player/remote/remote_server_riverpod.dart`（L364–365、L627–631）
  - `lib/dialogs/add_edit_remote_server_dialog.dart`（L91–100、L211–294）
- **问题与现状**：
  - `copyWith` 用 `??`，传 `null` 无法清除 `webDavHighlightedSongPath`。
  - 编辑弹窗在 `detectMismatchedServerType` 后提前重置 `_isSaving`；异步请求缺 `try/finally`；无法清空密码；旧密码异步回填会覆盖用户输入。
- **理想状态**：高亮路径可正常清除；保存期间按钮保持禁用且异常必然恢复；允许清空密码；用户开始输入后不被旧密码覆盖。
- **修改方法**：
  - 为 `ActiveRemoteSession.copyWith` 增加 `bool clearWebDavHighlightedSongPath = false`。
  - 将 `_isSaving` 覆盖至落盘与 `pop` 前，两处异步操作均用 `try/catch/finally`。
  - 增加 `_passwordDirty` 与显式清空密码语义。

---

## 第三批（P2）：安全性、数据一致性与协议细节

| 编号 | 位置 | 问题与现状 | 理想状态 | 修改方法 |
| --- | --- | --- | --- | --- |
| P2-1 | `lib/player/remote/remote_server_storage.dart` / `lib/utils/secure_storage.dart` | 静态盐 XOR+Base64 存 `SharedPreferences`，失败回退明文；全局静态 `_passwordCache` 吞异常 | 明确安全存储强度，写入失败可感知，无跨实例缓存串数据 | *待确认是否接入 Keychain/Keystore*；将缓存改为实例级，写入成功后再更新缓存，记录异常 |
| P2-2 | `lib/player/remote/remote_server_riverpod.dart` (L25–70, L565–580) | 增删改基于可能未加载完成的 `state.asData?.value ?? []`；`updateServer` 未同步 `activeRemoteSessionProvider`；`removeNavidromePlaylist` 未 `toString()` | 写操作以持久层/future 为基准，编辑活跃服务器即时生效，ID 比较类型一致 | 写操作改为先 `await future` 或基于 `storage.loadServers()` 串行化；同步更新活跃会话；统一 `?.toString()` |
| P2-3 | `lib/player/remote/services/remote_playback_reporter.dart` (L43–52) | 每次播放上报新建 `Dio` 且不关闭 | 客户端连接资源可控释放 | 为客户端提供 `close()` 并在 `finally` 调用，或按服务器复用实例 |
| P2-4 | `lib/player/remote/proxy/local_stream_proxy.dart` (L79–126) | 本地代理无会话 token 且 CORS 为 `*`，未拒绝 `..` | 仅受信任调用方可读取合法音频路径 | *待确认方案*：增加随机会话 token、收紧 CORS、拒绝 `..` / `\` |
| P2-5 | `lib/player/remote/services/remote_payload_guard.dart` (L169–171) | `0xFF 0xFE`（UTF-16LE BOM）被误判为 MPEG 帧同步 | 不误放行 UTF-16LE 错误页 | 排除 `0xFF 0xFE` 并校验 MPEG 帧头合法位；评估是否改为异步 IO |
| P2-6 | `lib/player/remote/clients/subsonic_client.dart` (L281–296, L359–368, L555–561, L743–851) | `getPlaylists`/`getArtists` 不兼容单元素 `Map`；`_parseStructuredLyrics` 未兜底 `double`/非 `List`；错误分支未兼容 String JSON；大歌单 GET 可能 414 | 兼容各种 Subsonic/Navidrome JSON 变异与类型差异 | 抽取统一的 `List`/`Map` 归一化函数；`(x as num?)?.toInt()`；`fetchLyricsResult` 兜底 `catch`；大歌单考虑 POST |
| P2-7 | `lib/player/remote/clients/jellyfin_client.dart` (L340–384, L629–655, L787–796, L1445–1450, L1570–1579) | `buildStreamUrl` 未编码 ID 且拼出空 `api_key=`；`getCoverArtBytes` 未校验图片魔数；`getAlbumList` 忽略 `fromYear`/`toYear`；`getAlbum`/`search` 缺 `Recursive: true`；`createPlaylist` 空 ID 仍返回非 null | URL 编码安全、封面校验严格、查询参数与层级一致 | `Uri.encodeComponent` 编码 ID；复用图片魔数校验；补 `Years` / `Recursive: true`；`createdId.isEmpty` 返回 `null` |
| P2-8 | `lib/player/remote/proxy/remote_media_resolver.dart` (L61–145, L169–185, L770–816) | `parseUri` 未校验 `queryIdx < slashIdx`；`extractCoverArtId` 会把本地路径当 ID；`fetchSidecarLrc`/`fetchEmbeddedLyrics` 在服务器被删时抛 `StateError` | 特殊字符 URI 解析健壮，删服务器后歌词查询优雅降级 | 校验分隔符顺序；限制 `extractCoverArtId` 排除本地路径；改用 `firstWhereOrNull` |
| P2-9 | `lib/player/remote/services/remote_folder_cover_service.dart` (L170–320, L420–465) | 无并发去重、未先检查 `contentLength > maxBytes`、`searchSubtree` 无 `visited` 去重、负缓存满 2000 直接 `clear()` | 同目录并发只扫描一次，不白传超大文件，避免循环 | 增加 in-flight Map、前置 size 检查、`visited` 集合与 FIFO/LRU 淘汰 |
| P2-10 | `lib/player/remote/services/webdav_metadata_helper.dart` (L97–125) | `tagData.readError == true` 时仍会保存可能残缺的封面 | 短读时不覆盖已有正常封面 | `readError` 为 true 时跳过封面保存或校验通过后再写入 |

---

## 第四批（P3）：UI 细节、生命周期、文案与死代码清理

### P3-1 WebDAV 浏览与右键菜单一致性
- **位置**：`lib/pages/remote/remote_folder_browser_page.dart`（L682 vs L825、L769–788、L884–896、L1538、L1915）、`lib/utils/remote_context_menu_utils.dart`（L1020/1044、L1545–1553、L1770、L1806–1821）
- **问题与现状**：
  - 多选子目录“从媒体库移除”因 `isFolderIndexed` 与 `findExactRoot` 不一致而静默无效。
  - 多选文件夹下载未递归，且硬编码 `contentLength: 0`、缺少 `await`。
  - 同一目录“播放全部”与单曲点击的 `PlaybackSource.id` 前缀不一致（`webdav-` vs `remote-`）。
  - 无音频可下载时误用 `l10n.noActiveDownloads`；歌单菜单误用 `l10n.downloadAlbum` / `l10n.viewAlbumDetails`。
  - `build()` 中同步调用 `existsSync()`；`dispose()` 无条件清空全局 `librarySelectionScopeProvider`。
- **理想状态**：菜单动作、枚举范围、文件大小、提示文案与来源前缀前后一致，UI 线程无同步磁盘 IO。
- **修改方法**：逐项对齐语义与本地化文案，将 `existsSync()` 移至加载/扫描阶段缓存，`dispose()` 仅在当前 scope 为本页且曾激活时清理。

### P3-2 异步 `mounted` 安全与控制器释放
- **位置**：`remote_download_manager_page.dart:76–82`、`remote_playlist_detail_page.dart`（多处 + `_showRenameDialog:866–925`）、`remote_folder_browser_page.dart`（L696、L1891、L1968）、`remote_context_menu_utils.dart`（L418、L702、L714、L905–930、L969、L1203、L1443、L1780）、`remote_album_detail_page.dart`（L473、L970）、`remote_library_selection_actions.dart`（L442、L508）
- **问题与现状**：`flutter analyze` 报告多处 `use_build_context_synchronously`，且多处 `await` 后未判 `mounted` 就调用 `setState`/`ref.read`；`_showRenameDialog` 的 `TextEditingController` 未 `dispose()`。
- **理想状态**：所有异步回调在操作 UI/State/Ref 前严格守卫 `mounted`，对话框控制器可靠释放。
- **修改方法**：补齐 `if (!mounted) return;` / `if (!context.mounted) return;`，`_showRenameDialog` 用 `whenComplete(controller.dispose)` 或独立 StatefulWidget。

### P3-3 错误反馈与视觉小问题
- 收藏/取消收藏失败补上 `showToast` 反馈（`remote_album_detail_page.dart`、`remote_artist_detail_page.dart`、`remote_library_page.dart`）。
- `remote_library_dashboard_view.dart:264` 传入真实的 `hasPlayingMusic`，避免迷你播放器遮挡底部内容。
- 清理 `flutter analyze` 报告的 2 条 `unused_local_variable`（`isZh`）以及 `smb_client.dart:304,324` 已弃用的 `isCanceled`（改用 `cancelToken`）。
- `add_edit_remote_server_dialog.dart` 收紧 URL 自动识别规则（避免 `:445` 命中 `:4450`、`/dav` 命中 `/david`），切换类型/URL 时清理旧的 `_mismatchedServerType`。

### P3-4 清理遗留的 12 个 1 行 `navidrome_*.dart` 死导出文件
*（待确认后执行）* 删除以下在 `lib/` 和 `test/` 均为 0 引用的重命名残留文件：
- `lib/pages/remote/navidrome_album_detail_page.dart`
- `lib/pages/remote/navidrome_artist_detail_page.dart`
- `lib/pages/remote/navidrome_library_page.dart`
- `lib/pages/remote/navidrome_playlist_detail_page.dart`
- `lib/pages/remote/widgets/navidrome_albums_tab.dart`
- `lib/pages/remote/widgets/navidrome_artists_tab.dart`
- `lib/pages/remote/widgets/navidrome_header_bottom.dart`
- `lib/pages/remote/widgets/navidrome_playlists_tab.dart`
- `lib/pages/remote/widgets/navidrome_search_tab.dart`
- `lib/pages/remote/widgets/navidrome_selection_actions.dart`
- `lib/pages/remote/widgets/navidrome_songs_tab.dart`
- `lib/player/remote/navidrome_navigation.dart`

---

## 整体回归验证清单

每完成一批改动后执行：
1. `flutter analyze lib/player/remote lib/pages/remote lib/utils/remote_library_playback.dart lib/utils/remote_context_menu_utils.dart lib/utils/remote_download_feedback.dart lib/dialogs/add_edit_remote_server_dialog.dart`
2. 针对性运行 `test/player/remote/`、`test/pages/remote/` 与新增的回归单元测试
3. 视改动范围执行 `./scripts/run_tests.sh`
