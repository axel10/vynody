# iOS 文件权限与安全作用域管理重构计划

## 一、 现状与痛点

### 1. 代码结构分散，职责边界不清
- **权限耦合在音频引擎接口中**：文件安全作用域接口（`beginScopedAccess`、`endScopedAccess`、`registerPersistentAccess`、`pickAndAuthorizeDirectory`）挂在 `AudioEngineInterface` 和 `MethodChannel('audio_core.player')` 上，导致与苹果平台无关的 `AndroidAudioEngine` 也不得不实现空方法。
- **Dart 侧“唯一入口”名不副实，存在 4 套并行调用链**：
  - `AppleFileAccess`（`lib/player/platform/apple_file_access.dart`）自称唯一入口，但仅被 `SharingService`、`MetadataHelper`、`LoudnessBackfillService` 使用。
  - `ScannerService` 与 `AudioService` 绕开 `AppleFileAccess`，直接调用 `VisualizerPlayerController` -> `RustAudioEngine`，且 `RustAudioEngine` 内部另行维护了一套 `_scopedAccessPaths` 去重表。
  - `AudioConverter`（`audio_core/lib/src/audio_converter.dart`）直接实例化 `MethodChannel('audio_core.player')` 手写 `_beginScopedAccess` / `_endScopedAccess`，且 `pickOutputDirectory()` 直接调 `FilePicker.getDirectoryPath()`，未走原生授权。
  - `AppleOpenedFiles`（`audio_core/lib/src/apple_opened_files.dart`）独立持有 `MethodChannel('audio_core.player')` 并注册 `setMethodCallHandler`，若其他模块也注册 handler 会静默覆盖。
- **沙盒判定逻辑重复**：Dart 侧 `IosPathManager` 与 Swift 侧 `SecurityScopedFileAccess.swift` 各自维护沙盒内部路径与历史 UUID 迁移规则（且 Swift 侧硬编码了无对应 entitlements 的 `group.app.vynody.player`）。

### 2. 已确认的权限管理 Bug
1. **`acquireAccess(for path:)` 误存子文件无效 Bookmark 覆盖父目录授权**：
   - `SecurityScopedFileAccess.swift` 中 `acquireAccess(for path:)`（被 `prepareForFileWrite` 调用）在解析到 `(url, parentScopeURL)` 后，会对无安全作用域的普通子文件 `url` 调用 `bookmarkStore.remember(url: url)`。
   - 下次重启 `resolveURL(for:)` 精确匹配命中该子文件记录，不再向上遍历父目录的合法 scope，导致该文件失去访问权限。
2. **`documentPicker` 与 `scene(_:openURLContexts:)` 存在 `default` holder 泄漏**：
   - `AudioCorePlugin.swift` 在选择器回调和外部打开回调里调用 `fileAccess.acquireAccess(for: url)`，以 `"default"` holder 增加计数，但后续从未释放。即使 `ScannerService` 移除目录并释放 `"scanner"` holder，系统 `stopAccessingSecurityScopedResource()` 也永远不会触发。
   - 且 `documentPicker` 在 `isDirectoryReadable` 失败返回 `DIRECTORY_ACCESS_DENIED` 时未回滚已写入的计数与 bookmark。
3. **转码输出目录在 iOS 上缺少持久化授权**：
   - `AudioConverter.pickOutputDirectory()` 走 `FilePicker.getDirectoryPath()`，未持原始 `URL` 创建 security-scoped bookmark，导致沙盒外目录转码写入失败。
4. **过期 Bookmark 刷新时未先激活作用域**：
   - `SecurityScopedBookmarkStore.resolveBookmarkDataLocked` 在 `isStale == true` 时直接 `rememberLocked(url: resolvedURL)`，未先成对调用 `startAccessingSecurityScopedResource()` / `stopAccessingSecurityScopedResource()`。
5. **`UserDefaults` 冗余膨胀**：
   - `rememberLocked` 每次保存都会为同一份 `Data` 写入 3 个路径 key。

### 3. 可测试性不足
- `AppleFileAccess` 全部是静态方法并硬编码 `MethodChannel('audio_core.player')`，测试只能通过 `TestDefaultBinaryMessengerBinding` 拦截全局通道，无法直接注入 Mock Gateway 验证租约生命周期、并发去重与异常回滚。
- Swift 侧 `SecurityScopedFileAccessCoordinator` 直接依赖 `UserDefaults.standard` 与系统 `URL.startAccessingSecurityScopedResource()`，缺少协议抽象，难以做无宿主 App 的纯单元测试。

---

## 二、 理想状态（目标架构）

1. **职责单一、边界清晰**
   - 音频引擎（`AudioEngineInterface` / `RustAudioEngine` / `AndroidAudioEngine`）**完全剥离**文件权限接口，只负责音频播放、解码与元数据读写。
   - 苹果文件权限收归到独立通道与统一封装（`AppleFileAccess`），成为**所有模块**（主工程 + `audio_core` 内部）申请、持有、释放安全作用域与目录授权的唯一入口。
2. **原生层状态严谨、无泄漏**
   - 只有原始 picker / `openURLContexts` 返回的带 scope 的 `URL` 才允许持久化 bookmark，绝不为派生子路径保存无效书签。
   - 每次 `beginScopedAccess` / `endScopedAccess` 必须由明确的业务 `holder` 成对闭环，消除孤儿 `"default"` 占用；校验失败时完整回滚。
3. **完全可单元测试**
   - Dart 侧将通道通信抽象为可注入的 Gateway/Client 接口，支持用纯内存 Fake 验证租约去重、并发合并、异常释放、路径规范化。
   - Swift 侧将 Bookmark 存储与 Scope 生命周期抽象为轻量协议（`BookmarkPersisting` / `SecurityScopeControlling`），不依赖真实 iOS 文件选择器即可测试引用计数、父目录回溯、stale 刷新、失败回滚等核心逻辑。

---

## 三、 架构放置方案选择（需确认）

由于 `audio_core` 内的 `AudioConverter` 也需要使用文件权限，且 `audio_core` 不能反向依赖主工程 `vynody`，有两个可行收口方向：

| 方案 | 做法 | 优点 | 缺点 |
| :--- | :--- | :--- | :--- |
| **方案 1（推荐）：权限模块上收到 `audio_core` 独立子模块，与音频引擎解耦** | 在 `audio_core` 中保留独立 Swift 文件权限层，使用独立通道 `audio_core.apple_file_access`；将 `AppleFileAccess`（重构为可注入实例 + 静态门面）与 `AppleOpenedFiles` 统一放在 `audio_core` 对外导出；从 `AudioEngineInterface` 删除所有权限方法。 | 改动可控；主工程和 `audio_core` 内的 `AudioConverter` 可直接共用同一套 `AppleFileAccess`，彻底消灭两份实现；`audio_core` 保持自包含。 | 主工程专属配置（如 App Group ID）需通过初始化参数注入，不能硬编码在 `audio_core`。 |
| **方案 2：权限代码全部迁入 `vynody` 主项目** | 将 `SecurityScopedFileAccess.swift` 迁入 `ios/Runner/`，主工程自建插件通道；`audio_core` 变成纯无权限感知的引擎。 | App 业务与权限 100% 留在主工程。 | `AudioConverter` 不能自己选目录或申请 scope，必须改成外部注入回调/预授权；`audio_core` 的 example 工程将失去 iOS 目录授权能力；`IosMediaLibraryService` 与播放代理耦合紧，仍需留在 `audio_core`。 |

> 建议采用 **方案 1**（兼顾解耦彻底性与重构成本）。后续具体编码前请确认最终选型。

---

## 四、 具体改动方法

### 阶段 1：原生层修复与通道独立（Swift）
1. **拆分独立通道**：
   - 将文件权限与外部打开事件从 `audio_core.player` 拆分到独立通道 `audio_core.apple_file_access`（或由独立 `AppleFileAccessPlugin` 注册），避免与播放器事件通道互相覆盖 `MethodCallHandler`。
   - `IosMediaLibraryService` 保留在 `audio_core`，职责仅限 `MPMediaLibrary` 授权与媒体库扫描。
2. **修复 `SecurityScopedFileAccess.swift` 核心 Bug**：
   - **禁止子文件覆盖父目录**：`acquireAccess(for path:)`（以及保留给写入同步用的接口）仅在 `parentScopeURL == nil` 且本身来自授权 URL 时才考虑持久化，绝不把 `URL(fileURLWithPath:)` 的普通子路径写入 `bookmarkStore`。
   - **修复 `default` holder 泄漏与失败回滚**：
     - `documentPicker(_:didPickDocumentsAt:)` 仅在验证 `isDirectoryReadable` 通过后才保存 bookmark；验证期间用局部 `startAccessingSecurityScopedResource()` + `defer { stop... }`，**不留常驻 `"default"` 计数**（后续由 `ScannerService` / `AudioConverter` 以各自 `holder` 正式 `hold`）。
     - `scene(_:openURLContexts:)` 仅调用 `registerPersistentAccess(for: url)` 落盘书签并在 `defer` 中释放临时 scope，同样不留常驻 `"default"` 计数，交由后续播放/入队链路按 `playback` / `scanner` 持有。
   - **修复 stale bookmark 刷新**：在 `resolveBookmarkDataLocked` 中遇到 `isStale == true` 时，先对 `resolvedURL` 执行 `startAccessingSecurityScopedResource()`，成功创建新书签后再 `stop`。
   - **精简存储与配置注入**：`SecurityScopedBookmarkStore` 统一只按规范化后的单一 key 存储（查询时做规范化对齐），App Group ID 改为由初始化参数传入或按主工程配置读取。
3. **可测性改造**：
   - 抽取 `BookmarkStoreProtocol` 与 `SecurityScopeProvider`（默认实现调系统 `URL.startAccessingSecurityScopedResource` / `stopAccessingSecurityScopedResource`），为 `SecurityScopedFileAccessCoordinator` 编写 `XCTest` 单元测试。

### 阶段 2：Dart 层统一抽象与引擎解耦
1. **设计可测试的 `AppleFileAccess` 架构**：
   - 抽象 `AppleFileAccessGateway` 接口（对应原生 `beginScopedAccess`、`endScopedAccess`、`registerPersistentAccess`、`forgetPersistentAccess`、`hasPersistentAccess`、`resolveBookmarkPath`、`pickAndAuthorizeDirectory`、`getPendingOpenedFiles` 与 `onOpenFiles` 流）。
   - 默认实现 `MethodChannelAppleFileAccessGateway` 对接 `audio_core.apple_file_access`。
   - `AppleFileAccessManager` 持有 `AppleFileAccessGateway`，管理常驻租约（`hold` / `release` / `releaseAll`）、并发 `_pending` 去重、瞬态读写租约（`withRead` / `withWrite`）。提供默认全局单例及 `AppleFileAccess` 门面，同时允许在测试中注入 `FakeAppleFileAccessGateway`。
2. **剥离 `AudioEngineInterface` 冗余方法**：
   - 从 `AudioEngineInterface`、`RustAudioEngine`、`AndroidAudioEngine`、`VisualizerPlayerController` 中移除 `beginScopedAccess`、`endScopedAccess`、`releaseScopedAccessHolder`、`registerPersistentAccess`、`forgetPersistentAccess`、`hasPersistentAccess`、`resolveBookmarkPath`、`pickAndAuthorizeDirectory` 等文件权限方法与 `_scopedAccessPaths` 状态表。
3. **统一沙盒路径判定**：
   - 梳理 `IosPathManager` 与原生 `isCurrentSandboxPath` 的规则，确保路径规范化（`/private/var` 前缀、尾斜杠、`file://`）在两端表现一致。

### 阶段 3：业务方全量收口
1. **`ScannerService`**：改用 `AppleFileAccess` 管理 `AppleFileAccessHolder.scanner` 租约与 bookmark 校验/迁移（`_healExternalBookmarkRootPaths`）。
2. **`AudioService` & `MediaDropImportService`**：改用 `AppleFileAccess` 管理 `AppleFileAccessHolder.playback` 租约及持久化登记；播放切歌时可改为按“当前曲目/父目录”按需更新租约，避免整会话无限累加同一目录计数。
3. **`AudioConverter` & `TranscodeDialog`**：
   - iOS 下 `pickOutputDirectory()` 改走 `AppleFileAccess.pickAndAuthorizeDirectory()`。
   - 转码过程改用 `AppleFileAccess.withReadMany` / `AppleFileAccess.withWrite`（或 `AppleFileAccessHolder.converter` 租约）替代手写 `MethodChannel` 调用。
4. **`SharingService`、`MetadataHelper`、`LoudnessBackfillService`**：保留并对齐到新的 `AppleFileAccess` API（`AppleOpenedFiles` 同步合入统一入口）。

### 阶段 4：独立单元测试与验证
1. **Dart 单元测试（基于 `FakeAppleFileAccessGateway`，不依赖真机或通道 mock）**：
   - `hold()` 同 `(path, holder)` 重复调用与并发调用仅触发 1 次 `beginScopedAccess`，且仅最初持有者 `release()` 时触发 `endScopedAccess`。
   - 不同 `holder`（如 `scanner` 与 `sharing`）持有同一目录时互不干扰，一方 `releaseAll` 不影响另一方。
   - `withRead` / `withWrite` 在正常返回与抛异常时均成对释放。
   - `pickAndAuthorizeDirectory` 区分用户取消与 `DIRECTORY_ACCESS_DENIED`。
   - `ScannerService` / `AudioService` / `AudioConverter` 集成 Fake Gateway 的边界测试（如根目录移除后确实释放 `scanner` 租约、iOS 转码目录拒绝时正确阻断）。
2. **Swift 单元测试（`XCTest`，基于 Mock `SecurityScopeProvider`）**：
   - `acquireAccess` 不为子文件写入覆盖父目录的无效书签。
   - `documentPicker` 验证失败时无引用计数残留、无脏书签写入。
   - 多 `holder` 并发占用同一父目录时，仅当全部 `holder` 释放后才调用 `stopAccessingSecurityScopedResource()`。
   - `isStale == true` 时刷新书签前后正确开启并关闭作用域。
3. **静态分析与回归**：
   - 运行 `flutter analyze lib`、`./scripts/run_tests.sh` 及 `audio_core` 测试确保零回归。
