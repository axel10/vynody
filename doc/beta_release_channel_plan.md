# 测试版通道与按平台定向更新规划

本文档规划 Vynody 在 GitHub 分发渠道中引入**测试版（Pre-release / Beta）更新通道**以及**按平台定向发版**的整体方案，使用户可以自主选择是否接收测试版更新，同时确保未发布对应平台安装包的平台不会收到无效的更新提示。

---

## 一、现状与痛点

### 1.1 当前更新机制
- 现有更新检查实现位于 `lib/player/update/app_update_service.dart` 与 `lib/player/update/app_update_provider.dart`，入口位于设置页“关于”分组（`lib/pages/settings/sections/about_section.dart`）及启动 3 秒后的自动检查（`lib/pages/main_layout.dart`）。
- 仅对 `AppChannel.isGitHubRelease` 生效；商店版（App Store / Microsoft Store）不走此流程。
- 当前通过请求 `https://github.com/axel10/vynody/releases/latest` 的 `302 Location` 重定向获取最新版本号，避免未认证 GitHub API 的 60 次/小时限流。

### 1.2 存在的问题与限制
1. **无法获取测试版**：GitHub 的 `/releases/latest` 永远只指向最新的正式版（非 Pre-release），无法感知预发布版本。
2. **无法按平台区分发版**：客户端只获取一个全局版本号。如果某次发版只构建了部分平台（例如仅修复 Windows 问题），其他平台也会收到更新通知，用户点进 Release 页面却无包可下。
3. **版本比较算法不完整**：`AppUpdateService.compareVersions` 对预发布后缀使用纯字符串字典序比较（`currentPre.compareTo(latestPre)`），会导致 `3.12.0-beta.10` 被错误判定为小于 `3.12.0-beta.2`。
4. **多平台构建脚本与预发布版本号不兼容**：
   - **Windows**（`.github/workflows/build.yml`）：正则 `^version:\s*([0-9]+\.[0-9]+\.[0-9]+)` 会截断 `-beta.1`，造成产物文件名冲突；原生二进制版本信息也无法携带 `-beta.1`。
   - **Linux**（`scripts/package_linux.sh`）：RPM 规范不允许 `Version` 字段包含连字符 `-`；DEB 中 `3.12.0-beta.1` 会被 `dpkg` 判定为高于 `3.12.0`，需映射为 `3.12.0~beta.1`。
   - **macOS / Windows 运行时版本号读取**：`PackageInfo.fromPlatform().version` 在桌面端读取原生纯数字字段（如 `CFBundleShortVersionString`），如果构建时未注入完整显示版本号，测试版客户端读到的自身版本会丢失 `-beta.N` 后缀，导致版本比对失效。
5. **CI 发布流程未做通道与平台隔离**：
   - `build.yml` 每次触发都会构建全部 5 个平台，无法按需勾选特定平台。
   - `softprops/action-gh-release@v2` 未设置 `prerelease` 标记，发测试版会直接覆盖正式版的 `Latest`。
   - `Publish to AUR` 未区分正式版与测试版，会将测试版推送到正式 `vynody-bin` 包。

---

## 二、理想状态

1. **用户侧**：
   - GitHub 渠道用户在“设置 → 关于”中可以自主开关**接收测试版更新**（默认关闭）。
   - 开启后，客户端同时关注本平台的正式版与测试版，自动提示版本更高者；正式版版本号高于当前测试版时，用户平滑过渡回正式版。
   - 仅当本次发版包含用户当前平台的安装包时，才会收到更新通知；未发布的平台静默无打扰。
   - 更新横幅、弹窗、启动提示与版本徽章对测试版有清晰标识（如 `Beta`）。
2. **发布侧**：
   - 在 GitHub Actions 手动触发 `build.yml` 时，可按需勾选本次要构建的平台。
   - 只要某个勾选的平台构建或冒烟测试失败，仍会阻断发版；未勾选（skipped）的平台不阻断发版。
   - 根据 `tag_name` 自动识别是否为预发布版（含 `-alpha` / `-beta` / `-rc` 等），自动设置 GitHub Release 的 `prerelease: true`，并自动跳过 AUR 正式包发布。
   - 发版结束后，CI 自动更新独立分支 `update-channel` 中的 `updates.json`，仅覆写本次实际产出的平台条目，其余平台保持原状。
3. **稳定性与兼容性**：
   - 彻底摆脱 GitHub API 限流，且在 `updates.json` 异常时具备清晰的错误处理（或对正式版保留兜底能力）。
   - 各平台安装包命名、原生版本号及客户端运行期版本比对全面支持预发布版本号。

---

## 三、整体架构与核心设计

### 3.1 独立分支与清单文件：`update-channel` / `updates.json`

在仓库中建立一个独立的孤立分支（orphan branch）`update-channel`，仅存放一个版本清单文件 `updates.json`（不污染 `main` 分支的提交历史）。

- **客户端读取地址**：
  `https://raw.githubusercontent.com/axel10/vynody/update-channel/updates.json`
- **文件结构（`schemaVersion: 1`）**：

```json
{
  "schemaVersion": 1,
  "updatedAt": "2026-12-20T04:00:00Z",
  "channels": {
    "stable": {
      "android": {
        "version": "3.11.5",
        "url": "https://github.com/axel10/vynody/releases/tag/v3.11.5"
      },
      "windows": {
        "version": "3.11.5",
        "url": "https://github.com/axel10/vynody/releases/tag/v3.11.5"
      },
      "macos": {
        "version": "3.11.5",
        "url": "https://github.com/axel10/vynody/releases/tag/v3.11.5"
      },
      "linux": {
        "version": "3.11.5",
        "url": "https://github.com/axel10/vynody/releases/tag/v3.11.5"
      }
    },
    "beta": {
      "android": {
        "version": "3.12.0-beta.2",
        "url": "https://github.com/axel10/vynody/releases/tag/v3.12.0-beta.2"
      },
      "windows": {
        "version": "3.12.0-beta.2",
        "url": "https://github.com/axel10/vynody/releases/tag/v3.12.0-beta.2"
      },
      "macos": {
        "version": "3.12.0-beta.1",
        "url": "https://github.com/axel10/vynody/releases/tag/v3.12.0-beta.1"
      }
    }
  }
}
```

- **平台键约定**：`android`、`windows`、`macos`、`linux`（iOS 走 App Store / TestFlight，不纳入此清单）。
- **扩展性预留**：`schemaVersion` 便于未来升级结构；单平台对象后续可按需增加 `publishedAt`、`notes`、`minOsVersion` 等可选字段，旧客户端忽略未知字段即可。

### 3.2 版本号规范与版本注入

1. **统一命名**：遵循 SemVer 2.0：
   - 正式版：`X.Y.Z`（Tag 为 `vX.Y.Z`，`pubspec.yaml` 为 `X.Y.Z+B`）
   - 测试版：`X.Y.Z-beta.N`（也可兼容 `-alpha.N` / `-rc.N`，Tag 为 `vX.Y.Z-beta.N`，`pubspec.yaml` 为 `X.Y.Z-beta.N+B`）
   - 每次定向发版建议递增版本号（例如今天 `v3.12.0-beta.1` 仅发 Windows，明天发 macOS 时使用 `v3.12.0-beta.2`），保持每个 Release 不可变，避免与客户端“忽略此版本”冲突。
2. **运行期版本读取**：
   - 在 CI 构建命令中统一注入 `--dart-define=APP_DISPLAY_VERSION=<完整版本号>`（不含 `+build`）。
   - 客户端新增统一版本读取入口：优先使用非空的 `APP_DISPLAY_VERSION`，未注入时（如本地开发构建）回退到 `PackageInfo.fromPlatform().version`。
   - 这样既保证 Windows / macOS 原生二进制版本字段合法，又能让客户端 UI 展示与更新比对拿到准确的 `-beta.N` 版本号。
3. **SemVer 比较算法修正**：
   - 将预发布后缀按 `.` 拆分为标识符列表逐段比较：
     - 两段均为纯数字 → 按整数值比较（解决 `beta.10 > beta.2`）。
     - 一段为数字、一段为非数字 → 数字标识符优先级低于非数字标识符。
     - 前缀相同 → 段数更多者更新。
   - 无预发布后缀（正式版）恒高于同主版本的预发布版（`3.12.0 > 3.12.0-rc.1 > 3.12.0-beta.10 > 3.12.0-beta.2`）。

### 3.3 客户端更新决策逻辑

```mermaid
flowchart TD
    A["开始检查更新"] --> B["确定当前平台 key (android/windows/macos/linux)"]
    B --> C["请求 updates.json"]
    C --> D["读取 stable[platform]"]
    D --> E{"是否开启接收测试版?"}
    E -- 否 --> F["候选列表 = [stable]"]
    E -- 是 --> G["读取 beta[platform], 候选列表 = [stable, beta]"]
    F --> H["过滤空项，选出 SemVer 最高的候选版本"]
    G --> H
    H --> I{"存在候选 且 候选版本 > 当前版本?"}
    I -- 否 --> J["返回 upToDate"]
    I -- 是 --> K{"自动检查 且 等于 ignoredVersion?"}
    K -- 是 --> J
    K -- 否 --> L["返回 available (携带 isPrerelease 标记)"]
```

- **向后兜底**：如果用户未开启测试版，且拉取 `updates.json` 失败（如分支尚未初始化或临时网络异常），可选择直接报网络失败，或在正式版模式下回退一次原有的 `releases/latest` 302 检查（仅限正式版）。建议初期直接以 `updates.json` 为单一事实源，逻辑更简单、行为更一致；上线前先初始化好 `update-channel` 分支即可。

### 3.4 客户端交互与状态联动

1. **持久化键**（`SharedPreferences`）：
   - 新增 `app_update_include_prerelease`（`bool`，默认 `false`）。
2. **设置页 UI（`AboutSection`，仅 `AppChannel.isGitHubRelease` 显示）**：
   - 在“自动检查更新”开关下方新增“接收测试版更新”开关。
   - 副标题说明测试版用途及潜在不稳定性。
   - 首次开启时可弹出简明确认框，提示测试版可能包含尚未稳定的变更，且暂不支持直接降级回旧版本。
   - 开启开关后：清空自动检查冷却时间戳（允许随后立即或手动检查，无需等待 24 小时），可选择顺带自动触发一次检查。
   - 关闭开关后：若当前状态里的 `availableUpdate?.isPrerelease == true`，立即清除该待更新状态与导航红点；若当前安装版本本身就是测试版，轻提示“将在下一个更高版本的正式版发布后自动切回稳定通道”。
3. **测试版视觉标识**：
   - `AppUpdateInfo` 增加 `bool isPrerelease` 字段（根据版本号是否含预发布后缀或来源通道确定）。
   - `_UpdateAvailableBanner`、手动检查弹窗、启动提示 Toast 在 `isPrerelease == true` 时显示 `Beta` / `预发布` 标签。
   - `_AboutHeroCard` 当本地版本为预发布版时，版本胶囊显示醒目的测试版样式。

---

## 四、详细改动清单与分阶段实施计划

### Phase 1：多平台打包脚本与版本注入适配

目标：让全平台在 `pubspec.yaml` 为 `X.Y.Z-beta.N+B` 时都能顺利构建、通过冒烟测试、生成不冲突的产物文件名。

| 文件 | 改动内容 |
| :--- | :--- |
| `.github/workflows/build.yml` | 1. 提取完整版本 `APP_VERSION`（不含 `+B`）与纯数字核心版本 `CORE_VERSION`（`X.Y.Z`）。<br>2. 各平台 `flutter build` 命令统一追加 `--dart-define=APP_DISPLAY_VERSION=$APP_VERSION`。<br>3. Windows 打包步骤：Inno Setup 内部 `MyAppVersion` 传入 `$CORE_VERSION`（或兼容格式），而产出的 `.zip` 与 `-setup.exe` 文件名改用 `$APP_VERSION`，避免与正式版文件名撞车。 |
| `scripts/package_linux.sh` | 1. 拆分 `RAW_VERSION` 为核心版本与预发布段。<br>2. DEB 包 `--version` 将预发布 `-` 替换为 `~`（如 `3.12.0~beta.1`），确保 `dpkg` 认为正式版 `3.12.0` 更新。<br>3. RPM 包 `--version` 使用纯核心版本（如 `3.12.0`），预发布信息放入 `--iteration`（如 `0.1.beta.1`），规避 RPM 禁止连字符问题。<br>4. 产物文件名统一保留清晰的完整版本号（如 `vynody-linux-3.12.0-beta.1-amd64.deb`）。 |
| `build_dmg.sh` | 确认 `flutter build macos` 透传 `APP_DISPLAY_VERSION`（环境变量传入），DMG 文件名继续使用完整版本。 |

### Phase 2：CI 定向发版与 `update-channel` 自动维护

目标：支持按平台勾选构建、自动识别 `prerelease`、隔离 AUR、自动增量更新 `updates.json`。

| 文件 | 改动内容 |
| :--- | :--- |
| `.github/workflows/build.yml` | 1. `workflow_dispatch.inputs` 新增 `build_android`、`build_windows`、`build_linux`、`build_macos`、`build_ios`（均为 `boolean`，默认 `true`），以及可选的 `prerelease` 覆盖项（`auto` / `true` / `false`，默认 `auto`）。<br>2. 各平台构建 job 与 `android-smoke-test` 绑定对应 `if` 条件。<br>3. `check-version` job 输出 `is_prerelease`（当 `tag_name` 含 `-` 或手动指定为 `true` 时为 `true`）与 `app_version`。<br>4. `release` job 条件改为：允许未勾选平台处于 `skipped`，但任意已勾选平台为 `failure` / `cancelled` 时仍阻断发布。<br>5. `download-artifact` 按实际构建的平台条件执行（或配合 `continue-on-error` / `if` 判断）。<br>6. `softprops/action-gh-release@v2` 传入 `prerelease: ${{ needs.check-version.outputs.is_prerelease == 'true' }}`。<br>7. `Publish to AUR` 增加条件：`needs.check-version.outputs.is_prerelease != 'true'` 且本次存在 Linux `.deb` 产物。<br>8. 新增 `Update update-channel manifest` 步骤：检出/初始化 `update-channel` 分支，调用脚本增量更新 `updates.json` 并提交推送。 |
| `scripts/update_manifest.py`（新增） | 负责读取现有 `updates.json`（不存在则初始化模板），根据 `release_assets/` 中实际存在的平台产物文件前缀（`vynody-android-*`、`vynody-windows-*`、`vynody-macos-*`、`vynody-linux-*`），只更新目标通道（`stable` 或 `beta`）对应平台的 `version` 与 `url`，并校验 JSON 合法性。 |

### Phase 3：客户端更新服务与状态管理

目标：升级 `AppUpdateService` 与 `AppUpdateNotifier`，支持清单拉取、平台过滤、测试版开关与完整 SemVer 比较。

| 文件 | 改动内容 |
| :--- | :--- |
| `lib/player/update/app_update_service.dart` | 1. `AppUpdateInfo` 增加 `isPrerelease` 字段（并在 `==` / `hashCode` 中体现）。<br>2. 新增 `includePrerelease` 配置读写（`app_update_include_prerelease`，默认 `false`）及 `clearAutoCheckCooldown()` 方法。<br>3. 新增平台映射 `currentPlatformKey`（`android` / `windows` / `macos` / `linux`，支持依赖注入方便单元测试）。<br>4. 升级 `compareVersions` 支持完整 SemVer 2.0 预发布分段数值比较。<br>5. 版本读取默认优先取 `String.fromEnvironment('APP_DISPLAY_VERSION')`，为空时回退 `PackageInfo.fromPlatform().version`。<br>6. 新增 `parseManifestAndSelectUpdate(...)`：拉取并解析 `updates.json`，按当前平台与 `includePrerelease` 选出目标版本并判断是否高于当前版本。 |
| `lib/player/update/app_update_provider.dart` | 1. `AppUpdateState` 增加 `includePrerelease` 字段。<br>2. `AppUpdateNotifier` 增加 `setIncludePrerelease(bool enabled)`：持久化设置；开启时清冷却时间；关闭时若当前 `availableUpdate?.isPrerelease == true` 则清除 `availableUpdate`。 |

### Phase 4：UI 呈现、文案国际化与测试

| 文件 | 改动内容 |
| :--- | :--- |
| `lib/pages/settings/sections/about_section.dart` | 1. 在“自动检查更新”下方增加“接收测试版更新”开关（仅 `AppChannel.isGitHubRelease` 显示）。<br>2. 开启时展示简明提示对话框；关闭且当前为测试版时展示切回稳定通道的说明。<br>3. 更新横幅、手动检查弹窗与 Hero 版本徽章增加 `Beta` 标签展示。 |
| `lib/pages/main_layout.dart` | 启动更新 Toast 在 `update.isPrerelease == true` 时使用带测试版标识的提示文案。 |
| `lib/l10n/app_zh.arb` & `lib/l10n/app_en.arb` | 新增中英文文案：开关标题与说明、风险确认弹窗文案、关闭后切回稳定版提示、测试版更新标签与 Toast 文案（使用书面化、克制的表达）。 |
| `test/app_update_service_test.dart` | 补充全面单元测试：<br>- SemVer 预发布比较（`beta.10 > beta.2`、`3.12.0 > 3.12.0-rc.1 > 3.12.0-beta.2`）。<br>- 按平台过滤（只发 Windows 时，Android/macOS/Linux 返回 `upToDate`）。<br>- 开关切换逻辑（开启后接收 beta；正式版高于当前 beta 时推荐正式版；关闭后忽略 beta 且清除已缓存的 beta 提醒）。<br>- 异常 JSON / 缺少当前平台条目 / 网络失败时的容错行为。 |
| `scripts/update_manifest.py` 对应测试 | 使用 Python `unittest` 验证增量更新：仅更新传入平台、保留其他平台旧条目、首次初始化模板、`stable` 与 `beta` 互不覆盖。 |

---

## 五、上线前演练与验证步骤

1. **初始化 `update-channel` 分支**：在仓库创建孤立分支 `update-channel`，提交一份包含当前最新正式版（如 `3.11.5`）的初始 `updates.json`。
2. **静态分析与单测**：
   - 执行 `flutter analyze lib` 确保无警告与错误。
   - 执行 `flutter test test/app_update_service_test.dart` 及 `scripts/update_manifest.py` 单元测试全部通过。
3. **定向测试版演练**：
   - 使用测试 tag（如 `v3.12.0-beta.1`）在 GitHub Actions 中**仅勾选 1 个平台**（如 Windows 或 Android）触发构建。
   - 验证：
     1. GitHub Release 自动标记为 `Pre-release`，未覆盖正式版 `Latest`；
     2. AUR 未被触发推送；
     3. `update-channel` 分支的 `updates.json` 中仅目标平台的 `beta` 条目更新，其他平台未改动；
     4. 目标平台开启测试版开关后可检测到更新，未构建平台即使开启开关也不会收到提示。

---

## 六、风险与注意事项

1. **Drift 数据库不可降级风险**：若测试版升级了本地 SQLite `schemaVersion`，用户卸载测试版并装回旧正式版可能导致数据库无法打开。需在开启测试版确认弹窗中明确告知，且在测试版开发期如涉及 schema 变更，建议在 Release Notes 中额外标注。
2. **网络访问一致性**：`raw.githubusercontent.com` 在国内部分网络环境下的连通性与 `github.com` 略有差异，后续如观察到拉取失败率偏高，可在客户端为 `updates.json` 配置同源镜像或备用地址（数据结构无需改动）。
3. **分支保护与权限**：`build.yml` 的 `release` job 已有 `permissions: contents: write`，可以直接推送 `update-channel` 分支；注意不要对 `update-channel` 设置会拦截 `github-actions[bot]` 推送的分支保护规则。
