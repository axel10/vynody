# `scoped_file_access` 接口契约与收敛计划

> **本文件的地位**：定义 `scoped_file_access` 对外公开 API 的收敛方案与验收标准，取代此前「19 + 33 硬分层」草案。
>
> **执行节奏**：先落地**第 1 批（收口导出 + 门面瘦身）**与**第 2 批（消除语义暗坑）**并跑通测试；第 3 批（机制层隔离）在 1、2 批验收后再评估是否需要。

---

## 一、现状与收敛原则

当前插件已经把 5 个平台（Windows / Android / Linux / iOS / macOS）的核心文件访问差异收口到后端，但对外门面仍存在三类噪音与风险：

1. **主入口导出过宽**：`package:scoped_file_access/scoped_file_access.dart` 把 Pigeon `HostApi`、4 个具体平台 `Backend`、`AndroidSafGrantStore` 全部默认暴露给业务代码。
2. **门面残留废弃与零调用方法**：`usesScopedLeases`、`resolveBookmarkPath`、`normalizePath`、`commitTempFile`、`delete`、`getDirectoryDisplayName` 等方法在业务层零调用或已废弃，继续留在门面只会增加误用与查阅成本。
3. **高频语义暗坑依赖人脑记忆**：
   - `holder` 为裸 `String`，拼错编译期不报错，运行时会静默破坏释放配对；
   - `exists(path)` 仅判定文件、目录一律返回 `false`，违背直觉；
   - `withWritableFile(atomic: false)` 布尔参数表意不清，调用方容易忘传 `atomic: true`。

**收敛原则**：优先做**减法**和**编译期防错**，不为了形式上的分层增加无谓的 import 负担或打穿 `lib/pages` / `lib/dialogs`。

---

## 二、第 1 批：收口导出 + 门面瘦身

### 2.1 拆分 `testing.dart`

- **主入口** `package:scoped_file_access/scoped_file_access.dart` 仅导出：
  - 门面类：`ScopedFileAccess`、平台注册类 `ScopedFileAccessLinux` / `ScopedFileAccessWindows`
  - 公开模型：`DirectoryPickResult`、`ScopedAccessHolder`、`ScopedAccessLease`、`ScopedFileAccessException`、`ScopedFileEntry`、`ScopedFileStat`、`ScopedNativeTarget`、`WriteMode`
- **测试入口** `package:scoped_file_access/testing.dart` 导出：
  - `ScopedFileAccessBackend` 及 4 个平台实现（`Android/Apple/Desktop/LinuxScopedFileAccessBackend`）
  - Pigeon 生成的 `AndroidSafHostApi`、`AppleFileAccessHostApi`、`AppleOpenedFilesFlutterApi` 及相关 DTO
  - `AndroidSafGrantStore`、`GrantKeyValueStorage`、`SharedPreferencesGrantStorage`
- 涉及改 import 的测试文件：插件 5 个、主工程 6 个、`audio_core` 3 个、集成测试 1 个（共 15 个）。

### 2.2 门面清理清单

| 方法 | 处置范围 | 理由 |
|---|---|---|
| `usesScopedLeases` | 删除门面 + backend 声明 + apple override | 已 `@Deprecated`，0 调用 |
| `resolveBookmarkPath` | **仅删门面**（保留 backend 内部方法供 `resolvePath` / `syncGrants` 使用） | 已 `@Deprecated`，0 外部调用 |
| `normalizePath` | **仅删门面**（保留 backend 内部方法） | 仅 1 处集成测试调用，改用 `resolvePathSync` 或测试入口 |
| `commitTempFile` | **仅删门面**（保留 backend 内部供 `withWritableFile` 调用） | 业务层已全量迁移至 `withWritableFile`，0 外部调用 |
| `delete` | **仅删门面**（保留 backend 内部实现） | 0 外部调用，且 POSIX（仅删文件）与 Android（可删目录）语义不统一，待拆成 `deleteFile`/`deleteDirectory` 后再开放 |
| `getDirectoryDisplayName` | **仅删门面**（保留 backend 内部实现） | 0 外部调用 |

> `listFiles`、`listEntries`、`writeBytes`、`listGrantedRoots` 暂保留，避免无谓拉长现有调用点或破坏集成测试。

---

## 三、第 2 批：消除高频语义暗坑

### 3.1 `ScopedAccessHolder` 升级为 `enum`

```dart
enum ScopedAccessHolder {
  scanner('scanner'),
  playback('playback'),
  sharing('sharing'),
  writer('writer'),
  reader('reader'),
  fallback('default');

  const ScopedAccessHolder(this.id);

  /// 传递给原生层（如 Apple security-scoped refcount）的稳定标识。
  final String id;

  @override
  String toString() => id;
}
```

- `hold` / `holdExclusive` / `release` / `releaseHolder` / `isHeld` / `heldPaths` 及 `ScopedAccessLease.holder` 全部改为接收/持有 `ScopedAccessHolder`。
- 后端在与原生 Host API 通信时传 `holder.id`，原生层协议保持兼容不变。
- 移除已废弃且无业务调用的 `converter` 常量。

### 3.2 `exists` 重命名为 `fileExists`

- `ScopedFileAccess.exists(String path)` → `ScopedFileAccess.fileExists(String path)`（同步修改 `ScopedFileAccessBackend` 及各平台实现）。
- 与 `directoryExists(String path)` 严格对称，从命名上杜绝「拿 `exists` 判目录」的误用。

### 3.3 `withWritableFile` 引入 `WriteMode` 枚举

```dart
enum WriteMode {
  /// 目标可直接写入时直写；不可直写（如 Android SAF）时自动临时文件中转后提交。
  directOrStage,

  /// 全平台强制临时文件中转 + 原子替换，确保目标路径不留半截文件（下载、导出场景）。
  atomic,
}
```

- 签名由 `bool atomic = false` 改为 `WriteMode mode = WriteMode.directOrStage`。
- 覆盖所有调用点与测试（转码用默认 `WriteMode.directOrStage`，下载与原子写入测试用 `WriteMode.atomic`）。

---

## 四、第 3 批（延后评估）：精简版机制层隔离

原草案计划将 50 个方法按 19 / 33 拆成 `ScopedFileAccess` 与 `ScopedFileAccessLowLevel`，经核对实际调用点后发现以下问题：

- `writeString`、`writeStream`、`canAccess`、`canWrite`、`isAppPrivatePath` 均只接收逻辑路径并返回常规结果，且被 `lib/pages/sharing_page.dart`、`lib/dialogs/transcode_dialog.dart`、`lib/dialogs/transfer_dialogs.dart`、`lib/player/metadata/metadata_helper.dart` 等业务/UI 层直接使用；将其划入底层会直接打穿页面层白名单。

因此，若第 1、2 批验收后仍需进一步做入口分层，仅隔离**真正涉及底层机制的 15 个方法**到 `package:scoped_file_access/scoped_file_access_low_level.dart`：

- 手动租约（6）：`hold`、`holdExclusive`、`release`、`releaseHolder`、`isHeld`、`heldPaths`
- 原生桥接与 FD（7）：`openFileDescriptor`、`withFileDescriptor`、`resolveReadableUri`、`resolveReadableUris`、`withNativeTarget`、`withNativeTargets`、`prepareWriteAccess`
- 启动期沙盒装配（2）：`configureSandbox`、`addHistoricalSandboxUuids`

其余读写、探针、选择器、权限查询与 `isAppPrivatePath` 全部保留在主入口。**本批暂不执行，待第 1、2 批全部测试通过后再决策。**

---

## 五、第 1 + 2 批验收命令

```bash
# 1. 主入口不再导出内部实现类型
rg "Backend|HostApi|GrantStore|GrantStorage|OpenedFilesFlutterApi" scoped_file_access/lib/scoped_file_access.dart   # 期望 0

# 2. 已清理的门面方法无外部残留
rg "ScopedFileAccess\.(usesScopedLeases|resolveBookmarkPath|normalizePath|commitTempFile|delete|getDirectoryDisplayName)\b" lib audio_core/lib test audio_core/test integration_test scoped_file_access/test   # 期望 0

# 3. 旧 exists 命名与 atomic 布尔参数无残留
rg "ScopedFileAccess\.exists\(" lib audio_core/lib test audio_core/test integration_test scoped_file_access/test   # 期望 0
rg "withWritableFile[^\n]*atomic:" lib audio_core/lib test audio_core/test integration_test scoped_file_access/test   # 期望 0

# 4. 静态分析与测试
(cd scoped_file_access && flutter analyze && flutter test)
(cd audio_core && dart analyze && flutter test)
flutter analyze lib
./scripts/run_tests.sh
```
