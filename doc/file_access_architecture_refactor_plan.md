# 跨平台文件读写架构问题梳理与重构计划

> 说明：本文档基于对 `scoped_file_access/`、`lib/` 与 `audio_core/` 现状的代码审查整理，用于明确当前文件访问体系的缺陷、收敛原则与分阶段重构路径。

---

## 一、现状与痛点

虽然项目已搭建 `scoped_file_access` 插件作为跨平台文件访问门面，但当前仍处于**“半抽象、半穿透”**状态，底层平台差异仍在向业务层和 UI 层泄漏，导致开发心智负担重且容易引入隐性缺陷：

### 1. 已暴露的具体 Bug 与隐患

1. **标签写回后未受保护地同步读取 `lastModifiedSync()`**
   - `lib/player/metadata/metadata_helper.dart` 中 `saveSelectedSongMetadata`（第 609、642 行）和 `saveDatabaseMetadataToFile`（第 710 行）在 `_writeSelectionMetadataToFile` 释放写租约之后，直接裸调 `File(filePath).lastModifiedSync()`（且无 `try/catch` 保护）。
   - 在 Apple 外部文件或 Android 无媒体权限仅 SAF 授权场景下，标签已经写入成功，但随后 `lastModifiedSync()` 会抛出异常并触发外层 `catch` 返回 `null` / `false`，导致“文件已修改但数据库未更新、UI 误判保存失败”。
   - 同时 `saveSelectedSongMetadata` 第 604 行将 `metadataTextScanned` 设为 `now`，第 643 行却只将 `lastModifiedTime` 更新为 `mtime`（未同步 `metadataTextScanned`）。
2. **Android SAF 目录每次重扫退化为全量重解析**
   - `lib/player/scanner/scanner_directory_scanner.dart` 的 `discoverMusicFiles`（第 46–65 行）通过 `ScopedFileAccess.listFiles` 仅取回路径字符串，`lastModifiedTime` 为 `null`。
   - `lib/player/scanner/scanner_scan_pipeline.dart` 的 `classifyDiscoveredFiles`（第 123–182 行）见 `lastModifiedTime == null` 后调用 `loadLastModifiedTimes`，而第 70 行直接执行 `File(path).lastModified()`。Android 无媒体权限时全部返回 `null`，最终命中 `currentLastModified != null` 为假，导致**每次扫描均被判定为 `ScanFileStage.full`**。
3. **局域网分享发送端在 Android SAF 下失效**
   - `lib/player/sharing/sharing_service.dart` 的 `sendFiles`（第 2293–2300 行）调用 `ScopedFileAccess.withReadAccessMany` 后丢弃了 `readableTargets` 参数，而在第 2655 行直接执行 `File(fileInfo.path).openRead()`。
4. **豆包 AI 歌词读取/上传绕过 `ScopedFileAccess`**
   - `lib/player/lyrics/lyrics_ai_doubao.dart`（第 65、174、220、263 行）直接调用 `File(filePath).exists()` 和 `MultipartFile.fromFile(file.path)`，与同目录下已走 `ScopedFileAccess` 的 Gemini / OpenRouter 实现不一致，无法兼容 SAF 与受限路径。
5. **目录封面探测与同步 TagLib 调用绕过授权层**
   - `MetadataHelper.findDirectoryCover`（第 782–847 行）与 `FolderCoverResolver.defaultProbeSongHasCoverSync`（`lib/player/scanner/folder_cover_resolver.dart` 第 30–60 行）使用同步 `File` / `Directory` 与同步 `TagLibFile.open`，既未走 SAF 映射，也未受 Apple 瞬态租约保护。

### 2. 结构性问题与高心智负担根源

1. **`withReadAccess` 回调参数语义分裂**
   - `ScopedFileAccess.withReadAccess(path, (readableTarget) => ...)` 在 Apple 上返回本地 POSIX 路径，在 Android SAF 下却返回 `content://...` URI。
   - 上层大量调用方（`ArtworkResolver`、`LoudnessBackfillNotifier`、`AudioService.getAudioDetails`、`PlaylistService.importPlaylistsFromM3u`）误将 `readableTarget` 当作可构造 `File(readableTarget)` 的路径，在 Android SAF 下形成隐性故障点。
2. **门面能力缺口与后端行为不对称**
   - `ScopedFileAccess` 缺少 `openRead(path)` 流式读取、缺少带 `mtime`/`size` 的目录条目列举（`listEntries`）、缺少统一可读/可写能力探测（`canWrite`）。
   - `AndroidScopedFileAccessBackend` 中，`readBytes` 先试 POSIX 再回退 SAF，而 `exists`/`stat`/`listFiles`/`writeBytes`/`commitTempFile` 只要有映射就优先走 SAF；且 `writeBytes`/`commitTempFile`/`delete`/`listFiles` 未处理 `content://` URI（与 `readBytes`/`stat`/`exists` 不对称）。
3. **平台知识泄漏到业务与 UI 层**
   - `/storage/`、`/sdcard/` 硬编码判定重复散落在 `MetadataHelper` 与 `PlaybackSessionManager`。
   - `TranscodeDialog` 在 UI 层直接判断 `Platform.isAndroid && !AudioConverter.isAppPrivateAndroidDirectory(...) && !ScopedFileAccess.hasPersistentGrant(...)`。
   - `ScannerService.addRootPath`（含冗余参数 `persistentDocumentId`）和 `MusicFoldersDialog` 裸用 `FileSystemEntity.isFileSync`；Linux 端虽无租约却仍通过 `_supportsPersistentAccess` 走一遍 `registerPersistentGrant` + `hold`。
4. **同类职责多处重复维护**
   - iOS/macOS 路径规范化与沙盒修复分散在 `IosPathManager`、`ScannerPathUtils` 与 `scoped_file_access` 内部的 `AppleScopedFileAccessBackend` / `SecurityScopedBookmarkStore`（Swift 持久化 key 仍残留 `audio_core.securityScopedBookmarks`）。
   - 外部打开文件双通道并存：iOS 走 `ScopedFileAccess`，macOS/Android 另走 `MethodChannel('vynody/file_opener')`（且 `MainActivity.kt` 兜底会把 `content://` 拷贝至 `cacheDir/external_opened/` 且按文件名覆盖、无清理）。
   - Android 写音频标签走 `MediaStore.createWriteRequest` + TagLib FD，写旁挂 `.lrc` 却走 SAF `DocumentFile`，两套逻辑割裂。
5. **UI 层裸用 `Image.file` / `FileImage`**
   - 迫使业务与页面层（`PlaybackPage._pathExists`、`MetadataHelper.isFileReadable`、`ArtworkResolver`）到处维护“试打开探测 + 负缓存”来避免沙盒 `EPERM` 红叉，也无法兼容 `content://` 图片。

---

## 二、理想状态

建立两条清晰、低心智负担的架构边界：

1. **私有目录 vs 外部路径二元分界**
   - **App 私有目录**（`ApplicationSupportDirectory` / `TemporaryDirectory` 内的数据库、缩略图缓存、歌单 JSON、自定义字体、转码临时文件）：直接走 `dart:io`，零抽象开销。
   - **一切外部/用户路径**（扫描目录、曲库歌曲、导出目标、分享目录、选中的文件）：业务层**严禁直接构造 `File` / `Directory` / `FileSystemEntity`**，统一通过 `ScopedFileAccess` 访问。
2. **门面 API 严格区分“透明 I/O”与“原生桥接句柄”**
   - **透明 I/O 层**（只进出逻辑路径与 Dart 数据/Stream）：`exists`、`directoryExists`、`stat`、`listEntries`、`readBytes`、`openRead`、`writeBytes`、`writeString`、`commitTempFile`、`delete`、`canRead`、`canWrite`。业务层使用这组 API 时完全无须关心底层是 POSIX、`content://` 还是 Security-Scoped Bookmark。
   - **原生桥接层**（仅供 `audio_core`、`flutter_taglib`、FFmpeg 等原生库使用）：显式返回结构化目标 `ScopedNativeTarget`（区分 `posixPath` 与 `contentUri`，并按需提供 `openFd`），从类型层面彻底消除“把 `content://` 当作 `File` 路径”的误用。
3. **单一权威入口**
   - 外部文件打开（iOS / macOS / Android）、路径规范化与书签恢复均收敛到 `scoped_file_access`，主工程只保留应用层迁移（如数据库路径前缀更新）逻辑。

---

## 三、改动方案与待确认的技术选型

### 待确认选型（需确认后实施）

1. **Android SAF 流式读取（`openRead`）实现方式**
   - **方案 A（推荐）**：Kotlin 端通过 `ContentResolver.openInputStream` 分块读取，经 EventChannel / 流式分片接口推送 `Stream<Uint8List>` 给 Dart；非 Android 或直连可读路径走 `File(path).openRead()`。优点：零临时文件、无 FD 泄漏风险、可随时取消。
   - **方案 B**：复用 `openFileDescriptor` 拿原生 `fd` 并通过 `/proc/self/fd/<fd>` 或 FFI 读取。优点：少一次通道拷贝；缺点：不同 Android 机型 SELinux/Dart VM 行为不一致，且 `detachFd` 后异常处理与关闭时机极易泄漏 FD。
2. **`withReadAccess` 语义分裂的治理方式**
   - **方案 A（推荐）**：业务层的纯文件读取（`ArtworkResolver`、`LoudnessBackfillNotifier` 存在性检查、`PlaylistService` M3U 读取、`DoubaoLyricsService` 上传等）全面改用 `ScopedFileAccess` 透明 I/O（`stat`、`readString`、`openRead`），不再调用 `withReadAccess`；保留并重命名/重构给原生引擎和 TagLib 用的 `withNativeTarget`（返回结构化 `ScopedNativeTarget`）。
   - **方案 B**：在 `withReadAccess` 内对 Android SAF 自动拷贝到临时文件，强行保证回调拿到的永远是本地文件。缺点：读取/探测/计算响度时会把大音频完整拷贝进缓存，性能与磁盘开销不可接受。
3. **外部图片渲染方式**
   - **方案 A（推荐）**：新增轻量 `ScopedFileImageProvider`（内部按需走 `ScopedFileAccess.readBytes` 并处理权限异常），用于外部/未确认来源封面；App 私有缩略图缓存仍直接用 `Image.file`。
   - **方案 B**：继续全部用 `Image.file`，在读取外部图片前统一先拷贝到临时缓存目录。缺点：额外引入缓存生命周期管理与初次加载延迟。

---

### 分阶段实施步骤

#### 阶段 1：优先止血（修复已确认的高危 Bug，低风险可先做）
1. 修复 `MetadataHelper.saveSelectedSongMetadata` 与 `saveDatabaseMetadataToFile`：用 `ScopedFileAccess.stat(filePath)` 替代写后的裸 `File(filePath).lastModifiedSync()`，加兜底保护并同步 `metadataTextScanned`。
2. 清理 `ScannerService.addRootPath` 的无用参数 `persistentDocumentId`，避免 Linux 无效走租约逻辑。

#### 阶段 2：补齐 `scoped_file_access` 能力短板与契约收口
1. 扩展 `ScopedFileAccess` API：
   - 新增 `openRead(String path)`（支持流式读）。
   - 新增 `listEntries(String dirPath, ...)`（同时返回 `path`、`size`、`lastModifiedMs`，让 Android SAF 扫描一次完成，无需二次 `stat`）。
   - 新增 `canWrite(String path)`（替代 UI 层的 `AudioConverter.isAppPrivateAndroidDirectory` + `hasPersistentGrant` 手工组合判断）。
   - 补齐 `AndroidScopedFileAccessBackend` 对 `content://` 的写/删/列举对称处理，统一直连与 SAF 路由优先级，并清理 `withWriteAccess` 等无意义穿透调用。
2. 推出强类型原生桥接对象 `ScopedNativeTarget`，将 `withReadAccess` 中误用 `File(readableTarget)` 的业务调用全部迁出。

#### 阶段 3：主工程业务去 `dart:io` 化（外部路径全量收口）
1. **扫描与元数据链路**：
   - `ScannerScanPipeline.loadLastModifiedTimes` 与 `MetadataHelper.processMetadata` 改用 `listEntries` 携带的 `mtime` 或 `ScopedFileAccess.stat`。
   - `ScannerDirectoryScanner`、`ScannerService._isRootPathAvailable`、`PlaybackSessionManager.songExists` 收口到 `ScopedFileAccess.directoryExists` / `exists` / `canAccess`。
   - `MetadataHelper.findDirectoryCover` 与 `FolderCoverResolver` 改为使用 `ScopedFileAccess` 枚举/探测（并保留高频缓存）。
2. **传输、歌词、歌单与音频详情**：
   - `SharingService.sendFiles` 改用 `ScopedFileAccess.openRead(path)`。
   - `DoubaoLyricsService` 与 `GeminiLyricsApiClient` / `OpenRouterLyricsService` 对齐，统一通过 `ScopedFileAccess` 读取与流式上传。
   - `AudioService.getAudioDetails`、`LoudnessBackfillNotifier`、`ArtworkResolver`、`PlaylistService.importPlaylistsFromM3u` 消除在回调内裸用 `File(...)` 的写法。
3. **工具与弹窗**：
   - `TranscodeDialog`、`MusicFoldersDialog`、`SongContextMenuUtils` 移除裸 `FileSystemEntity` 与私有路径硬编码判断。

#### 阶段 4：收口重复的平台基建（可独立迭代）
1. 统一 macOS / Android 的 `vynody/file_opener` 与 iOS 的 `ScopedFileAccess.attachOpenedFilesHandler`，由原生入口统一完成持久化授权登记再投递给 Dart（并处理好 Android 缓存临时文件的去重与清理）。
2. 梳理 `IosPathManager`、`ScannerPathUtils` 与 `AppleScopedFileAccessBackend` 的边界：将底层路径规范化与书签解析下沉到 `scoped_file_access`，主工程仅保留历史数据库路径前缀迁移逻辑。
3. 视选型确认情况，引入 `ScopedFileImageProvider` 替换外部封面处的裸 `Image.file`。

---

## 四、验证计划

- **`scoped_file_access` 单测**：补充 `openRead`、`listEntries`、`canWrite`、`ScopedNativeTarget` 与 Android `content://` 写入分支测试。
- **主工程单测与回归**：
  - 补充 `MetadataHelper` 写回后在 SAF/受限权限下不因 `lastModified` 抛错的回归测试；
  - 补充 `ScannerScanPipeline` 对 SAF 列表携带 `mtime` 不触发全量重扫的测试；
  - 补充 `SharingService` 与 `DoubaoLyricsService` 通过 `ScopedFileAccess` Fake 后端读取/上传的测试；
  - 运行 `flutter analyze lib` 与 `./scripts/run_tests.sh` 确保全绿。
