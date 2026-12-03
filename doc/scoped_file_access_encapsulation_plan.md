# `scoped_file_access` 彻底封装与解耦工作计划

## 一、现状与痛点

当前 `scoped_file_access` 已经承担了基础的跨平台选择器与单次 I/O（`exists`、`stat`、`listEntries`、`readBytes`、`writeStream`、`commitTempFile`、`withReadAccess`、`withNativeTarget`），但**策略决策、平台路径语义和权限补丁仍大量散落在 `vynody` 与 `audio_core` 中**：

1. **平台语义外泄到调用方**
   - 插件暴露了 `usesScopedLeases`、`resolveBookmarkPath` 等偏底层的概念，导致 `ScannerService`、`RemoteDownloadService`、`RustAudioEngine` 仍需显式写 `if (Platform.isIOS || Platform.isMacOS)` 或 `if (ScopedFileAccess.usesScopedLeases)`。
2. **路径规范化与沙盒迁移逻辑分裂**
   - `vynody` 维护了 `IosPathManager` 和 `ScannerPathUtils`（处理 `/var/mobile/Containers/...`、`/private/var/`、沙盒 UUID 迁移），与插件内部的 `AppleScopedFileAccessBackend.normalizePath` 存在重复与耦合。
   - `AudioConverter` 与 `RemoteDownloadService` 各自硬编码 `/data/data/`、`/data/user/`、`/Android/data/` 来判定 Android 私有目录。
3. **目录扫描与权限检查各自为政**
   - `ScannerDirectoryScanner` 针对 Android（SAF vs 媒体库权限 + `dart:io`）、Apple（内联 `Directory.list`）、桌面端写了三套分支，未能统一收口到插件。
   - `MetadataHelper` 自己维护 Android 媒体权限缓存与 `/storage/`、`/sdcard/` 前缀判断；`flutter_taglib_metadata_bridge` 自己判断 `Platform.isAndroid` 调用 `TagLibFile.requestWritePermissions`。
4. **临时文件中转与 FD 生命周期由调用方手写**
   - `AudioConverter` 自己构造 `Directory.systemTemp` 临时路径再调 `commitTempFile`；`AndroidAudioEngine` 自己判断 `Platform.isAndroid` 打开 FD 并通过 `dart:ffi` 手动 `close(fd)`。

---

## 二、理想状态

- **`vynody` 与 `audio_core` 只面对逻辑路径与业务语义**：文件/目录读写、扫描、转码输出、TagLib 写入、拖拽/打开外部文件等场景中，**零 `Platform.isXXX` 文件访问分支、零沙盒/SAF/Bookmark/FD 底层细节**。
- **`scoped_file_access` 成为唯一的文件访问策略层**：
  - 内部透明处理：Apple Security-Scoped Bookmark/Lease 与沙盒 UUID 迁移、Android SAF 映射 vs 媒体库权限 vs 私有目录、Linux Flatpak Portal 授权、Desktop 直接 I/O。
  - 对外只暴露**结果导向的高层原语**（如 `streamEntries`、`withWritableFile`、`prepareWriteAccess`、`withFileDescriptor`、`isAppPrivatePath`）。
- **明确边界**：系统媒体库专有协议（iOS `ipod-library://`、Android `OnAudioQuery`）与音频硬件能力（USB 独占、WASAPI）不属于通用文件系统，保留在音频引擎/业务层。

---

## 三、改动方法（分 5 阶段演进）

### Phase 1：路径规范化、私有目录判定与沙盒迁移下沉
- **插件侧 (`scoped_file_access`)**：
  - 新增统一接口：`normalizePath(String path)`、`resolvePath(String path)`（内部透明完成 Apple Bookmark 解析与沙盒 UUID 迁移）、`isAppPrivatePath(String path)`（内部封装 iOS Documents/Library、Android `/data/data/` `/data/user/` `/Android/data/` 判定）。
  - 将 `IosPathManager` 的核心沙盒容器识别与历史 UUID 迁移逻辑迁入 `AppleScopedFileAccessBackend`。
- **调用方 (`vynody` / `audio_core`)**：
  - 移除 `RemoteDownloadService`、`ScannerServiceRoots`、`AudioConverter` 中的平台路径硬编码与 `resolveBookmarkPath` 显式平台判断。
  - 将 `resolveBookmarkPath` 标记为 `@Deprecated`，后续移除。

### Phase 2：权限检查与批量写权限收口
- **插件侧 (`scoped_file_access`)**：
  - 完善 `AndroidScopedFileAccessBackend.canAccess` 与 `resolveReadableUri`：在无 SAF 授权时，由插件内部统一检查 Android 媒体库权限（带 TTL 缓存）及私有目录白名单。
  - 新增 `prepareWriteAccess(List<String> paths)`（或升级 `withWriteAccess`）：统一封装 Android `MediaStore.createWriteRequest` 批量授权弹窗与 SAF 写校验，非 Android 平台直接透传。
- **调用方 (`vynody` / `audio_core`)**：
  - `MetadataHelper.canAccessAudioFile`、`resolveReadTargetPath` 简化为直接委托 `ScopedFileAccess.canAccess` / `resolveReadableUri`。
  - `flutter_taglib_metadata_bridge.dart` 移除 `Platform.isAndroid` 判断与直接调用 `TagLibFile.requestWritePermissions`，改为调用 `ScopedFileAccess.prepareWriteAccess`。

### Phase 3：全平台统一目录扫描（`streamEntries`）
- **插件侧 (`scoped_file_access`)**：
  - 新增 `Stream<ScopedFileEntry> streamEntries(String dirPath, {bool recursive = true, List<String>? extensions, bool followLinks = false})`。
  - 在各后端内部处理好：Apple/Packaged Windows 的主线程分片让出（yield）、桌面端的 Isolate 并发扫描、系统保护目录过滤（如 `$RECYCLE.BIN`、`System Volume Information`）、Android SAF 与普通目录的无缝切换。
- **调用方 (`vynody`)**：
  - `ScannerDirectoryScanner.discoverMusicFiles` 删除 `if (Platform.isAndroid)` 与 `_discoverMusicFilesInlineForApple` 分支，统一消费 `ScopedFileAccess.streamEntries`。

### Phase 4：安全写入中转、FD 托管与 Lease 透明化
- **插件侧 (`scoped_file_access`)**：
  - 新增 `withWritableFile<T>(String targetPath, Future<T> Function(String writablePath) action)`：
    - 可直接写（桌面/Apple/Android 私有目录）时直接传入 `targetPath`；
    - Android SAF 等不可直接写路径时，插件自动分配临时文件、执行 `action`、成功后自动 `commitTempFile`、异常时自动清理临时文件。
  - 新增 `withFileDescriptor<T>(String path, Future<T> Function(int? fd) action, {String mode = 'r'})`：插件内部完成 FD 打开与 `finally` 安全关闭，调用方无需再写 `dart:ffi` `close(fd)`。
  - 将 `hold` / `holdExclusive` / `release` / `releaseHolder` 进一步简化为无条件调用（非 Lease 平台内部零开销 no-op），逐步淘汰 `usesScopedLeases` 暴露。
- **调用方 (`audio_core` / `vynody`)**：
  - `AudioConverter` 改用 `ScopedFileAccess.withWritableFile`，删除手写临时路径与 `isAppPrivateAndroidDirectory`。
  - `AndroidAudioEngine` 改用 `ScopedFileAccess.withFileDescriptor`（不再自己判断 `Platform.isAndroid` 及 FFI 关闭 FD）。
  - `RustAudioEngine` 删除 `_isApple` 对 `holdExclusive` / `releaseHolder` 的包裹。
  - `TranscodeService` 删除 `Platform.isAndroid ? resolveReadableUri : outputPath`，统一调用 `withNativeTarget` 或 `resolveReadableUri`。

### Phase 5：选择器与 Linux 边界收口
- **选择器**：在 `ScopedFileAccess` 增加 `pickMedia`（或 `pickFiles` 支持媒体类型），收口 `FileSelectorHelper` 中的 `_isIosMediaLibraryPick` 分支。
- **Linux 挂载与 Portal**：
  - `restoreAllGrants` 返回的迁移映射统一封装为 `Future<Map<String, String>> syncGrants()`，消除 `ScannerService` 中的 `if (Platform.isLinux)`。
  - 评估是否将 `LinuxMountHelper`（`/run/media/`、`lsblk` 自动挂载）下沉至 `LinuxScopedFileAccessBackend`。

---

## 四、测试与验证策略
- **插件单元测试 (`scoped_file_access/test/`)**：覆盖 `isAppPrivatePath`、沙盒 UUID 迁移、`withWritableFile` 成功提交与异常清理、`streamEntries` 取消与过滤。
- **集成/回归测试 (`test/` & `audio_core/test/`)**：
  - 复用 `ScopedFileAccess.setBackendForTest(...)`，验证 `ScannerDirectoryScanner`、`AudioConverter`、`RustAudioEngine`、`TranscodeService` 在 Mock 后端下不依赖真实 `Platform.isXXX` 即可完整跑通。
- **静态检查**：每阶段完成后运行 `flutter analyze lib`、`audio_core` 与 `scoped_file_access` 的 `dart analyze` 及对应测试集。
