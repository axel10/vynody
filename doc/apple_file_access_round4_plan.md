# Apple 平台文件权限管理第四轮修复计划

## 一、现状与痛点

前三轮重构完成了 `AppleFileAccess` 统一门面与通道拆分，iOS 核心租约模型已较完善，但深度审查仍暴露出以下明显问题：

1. **【P0 · macOS 沙盒】持久化书签注册在 macOS App Sandbox 下失效**
   - `SecurityScopedFileAccessCoordinator.registerPersistentAccess(for path:)` 对普通 `URL(fileURLWithPath: path)` 强制先执行 `startAccessingSecurityScopedResource()` 且 `guard started else { return false }`。
   - 在 macOS 沙盒下，Powerbox（`NSOpenPanel` / Finder 打开）授予进程的是内核级沙盒扩展，对普通 `URL(fileURLWithPath:)` 调用 `startAccessingSecurityScopedResource()` 恒返回 `false`，导致永远无法落盘 `.withSecurityScope` 书签，应用重启后所有外部目录被 `loadRootPaths` 清除。
   - 同时 `isCurrentSandboxPath` / `resolveSandboxInternalPath` 仅覆盖 `#if os(iOS)`，macOS 自身沙盒容器路径未纳入豁免。
2. **【P1 · iOS 外部打开】冷启动丢文件 & 通道就绪竞态**
   - `AudioCorePlugin` 仅实现 `scene(_:openURLContexts:)`，未实现 `scene(_:willConnectTo:options:)`，冷启动从“文件 App → 用 Vynody 打开”进入时丢失 URL 授权与事件。
   - `notifyOpenedPaths` 仅检查 `appleOpenedFilesChannel != nil`，在插件注册后、Dart 执行 `AppleOpenedFiles.attach()` 前触发的事件会直接 `invokeMethod` 而非入队，导致事件丢失。
3. **【P1 · 转码链路】重名检测早于权限申请，元数据复制晚于权限释放**
   - `AudioConverter.convertToOutputDirectory` / `convertFilesToOutputDirectory` 在 `hold(outputDirectory)` 之前调用 `_generateUniqueOutputPath`（`File.existsSync()`），无权限时易误判重名。
   - `convertFilesToOutputDirectory` 与 `TranscodeService.convertToOutputDirectory` 在释放输出与输入租约后才执行 `copyMetadata` 与日志探测，外部目录/文件会触发 EPERM。
4. **【P1 · macOS 多窗口】副窗口插件注册覆盖主窗口通道**
   - `desktop_multi_window` 创建副窗口时再次调用 `AudioCorePlugin.register(with:)`，单例复用逻辑会覆盖主窗口的 `MethodChannel` 并触发 `softCleanup()`。
5. **【P2 · 局部读写入口遗漏与租约残留】**
   - `loadWaveformFromRust`、`RustAudioEngine.extractFingerprint`、`TrackArtworkSupport.generateTrackArtwork`、`AudioService.getAudioDetails`、`SidecarLrcProvider._readLocalLrc`、`EmbeddedTagProvider.load`、AI 歌词本地音频读取（`LyricsAiService` / `GeminiLyricsApiClient` / `OpenRouterLyricsService`）、`ArtworkResolver.findRawArtwork`、`ArtworkExportHelper.resolveCoverBytes`、`RemoteDownloadService._checkFileExistsLocally` 未包裹 `AppleFileAccess.withRead`。
   - `SharingService.resetSharingFolderPathToDefault` 漏调 `releaseAll(sharing)`；`checkSharingFolderWritable` 对临时探测路径使用常驻 `hold` 导致租约残留。
   - `RustAudioEngine.prepareForFileWrite` / `finishFileWrite` 仍走旧的 `audio_core.player` 通道 + `default` holder，尚未收口到 `AppleFileAccess`。
6. **【P3 · 路径管理与迁移细节】**
   - `IosPathManager` 中 `_iosThumbRegex` 过宽（外部目录名含 `thumbnails/` 会被误重写），且 `normalize` 未剥离 `/private/var/`。
   - `ScannerService._healExternalBookmarkRootPaths()` 迁移根目录后未即时同步 `scanner` 租约。

## 二、理想状态

- macOS 与 iOS 沙盒下，目录/文件持久化书签创建、解析、重启恢复均可靠工作；macOS 多窗口互不干扰且共享进程级权限账本。
- iOS 外部打开文件在冷启动、热启动、引擎未就绪竞态下均可靠落盘书签并投递给 Dart。
- 转码、波形、指纹、封面、歌词、音频详情、下载探测、局域网共享及写入同步全链路均收口于 `AppleFileAccess`，无租约泄漏与 EPERM 漏网点。
- 补充覆盖上述全部修复的 Dart 单元测试、macOS/iOS 原生 XCTest 及集成测试。

## 三、改动方案

1. **Swift 原生层（`audio_core/darwin`）**
   - `SecurityScopedFileAccess.swift`：
     - 区分 `#if os(macOS)` 与 `#if os(iOS)` 的 `registerPersistentAccess(for path:)`：macOS 在无父书签覆盖时直接尝试 `bookmarkStore.remember(url: url)` 并验证可读/可解析，无需前置 `startAccessingSecurityScopedResource()`。
     - 扩展 `isCurrentSandboxPath` / `resolveSandboxInternalPath` 支持 macOS App Sandbox 容器（基于 `APP_SANDBOX_CONTAINER_ID` / `/Library/Containers/`）及 `com.apple.security.assets.music.read-write` 对应的用户音乐目录（仅当明确处于沙盒且可读时识别，或统一走书签+容器豁免）。
   - `AudioCorePlugin.swift`：
     - 将 `SecurityScopedFileAccessCoordinator` 改为进程级共享实例，每个 `FlutterPluginRegistrar` 注册独立 `AudioCorePlugin` 实例，彻底隔离 macOS 多窗口的 `MethodChannel`。
     - 增加 `isOpenedFilesChannelReady` 标记，仅在收到 `getPendingOpenedFiles` 后置位，之前一律入队 `pendingOpenedPaths`；补充 `scene(_:willConnectTo:options:)` 消费冷启动 `connectionOptions.urlContexts`。
2. **`audio_core` Dart 层**
   - `audio_converter.dart`：在安全作用域内执行输出路径冲突检测、转码及 `copyMetadata`。
   - `audio_engine_interface.dart` / `rust_audio_engine.dart` / `track_artwork_support.dart`：为 `loadWaveformFromRust`、`extractFingerprint`、`generateTrackArtwork`（无 bytes 时）补充 `AppleFileAccess.withRead`；将 `RustAudioEngine.prepareForFileWrite` / `finishFileWrite` 收口至 `AppleFileAccess` 写租约。
3. **主工程 `lib/` 层**
   - `transcode_service.dart`：单文件转码后的 `_copyMetadataFromSourceToOutput` 与 `_logTranscodedFileMetadata` 包裹读写租约。
   - 补齐 `SidecarLrcProvider`、`EmbeddedTagProvider`、`AudioService.getAudioDetails`、`LyricsAiService` / `GeminiLyricsApiClient` / `OpenRouterLyricsService`、`ArtworkResolver`、`ArtworkExportHelper`、`RemoteDownloadService._checkFileExistsLocally` 的 `AppleFileAccess.withRead`。
   - `SharingService`：`resetSharingFolderPathToDefault` 释放旧 `sharing` 租约；`checkSharingFolderWritable` 对非当前目录改用瞬态 `withWrite`。
   - `IosPathManager`：归一化剥离 `/private/var/`，缩窄 `_iosThumbRegex` 避免误伤外部目录；`ScannerService._healExternalBookmarkRootPaths` 迁移后补调 `_syncActiveScopedRootAccess()`。
4. **三层测试补齐**
   - `audio_core` Dart 单测 + 主工程 Dart 单测（覆盖转码时机、波形/指纹/写入锁收口、歌词/AI/封面/下载/共享租约、IosPathManager 边界）。
   - `ios/RunnerTests/RunnerTests.swift` & `macos/RunnerTests/RunnerTests.swift` 原生 XCTest（验证 macOS 沙盒书签注册与容器识别、多窗口隔离、iOS 冷启动 `willConnectTo` 与通道就绪竞态）。
   - `integration_test/apple_file_access_macos_test.dart` 与扩展 `integration_test/apple_file_access_ios_test.dart`。
