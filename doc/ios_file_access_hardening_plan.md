# iOS 文件读写权限架构加固与防回归计划

> 背景：历经多轮重构，Apple 平台的书签与作用域管理已收口至独立插件 `scoped_file_access`。但在全链路复查中，仍发现若干会导致「播放中途失权」的异步竞态，以及大量散落在业务层与桥接层的裸 `dart:io` / 无租约原生调用。本文档系统梳理现有隐患，并给出**从结构上根治**及**低成本防回归**的实施方案。

---

## 一、现状与痛点

当前问题之所以「修一个冒一个」，根源在于三点结构性缺陷：

1. **双份状态机（Dual Source of Truth）**：Dart 侧 `AppleScopedFileAccessBackend._held` 与 Swift 侧 `SecurityScopedFileAccessCoordinator.activeAccessHolders` 各自维护一份持有者账本，中间隔着异步 Pigeon 通道，缺乏原子性与代际号保护。
2. **命令式手工租约暴露过深**：`hold` / `holdExclusive` / `release` 允许不同模块借用同名常驻 holder，且释放与获取跨异步边界执行，天然容易产生竞态与误释放。
3. **调用边界不封闭且无自动化门禁**：底层桥接（如 `flutter_taglib`）不自带兜底租约，业务层可随意直接 `import 'dart:io'` 访问外部文件路径，只能依赖人工排查。

### 完整隐患清单

#### P0 · 直接导致「开始能播、过一会儿权限丢失」

| # | 位置 | 隐患描述 | 触发场景 |
|---|---|---|---|
| 1 | `scoped_file_access/lib/src/backends/apple_backend.dart:558-581`<br>`audio_core/lib/src/audio_engine/rust_audio_engine.dart:169-173` | **`holdExclusive` 与 `crossfade` 定时器异步竞态**：`crossfade(B)` 结束后的 `Timer` 发起 `unawaited(_acquireExclusivePlaybackLease(B))`，且无法取消已发出的异步任务；`holdExclusive(B)` 在 `await hold(B)` 后会无条件释放所有 `holder == playback && key != playback|B` 的租约。若此时已切歌到 `C`，会直接释放正在播放的 `C`。此外，`holdExclusive` 先同步 `_held.remove` 再异步 `_endRaw`，若与同路径并发 `hold` 交错，Swift 侧（`Set` 语义）会被晚到的 `_endRaw` 清空并 `stopAccessing`，而 Dart `_held` 仍认为已持有，导致永久失权。 | 开启 Crossfade 切歌、快速连续切歌、播放外部单文件或跨目录切歌 |
| 2 | `scoped_file_access/lib/src/backends/apple_backend.dart:500-509`<br>`scoped_file_access/darwin/.../SecurityScopedFileAccess.swift:689-693`<br>`audio_core/lib/src/audio_engine/rust_audio_engine.dart:60-64` | **系统回收句柄后无自愈机制**：Dart `_held` 与 Swift `startedSecurityScope[key] == true` 均缓存「已授权」状态，不会重新解析书签或重新调用 `startAccessingSecurityScopedResource()`。且 `RustAudioEngine.load` 忽略了 `lease.granted`，失败时没有强制刷新作用域并重试的兜底。 | 长时间后台挂起恢复、iCloud Drive / 第三方 File Provider 或外接存储回收扩展 |
| 3 | `scoped_file_access/lib/src/backends/apple_backend.dart:403-420` | **`streamEntries` 误用常驻 `ScopedAccessHolder.scanner`**：一次性目录遍历借用了与 `ScannerService` 相同的常驻 holder（同类 `openRead` 用的是瞬态 `reader`）。若 `streamEntries(root)` 先于 `ScannerService` 建租，`ScannerService` 见 `isHeld == true` 会跳过建租，待流结束进入 `finally` 便会把整个曲库根目录的 `scanner` 租约撤掉。 | 冷启动/刷新目录时与 `ScannerService` 持租交错 |

#### P1 · 外部单文件 / 非播放态读写失败（漏包租约或裸 `dart:io`）

| # | 位置 | 隐患描述 |
|---|---|---|
| 4 | `scoped_file_access/lib/src/backends/apple_backend.dart:620-637` | `withWritableFile` 注释过时，硬编码对 `p.dirname(norm)` 申请写租约。实际上 Swift 侧已支持单文件精确匹配与父目录向上查找，强取父目录会导致单独授权的文件写入失败。 |
| 5 | `audio_core/lib/src/audio_engine/rust_audio_engine.dart:459-481, 534-543`<br>`audio_core/lib/src/audio_engine/flutter_taglib_metadata_bridge.dart:34-48, 112-137, 334-348` | `getTrackMetadata`、`removeAllTags` 及 TagLib 桥接层本身未包裹 `ScopedFileAccess.withReadAccess` / `withWriteAccess`；仅靠曲库目录的 `scanner` 租约兜底，外部单文件在非播放态直接失败。 |
| 6 | `lib/player/metadata/metadata_helper.dart:708-775, 1517-1690, 1752-1790, 1905-1945` | `isFileReadable`、`findDirectoryCover`、`readMetadataBatch`、`readMetadataIsolate` 等直接调用裸 `File` / `Directory` / `TagLibFile.open` / `readBatchAsync`，未走 `ScopedFileAccess` 读租约。 |
| 7 | `lib/player/scanner/folder_cover_resolver.dart:30-79` | `defaultProbeSongHasCoverSync` / `defaultProbeSongHasCover` 直接使用 `File(resolved)` 与 `TagLibFile.open(resolved)` 探测封面。 |
| 8 | `lib/player/audio/audio_service.dart:93-95, 1389, 1628, 2681`<br>`lib/player/audio/playback_queue_processor.dart:75, 559-560` | 播放元数据刷新、波形加载、队列预检仍使用裸 `File(song.path).existsSync()` / `lastModified()`，外部单文件在未持租时易误判不存在。 |
| 9 | `lib/player/metadata/artwork_resolver.dart:441-445, 467-469`<br>`lib/widgets/folder_header_banner.dart:182, 305, 898` | 读取外部目录封面原图（如 `cover.jpg`）时直接用 `File(raw.filePath!).readAsBytes()` / `FileImage(File(path))`，绕过了 `ScopedFileAccess.readBytes` 与 `ScopedFileImageProvider`。 |
| 10 | `lib/player/audio/media_drop_import_service.dart:252-268`<br>`lib/player/metadata/remote_song_matcher.dart:74`<br>`lib/utils/artwork_signature.dart:59`<br>`lib/pages/sharing_page.dart:189, 296, 303`<br>`lib/player/scanner/scanner_service.dart:3181` | 多处零散使用 `FileSystemEntity.isFileSync` / `isDirectorySync` / `typeSync` / `File(path).exists()` / `Directory(path)` 直接探测外部路径。 |

#### P2 · 书签可靠性与长期运行退化

| # | 位置 | 隐患描述 |
|---|---|---|
| 11 | `scoped_file_access/darwin/.../SecurityScopedFileAccess.swift:80-105`<br>`scoped_file_access/darwin/.../ScopedFileAccessPlugin.swift:224, 396, 409` | iOS 创建书签时若 `.minimalBookmark` 抛出异常，会静默回退到 `options: []`（注释已明确其跨重启必败）；且插件层忽略了 `registerPersistentAccess(for: url)` 的布尔返回值，无法向上暴露授权落盘失败。 |
| 12 | `scoped_file_access/darwin/.../SecurityScopedFileAccess.swift:139, 394-403` | 单文件书签采用 200 条固定上限 LRU 淘汰。用户通过「用 Vynody 打开」或单选文件累积超过 200 首后，歌单中的旧单曲书签会被淘汰，无法再播放。 |
| 13 | `lib/player/scanner/scanner_service.dart:1397-1399, 1427-1432` | `canUsePersistentAccess` 仍以 `_playerController != null` 作为门控（`scoped_file_access` 独立前的历史残留），导致冷启动阶段根目录 `scanner` 租约延迟到播放器挂载后才异步补齐。 |
| 14 | `scoped_file_access/darwin/.../SecurityScopedFileAccess.swift:672, 816` | 每次 `beginScopedAccess` 与 `releaseAccess` 均重新调用系统 `URL(resolvingBookmarkData:)`，高频 `stat`/`fileExists` 存在多余 IPC 开销；且 `releaseAccess` 若解析异常回退到子路径 `requestKey`，会匹配不到父目录 `scopeKey` 造成引用计数残留。 |

---

## 二、理想状态

1. **单一真相来源（Single Source of Truth）**：所有活跃作用域及其 holder 集合仅由原生 `SecurityScopedFileAccessCoordinator.stateQueue` 单点维护，Dart 侧不再缓存易失步的 `_held` 状态机。
2. **原子化、带代际校验的常驻同步**：常驻 holder（`scanner` / `playback` / `sharing`）统一通过原生原子接口 `syncHolderPaths(holder, paths, generation)` 声明式更新；过期异步请求自动丢弃，不可能出现跨切歌误释放。
3. **类型隔离**：在 Dart 类型层将「常驻 holder」与「瞬态 holder」拆分为不同类型，编译期杜绝一次性 I/O 误借常驻 holder。
4. **底层封闭 + 失败自愈**：所有直接打开文件句柄的底层桥接自带瞬态租约包裹；App 切回前台与引擎加载遇权限错误时自动刷新作用域并重试。
5. **低成本自动化防回归**：通过静态扫描脚本 + 并发竞态单测 + Debug 失权日志，在数秒内发现任何新增的裸 `dart:io` 或租约竞态，不再依赖人工通读全库。

---

## 三、改动方案

建议按**「先立门禁 → 再收口架构 → 最后清零存量」**三个阶段推进：

### 阶段一：建立低成本自动化门禁与压测（先暴露问题，防新增）

1. **新增静态检查脚本 `scripts/check_scoped_file_access.sh`**
   - 使用 `rg` 扫描 `lib/` 与 `audio_core/lib/`：
     - **规则 1（裸 `dart:io` 拦截）**：禁止在白名单之外直接调用 `File(`、`Directory(`、`FileSystemEntity.`、`FileImage(`、`Image.file(`。白名单仅包含：
       - `scoped_file_access/` 插件内部；
       - 明确操作应用私有沙盒目录（`getApplicationSupportDirectory` / `getTemporaryDirectory` / 数据库 / 日志 / 缩略图缓存）的模块或经注释豁免行（如 `// scoped_file_access: allow-private-io`）。
     - **规则 2（收敛手工租约调用面）**：限制常驻 holder 同步 API 仅允许在 `ScannerService`、`RustAudioEngine`、`SharingService` 三个白名单文件内调用，其余业务代码一律使用闭包式 `withReadAccess` / `withWriteAccess` / `withWritableFile`。
   - 将该脚本纳入日常预检流程（与 `flutter analyze lib` 并列）。

2. **新增纯 Dart 并发竞态压测（无需真机，秒级运行）**
   - 在 `scoped_file_access/test/` 与 `audio_core/test/` 中基于 Mock `AppleFileAccessHostApi` 注入随机延迟，并发交错执行：
     - `load(A)` → `crossfade(B)` → 快速 `load(C)` → `prepareForFileWrite` → `streamEntries` → `stop`。
   - 校验不变量：任意时刻，当前播放曲目在 Mock 原生层必须处于 active 状态，且不能出现未配对的 `stopAccessing`。

3. **Swift 侧补充 Debug 失权追踪日志**
   - 在 `#if DEBUG` 下，于 `releaseAllAccessLocked` 调用 `stopAccessing` 及 `startAccessing` 返回 `false` 时输出结构化日志（含 `scopeKey`、最后释放的 `holder`、触发原因），便于真机秒级定位失权源头。

---

### 阶段二：原生层与插件层架构收口（彻底消灭竞态与失权）

1. **新增原子同步接口并引入代际号（`generation`）**
   - Pigeon `AppleFileAccessHostApi` 新增：
     - `syncHolderPaths(String holder, List<String> paths, int generation) -> List<String>`（返回授权失败的路径列表）；
     - `refreshActiveScopes() -> List<String>`（重新解析并刷新当前活跃作用域，返回失效路径）；
     - `forceRefreshScope(String path) -> bool`（针对单路径强制重新解析书签并重新 `startAccessing`）。
   - Swift `SecurityScopedFileAccessCoordinator` 在 `stateQueue` 内记录 `lastGenerationByHolder[holder]`：
     - 若 `generation < lastGenerationByHolder[holder]`，直接忽略过期请求；
     - 否则在单次锁内**先为新路径集建立/保留作用域，再释放旧路径集差集**，保证新旧交接无窗口期。
   - Dart `AppleScopedFileAccessBackend` 移除 `_held` 作为真相来源，直接透传原生原子同步；`RustAudioEngine` 维护自增 `_playbackLeaseGeneration`，`crossfade` 定时器回调携带当时的 `generation`，切歌时自然失效。

2. **类型层隔离常驻 Holder 与瞬态 Holder**
   - 拆分 `PersistentAccessHolder`（`scanner` / `playback` / `sharing`）与 `TransientAccessHolder`（`reader` / `writer`）。
   - `streamEntries` 改为瞬态 `reader`（与 `openRead` 一致），彻底消除与 `ScannerService` 冲突。

3. **内置失效自愈机制**
   - `AppLifecycleState.resumed` 时调用 `ScopedFileAccess.refreshActiveScopes()`，并在发现失效作用域时触发根目录健康检查。
   - `RustAudioEngine.load` / `crossfade` / `transition` 首次加载失败且疑似权限错误（或 `lease.granted == false`）时，自动触发 `forceRefreshScope(path)` 后重试一次，再向上抛错。

4. **修复原生书签细节**
   - iOS `createBookmarkData` 移除静默回退到 `options: []` 的逻辑，`.minimalBookmark` 失败时直接返回错误并由 `ScopedFileAccessPlugin` 向上反馈；
   - `withWritableFile` 改为先尝试对 `norm` 申请写租约（覆盖单文件授权与父目录授权），在 `WriteMode.atomic` 需要创建同目录临时文件时再额外覆盖 `p.dirname(norm)`；
   - 在 `SecurityScopedFileAccessCoordinator` 中维护 `requestKey -> scopeKey` 的活跃映射表，避免 `releaseAccess` 重复解析书签且防止解析失败导致的计数泄漏；
   - 评估调高单文件书签上限（例如 1000 条），并在淘汰时跳过当前播放队列或歌单仍引用的路径（或由应用层定期同步活跃单文件集合）。

---

### 阶段三：底层桥接自封闭与存量裸 `dart:io` 清零

1. **底层桥接自带租约**
   - `flutter_taglib_metadata_bridge.dart` 的读/写/清标签接口统一内置 `ScopedFileAccess.withReadAccess` / `withWriteAccess`（或 `withReadAccessMany`）。
   - `MetadataHelper.readMetadataBatch`、`FolderCoverResolver.defaultProbeSongHasCover` 统一包裹读租约后再进入 TagLib 读取。
2. **清理业务层存量裸 `dart:io`**
   - 替换 `audio_service.dart`、`playback_queue_processor.dart`、`artwork_resolver.dart`、`metadata_helper.dart`、`media_drop_import_service.dart`、`remote_song_matcher.dart`、`sharing_page.dart`、`folder_header_banner.dart` 等处的裸 `File` / `Directory` / `FileSystemEntity` 调用，统一走 `ScopedFileAccess` 与 `ScopedFileImageProvider`。
   - 移除 `ScannerService._init` 中已过时的 `_playerController != null` 门控，使根目录 `scanner` 租约在启动最早阶段即生效。
3. **运行 `scripts/check_scoped_file_access.sh` 验收归零**。

---

## 四、验证与回归清单

1. **静态门禁**：`./scripts/check_scoped_file_access.sh` 退出码为 0，`flutter analyze lib` 零错误。
2. **Dart 单测**：`scoped_file_access`、`audio_core`、主工程新增的并发竞态与失权自愈测试全部通过。
3. **iOS 原生 XCTest**：在 `ios/RunnerTests/RunnerTests.swift` 补充 `syncHolderPaths` 原子切换、过期 `generation` 丢弃、`forceRefreshScope` 重试、`releaseAccess` 无需二次解析书签等测试。
4. **iOS 真机核查重点**：
   - 外部目录（Files / iCloud Drive）开启 Crossfade 连续快速切歌 20 次；
   - 从「文件 App → 用 Vynody 打开」导入外部单曲，播放中切后台静置后切回前台继续播放与拖动进度；
   - 播放外部单曲的同时编辑其内嵌标签、读取波形与封面，确认无权限丢失。

---

## 五、落地记录（2026-12-03，第二轮）

上一轮的 `syncHolderPaths` + 代际号 + 回前台刷新解决了「切歌途中误释放」，但复查发现
**「失权 → 判定缺失 → 删库」这条链路会把一时的权限问题升级成永久丢歌**，本轮据此收口：

| # | 位置 | 改动 |
|---|---|---|
| 1 | `lib/player/audio/audio_service.dart` `setSongMissingStateByPath` | 删除 `_db.deleteSongByPath(path)`。播放前的存在性探测在 Apple 平台会被假失权污染，不能作为删库依据；清理只保留扫描器的 `purgeMissingSongPaths`（完整遍历确认后再删）。 |
| 2 | `lib/player/audio/playback_session_manager.dart` `songExists` | 首次 `fileExists == false` 时在 iOS/macOS 上先 `forceRefreshScope(path)` 再探测一次，仍 false 才判缺失。回归：`test/player/playback_song_exists_self_heal_test.dart`。 |
| 3 | `lib/player/audio/audio_service.dart` `_songExists` | 探测成功时复位 `isMissing`，避免误标一次后元数据刷新/队列预热被永久跳过。 |
| 4 | `SecurityScopedFileAccess.swift` `refreshActiveScopes` / `forceRefreshScope` | 刷新失败不再 `releaseAllAccessLocked` 撤销 holder，改为 `markScopeStaleLocked`：保留账本与上次 URL，仅清 `startedSecurityScope`，下一次 `retainAccess` / `syncHolderPaths` 真正重开；重开成功时用 `releaseStaleURLIfNeededLocked` 配对归还旧句柄，避免计数叠加。 |
| 5 | `lib/main.dart` `didChangeAppLifecycleState` | 回前台刷新失败时输出失败 scope 列表，便于真机定位。 |
| 6 | `audio_core/lib/src/audio_engine/rust_audio_engine.dart` `transition` | 默认 `FadeMode.sequential` 的自动续播此前忽略 `syncHeldPaths` 的 failed 且加载失败不重试：后台失权时直接报错，要等用户回前台或手动点歌才恢复。现在 failed 路径先 `forceRefreshScope` 再重持，加载失败也刷新后重试一次；加载改走可注入的 `_loadNativeAudio`，音量交接新增 `setAudioVolumeOverride` 供测试。回归：`audio_core/test/rust_audio_engine_lease_test.dart`。 |

仍未闭环（属于数据可得性而非授权问题，需产品决策）：iCloud 文件被驱逐、外接存储拔出、
File Provider 断连时，即使授权有效也读不到；这类情况目前只表现为「加载失败」，没有
「重新下载 / 重新授权」的用户引导。另：书签按路径索引，容器/目录路径变化后匹配不到旧
bookmark，需用户重新选目录；单文件书签 LRU 上限 1000，超出后旧单曲会失去授权。
这两项用户已明确暂不做。
