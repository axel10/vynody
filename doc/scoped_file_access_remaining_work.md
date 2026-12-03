# `scoped_file_access` 封装缺口清单与整改方案

> 对照 `doc/scoped_file_access_encapsulation_plan.md` 的 5 个 Phase，逐项核实「是否真正做到只调用、不管底层」。
> 审计基准：2026-12-03 工作区代码状态。
>
> **动工前先读第七节（收益与风险评估）**：清单不建议一次全做完，分三批落地，第一批即可拿到约 70% 收益且风险最低。P1-1 建议缓做。

## 零、总结论

**（审计基线）没有真正做到。** 文件 I/O 通道已收口，但**策略决策层仍外泄在调用方**，且 Phase 4 只完成了一半（插件写了原语，调用方没迁）。

**（当前状态，2026-12-03）** 三批主改造 + P1-4 补充已全部落地：硬指标 1–4 归零，单次操作型租约配对归零。剩下的是 P1-1（缓做）、P1-5（不改，只加注释）、P1-4 的三项真边界。

| Phase | 内容 | 状态 |
|---|---|---|
| 1 | 路径规范化 / 私有目录判定 / 沙盒迁移下沉 | ✅ 完成（`IosPathManager` 已删；`ScannerPathUtils` 只保留薄委托，见 P1-1） |
| 2 | 权限检查与批量写权限收口 | ✅ 完成（读权限申请已下沉到插件，见 P0-4） |
| 3 | 全平台统一目录扫描 `streamEntries` | ✅ 完成 |
| 4 | 安全写入中转 / FD 托管 / Lease 透明化 | ✅ 完成（`withWritableFile` 已接管转码与下载） |
| 5 | 选择器与 Linux 边界收口 | ✅ 完成（授权恢复下沉为 `syncGrants()`；`lsblk` 与 `/run/media` 白名单为有意保留，见 P1-4 与边界表） |

判定「封装不彻底」的五条硬指标（审计时的结论，右侧为逐批修复后的现状）：

1. 调用方仍存在 **10 处 `usesScopedLeases` 判断** + **9 处 `_isApple` 判断** —— 底层租约概念未透明化。（**已解决**：`rg` 结果为 0，插件侧的 `usesScopedLeases` 只保留为 `@Deprecated` 定义）
2. `ScopedFileAccess.withWritableFile` 插件侧三端已实现，**调用方 0 处使用**；另有一条下载链路（`remote_download_service`）在完全手工管临时文件。（**已解决**）
3. 仍有 **11 处 `File/Directory.existsSync()` 直读** + **3 处 Android 路径前缀硬编码**，在 SAF 授权目录下会给出错误结论。（**已解决**：根判断与转码重名探测走插件，剩余 `existsSync` 均在应用私有目录，属 P1-5 可接受项）
4. **Android 读权限申请仍完全在业务层**：SDK 版本阶梯、`Permission.audio` / `Permission.storage` 分流、`permission_handler` 与 `device_info` 依赖，全部留在 `scanner_service`。插件只有 `hasMediaReadPermission()`（纯查询），没有 request。（**已解决**）
5. **5 组 `hold` / `release` 配对由业务层手工维护**，其中 3 组没有结构性保护（播放租约、写租约、下载 temp 落盘）——这是「容易漏」的主体，与第 1 条是两件事：删掉平台判断不等于删掉配对。插件其实已有 closure 型租约原语（`withWriteAccess` / `withReadAccess` → `_withTransient`），问题是有原语没用，业务层在手工调底层 `hold`。（**单次操作型已收敛，只剩播放/常驻租约**）

判据（本清单所有方案的取舍依据）：**凡「能不能读/写/找到」的平台差异都归插件；业务层只表达「扫什么、什么时候扫、给谁转码、怎么显示」。** 任何把业务时序（如 crossfade 延迟）、扫描策略、UI 展示规则塞进插件的改动，一律否决——那只是把复杂度换了个位置。

### 目标形态：改后各场景的调用链

全清单执行完后，业务层面对的应该是这样（第三列是业务层仍需知道的东西）：

| 场景 | 业务层代码 | 插件内部做的事 | 业务层还需懂什么 |
|---|---|---|---|
| 扫描目录 | `streamEntries(dir, recursive, extensions)` | SAF 映射 / 沙盒解析 / 分片让出 | 无 |
| 判断根可用 | `directoryExists(path)` | 权限 + SAF + 路径迁移 | 无 |
| 检查/申请权限 | `requestMediaReadPermission()` | SDK 阶梯 / 权限弹窗 / 缓存 | 无 |
| 转码输出 | `withWritableFile(target, (p) => convert(p))` | staging + commit + 失败清理 | 无 |
| 下载落盘 | `withWritableFile(target, write, atomic: true)` | 强制 staging + 原子替换 | 无 |
| 写标签 | `withFileWriteLease(() => ...)` + `prepareWriteAccess` | SAF 批量授权 + 写租约配对 | 一次 `prepareWriteAccess` 预授权 |
| 读封面/歌词 | `readBytes` / `withNativeTarget` | 全部 | 无 |
| 播放本地文件 | `holdExclusive(path, holder: playback)` … `releaseHolder` | 非 Apple 假租约 | **租约配对（唯一显式例外）** |

判读这张表的方法：**「业务层还需懂什么」那一列，只有最后一行不为空。**

平台判断会从 19 处（10 `usesScopedLeases` + 9 `_isApple`）降到 1 处（`_checkPermissions` 的 iOS 分叉，插件无法替代）；文件访问控制流上的 `Platform.is` 归零，剩余的都属于事件通道、系统媒体库、Linux 挂载约定。

但「配对型 API」不会自动减少——这需要 P0-5 单独处理，也是本清单里最容易被忽略的一项：**删掉平台判断 ≠ 删掉配对**。

---

## 一、P0：阻塞「彻底封装」的缺口

### P0-1 ✅ `withWritableFile` 无人使用，Android 转码链路仍是手写三段式

**位置**
- `audio_core/lib/src/audio_converter.dart`
  - `ConvertRequest.forOutputDirectory` L121-135
  - `AudioConverter.isAppPrivateAndroidDirectory` L366-370
  - `AudioConverter._shouldCommitToAndroidScopedDirectory` L372-377
  - `_finalizeAndroidTempResult` L913-954
  - `convertToOutputDirectory` L737-749
  - `convertFilesToOutputDirectory` L846-883
- 调用侧 `lib/transcode/transcode_service.dart` L71、L116（`copyMetadata` 的平台判断）

**现状**

```dart
// forOutputDirectory：自己拼系统临时目录
final isAppPrivateDirectory = Platform.isAndroid &&
    AudioConverter.isAppPrivateAndroidDirectory(outputDirectory);
final outputPath = (Platform.isAndroid && !isAppPrivateDirectory)
    ? p.join(Directory.systemTemp.path, 'audio_converter',
        '${baseName}_${now}.${outputFormat.value}')
    : _generateUniqueOutputPath(...);

// 然后调用方再补一套 create → convert → commitTempFile
if (_shouldCommitToAndroidScopedDirectory(outputDirectory)) {
  final request = buildRequest();
  await Directory(p.dirname(request.outputPath)).create(recursive: true);
  final result = await convertFile(request, onProgress: onProgress);
  return _finalizeAndroidTempResult(result: result, ...);
}
```

**问题**

- 「要不要写临时文件中转」这个决策由 audio_core 判断，正是插件该负责的事。
- `isAppPrivateAndroidDirectory` 里硬编码包名 `app.vynody.player` / `com.example`，换个 applicationId 就失效；`ScopedFileAccess.isAppPrivatePath` 已经能判，这段是冗余兜底。
- 临时目录固定用 `Directory.systemTemp`，绕开插件 `createStagingTempFilePath`，在 Android 上会和插件的 staging 策略（同分区、可 commit）不一致，跨分区 rename 会退化成 copy 或直接失败。
- `ConvertResult.outputPath` 需要事后 `copyWith` 改写，调用方要维护「临时路径 → 目标路径」的映射，这是典型的底层细节泄漏。

**改法**

插件侧不用改（`withWritableFile` 三端已实现：Android 分支 `android_backend.dart:611-637` 先试直接写、否则 staging + commit；基础实现 `scoped_file_access_backend.dart:319-323` 直通）。

audio_core 侧改为：

```dart
// 1. forOutputDirectory 退化为纯路径构造（去掉所有 Platform 分支）
factory ConvertRequest.forOutputDirectory({...}) {
  final outputPath = p.join(
    outputDirectory.trim(),
    '${p.basenameWithoutExtension(inputPath)}.${outputFormat.value}',
  );
  return ConvertRequest(inputPath: inputPath, outputPath: outputPath, ...);
}
```

```dart
// 2. 重名探测统一放到异步的 _resolveUniqueScopedOutputPath（已存在，L956）
//    它已经用 ScopedFileAccess.exists，不要再引入 File.existsSync

// 3. 用 withWritableFile 替换整段 Android 特判
//    前置：ConvertRequest 目前没有 copyWith，需要补一个（只读字段，纯工厂）
//    ConvertRequest copyWith({String? outputPath, ...}) => ConvertRequest(...);

Future<ConvertResult> convertToOutputDirectory({...}) async {
  final targetPath = await _resolveUniqueScopedOutputPath(
    inputPath: inputPath,
    outputDirectory: outputDirectory,
    outputFormat: outputFormat,
    overwrite: overwrite,
  );
  try {
    return await ScopedFileAccess.withWritableFile<ConvertResult>(
      targetPath,
      (writablePath) async {
        final result = await convertFile(
          buildRequest().copyWith(outputPath: writablePath),
          onProgress: onProgress,
        );
        if (!result.success) return result;
        // 标签必须在 commit 前写到临时文件：SAF URI 写不进 TagLib
        await _copyMetadataInternal(
          sourcePath: metadataSourcePath ?? inputPath,
          targetPath: writablePath,
          controller: audioCoreController,
        );
        return result.copyWith(outputPath: targetPath);
      },
      overwrite: overwrite,
    );
  } catch (error) {
    return ConvertResult(
      success: false,
      errorCode: 'android_saf_save_failed',
      errorMessage: 'Export failed: $error',
    );
  }
}
```

**删除清单**（改完后应全部消失）
- `isAppPrivateAndroidDirectory`
- `_shouldCommitToAndroidScopedDirectory`
- `_finalizeAndroidTempResult`
- `forOutputDirectory` 里的 `Platform.isAndroid` 三元
- `transcode_service.dart` 的 `!(Platform.isIOS || Platform.isMacOS)`（`copyMetadata` 语义应由 `withWritableFile` 的 action 内是否执行决定，不需要调用方判平台）
- **`convertToOutputDirectory` / `convertFilesToOutputDirectory` 里的 `hold(converter)` + `lease.release()`**（`withWritableFile` 在 Apple backend 内部已走 `withWriteAccess` → `_withTransient`，自动持租约，见 P0-5 改法 1）

**需要新增的小件**
- `ConvertRequest.copyWith({String? outputPath, ...})` —— 目前只有 `ConvertResult.copyWith`（L244），`ConvertRequest` 没有，改法里的覆盖输出路径依赖它。

**注意点**
- `withWritableFile` 内部只在 `action` 正常返回且临时文件存在时 commit（`android_backend.dart:625`），转换失败的半成品会被 finally 清理，语义正确。
- `copyMetadata` 的时机必须是 **action 内、commit 前**，这点比现在的实现更正确（现在是在 `_finalizeAndroidTempResult` 里写 tempPath，等价）。
- `ConvertResult` 没有 `failure` 工厂，失败分支用主构造函数（L202）构造，不要新增公开 API 只为这个 catch。
- **Apple 上租约必须持父目录，不能持文件**：security-scoped bookmark 是按用户授权的目录保存的，对目录内的单个文件路径 `beginScopedAccess` 会解析不到（返回 false，随后写入 EPERM）。`apple_backend.withWritableFile` 已改为 `withWriteAccess([p.dirname(norm)])`。原实现持的是文件路径，因为此前零调用所以从未暴露。
- 由此会产生 **目录 + 文件两次 begin/end**（外层 `withWritableFile` 持目录，内层 `commitTempFile` 持文件），功能正确且租约成对；若要消除冗余需让 `stagedWrite` 绕过 `commitTempFile` 的租约，收益不值得，暂不做。
- `ConvertRequest.forOutputDirectory` 的 `overwrite` 参数现在已无实际作用（重名探测移到了 `_resolveUniqueScopedOutputPath`），保留签名仅为兼容既有调用方，后续可考虑标记 deprecated。

**验证**
- `audio_core/test/` 下用 `ScopedFileAccess.setBackendForTest` 注入 Mock 后端，断言：Android 非私有目录下 `convertFile` 收到的路径是 temp 且 `commitTempFile` 被调用一次。
- 真机回归：Android 导出到 `Documents/`（SAF）与私有目录两条路径各跑一次，检查输出文件存在、标签完整、无残留 `audio_converter` 临时文件。

**Part B：下载链路同样在手工管临时文件**

`lib/player/remote/services/remote_download_service.dart` 的 `_startDownload`（L823-960）是另一条手写三段式，上一版漏了：

```dart
final tempDir = await getTemporaryDirectory();          // 业务层自建 temp
final tempPath = p.join(tempDir.path, 'vynody_dl_xxx.part');
await _dio.download(task.downloadUrl, tempPath);        // 直接写 temp
final payloadError = RemotePayloadGuard.inspect(File(tempPath), ...);
if (tempFile.existsSync() && tempFile.lengthSync() > 0) {
  await saveTempFileToTargetPath(tempFile, task.targetPath);  // → commitTempFile
}
// 失败分支手工 tempFile.deleteSync()；外层 catch 再删一遍
```

问题：

- **没有 `finally` 保护**。`dio.download` 抛异常、`RemotePayloadGuard` 抛异常、`stat` 抛异常，任一条路径都可能把 `.part` 文件留在 tmp 目录。现在靠两处分散的 `deleteSync()` 兜，新增一个失败分支就会漏。
- 临时路径来自业务层的 `getTemporaryDirectory()`，与插件的 staging 策略无关（插件内 `createStagingTempFilePath` 只存在于 `PosixIoMixin`，未暴露为公开 API）。

**改法：给 `withWritableFile` 加 `atomic` 参数，而不是新增第二个原语**

```dart
// scoped_file_access
// atomic: true 时无条件走 staging + commit（不论平台），保证目标路径要么是
// 旧内容、要么是完整新内容，绝不留半截。默认 false 表示「能直写就直写」。
static Future<T> withWritableFile<T>(
  String targetPath,
  Future<T> Function(String writablePath) action, {
  bool overwrite = true,
  bool atomic = false,
}) => backend.withWritableFile(
  targetPath,
  action,
  overwrite: overwrite,
  atomic: atomic,
);
```

语义区分（这是关键，两个场景需求不同）：

| | 解决的问题 | 桌面 / iOS 行为 |
|---|---|---|
| `withWritableFile(atomic: false)` | 目标**可能写不进去**（Android SAF） | 直写目标 |
| `withWritableFile(atomic: true)` | 目标**不能留半截**（下载、导出） | staging + 原子替换 |

转码用 `atomic: false`（失败就不 commit，靠插件清理），下载用 `atomic: true`（避免半截文件被扫描器当成品扫进去）。

下载侧改为：

```dart
await ScopedFileAccess.withWritableFile<void>(
  task.targetPath,
  (writablePath) async {
    await _dio.download(task.downloadUrl, writablePath, cancelToken: cancelToken, ...);
    final payloadError = RemotePayloadGuard.inspect(
      File(writablePath),
      contentType: ...,
      parseSubsonicError: task.isSubsonic,
    );
    if (payloadError != null) throw payloadError;   // 抛出即不 commit，插件清理
    if (!await File(writablePath).exists() || await File(writablePath).length() == 0) {
      throw const EmptyResponseException();
    }
  },
  atomic: true,
  overwrite: true,
);
```

改完删除：`saveTempFileToTargetPath`（唯一作用是转调 `commitTempFile`）、三处手工 `deleteSync()`、`tempFile.lengthSync()` 同步判空。

**注意点**
- `atomic: true` 在 Android SAF 下与现有 staging 逻辑同一路径，无额外成本；在桌面/iOS 下多一次 rename，成本可忽略。
- 下载的进度回调 `onReceiveProgress` 依赖 dio，不受影响。
- 取消（`CancelToken`）会抛 `DioException`，走 throw → 不 commit → 插件清理，比现在更可靠。

**验证**
- 下载 100MB 文件，中途取消，确认目标目录无 `.part` 残留、无半截文件。
- 服务端返回 Subsonic 错误 JSON，确认被 `RemotePayloadGuard` 拦下且不落盘（现有行为不能回退）。
- 静态检查：`rg "commitTempFile|getTemporaryDirectory" lib/player/remote/` 结果应为 0。

---

### P0-2 ✅ `usesScopedLeases` / `_isApple` 分支未消除

**位置**

| 文件 | 行 | 用途 |
|---|---|---|
| `lib/player/scanner/scanner_service.dart` | 158 | `_supportsPersistentAccess` 拼接平台矩阵 |
| 同上 | 1768、1870、2080、2098、2127、4868 | 决定是否 syncing / heal / 校验 bookmark |
| `lib/player/sharing/sharing_service.dart` | 1809 | 决定是否持租约 |
| `audio_core/lib/src/audio_engine/audio_engine_interface.dart` | 216 | `loadWaveformFromRust` 是否包 `withReadAccess` |
| `audio_core/lib/src/audio_engine/track_artwork_support.dart` | 52 | 同上 |
| `audio_core/lib/src/audio_engine/rust_audio_engine.dart` | 148、161、186、193、218、357、374、414、430 | `_isApple` 一整套 |

**问题**

`withReadAccess` / `hold` / `releaseHolder` 在非 Lease 平台本身已是 no-op（`scoped_file_access_backend.dart:217/224/233`，`usesScopedLeases` 默认 `false`），外层这层 if 的唯一作用是「省一次无意义调用」，代价却是每条路径都要理解 Apple 的租约模型。

`rust_audio_engine` 的 9 处看起来纠缠了「平台判断」和「生命周期编排」，但逐处核对后**全部可以直删，不需要新增任何插件 API**。依据：非 Apple 平台 `hold` 返回 `granted: true` 的假租约、`releaseHolder` 是空实现（`scoped_file_access_backend.dart:217-233`）；而 `_acquireExclusivePlaybackLease`（同文件 L78）本身就没有 `_isApple` 判断，只判 `_isLocalFilePath`——说明插件已经能正确处理，其余地方的 if 纯属冗余。

**改法：全部直删，不新增原语**

第 1 步：`audio_core`（低风险）

```dart
// audio_engine_interface.dart:216
- if (ScopedFileAccess.usesScopedLeases && _isLocalFilePathForRead(path)) {
-   return ScopedFileAccess.withReadAccess(path, invoke);
- }
- return invoke(path);
+ return ScopedFileAccess.withReadAccess(path, invoke);
```

`track_artwork_support.dart:52` 同理。

第 2 步：`rust_audio_engine.dart` 的 9 处 `_isApple`，逐处结论

| 行 | 位置 | 处理 |
|---|---|---|
| 148 | `dispose()` 回收 `_preparedWriteLeases` + `releaseHolder` | 直删 if |
| 161 | `stop()` 的 `releaseHolder` | 直删 if |
| 186 | `crossfade()` 的 `hold` | 直删 if（保留 `_isLocalFilePath` 判断） |
| 193 | `crossfade()` 的延迟 `Timer` | 直删 if，Timer 无条件起 |
| 218 | `transition()` 的 `hold` | 直删 if（保留 `_isLocalFilePath` 判断） |
| 357 | `getAudioPcm` 的 `withReadAccess` | 直删 if |
| 374 | `getAudioPcmChannelCount` 的 `withReadAccess` | 直删 if |
| 414 | `extractFingerprint` 的 `withReadAccess` | 直删 if |
| 430 | `prepareForFileWrite` 的 `hold` + 入列 | 直删 if（保留 `_isLocalFilePath` 判断） |

唯一需要权衡的是 **193 的 Timer**：删掉 `if (_isApple)` 后，非 Apple 平台也会在 crossfade 结束后起一个 150ms 定时器、到点调一次 no-op 的 `holdExclusive`。代价是一个 `Timer` 对象加一次空调用，换来的是**不再需要向业务层解释「为什么这里要判平台」**。接受这个代价。

> 曾考虑新增 `withExclusiveLease(path, action, linger:)` 把延迟租约收进插件，已否决：`linger` 是 crossfade 的播放器时序，不是文件访问语义，塞进去等于让插件开始理解播放器行为，是把复杂度换位置而非消除。

第 3 步：vynody 侧

`sharing_service.dart:1809`、`scanner_service.dart` 的 2080/2098/2127 同理直删（这些位置的 body 本身就是 hold/release）。

`rust_audio_engine` 的 `_isApple` 删完后，仅剩 `ipod-library://` 那一处专用协议判断（L519，属于边界，保留）。`_isApple` getter 与 `_isAppleOverride` 一并删除。

**注意点**
- `scanner_service.dart:158` 的 `_supportsPersistentAccess = usesScopedLeases || Platform.isLinux` 不要硬删：Linux 的 grant 恢复确实不是 Lease 语义但需要持久化。应改为插件提供 `ScopedFileAccess.supportsPersistentGrants` 单一布尔，由各 backend 实现（Apple=true、Linux=true、其余=false），调用方不再拼矩阵。
- `resolveBookmarkPath`（`scoped_file_access.dart:140`）应打 `@Deprecated`，并把 `scanner_service.dart:1784` 改为 `resolvePath`（后者内部已含 bookmark 解析 + 沙盒迁移）。

**验证**
- 删除后跑 macOS / iOS 的 `integration_test/apple_file_access_*.dart`，重点看扫描后播放、跨 fade 切歌、退出重进后 bookmark 是否仍有效。
- 静态检查：`rg "usesScopedLeases|_isApple" lib/ audio_core/lib/` 结果应为 0（`ipod-library` 除外）。

---

### P0-3 ✅ `existsSync` 直读绕过插件，SAF 下假阴性

**位置**

| 文件 | 行 | 语义 |
|---|---|---|
| `lib/player/scanner/scanner_service.dart` | 501、530 | 缩略图文件是否还在 |
| 同上 | 2021、2027、2034 | 根目录是否可用 |
| 同上 | 3068、4336 | 单曲文件是否存在 |
| 同上 | 3564 | 扫描根是否仍挂载 |
| 同上 | 4276 | 缓存缩略图是否存在 |
| `audio_core/lib/src/audio_converter.dart` | 1117、1126 | 输出重名探测 |

**问题**

`Directory('/storage/emulated/0/Music').existsSync()` 在 Android 未授权或走 SAF 授权时返回 `false`，但目录实际可访问。现在 `scanner_service.dart:2013` 用「`Platform.isAndroid && !_hasPermission` 就返回 true」这种补丁绕过，属于用平台特判掩盖插件能力缺口。

**改法**

`_isRootPathAvailable` 改异步，内部单一来源：

```dart
- bool _isRootPathAvailable(String path) {
-   if (Platform.isLinux && (path.startsWith('/run/media/') || path.startsWith('/media/'))) return true;
-   if (Platform.isAndroid && !_hasPermission) return true;
-   if (Platform.isIOS || Platform.isMacOS) { ... Directory(...).existsSync() ... }
-   ...
- }

+ Future<bool> _isRootPathAvailable(String path) async {
+   return ScopedFileAccess.directoryExists(path);
+ }
```

调用点改造：`1656`、`1812`、`1944` 已在 async 上下文，直接 `await`；`2389` 的 `.where(_isRootPathAvailable)` 改为 `for` 循环收集。

`audio_converter` 的两处：`_generateUniqueOutputPath` 是同步顶层函数，需改为 async 或整体并入 `_resolveUniqueScopedOutputPath`（推荐后者，见 P0-1）。

**注意点**
- 根可用性判断被频繁调用（每次扫描、每次切根），`directoryExists` 在 Android 上会走权限/SAF 解析，比 `existsSync` 慢。**不要给插件加 TTL 缓存**——隐式缓存会让「刚复制进来的目录被判为不存在」变成难排查的玄学问题，与降低心智负担的目标相反。正确做法是调用方在一次扫描循环里复用一个结果（`_isRootPathAvailable` 的 4 个调用点都不在紧循环里，实测影响可忽略）。
- `2021/2027` 的 Apple 分支删掉后，`resolveIosSandboxPath` 的调用也一并消失——`ScopedFileAccess.directoryExists` 内部已做 `resolvePathSync`（`apple_backend.dart:88-92`）。

**验证**
- Android：撤销音频权限后启动，确认已配置根不塌陷（现有行为不能回退）。
- Android：SAF 授权目录下扫描，确认不再出现「根不可用」误判。

---

### P0-4 ✅ Android 读权限申请仍在业务层

**位置**
- `lib/player/scanner/scanner_service.dart:2165-2225` `_checkPermissions`
- `lib/player/scanner/scanner_service.dart:2220-2226` iOS 分支（**保留**，见下）
- `lib/player/metadata/metadata_helper.dart` `hasAndroidAudioPermission` / `invalidatePermissionCache`
- 依赖：`permission_handler`、`device_info_plus`

**现状**

```dart
Future<bool> _checkPermissions({bool request = true}) async {
  if (Platform.isAndroid) {
    if (!request) return MetadataHelper.hasAndroidAudioPermission();
    final controller = _playerController;
    if (controller != null) {
      return await controller.ensureAndroidMediaLibraryPermission();
    }
    final androidInfo = await deviceInfo.androidInfo;
    bool granted;
    if (androidInfo.version.sdkInt >= 33) {
      var status = await Permission.audio.status;
      if (!status.isGranted) status = await Permission.audio.request();
      granted = status.isGranted;
    } else {
      var status = await Permission.storage.status;
      if (!status.isGranted) status = await Permission.storage.request();
      granted = status.isGranted;
    }
    MetadataHelper.invalidatePermissionCache();
    return granted;
  }
  if (Platform.isIOS) { /* ipod-library 权限，保留 */ }
  return true;
}
```

**问题**

这是「权限管理细节留在业务层」最典型的一处，也是 Phase 2 唯一没做完的部分：

- **SDK 版本阶梯**（33 前后 `Permission.audio` vs `Permission.storage`）由扫描器维护——每加一个 Android 版本兼容就要改业务代码。
- **`permission_handler` + `device_info_plus` 两个依赖**被业务层直接持有，插件侧只有 `hasMediaReadPermission()`（`android_backend.dart:30`）这个纯查询，没有 request。
- 有 **3 条并行路径**（`AudioCoreController` 兜底、`MetadataHelper` 缓存、内联 `permission_handler`），任一条行为不一致就会出现「有时能扫有时不能」的偶发问题——这正是要消灭的那类出错概率。
- 权限缓存 `MetadataHelper.invalidatePermissionCache()` 散落在各调用点手工调用，漏一处就是陈旧状态。

**改法**

插件侧（Android）新增一个方法，把阶梯和申请动作全部收进去：

```dart
// lib/src/backends/scoped_file_access_backend.dart
Future<bool> requestMediaReadPermission() async => hasMediaReadPermission();
```

```dart
// lib/src/backends/android_backend.dart
// 现有缓存字段：_cachedMediaReadPermission / _mediaPermissionCachedAt /
// _mediaPermissionCacheTtl（10s），沿用即可
@override
Future<bool> requestMediaReadPermission() async {
  if (await hasMediaReadPermission(forceRefresh: true)) return true;
  final granted = await _safApi.requestMediaReadPermission();  // 走 pigeon
  _cachedMediaReadPermission = granted;                        // 授权结果直接写缓存
  _mediaPermissionCachedAt = DateTime.now();
  return granted;
}
```

Kotlin 侧 `ScopedFileAccessPlugin.kt` 用 `ActivityCompat.requestPermissions` + `onRequestPermissionsResult` 回传，内部按 `Build.VERSION.SDK_INT >= 33` 选 `READ_MEDIA_AUDIO` 还是 `READ_EXTERNAL_STORAGE`。**SDK 阶梯只存在于 Kotlin 一处。**

接口定义要同步改 `pigeon/android_api.dart` 并重新生成（`dart run pigeon --input pigeon/android_api.dart`），`AndroidApi.g.kt` 与 `android_api.g.dart` 都会更新。

业务层收敛为：

```dart
Future<bool> _checkPermissions({bool request = true}) async {
  if (Platform.isAndroid) {
    return request
        ? ScopedFileAccess.requestMediaReadPermission()
        : ScopedFileAccess.hasMediaReadPermission();
  }
  if (Platform.isIOS) {
    final controller = _playerController;
    if (controller == null) return false;
    return request
        ? controller.ensureIosMediaLibraryPermission()
        : controller.hasIosMediaLibraryPermission();
  }
  return true;
}
```

- 删除 `MetadataHelper.hasAndroidAudioPermission` / `invalidatePermissionCache` 的缓存职责（由插件持有），业务层不再手工失效。
- `AudioCoreController.ensureAndroidMediaLibraryPermission` 这条兜底路径应删除或改为直接委托插件——它和插件申请的是同一个权限，两条路径并存是偶发问题的根源。
- `permission_handler` / `device_info_plus` 从 vynody 的 Android 权限路径上退场（其他业务如通知权限仍需要，不强制卸载依赖）。

**iOS 部分保留在业务层**：`ensureIosMediaLibraryPermission` 申请的是 `ipod-library://` 媒体库访问（`MPMediaLibrary.requestAuthorization`），不是文件系统权限，属于音频引擎边界，不进插件。

**注意点**
- Android 13+ 的 `READ_MEDIA_AUDIO` 与 12 以下的 `READ_EXTERNAL_STORAGE` 语义不同，13+ 授的是「媒体库可见性」而非「文件全盘可读」，所以 `requestMediaReadPermission` 成功后**不等于** SAF 目录可直接 `dart:io` 读——这一点必须写进插件文档注释，否则调用方会误以为拿到权限就能绕开 SAF。
- 权限回传要处理「用户勾选不再询问」的永久拒绝态，返回 `false` 而不是抛异常，由业务层决定是否引导去设置页。

**验证**
- Android 12 / 13 / 14 三档各跑一次首次启动授权流程。
- 拒绝后再进入，确认已配置根不塌陷（与 P0-3 的回归项合并测）。
- 静态检查：`rg "Permission\.audio|Permission\.storage|DeviceInfoPlugin" lib/player/scanner lib/player/metadata` 结果应为 0。

---

### P0-5 ✅ `hold` / `release` 配对仍由业务层手工维护

**这是「容易错容易漏」的主体，比平台判断更值得处理。** P0-2 只消除了「要不要调」的判断，没有消除「调了要记得还」。

> **先纠正一个可能被误提的方案**：曾考虑新增 `withLease(paths, action, holder)` 统一收配对，核实后**不需要**。插件已有 closure 型租约原语——`withWriteAccess` / `withReadAccess` 在 Apple backend 内部走 `_withTransient`（`apple_backend.dart:649-671`，begin → body → finally end），本来就自动配对。真正的问题不是「缺原语」，而是**有原语没用，业务层在手工调底层 `hold`**。所以这一项的正确做法是「删掉手写的，改用已有的 closure」，而不是新增第三个名字。

**位置（改完 P0-2 后仍然存在）**

| 配对 | 位置 | 有没有结构性保护 | 结论 |
|---|---|---|---|
| `holdExclusive` ↔ `releaseHolder(playback)` | `rust_audio_engine.dart` 80/85/153/162/187/220 | ❌ 靠 `load` ↔ `stop`/`dispose` 调用契约；`load` 抛异常即漏 | 保留（跨方法型），清理集中 |
| `hold(writer)` ↔ `releaseHolder(writer)` | `rust_audio_engine.dart` 435/453，调用方 `visualizer_player_controller.dart` **6 处** | ❌ 靠 `prepareForFileWrite` ↔ `finishFileWrite` 契约，6 个点各写一遍 try/catch | **收敛为 `withFileWriteLease`** |
| `hold(converter)` ↔ `lease.release()` | `audio_converter.dart` 764/902 | ✅ 已有 `try/finally` | **P0-1 后直接消失**（`withWritableFile` 内部已持租约） |
| `hold(scanner)` ↔ `release` | `scanner_service.dart` 2109/2141 | ⚠️ 会话级常驻，靠 `_syncActiveScopedRootAccess` 对齐 | 保留（常驻型） |
| `hold(sharing)` ↔ `releaseHolder` | `sharing_service.dart` 629/702/709 | ⚠️ 会话级常驻，靠切目录时手动释放 | 保留（常驻型） |

**分类：三种租约，只有一种该改**

| 类型 | 特征 | 处理 |
|---|---|---|
| **单次操作型** | 一次业务动作内持有、结束即还（转码输出目录、写标签） | **改用已有 closure 原语**（`withWritableFile` / `withFileWriteLease`） |
| **常驻型** | 跨多次操作持有到会话结束（扫根、分享目录） | 保留现状，closure 语义不匹配 |
| **跨方法型** | 生命周期由对象状态机决定（播放租约：`load` 与 `stop` 之间） | 保留，但清理统一收进 `stop()` / `dispose()` |

**改法 1：删掉 `audio_converter` 的手动租约（P0-1 的连带收益）**

`convertToOutputDirectory` 现在是这样：

```dart
final outputLease = await ScopedFileAccess.hold(scopedOutputDirectory, holder: converter);
try {
  return await ScopedFileAccess.withReadAccess(inputPath, (_) => convertFile(...));
} finally {
  await outputLease.release();
}
```

而 `withWritableFile` 在 Apple backend 内部就是 `withWriteAccess([norm], () => action(norm))`（`apple_backend.dart:603-610`），`withWriteAccess` → `_withTransient` 会自动 begin/end。**P0-1 改完后这段手动 hold/release 直接删，不需要任何替代品。** 两处（764-775、902-920）都删。

**改法 2：`audio_core` 内部收敛 `prepareForFileWrite` / `finishFileWrite`**

这两个方法本质是一对租约，但被拆成两个公开方法，导致 `visualizer_player_controller` 里 6 处调用点各自维护 try/catch（其中 3 处写了 `.catchError((_) {})`，说明已经有人踩过漏释放的坑）。

引擎新增一个 closure 版本：

```dart
// RustAudioEngine / AudioEngineInterface
Future<T> withFileWriteLease<T>(Future<T> Function() action);
```

内部：

```dart
Future<T> withFileWriteLease<T>(Future<T> Function() action) async {
  await prepareForFileWrite();
  try {
    return await action();
  } finally {
    await finishFileWrite();
  }
}
```

`visualizer_player_controller` 的 6 处调用点：

```dart
- await _engine.prepareForFileWrite();
- try { ...写... } finally { await _engine.finishFileWrite().catchError((_) {}); }
+ await _engine.withFileWriteLease(() async { ...写... });
```

`prepareForFileWrite` / `finishFileWrite` 保留为内部方法（Android 引擎也要实现），但从 `AudioEngineInterface` 的公开面移除，强制走 closure 版本。

**改法 3：播放租约保留，但清理集中**

`load` / `stop` / `dispose` / `crossfade` 四处都碰 `ScopedAccessHolder.playback`，是靠状态机维护的，closure 套不上。保留现写法，但要求：

- `releaseHolder(playback)` 只在 `stop()` / `dispose()` 两处出现（现在 153/162 已经是，保持）。
- `crossfade` 的延迟恢复 `Timer` 回调里加 `try/catch`，避免 Timer 内异常导致 `releaseHolder` 不执行。

这处作为**显式例外**写进验收标准，防止后人以为漏了。

**注意点**
- `_withTransient` 的 `finally` 已经逐个释放并吞掉单条失败（`apple_backend.dart:664` 起），不需要在调用方再补。
- 常驻型租约**不要**改 closure：`scanner_service` 的根目录租约要活到扫描结束甚至应用退出，套 closure 会导致每次扫描重复 hold/release，Apple 上 begin/end 是有成本的系统调用。
- 播放租约的例外必须在代码里写注释说明原因，否则下一个人会试图「统一」它。
- `audio_converter` 删完手动租约后，`ScopedAccessHolder.converter` 这个常量可能只被插件内部使用，检查是否还能删（如果 `_withTransient` 用的是 `ScopedAccessHolder.writer`，那 `converter` 就没人用了）。

**验证**
- `audio_core/test/`：注入 Mock 后端，断言 `withFileWriteLease` 的 action 抛异常时 `finishFileWrite` 仍被调用。
- 真机（Apple）：播放中强制 `load` 抛异常（注入 override），确认租约被回收、文件可被外部修改。
- 真机（Apple）：转码到外部目录（bookmark 授权），确认 P0-1 删除手动 hold 后仍能写入（验证 `withWritableFile` 内部租约确实生效）。
- 静态检查：`rg "ScopedFileAccess\.(hold|holdExclusive)" lib/ audio_core/lib/` 应只剩——
  - `rust_audio_engine` 播放租约（80/85/153/162/187/220）与写租约（435/453，引擎内部）
  - `scanner_service` 2109/2141、`sharing_service` 629/702/709（常驻型）
  - `audio_converter`、`visualizer_player_controller` 应为 **0**

---

## 二、P1：结构性重复与残留

### P1-1 `ScannerPathUtils` 与插件路径语义重复（349 行）—— **建议缓做**

> **优先级下调**：全清单里性价比最低的一项。349 行中只有 22 行与路径归一有关，改完省不下多少代码，却要动扫描器最核心的判断（`pathContains` / `pathsEqual` 决定「某目录是否已在扫描范围内」）。行为若出现微妙差异，表现是「某目录被扫两次」或「漏扫」，这类 bug 极难定位。
>
> 如果确实要做，先补等价性测试：把插件 `normalizePath` 的语义用 golden test 固定住（覆盖 `/private/var/`、Windows 大小写、尾部斜杠、`..` 归一），两边跑同一套用例证明等价，再改。**不做也不影响本清单的其他收益。**

**位置** `lib/player/scanner/scanner_path_utils.dart`

**现状** 自维护 `normalizePath`（含 `/private/var/` 裁剪、Windows 大小写、`pathContains` 包含判断），同时又在 `setExternalRoots` / `setIosSandboxDirs` 里把配置转发给插件和 `IosPathManager`——两边各存一份状态。

**问题** 平台相关的归一规则（`/private/var/` 裁剪、Windows 分隔符与小写）插件已实现（`apple_backend.dart:77`、`scoped_file_access_backend.dart:41`），这里再实现一份，任一侧改动就会不一致；`pathContains` 被扫描器的「根包含判断」依赖，两条规则不同会导致同目录被扫两次或漏扫。

**改法（只消除重复，不搬家）**

| 方法 | 归属 | 理由 |
|---|---|---|
| `normalizePath` | **插件** | 含 `/private/var/` 裁剪、Windows 归一 —— 是平台差异，本来就在插件里 |
| `pathLookupKey` | 业务层，基于插件的 `normalizePath` | 只是 Windows 小写 + 复用归一，无平台分支 |
| `pathsEqual` / `pathContains` | 业务层，基于插件的 `normalizePath` | 纯字符串比较，无平台差异 |
| `isHiddenOrExcludedPath` | 业务层 | 扫描策略，不是文件访问语义 |
| `cleanDisplayPath` | 业务层 | 纯 UI 展示 |

具体只做两件事：

1. `ScannerPathUtils.normalizePath` 改为薄委托 `ScopedFileAccess.normalizePath`。
2. `pathLookupKey` / `pathsEqual` / `pathContains` **保留在业务层**，但内部统一基于委托后的 `normalizePath`，删掉各自重复的 `/private/var/` 与分隔符处理逻辑。

> 曾考虑让插件补 `pathsEqual` / `pathContains` / `pathLookupKey` 三个静态方法，已否决：它们是纯字符串工具，没有平台差异，下沉只会让插件的公开 API 从「文件访问」扩散成「路径工具库」，公开面一旦变大就难收回，而业务层的心智负担并没有降低——**目标是消除两份实现，不是换个地方放一份。**

**注意点** 这一步牵动扫描器核心判断，属于高风险重构，单独一个 commit，且在 P0-3 之后做（P0-3 已让根判断走插件，此时再统一 normalize 语义才不会被两处改动互相干扰）。

---

### P1-2 ✅ `IosPathManager` 应删除（320 行）

**位置** `lib/player/scanner/ios_path_manager.dart`，调用方 `lib/player/metadata/metadata_drift_database.dart:3283/3285/3288/3334/3336/3339/3855/3869`

**问题** 计划 Phase 1 明确要求「将核心沙盒容器识别与历史 UUID 迁移逻辑迁入 `AppleScopedFileAccessBackend`」，插件侧已具备（`resolvePathSync` + `configureSandbox(historicalSandboxUuids:)`），但这个类还在，且承担了 DB 迁移路径的重写。

**改法**

- `metadata_drift_database.dart` 的 6 处 `IosPathManager.resolveSandboxPath(x)` → `ScopedFileAccess.resolvePathSync(x)`。
- 2 处 `addHistoricalSandboxUuids` → `ScopedFileAccess.addHistoricalSandboxUuids`（已存在，`scoped_file_access.dart:67`）。
- 删除 `ios_path_manager.dart`，并清掉 `scanner_path_utils.dart:250/278` 的转发调用。

**注意点** `resolvePathSync` 在 Apple 上会读内存中的 bookmark 缓存，DB 迁移发生在启动早期，必须保证 `configureSandbox` 已先执行（`main.dart` 里的初始化顺序要确认）。若顺序不保证，DB 层应改用异步 `resolvePath`。

---

### P1-3 ✅ Android 路径前缀硬编码（3 处）

**位置**
- `lib/player/audio/playback_session_manager.dart:191` — `path.startsWith('/storage/') || path.startsWith('/sdcard/')`
- `lib/pages/sharing_page.dart:849-850` — `startsWith('/data/user/') || startsWith('/data/data/')`
- `lib/dialogs/transfer_dialogs.dart:128-129` — 同上

**问题** 语义是「这个路径是不是应用私有/外部存储」，插件 `isAppPrivatePath` 已覆盖（`android_backend.dart:107-115` 处理 `/data/data/`、`/data/user/`、`/Android/data/`），这里再判一次前缀，包名或路径形态变化就错。

**改法**

```dart
- final isExternal = path.startsWith('/storage/') || path.startsWith('/sdcard/');
+ final isExternal = !ScopedFileAccess.isAppPrivatePath(path);
```

`sharing_page` / `transfer_dialogs` 的「是否在私有目录」判断同理换 `isAppPrivatePath`。注意这三处在 widget 层，`isAppPrivatePath` 是同步的，可直接用。

---

### P1-4 ✅ Linux 挂载迁移未下沉

**位置** `lib/utils/linux_mount_helper.dart`、`scanner_service.dart` 的 `_init` / `_resolveAndMigrateLinuxRoots`

**原问题** Phase 5 遗留项：`_resolveAndMigrateLinuxRoots`、`/run/media/` 白名单、`Platform.isLinux` 跳过文件观察器，都是调用方在维护 Linux 特有行为。

**落地结果（2026-12-03）**

插件侧把 `restoreAllGrants()` 改名为 `syncGrants()`（语义不变，命名更贴近「同步授权并报告哪些路径变了」），作为**唯一**入口：

| 平台 | `syncGrants()` 行为 |
|---|---|
| Apple | 遍历已注册 bookmark，`resolveBookmarkPath` 后返回「旧容器路径 → 新容器路径」 |
| Linux | Flatpak 下按 portal documentId 重新恢复目录，返回挂载点迁移映射 |
| Android | 返回空映射（SAF 的 treeUri↔路径映射存本地 grant store，与挂载点无关，不需要迁移） |
| 桌面 | 返回空映射 |

调用方随之收敛：

```dart
// 之前：只有 Linux 走授权恢复
if (Platform.isLinux) {
  await _timeInitStep('resolve and mount linux roots', ...);   // lsblk，保留
  await _timeInitStep('restore Linux portal roots', _restoreLinuxPortalRoots);
}

// 现在：lsblk 仍在 Linux 分支（系统集成），授权恢复无条件
if (Platform.isLinux) {
  await _timeInitStep('resolve and mount linux roots', ...);
}
await _timeInitStep('sync persistent grants', _syncGrantedRoots);
```

`_restoreLinuxPortalRoots` 改名为 `_syncGrantedRoots`，内部加了 try/catch（启动期授权恢复失败不该让扫描器起不来），并且只在真的有路径被改写时才回写 prefs。

顺带把 `MetadataDatabase.migrateLinuxRootPath` 改名为 `migrateRootPath` —— 它本来就是通用的「把旧根下的记录 REPLACE 成新根」，现在 Apple 的容器迁移也走它，旧名字会误导。

**仍然保留在业务层的三项**（都是真边界，已在第五节边界表登记）

- `/run/media/`、`/media/` 白名单：Linux 挂载目录约定，不是「能不能读写」的能力差异。塞进 `directoryExists` 会让插件变成「有些目录我假装存在」。
- `LinuxMountHelper`（`lsblk`）：系统集成而非文件访问。
- `_enqueueWatchedPath` 的 `Platform.isLinux` 跳过：`Directory.watch` 在部分 Linux 文件系统上不可靠，是**启发式策略**不是能力查询，且插件没有文件观察器 API。

**与 `_healExternalBookmarkRootPaths` 的分工**（Apple 上两者都跑，是有意的）

- `_syncGrantedRoots`：启动时消费插件返回的映射，只覆盖**授权存储里有记录**的路径。
- `_healExternalBookmarkRootPaths`：扫描 stage 0.5，按当前配置的每个根逐个 `resolvePath`，覆盖「配置里有、授权存储里没记录、但沙盒容器 UUID 变过」的根。
- 常见情况下启动已迁移完，heal 不会产生替换并直接返回。


---

### P1-5 `File(...).exists()` 用于应用私有目录（可接受但需标注）

**位置** `scanner_service.dart:501/530/2869/4276`、`custom_font_service.dart:80/149`、`folder_cover_resolver.dart:36`

**说明** 这些路径都在应用私有目录（缩略图缓存、字体、封面缓存），`dart:io` 直读是安全的，不影响 SAF。**不建议改**——走插件只会增加开销。

**要做的事** 加注释说明「仅限应用私有目录，勿用于用户目录」，避免后续被误用扩散。同时给 `lib/utils/` 加一条 lint 约定（可选）：凡 `File(` 出现在 scanner/lyrics 目录需 review。

---

## 三、P2：API 卫生

### P2-1 ✅ 未标记弃用的底层概念

- `ScopedFileAccess.usesScopedLeases`（`scoped_file_access.dart:49`）→ 加 `@Deprecated('直接调用 withReadAccess / hold，非 Lease 平台内部 no-op')`
- `ScopedFileAccess.resolveBookmarkPath`（同文件 L140）→ 加 `@Deprecated('使用 resolvePath')`

`holdExclusive` / `hold` / `releaseHolder` **不弃用**——它们是业务层需要的正常原语（如 `AudioConverter` 持输出目录租约），要被消灭的是「调用方判平台再决定要不要调」，不是原语本身。

### P2-2 ✅ 插件缺少一个策略查询

只补一个，避免调用方拼平台矩阵：

```dart
/// Apple / Linux 需要跨会话恢复目录授权，其余平台恒为 false。
static bool get supportsPersistentGrants;
```

用于替换 `scanner_service.dart:158` 的 `usesScopedLeases || Platform.isLinux`。

---

## 四、改造顺序与依赖

```
P0-1 (withWritableFile 迁移 + atomic 参数)
   └─ 无依赖，可立即做，收益最高，完全不碰 vynody 的扫描/播放
       ├─ Part A: audio_core 转码
       └─ Part B: remote_download_service 下载（需插件先支持 atomic）

P0-5 (配对收敛，插件侧零新增)
   └─ 依赖 P0-2 完成（先删平台判断，配对才看得清）
       ├─ audio_converter 两处手动 hold：随 P0-1 一起删（插件内部已持租约）
       └─ audio_core withFileWriteLease → visualizer_player_controller 6 处

P0-4 (权限申请下沉)
   └─ 插件 Kotlin + Dart 双改，Android 三档真机验证
       └─ 与 P0-3 有交集（都在 _checkPermissions 附近），建议连着做

P0-3 (existsSync → 插件)
   └─ 先做 scanner_service，再做 audio_converter
       └─ 是 P1-1 的前置（根判断先归口，再统一 normalize 语义）

P0-2 (删 usesScopedLeases / _isApple，全部直删)
   └─ 无新增插件 API，无依赖；但需 Apple 真机验证 crossfade 与退出重进

P1-2 (删 IosPathManager)
   └─ 依赖 main.dart 初始化顺序确认

P1-1 (ScannerPathUtils 只做委托)
   └─ 依赖 P0-3 完成

P1-3 / P1-4 / P2
   └─ 可并行，各自独立
```

commit 序列建议（各自独立、互不污染 diff，按依赖排序）：

- **commit A**：`audio_core` 转码链路（P0-1 Part A + P0-5 里 `audio_converter` 的手动 hold 删除），不碰 vynody。
- **commit B**：插件 `atomic` 参数 + `remote_download_service`（P0-1 Part B）。
- **commit C**：插件 Kotlin + 扫描器权限收口（P0-4）。
- **commit D**：`vynody` 扫描层（P0-3 + P0-2 里 vynody 那几处 + P1-2 + P1-3）。
- **commit E**：`audio_core` 引擎层删 `_isApple`（P0-2 里 `rust_audio_engine` / `audio_engine_interface` / `track_artwork_support`）。
- **commit F**：`withFileWriteLease` 收敛（P0-5），依赖 E 先落地。
- **commit G**：P1-1 单独一个（扫描器核心判断，回滚风险最高）——**建议缓做或不做**，理由见 P1-1 与 7.6。

> 上述 commit 按依赖排序；但**落地节奏建议按分批而非逐 commit**：A + B 为第一批，C + D 为第二批，E + F 为第三批。每批之间跑一轮真机回归。详见 7.6。

---

## 五、有意保留的边界（不改造，写进文档防止反复讨论）

| 项目 | 原因 |
|---|---|
| `ipod-library://`（`rust_audio_engine.dart:519`） | 系统媒体库专有协议，不是文件系统 |
| iOS `MPMediaLibrary` 权限（`ensureIosMediaLibraryPermission`） | 申请的是媒体库访问授权，非文件系统权限，属音频引擎边界 |
| `OnAudioQuery` / `MediaStore` 封面查询（`metadata_helper.dart:232`） | 系统媒体库 API，非文件路径访问 |
| `LinuxMountHelper` 的 `lsblk` 自动挂载 | 系统集成行为，不属于文件访问抽象 |
| `/run/media/`、`/media/` 白名单（`scanner_service.dart:2007`） | Linux 挂载目录约定，不是「能不能读写」的能力差异 |
| `_enqueueWatchedPath` 的 `Platform.isLinux` 跳过 | `Directory.watch` 在部分 Linux 文件系统上不可靠，是**启发式策略**不是能力查询；插件没有文件观察器 API |
| **播放租约**（`holdExclusive` ↔ `releaseHolder(playback)`，`rust_audio_engine` 4 处） | 生命周期跨 `load` / `stop` / `dispose`，由引擎状态机决定，closure 套不上；要求清理集中在 `stop`/`dispose` |
| **常驻型租约**（scanner 根、sharing 目录） | 会话级持有，套 closure 会导致每次扫描重复 begin/end，Apple 上有系统调用成本 |
| USB 独占 / WASAPI（`android_usb_exclusive.dart`） | 音频硬件能力 |
| `AudioConverter._isApplePlatform`（`getCapabilities`、`isAppleAAC` 分支） | 问的是「这个平台有没有系统 AAC 编码器 / AVFoundation 转码能力」，是**转码后端能力**而非文件访问或租约语义 |
| `_isAppleStore`（`about_section.dart`） | 应用商店渠道判断，与文件无关 |
| 应用私有目录的 `File()` 直读（P1-5） | 无 SAF 问题，走插件只有开销 |
| `cleanDisplayPath` 的容器路径正则 | 纯 UI 展示，不参与解析 |

---

## 六、验收标准

改完后应满足：

1. `rg "Platform\.is(Android|iOS|MacOS|Linux|Windows)" lib/player/scanner lib/player/metadata lib/player/remote lib/transcode audio_core/lib/src/audio_converter.dart audio_core/lib/src/audio_engine` 的结果**只剩**：
   - `_checkPermissions` 里「Android 调插件 / iOS 调 controller」的单一分叉（`Platform.isIOS`），且该分支内**不得**出现 `Permission.`、`DeviceInfoPlugin`、`sdkInt` 判断
   - 媒体观察者 EventChannel 注册（`scanner_service.dart:1482`）
   - 上述「有意保留的边界」清单内的位置
2. `rg "usesScopedLeases|_isApple|resolveBookmarkPath" lib/ audio_core/lib/` 结果为 0（插件自身 `scoped_file_access/lib/` 内的定义不计入；`resolveBookmarkPath` 保留实现但应已无调用方）。
3. `rg "Permission\.audio|Permission\.storage|DeviceInfoPlugin" lib/player/scanner lib/player/metadata` 结果为 0。
4. **配对检查（核心）**：`rg "ScopedFileAccess\.(hold|holdExclusive|release|releaseHolder)" lib/ audio_core/lib/` 的结果**只剩**下面四处，其余全部消失：
   - `rust_audio_engine` 播放租约（80/85/153/162/187/220）
   - `rust_audio_engine` 写租约（435/453，已在 `withFileWriteLease` 内部，不再对外暴露）
   - `scanner_service` 根目录常驻租约（`_syncActiveScopedRootAccess` 的 hold/release 对）
   - `sharing_service` 分享目录常驻租约（`_holdSharingFolder` / `releaseHolder`）
   即：**`audio_converter` 与 `visualizer_player_controller` 中必须为 0，单次操作型配对全部消失**。
5. `rg "commitTempFile|getTemporaryDirectory" lib/player/remote/ audio_core/lib/src/audio_converter.dart` 结果为 0。
6. `rg "withWritableFile" audio_core/lib/ lib/` 至少 3 处实际调用（单文件转码 + 批量转码 + 下载），其中下载那处必须带 `atomic: true`。
7. `rg "prepareForFileWrite|finishFileWrite" lib/` 结果为 0（已由 `withFileWriteLease` 覆盖），`audio_core` 内允许保留但不在 `AudioEngineInterface` 公开面上。
8. `scoped_file_access/test/` 新增覆盖：`withWritableFile` 成功提交 / 失败清理 / 非 SAF 直通 / `atomic: true` 强制 staging；`syncGrants` 迁移映射；`requestMediaReadPermission` 已授权直通。`audio_core/test/` 新增：`withFileWriteLease` 在 action 抛异常时仍执行 `finishFileWrite`。
9. `flutter analyze lib` 与 `dart analyze`（audio_core / scoped_file_access）零 error；现有测试集全绿。
10. 心智负担自检：新加一个平台（假设某天支持 HarmonyOS）时，需要改动的文件数应 ≤ 3（插件 backend + pubspec + backend 选择处），业务层零改动。这条是本清单的最终目的，其余都是手段。

---

## 七、收益与风险评估（动工前请先读这一节）

规模基准：`lib/` 311,498 行，`audio_core/lib/` 20,563 行，`scoped_file_access/lib/` 4,390 行。

### 7.1 量化对比

| 指标 | 现在 | 改完后 | 性质 |
|---|---|---|---|
| 文件访问路径上的平台分支 | 19 处 | 1 处 | 真减少 |
| 单次操作型租约配对点 | 4 组 / 10 个调用点 | 0 | 真减少 |
| 权限申请路径 | 3 条并行 | 1 条 | 真减少 |
| 路径归一实现 | 2 份 | 1 份（若做 P1-1） | 真减少 |
| 插件公开 API | — | **+3**（`atomic`、`requestMediaReadPermission`、`withFileWriteLease`） | **增加** |
| 代码量 | — | 业务 −300 行 / 插件 +120 行 | 基本持平 |

业务层 311k 行，本清单触及约 300 行（0.1%）。**结论：不要用「代码量下降」来衡量这次改动**——收益全部落在「控制流分支数」和「必须理解的平台概念数」这两个维度。

### 7.2 确实显著改善的三点

1. **踩坑概率**。三类历史高频 bug 在结构上变得不可能：SAF 目录 `existsSync` 返回假阴性、`commitTempFile` 漏调用、`hold` 漏 release。前两个被 closure 包住，第三个被 `_withTransient` 的 `finally` 兜住。
2. **新人上手成本**。不必再理解 bookmark / SAF / 沙盒 UUID / 假租约四个概念，只需记住三个入口：`streamEntries` 扫、`withWritableFile` 写、`withFileWriteLease` 改标签。
3. **加平台的可预测性**。验收标准第 10 条（业务层零改动）是本清单的原始动机，也是唯一能用「未来某天」验证的收益。

### 7.3 不会改善、甚至变差的三处

1. **排查路径变长**。现在 `scanner_service.dart:2013` 那行 `if (Platform.isAndroid && !_hasPermission) return true;` 带注释，一眼懂。改完后判断进了插件，出问题要进插件翻。**知识不是消失，是从调用处搬到插件内部**——所以 7.5 的注释要求是这项改动能否成立的前提，不是可选项。
2. **Android 权限的调试面移到 Kotlin**。P0-4 消掉了 SDK 阶梯和 3 条并行路径，但以后权限问题要读 Kotlin。对不熟 Kotlin 的人是净成本。
3. **总量没减**。插件从 4.4k 涨到 4.5k。换来的是「复杂度归位」，不是「复杂度消失」。

### 7.4 两块永久留在业务层（不是遗漏）

- **播放租约**：`load` / `stop` / `dispose` 之间的状态机，closure 套不上。
- **常驻型租约**：扫根、分享目录，套 closure 会导致每次扫描重复 begin/end。

所以「底层细节集中消化」的目标是 **90%**，剩下 10% 结构上就不该进插件。这两块已列入「五、有意保留的边界」，改动时不要试图「统一」它们。

### 7.5 前提条件：插件内部必须承接注释

这是整个方案能否成立的关键，也是最容易在实施时被忽略的一点。

现在这些知识写在调用处：

```dart
// scanner_service.dart:2014
// On Android without audio permission, Directory.existsSync() on external
// storage returns false. Preserve configured roots so they don't collapse.
```

改完后这类注释必须**原样搬进插件对应方法**，否则等于把「有注释的平台分支」变成「无注释的黑盒」，可维护性反而下降。

要求：
- 每个 backend 方法的平台特判都要说明「为什么」，不只是「做什么」。
- `requestMediaReadPermission` 必须注明「13+ 授的是媒体库可见性，不等于 SAF 目录可直读」。
- `withWritableFile` 必须注明 `atomic` 两种模式的差别，以及「转码用 false、下载用 true」的理由。

### 7.6 建议的执行分段

**不要一次全改完。** 按下表分三批，每批落地后跑一轮真机回归再继续。

| 批次 | 内容 | 拿到约 | 风险 |
|---|---|---|---|
| **第一批** ✅ 已完成 | P0-1（含 Part B 下载）+ P0-5 | **70%** | 低—中，隔离性好，不碰扫描器 |
| **第二批** ✅ 已完成 | P0-3 + P0-4 + P1-2 + P1-3 | 85% | 中，涉及插件 Kotlin 与扫描器根判断 |
| **第三批** ✅ 已完成 | P0-2（vynody 侧 → `rust_audio_engine`） | 90% | 中—高，需 Apple 真机验证 crossfade / 退出重进 |
| **补充** ✅ 已完成 | P1-4 的 `syncGrants()`（授权恢复下沉） | +2% | 低，只改启动期一次调用 |
| **缓做** | P1-1 | +2% | 中，动扫描器核心判断 |
| **不做** | P1-4 的 `/run/media/` 白名单、`lsblk` 下沉 | — | 真边界 |

> 第一批落地记录（2026-12-03）：插件加 `atomic` + `stagedWrite`，转码/下载全部走 `withWritableFile`，
> 新增 `FileWriteLeaseSupport` 收敛写标签租约。测试：插件 17、audio_core 39、vynody 14 全过。
> 落地过程中发现并修正一处计划外的隐患：Apple 的 `withWritableFile` 原本持文件租约，
> 而 bookmark 是按目录授权的，已改为持父目录。
>
> 另外暴露一处**既有**问题（与重构无关）：`ScopedFileAccessPlugin.kt` 的
> `hasMediaReadPermission` / `requestWritePermissions` 仍是旧 Pigeon callback 签名，
> 而 `AndroidApi.g.kt` 已是 suspend，`compileProfileKotlin` 直接编译失败。
> 已改为 suspend 实现（`withContext(Dispatchers.Main)` + `suspendCancellableCoroutine`）。
> 教训：**改完插件必须跑一次 Android 编译**，此前只在 iOS/macOS 上验证，Android 路径长期未覆盖。

> 第二批落地记录（2026-12-03）：`_isRootPathAvailable` 改为 `ScopedFileAccess.directoryExists`，
> 转码输出路径预测改异步走 `ScopedFileAccess.exists`，插件新增 `requestMediaReadPermission`
> （Kotlin 侧 `ActivityCompat.requestPermissions` + `onRequestPermissionsResult`，SDK 阶梯只活在
> Kotlin 一处；插件 Manifest 自己声明所需权限），业务层 `_checkPermissions` 收敛到一次转发，
> 删除 `IosPathManager`（320 行）与 3 处 Android 前缀硬编码。
> 测试：插件 20、audio_core 39、vynody `test/player` 823 + `test/pages`/`dialogs`/根 216 全过；
> `compileDebugKotlin` / `compileProfileKotlin` 通过。
>
> **一处需要拍板后确认的口径**：Android 无媒体读权限时，原来的
> `Platform.isAndroid && !_hasPermission → return true` 兜底被删除。理由是插件的读取策略本身就是
> 「有 SAF 授权走 SAF → 没 SAF 但有媒体权限走 posix → 两个都没有就是真的读不到」，所以「兜底」
> 掩盖的是真实不可读状态；拒绝授权时根显示不可用是正确结论，授权后 `checkAndRequestPermissions`
> 会重算可用性。**没有为此新增三态探测 API。**
>
> 三处计划外发现：
> 1. `_isScanRootStillActive` 的 `checkDisk` 参数全库无调用点传 true，那段 `Directory.existsSync`
>    是死代码，已删除（根可用性统一由 `_isRootPathAvailable` 负责，两者不要混用）。
> 2. `ScopedFileAccess.resolvePathSync` 收尾会做 Apple 路径归一（去掉 `/private` 前缀），
>    而 `IosPathManager.resolveSandboxPath` 保留。`metadata_drift_database` 改用前者后，
>    DB 里的陈旧沙盒路径会以 `/var/...` 形式落库——与扫描器内存路径的同一种形态一致，
>    `pathsEqual` 不再需要跨形态比较。两处既有测试的期望值因此失效（`scanner_service_roots_test`
>    的 File Provider Storage 用例），已按新口径修正。
> 3. `apple_file_access_round4_test` 里 4 处 `AppleScopedFileAccessBackend.normalizePath(...)`
>    是静态调用一个实例方法，**本来就是编译失败状态**（此前未跑过该文件）。已改为 `normalizeApplePath`。

> 第三批落地记录（2026-12-03）：`usesScopedLeases`（vynody 7 处 + sharing 1 处 + audio_core 2 处）
> 与 `_isApple`（`rust_audio_engine` 9 处）全部直删，**插件侧零新增租约 API**。
> 唯一新增的是 `supportsPersistentGrants`（Apple/Linux=true，Android/桌面=false），
> 替换 `scanner_service` 里 `usesScopedLeases || Platform.isLinux` 的平台矩阵；
> `usesScopedLeases` 与 `resolveBookmarkPath` 已标 `@Deprecated`。
>
> 删 `_isApple` 后 `RustAudioEngine` 的 5 个 `isAppleOverride` 测试参数一并移除——引擎不再按平台
> 分支，测试注入 Apple backend 即可覆盖租约行为。
>
> **实测**：插件 20、audio_core 39、vynody `test/player` 823 全过；iOS 真机集成 9 例全过
> （含「真机复现4」crossfade 双租约与「真机复现7」切歌不累积）；Android 真机集成 7 例全过。
>
> 两点说明：
> 1. `crossfade` 的 150ms 清理 Timer 现在**无条件**启动。非 Apple 平台上到点执行的是
>    `_acquireExclusivePlaybackLease`，内部只判 `_isLocalFilePath`，`hold` 返回假租约——
>    代价是一个 Timer 对象，换来的是不再需要解释「这里为什么判平台」。
> 2. `AudioConverter._isApplePlatform` **保留**：它问的是「有没有系统 AAC 编码器 / AVFoundation
>    转码能力」，属于转码后端能力，不是文件访问或租约语义，已列入边界表。
>
> 仍需人工验证的一项：**真机重启后 bookmark 是否仍有效**。集成测试只能证明当前进程内的
> 通道闭环，杀进程重进需要手动做一遍（选外部目录 → 杀 app → 重开 → 确认可读）。

> 补充落地记录（2026-12-03，P1-4）：插件 `restoreAllGrants()` 更名 `syncGrants()`，成为授权恢复的
> 唯一入口；`scanner_service._init` 里「恢复 Linux portal 根」从 `if (Platform.isLinux)` 内部提到
> 无条件执行，Apple 因此也获得了启动期的一次容器路径迁移。`_restoreLinuxPortalRoots` 改名
> `_syncGrantedRoots` 并补 try/catch（授权恢复失败不该让扫描器起不来）。
>
> `MetadataDatabase.migrateLinuxRootPath` → `migrateRootPath`：它本来就是通用路径迁移，
> 现在 Apple 也走它，旧名字会误导。
>
> 同时删掉 Android 侧 `syncGrants` 里的死循环：原来对每条 SAF 映射调一次 `directoryExists`，
> 然后空 `if` 体什么也不做（注释说 prune，实际没 prune），是启动期的纯浪费。
>
> 测试：插件 20、vynody `test/player` 823（3 skipped）全过；audio_core 38 过，
> `streaming_vs_buffering_benchmark_test` 因访问公网 demo.navidrome.org 的 TLS 握手失败而红
> （`audio_core` 工作区零改动，属环境问题）。

### 7.7 一句话结论

**是，但不是「显著降低复杂度」，而是「显著降低出错概率 + 把复杂度搬到正确的位置」。**

- 出错风险：显著降低（结构性保障，不靠人记得）
- 心智负担：明显降低（少四个平台概念），但排查时略增
- 可维护性：提升，主要体现在「改一个平台不动业务层」，日常阅读体验提升有限
- 底层细节集中消化：做到 90%，剩余 10% 为有意保留

如果只做第一批，能拿到 70% 收益、承担 30% 风险；全做完收益到 90%，但验证成本翻倍。

---

## 八、集成测试覆盖边界（单元测试够不到的部分）

单元测试跑在 VM 上、用假后端，能验证控制流但验证不了「真实平台通道 + 真实租约 + 真实文件系统」。
这一层由 `integration_test/` 承担，现有资产：

| 文件 | 平台 | 覆盖 |
|---|---|---|
| `apple_file_access_ios_test.dart` | iOS 真机 | 通道闭环、沙盒识别、bookmark 注册、`/private/var` 去重、crossfade 租约、UUID 迁移、旁挂 LRC/封面 |
| `apple_file_access_macos_test.dart` | macOS | 沙盒容器识别、entitlement 目录 bookmark、未授权路径拒登记 |
| `folder_playback_test.dart` | 任意 | 文件夹播放队列（用 fake AudioService） |
| `scoped_file_access/example/integration_test/plugin_integration_test.dart` | 任意 | 插件通道 smoke |

### 8.1 第三批（P0-2）最关键的一条已经有覆盖

`_isApple` 的 9 处里风险最高的是 crossfade 之后「旧曲目租约靠 Timer 回收」。
`apple_file_access_ios_test.dart` 的「真机复现4」已在验：

- crossfade 刚开始：两首同时持有 `playback` 租约
- 400ms 淡出 + 150ms 缓冲后：旧曲目释放、新曲目仍持有

本次补了两条断言，把「不泄漏」也钉住：

- 同一用例末尾 `clearPlayback()` 后 `heldPaths(playback)` 必须为空
- 新增「真机复现7」：连续切 3 首后 `heldPaths` 只能剩 1 条，`clearPlayback` 后归零

**这就是删除 `_isApple` 分支后的验收手段**——平台判断删掉后如果哪里漏了回收，`heldPaths`
会残留，用例直接失败。

### 8.2 本次新补的集成测试

| 用例 | 为什么单测测不了 |
|---|---|
| macOS `withWritableFile` 直写 / 原子写 / 失败不留半截 | 需要真实文件系统验证「action 抛异常时目标保留旧内容、staging 临时文件被清掉」；mock 后端的 `stagedWrite` 用的是内存假文件，看不出真实覆盖语义 |
| macOS `directoryExists` / `exists` 与真实文件系统一致 | P0-3 把根判断改成走插件后，需要确认真实沙盒下返回值与 `Directory.existsSync` 口径一致（含「目录也 exists=true」） |
| iOS「切歌不累积租约」 | 需要真实引擎的生命周期与真实 security-scoped 通道 |

### 8.3 集成测试也测不了的（只能人工）

| 场景 | 原因 | 人工怎么做 |
|---|---|---|
| `requestMediaReadPermission` 首次授权 | 系统权限弹窗必须人点「允许/拒绝」，测试代码无法代劳 | Android 12 / 13 / 14 各一台（或三个 API level 的模拟器），首次启动走一遍；再测一次「拒绝后重启」确认根不塌陷 |
| SAF 目录选择 `pickDirectory` | 系统文件选择器是原生 UI | 手动选一个外部目录，然后在里面扫描、转码、下载各一次 |
| Bookmark 在真机重启后仍有效 | 需要杀进程再启动，测试进程无法自证 | iPhone 上选外部目录 → 杀 app → 重开 → 确认目录仍可读 |
| macOS 集成测试 `flutter test -d macos` | 在 **agent 的 shell 环境里**跑不起来：app 在 `libsystem_secinit` 的 `_libsecinit_appsandbox` 阶段 SIGTRAP，早于 Dart 入口（启动环境的 sandbox 初始化冲突，不是代码问题）。在用户自己的终端里同一个命令可以正常跑 | 用自己的终端执行 `./scripts/integration_test.sh macos` |

### 8.4 怎么跑

一键脚本（推荐）：

```bash
./scripts/integration_test.sh list       # 列设备 + 已登记的用例
./scripts/integration_test.sh android    # Android 真机/模拟器（真机优先）
./scripts/integration_test.sh ios        # iOS 真机
./scripts/integration_test.sh all        # 两个平台依次跑
./scripts/integration_test.sh macos      # 本机 macOS

# 只跑某个文件（名字可省 _test.dart）
./scripts/integration_test.sh ios --file apple_file_access_ios_test

# 附加插件 example 的集成测试
./scripts/integration_test.sh android --plugin
```

脚本做的事：自动把 `~/flutter/bin` 补进 PATH、**清掉代理环境变量**（否则
`flutter_tester` 的本地 WebSocket 被拦，报成「Unable to start the app」）、
按平台挑设备（真机优先于模拟器）、逐个文件跑、**默认带 `--no-uninstall`**（保住
app 数据与已授权状态，见 8.6）、日志落到 `build/integration_test_logs/`、
末尾汇总并 grep 出失败断言。

手动跑（脚本不好使时）：

```bash
export PATH="$HOME/flutter/bin:$PATH"

# iOS 真机（先确认设备已连接：flutter devices）
env -u HTTP_PROXY -u HTTPS_PROXY -u http_proxy -u https_proxy \
  flutter test integration_test/apple_file_access_ios_test.dart -d <ios-device-id>

# Android
env -u HTTP_PROXY -u HTTPS_PROXY -u http_proxy -u https_proxy \
  flutter test integration_test/android_scoped_file_access_test.dart -d <android-device-id>

# macOS
env -u HTTP_PROXY -u HTTPS_PROXY -u http_proxy -u https_proxy \
  flutter test integration_test/apple_file_access_macos_test.dart -d macos

# 插件侧 smoke（在 example 目录下）
cd scoped_file_access/example && flutter test integration_test -d <device-id>
```

判断标准：**P0-2 落地后，iOS 真机上「真机复现4」与「真机复现7」必须全绿**，其余用例不允许由绿转红。

### 8.5 Android 侧覆盖到哪里（`android_scoped_file_access_test.dart`）

| 用例 | 覆盖 |
|---|---|
| 通道 smoke | `listGrantedRoots` / `drainPendingOpenedFiles` / `hasMediaReadPermission` 不抛异常 |
| exists vs directoryExists | 真实私有目录下的双向否定断言，钉住「exists 是文件语义」 |
| `isAppPrivatePath` | 自身 Documents=true、`/storage/emulated/0/Android/data/<pkg>=true`、`/storage/emulated/0/Music=false`、`/sdcard/Download=false` |
| `withWritableFile` | 私有目录直写 / `atomic: true` staging / action 抛异常保留旧内容 / 无 staging 残留 |
| **自建音乐根目录** | 在 `/storage/emulated/0/Android/data/<pkg>/files/VynodyIntegrationMusic` 写入 2 个 WAV，登记进 `root_paths`，再用插件验证「目录语义识别 + 枚举出音频 + 带真实大小」 |
| 已授权 SAF 根 | 有授权根时验证 `directoryExists` + `streamEntries`；没有则打印提示并跳过（不算失败，SAF 授权必须人工完成） |

### 8.6 为什么测试要自己准备根目录

`flutter test` 默认在测试跑完后**卸载 app**，卸载会连数据一起清掉——手动添加的根目录、
SAF 授权、bookmark 全部消失，下一次想接着手动验证就得从零再来一遍。

两条处理：

1. **脚本默认加 `--no-uninstall`**（Flutter 3.50+ 支持）。app 与数据跨多次测试累积，
   手动加过的根、授过的权都还在。想从干净状态开始时加 `--uninstall`。
2. **测试自建一个根目录**。「自建音乐根目录」用例把两首 WAV 写进外部存储上的应用专属目录
   并登记到 `root_paths`，跑完**故意不删**：

   - 不依赖任何权限或 SAF 授权 → 全新安装也能跑，不需要人工前置
   - 路径形态与真实音乐目录一致（`/storage/emulated/0/...`），会走 Android 的路径归一分支
   - 配合 `--no-uninstall`，app 重新打开就能看到这个根和两首歌，手动验证有现成素材

写 `root_paths` 时只做「追加」，已在列表里就不动，**绝不覆盖用户已有的根**。这是整套集成
测试里唯一会写 app 真实配置的地方。

仍需人工的只剩两件：系统权限弹窗（`requestMediaReadPermission`）、SAF 目录选择器
（`pickDirectory`）。前者一旦授权过就由 `--no-uninstall` 保住，后者人工授权一次后
「已授权 SAF 根」用例会真正执行断言。

---

## 九、外部代码审查的 7 条意见（核实结论与处理）

> 2026-12-03 收到一份代码审查，逐条核实后的结论。**5 条完全成立、2 条方向对但措辞需修正**。

| # | 条目 | 核实 | 处理 |
|---|---|---|---|
| 1 | `MyExoplayerPlugin.kt` 直接读 `FlutterSharedPreferences` 里的 SAF 映射表 | ✅ 真，且比 review 说的更严重 | **已修** |
| 2 | `music_folders_dialog.dart` 仍自己申请 Android 读权限 | ✅ 真 | **已修** |
| 3 | `audio_service.dart` 保留 `Platform.isIOS \|\| isMacOS` 守卫 + `File` 直读 | ⚠️ 部分真（守卫确实是平台概念外泄，但里面那处 `File.existsSync` 是旧容器路径兜底，不是纯平台判断） | 未做 |
| 4 | `scanner_path_utils` 的 `resolveIosSandboxPath` / `isSandboxInternalPath` 是薄壳 | ⚠️ 部分是（壳是真的，但守卫承担「非 Apple 不做归一」的行为语义，删了会改 Windows 行为） | 未做 |
| 5 | 外部打开文件三端不齐（只有 iOS 走 `attachOpenedFilesHandler`） | ✅ 真 | **已修** |
| 6 | `visualizer_player_controller` 写标签前用 `File(path).existsSync()` | ✅ 真 | **已修** |
| 7 | 插件导出面过宽（pigeon host api + 三个 store 类型） | ✅ 真（但多数是测试注入与宿主复用所需） | 未做 |

### 9.1 第 1 条：真正的架构破口

`resolvePhysicalPathToSafUri` 读取 prefs 的 `flutter.saf_tree_mappings_v1`、自己拼
`DocumentsContract` 的 document URI，等于把插件的**私有存储格式**变成 audio_core 的隐式契约。
更糟的是两边算法已经不一致：

- 插件 Dart 侧用 `p.isWithin` / `p.relative`（按路径段）；
- Kotlin 侧用 `startsWith` + `substring`（纯字符串）。

映射根是 `/storage/emulated/0/Music` 时，Kotlin 会把 `/storage/emulated/0/MusicExtra/a.flac`
也判成命中，拼出一个不存在的 document URI → 该曲目直接放不出来。

**修法**：解析全部回到 Dart。`AndroidAudioEngine` 在 `load` / `crossfade` / `transition` 前调
`ScopedFileAccess.resolveReadableUri`，`AudioConverter` 在送 `convertFileWithTransformer`
前替换 `inputPath`；Kotlin 侧删除 `resolveUri` / `resolvePhysicalPathToSafUri` /
`ensureLocalPath`（三个函数共 82 行）以及随之无用的 `JSONObject`、`DocumentsContract` 导入。

> review 说 `ensureLocalPath`（content:// 拷到 cacheDir）也是破口——**这点不准确**：它是死代码，
> 全文件零调用点。删掉即可，不需要替代方案。

### 9.2 第 2 条：上一批 P0-4 的漏网

`scanner_service` 已经收口成 `requestMediaReadPermission()`，对话框却还在用
`permission_handler` + `device_info_plus` 自己走 SDK 阶梯。两条并行申请路径正是 P0-4 要消灭的
东西。已改为 `await ScopedFileAccess.requestMediaReadPermission()`，删掉两个依赖导入。

### 9.3 第 6 条：同一类 SAF 假阴性

写标签前 `final file = path.startsWith('content://') ? null : File(path)` +
`file.existsSync()`：SAF 授权目录下的物理路径会返回 false，标签写入被误判成「文件不存在」。

改为 `ScopedFileAccess.exists(path)`（内部按 SAF 映射 → posix 的顺序判断）。**但 content://
保留原样**：MediaStore 这类 URI 不是 `DocumentsContract` 文档，插件 `statUri` 走
`DocumentFile.fromSingleUri` 认不出来，一律当不存在会把本来能写的标签拒掉。

### 9.4 第 5 条：外部打开文件三端统一

**改造前**：iOS 走插件（UIScene 生命周期里完成 security scope + 书签登记），macOS 和
Android 各自在 Runner 里实现了一个 `vynody/file_opener` MethodChannel——macOS 还要靠
`audio_service.registerPersistentAccessForPaths` 事后补登记，Android 则在自己的
`MainActivity` 里把 `content://` 查表还原成路径、还原不了就拷进 `cacheDir`。

**改造后**：三端只有一个入口。

| 端 | 谁收事件 | 插件内做什么 |
|---|---|---|
| iOS | `FlutterSceneLifeCycleDelegate` | scope + 书签 + 待投递队列（原有） |
| macOS | `AppDelegate` 调 `ScopedFileAccessPlugin.handleOpenedFileURLs(_:)` | scope + 书签 + 待投递队列（新增） |
| Android | 插件自己 `addOnNewIntentListener` + attach 时读 `activity.intent` | URI→可读路径 + 待投递队列（新增） |

Dart 侧变成一段无平台分支的代码：

```dart
ScopedFileAccess.attachOpenedFilesHandler(queueFileOpen);
final pending = await ScopedFileAccess.drainPendingOpenedFiles();
if (pending.isNotEmpty) queueFileOpen(pending);
```

**两个实现细节值得记下来**

1. **Android 的 intent 去重用「对象身份」而不是「内容签名」。** 配置变更会让同一个
   `Intent` 实例重新 attach 一次，用 `System.identityHashCode(intent)` 记住就能跳过；
   如果按「action + uri 相同」去重，用户连续两次打开同一个文件时第二次会被吞掉。
2. **Android 仍然返回文件路径**（不是 `content://`）。因为业务侧拿到路径后会直接进
   播放/导入流程，改成 URI 会把复杂度转嫁给整条链路。还原不到真实路径时，插件才把
   流拷进 `cacheDir/external_opened`——这段兜底从 `MainActivity` 搬进了插件，语义未变。

删除的代码：`MainActivity` 从 406 行降到 152 行（intent 解析、缓存拷贝、通道全部移走）；
`MainFlutterWindow.swift` 的通道注册；`main.dart` 里两个平台分支。

### 9.5 剩下三条为什么先不动

- **3 / 4 / 7** 是「平台概念泄漏」类，不影响正确性，但改动面广（`resolveIosSandboxPath`
  有 17 个文件约 70 处调用），属于纯机械替换，留待专门一批做。
