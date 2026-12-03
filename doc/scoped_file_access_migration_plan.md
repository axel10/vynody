# `scoped_file_access` 跨平台文件读写插件设计与迁移计划

## 一、现状与痛点

当前项目在 `vynody` 主工程与 `audio_core` 子模块之间同时存在多套互相割裂的文件授权与读写机制，业务层需要显式感知平台差异，心智负担高且容易遗漏出错：

1. **三套平台机制形态不对称、职责错位**
   - **Apple（iOS / macOS）**：`AppleFileAccess` 位于 `audio_core`（`audio_core/lib/src/apple_file_access.dart` + `audio_core/darwin/.../SecurityScopedFileAccess.swift`），具备租约与 holder 分账能力，但业务层必须到处手动包裹 `AppleFileAccess.withRead` / `withWrite`，且与 `IosPathManager`（`lib/player/scanner/ios_path_manager.dart`）分散耦合；仍有部分直接 `File` 调用（如写后 `lastModifiedSync()` / `lengthSync()`）漏在保护之外。
   - **Android SAF**：没有与 Apple 对等的高层门面。`AndroidSafStorageHelper` 寄生在 `lib/player/metadata/metadata_helper.dart` 末尾；原生的 `MethodChannel('com.example.audio_converter/saf')` 由 `MyExoplayerPlugin.kt` 注册，却在 `metadata_helper.dart`、`sharing_service.dart`、`remote_download_service.dart`、`audio_converter.dart` 四处硬编码裸调。且 `findBestMapping` / `resolvePhysicalPathToSafUri` 使用纯 `startsWith` 匹配目录前缀，存在无分隔符边界误匹配风险。
   - **Linux Flatpak**：`LinuxDirectoryAccess` 的 `isFlatpak` 与 `documentId` 持久化/恢复直接硬编码在 `ScannerService` 与 `MusicFoldersDialog` 中，未融入统一文件访问体系。

2. **选择器入口分叉且产生反向依赖**
   - `lib/utils/file_selector_helper.dart` 仅聚合了 `file_selector`、`file_picker` 和 iOS `AppleFileAccess`，未涵盖 Android SAF 与 Linux Flatpak。
   - 导致 `MusicFoldersDialog`、`RemoteDownloadService` 等模块为了在 Android 上选目录，不得不依赖 `transcodeServiceProvider`（转码服务）调用 `pickAndroidOutputDirectory()`。

3. **业务层充斥“试写探针 / 双临时文件 / 伪跨平台”模板代码**
   - `MetadataHelper.saveLyricsToExternalLrc` 先在目标目录创建 `.vynody_write_test` 探针再回退 SAF；`SharingService` 维护 `tempFile` 与 `nonSafTempFile` 两套缓冲；`RemoteDownloadService` 先走 `AppleFileAccess.withWrite` 捕获异常后再回退 SAF。
   - `SidecarLrcProvider`、`EmbeddedTagProvider`、`ArtworkResolver`、`ScannerDirectoryScanner.discoverMusicFilesInDirectory` 等只顾了 `AppleFileAccess` 或部分检查，在 Android 仅有 SAF 授权的场景下存在行为不一致隐患。

---

## 二、理想状态

- **独立基础设施插件 `scoped_file_access`**：同时服务于 `vynody` 主工程与 `audio_core` 子模块，把原本挂在 `audio_core` 上的通用文件选择、Apple Security-Scoped、Android SAF 从音频模块中剥离出来。
- **调用方只面对“逻辑路径 + 读写意图”**：业务代码不再出现 `useSaf`、`treeUri`、`bookmark`、`documentId`、`.vynody_write_test` 探针、`MethodChannel('com.example.audio_converter/saf')` 或多分支 Picker 判断。
- **平台差异完全下沉**：
  - Windows / 非沙盒 Linux：纯 Dart `dart:io` + `file_selector`，零多余 C++/GObject 胶水负担；
  - Linux Flatpak：整合 `linux_directory_access`；
  - Apple（iOS / macOS）：Pigeon 调 Swift 管理 Picker、Bookmark 与作用域引用计数，实际 IO 仍走高速 `dart:io`（内部自动包裹租约）；
  - Android：内部维护 `path <-> treeUri` 映射，可用直接存储时走 `dart:io`，受限目录通过 Pigeon 调 Kotlin SAF 流式完成。
- **可测试性**：提供统一抽象后端 / Gateway，上层与业务单测可注入内存 Fake，无需真实宿主通道。

---

## 三、改动方案

### 1. 插件内部目录结构设计（`scoped_file_access/`）

```text
scoped_file_access/
├── pigeon/
│   └── messages.dart                     # 定义 Apple / Android 原生宿主接口（Pigeon 生成 Swift + Kotlin）
├── lib/
│   ├── scoped_file_access.dart           # 对外统一 export 入口
│   ├── scoped_file_access_platform_interface.dart
│   └── src/
│       ├── messages.g.dart               # Pigeon 生成代码
│       ├── scoped_file_access.dart       # 统一门面类（单例 + 可注入后端实例）
│       ├── models/
│       │   ├── directory_pick_result.dart # path / cancelled / accessDenied
│       │   ├── scoped_file_stat.dart      # size / lastModifiedMs / isDirectory / exists
│       │   └── scoped_access_holder.dart  # scanner / playback / sharing / converter / writer / reader
│       ├── store/
│       │   └── android_saf_grant_store.dart # path <-> treeUri 持久化与严格的 p.isWithin 匹配
│       └── backends/
│           ├── apple_backend.dart        # 规范化路径 + 租约管理 + 自动包 dart:io
│           ├── android_backend.dart      # 直连 dart:io 与 SAF 路由 + 映射消化
│           ├── linux_backend.dart        # dart:io + Flatpak Portal (linux_directory_access)
│           └── desktop_backend.dart      # Windows / 通用桌面 dart:io + file_selector
├── darwin/ (或 ios/ + macos/)            # 迁移 SecurityScopedFileAccess.swift + Picker
└── android/                              # 迁移 SAF 选择、DocumentFile 列表/探测/流式拷贝
```

> **桌面端与 Pigeon 约定**：Pigeon 接口聚焦在 Dart 无法完成的原生系统能力（Apple Picker/Bookmark/Scope、Android SAF Picker/DocumentFile IO）。Windows/Linux 端在 Dart 层直接路由到 `DesktopBackend` / `LinuxBackend`，避免用 C++ / GObject 重复造 `dart:io` 的轮子。

---

### 2. 对外统一 API 规划（`ScopedFileAccess`）

1. **选择与授权（Picker & Grants）**
   - `pickDirectory({String? initialDir}) -> Future<DirectoryPickResult>`
   - `pickFiles({List<String>? extensions, bool allowMultiple = false}) -> Future<List<String>?>`
   - `saveFile({required String suggestedName, Uint8List? bytes, List<String>? extensions}) -> Future<String?>`
   - `restoreAllGrants() -> Future<Map<String, String>>`（返回发生路径迁移的映射，如 iOS 外部容器更新或 Flatpak 恢复）
   - `canAccess(String path) -> Future<bool>` / `hasPersistentGrant(String path) -> Future<bool>`
   - `revokeGrant(String path) -> Future<void>`

2. **透明文件读写（消除业务侧平台分支）**
   - `exists(String path) -> Future<bool>`
   - `directoryExists(String path) -> Future<bool>`
   - `stat(String path) -> Future<ScopedFileStat?>`
   - `listFiles(String dirPath, {bool recursive = false, List<String>? extensions}) -> Future<List<String>>`
   - `readBytes(String path) -> Future<Uint8List>` / `readString(String path) -> Future<String>`
   - `writeBytes(String path, Uint8List bytes) -> Future<void>` / `writeString(String path, String content) -> Future<void>`
   - `commitTempFile(String tempFilePath, String targetPath, {bool overwrite = true}) -> Future<void>`（大文件专用：桌面/Apple 原子移动+跨卷兜底，Android SAF 走 Kotlin 后台流式写入）
   - `delete(String path) -> Future<void>`

3. **长驻租约与原生引擎逃生舱（给 Scanner / AudioCore / TagLib 用）**
   - `hold(String path, {required String holder})` / `holdExclusive(...)` / `release(...)` / `releaseHolder(String holder)`（非作用域平台为 no-op）
   - `withReadAccess<T>(String path, Future<T> Function(String readableTarget) action)`（Apple 自动激活作用域；Android 仅有 SAF 时解析为 `content://` URI 供 TagLib/ExoPlayer 读取）
   - `withWriteAccess<T>(Iterable<String> paths, Future<T> Function() action)`

---

### 3. `pubspec.yaml` 与工程配置调整

#### （已完成）主工程与插件基础依赖
- `pubspec.yaml`：在 `dependencies` 中加入 `scoped_file_access: path: ./scoped_file_access`。
- `scoped_file_access/pubspec.yaml`：统一 `sdk: ^3.11.1`，补齐 `file_picker`、`file_selector`、`linux_directory_access`、`path`、`path_provider`、`shared_preferences`。

#### （后续迁移 `audio_core` 时）子模块与仓库管理调整
- 若 `audio_core` 也要迁出 `AppleFileAccess` 和 `safChannel` 并直接依赖 `scoped_file_access`：
  1. 在 `audio_core/pubspec.yaml` 的 `dependencies` 中添加 `scoped_file_access`（若后续拆成独立 Git 仓库，填 `git:` 地址）；
  2. 在主工程 `pubspec.yaml` 的 `dependency_overrides` 中添加 `scoped_file_access: path: ./scoped_file_access` 覆盖本地开发路径；
  3. 决定仓库归属方式：若 `scoped_file_access` 拆为独立 Git 仓库并放根目录联调，记得按现有规则同步加入到主工程 `.gitignore` 与 `analysis_options.yaml` 的 `exclude` 列表；若作为主仓库内包长期维护，建议移至 `packages/scoped_file_access`。

---

### 4. 分阶段实施步骤（渐进迁移，保证每一步可编译可验证）

#### 阶段 1：搭建 `scoped_file_access` 骨架与原生桥（不破坏现有业务）
1. 修改 `scoped_file_access/pubspec.yaml` 的 Android package 与 Darwin `sharedDarwinSource` 配置，定义 `pigeon/messages.dart` 并运行 `dart run pigeon --input pigeon/messages.dart`。
2. **迁移 Darwin 原生实现**：将 `audio_core/darwin/audio_core/Sources/audio_core/SecurityScopedFileAccess.swift` 及 `AudioCorePlugin.swift` 中目录/文件 Picker、书签管理、scope 计数逻辑迁入 `scoped_file_access`（保留多窗口共享协调器与冷启动安全策略）。
3. **迁移 Android SAF 原生实现**：将 `MyExoplayerPlugin.kt` 中的 `pickOutputDirectory`、`saveFileToDirectory`、`fileExistsInDirectory`、`directoryExists`、`listMusicFilesInDirectory` 迁入 `scoped_file_access`，并补充 `readBytesFromUri` / `statUri`（供中小文件读取和写后 `stat` 使用）。
4. **实现 Dart 后端与 `AndroidSafGrantStore`**：实现 `AppleBackend`、`AndroidBackend`、`LinuxBackend`、`DesktopBackend`，用 `p.isWithin` / `p.equals` 修复原有的 `startsWith` 目录边界匹配漏洞。

#### 阶段 2：主工程业务逐模块切换（`vynody`）
1. **收口目录/文件选择入口**：改造 `FileSelectorHelper` 内部代理到 `ScopedFileAccess`；更新 `MusicFoldersDialog`、`RemoteDownloadManagerPage`、`SharingPage`、`RemoteDownloadService.ensureDownloadFolderWritable`，切断对 `transcodeServiceProvider.pickAndroidOutputDirectory()` 的反向依赖。
2. **收口写入模板**：
   - `MetadataHelper.saveLyricsToExternalLrc` 替换为 `ScopedFileAccess.writeString`（删除 `.vynody_write_test` 探针和裸 SAF Channel）；
   - `RemoteDownloadService` 与 `SharingService` 替换为 `ScopedFileAccess.exists` / `commitTempFile` / `stat`（删除双临时文件和裸 SAF Channel）。
3. **补齐读取对称性**：将 `SidecarLrcProvider`、`EmbeddedTagProvider`、`ArtworkResolver`、`ArtworkExportHelper`、`PlaylistService`、`LyricsAiService` / `GeminiLyricsApiClient` / `OpenRouterLyricsService`、`CustomFontService` 改为调用 `ScopedFileAccess.readString` / `readBytes` / `withReadAccess`，消除“只保护 Apple、漏了 Android SAF”的不对称问题。
4. **收口扫描器**：`ScannerService` 接入 `ScopedFileAccess.restoreAllGrants` / `hold` / `revokeGrant`；`ScannerDirectoryScanner` 的递归与非递归发现统一走 `ScopedFileAccess.listFiles`，移除 `metadata_helper.dart` 中的 `AndroidSafStorageHelper`。

#### 阶段 3：清理 `audio_core` 与老通道
1. 让 `audio_core` 改用 `scoped_file_access` 提供的 `hold` / `withReadAccess` / `withWriteAccess` / `commitTempFile`（包括 `RustAudioEngine`、`AudioConverter`、`TrackArtworkSupport`）。
2. 移除 `audio_core` 内冗余的 `AppleFileAccess`、`SecurityScopedFileAccess.swift` 和 `com.example.audio_converter/saf` Channel，完成全链路统一。

---

### 5. 验证与测试策略

- **`scoped_file_access` 单元测试**：使用内存 Fake 后端验证 `AndroidSafGrantStore` 边界匹配（`/Music` 不误匹配 `/Music2`）、Apple 租约去重与 `holdExclusive` 释放、`commitTempFile` 异常清理。
- **原生单元测试**：在 `scoped_file_access` 侧迁移/补充 Darwin XCTest（macOS 沙盒书签与 iOS minimalBookmark 往返）与 Android 单元测试。
- **主工程回归**：保持现有 `flutter analyze lib`、`./scripts/run_tests.sh` 全绿，并验证 iOS 外接目录、macOS 沙盒、Android SAF 外置存储、Linux Flatpak 四种场景的扫描/播放/改标签/下歌/局域网传歌。
