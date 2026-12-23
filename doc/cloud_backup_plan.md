# 云端备份功能方案（设置项 / 歌词 / 歌单）

> 状态：方案评估，待确认后实施
> 目标版本：待定
> 涉及平台：Windows / macOS / Linux / Android / iOS

## 1. 现状与痛点

### 1.1 待备份数据的分布

| 数据 | 存储位置 | 现状 |
| --- | --- | --- |
| 设置项 | `SharedPreferences`（`SettingsService` 约数百个键），另有 `AppSecureStorage` 写入的 `app_sec:*`（AI API Key、服务器口令等） | 无导出能力；键值在 `SettingsService` 构造时读入 `SettingProperty` 缓存 |
| 歌词 | SQLite（Drift）：`lyrics_cache`、`lyrics_translation_cache`、`lyrics_history`；逐曲选中的歌词源/译文语言另存于 `SharedPreferences` | 已有 JSON 导出/导入（`LyricsImportExportService`，含冲突检测与逐条处理），仅限本地文件 |
| 歌单 | 应用支持目录 `playlists.json`（含歌曲路径快照）；收藏夹是 id 为 `favorites` 的歌单 | 仅支持单条歌单导出为 M3U，没有恢复为歌单列表的能力 |
| 其他关联数据 | `song_ratings`、`song_play_histories` 等表 | 本次不纳入，可留作后续扩展 |

### 1.2 已有可复用能力

- 远端存储：`dart_webdav`（`uploadBytes` / `createDirectory` / `getText` / `delete`）与 `dart_smb2`（`writeFile` / `readFile` / `mkdir`）均已在用，`RemoteServerStorage` 已有服务器配置与口令托管。
- 跨设备歌曲匹配：`RemoteSongMatcher` 已用于局域网同步，支持按元数据匹配本地条目，并区分 `matched` / `missing` / `ambiguous`。
- 歌词冲突处理：`LyricsImportExportService.scanBackup` 已能返回冲突列表，设置页已有冲突处理对话框。
- 系统浏览器与回环服务器：`url_launcher`、`HttpServer` 已在项目中使用。

### 1.3 核心痛点

1. 换机或重装后，界面偏好、歌词 AI 配置、音效设置等无法迁移。
2. 歌词已有文件导出，但需要用户手动搬运，且未覆盖时间线历史版本。
3. 歌单保存的是本机绝对路径，跨平台/跨设备直接还原基本失效；局域网同步又要求同网段。
4. 设置项与凭据混在同一存储中，直接整体导出会把 API Key、服务器口令、设备路径、窗口状态等一并带走，既有隐私风险也会污染目标设备配置。

## 2. 目标与范围

### 2.1 产品形态

- 设置页新增「云端备份」分组：
  - 备份目标管理：WebDAV、SMB（复用已有媒体源配置）以及 Google Drive、百度网盘（OAuth 账号绑定）。
  - 备份范围勾选：设置项 / 歌词 / 歌单。
  - 操作：立即备份、从云端恢复（先预览再应用）、查看最近备份记录。
  - 保留策略：保留最近 N 份（默认 5 份），备份前可手动选择目标。
- 首版仅做手动备份与恢复，自动定时备份留待后续。

### 2.2 统一备份包格式

单文件 JSON（体积较大时 gzip），`schemaVersion: 1`：

```json
{
  "schemaVersion": 1,
  "manifest": {
    "createdAt": "...",
    "appVersion": "3.11.7+1",
    "platform": "windows",
    "deviceId": "...",
    "deviceName": "...",
    "counts": { "settings": 0, "lyrics": 0, "translations": 0, "playlists": 0 }
  },
  "settings": { "values": { }, "omittedKeys": ["..."] },
  "lyrics": { "lyricsCaches": [], "lyricsTranslationCaches": [], "histories": [] },
  "playlists": { "playlists": [] }
}
```

- `settings`：只包含可携带的设置键；`omittedKeys` 仅记录键名、不记录值，便于排查。
- `lyrics`：前两段沿用现有导出结构，便于复用扫描/冲突逻辑；`histories` 为可选扩展。
- `playlists`：规范化导出，每首歌记录 `title` / `artist` / `album` / `durationMillis` 等可匹配字段，以及原 `path` 作为提示，不保存缩略图路径与主题色 blob。

### 2.3 各类数据的边界

**设置项**

- 纳入：界面与主题、语言、播放与音效、歌词与 AI 模型配置、代理行为（不含口令）、快捷键、标签与转码偏好、歌词时间线历史数量等。
- 排除：
  - 凭据类：`app_sec:*`、各 AI API Key、Last.fm、AcoustID Key、远程服务器列表与口令、代理凭据。
  - 设备相关：扫描根目录 `root_paths`、窗口几何/托盘/置顶状态、音频输出设备 ID、沙箱 UUID、下载目录、引导已完成标记、当前播放会话与当前歌单、缩放/滚动位置等。
- 导入策略：按勾选范围写入对应键，不触碰排除键；随后提示重启应用（原因见 3.5）。

**歌词**

- 导出 `lyrics_cache` 与 `lyrics_translation_cache`，结构兼容现有文件格式。
- 逐曲的歌词源选择（`selected_lyric_source_*` 等 prefs 键）归属哪一段需要确认：建议归入歌词段，随歌词一起迁移，不进入设置段。
- `lyrics_history`（时间线回滚版本）是否纳入待确认；纳入时导入逻辑需要单独补充（现有导入器不处理该表）。

**歌单**

- 导出全部歌单（含 `favorites`）：`id` / `name` / `createdAt` / `updatedAt` / 歌曲列表（描述性元数据 + 原路径提示）。
- 恢复时用 `RemoteSongMatcher` 匹配本地曲库：
  - 唯一命中：写入本地路径。
  - 未命中：计入 `missing`，不写入占位条目。
  - 多候选：取最优候选并计入 `ambiguous`，结果页给出明细样本（沿用局域网同步的提示口径）。
- 同名歌单处理由用户选择：覆盖 / 合并去重 / 另存为副本。

## 3. 远端存储适配

| 目标 | 实现方式 | 复用与前置条件 | 主要风险 | 建议阶段 |
| --- | --- | --- | --- | --- |
| WebDAV | `dart_webdav` 上传/下载/建目录 | 复用现有 `WebDavClient` 与 `RemoteServer` 配置；支持自定义路径、忽略 SSL | 个别服务商对 PUT/目录有差异，需要兼容已有 `customPath` 探测逻辑 | 第一阶段 |
| SMB | `dart_smb2` `writeFile` / `readFile` / `mkdir` | 复用现有 `SmbClient` 及连接池；要求共享目录可写 | 仅限局域网/VPN；移动端网络切换时需处理超时与重连 | 第一阶段 |
| Google Drive | OAuth 2.0 授权码 + PKCE，REST 直连 Drive v3（`dio`），不引入 `google_sign_in` | 需项目注册 Google Cloud 项目及各平台 OAuth 客户端；使用 `drive.file` 范围，在用户网盘创建可见的 `Vynody Backups` 文件夹；`refresh_token` 存 `AppSecureStorage` | 桌面端走 `127.0.0.1` 回环回调 + 系统浏览器；移动端需自定义 scheme；需配置同意屏幕，正式对外可能涉及应用验证；各平台客户端标识需分别登记 | 第二阶段 |
| 百度网盘 | 开放平台 OAuth 2.0 + 网盘 API | 需注册开放平台应用（实名认证、逐项申请上传/管理等权限、应用上线审核）；上传流程为 `precreate` → `superfile2` 分片 → `create`，文件只能写入 `/apps/<应用名>/`；access token 30 天、refresh token 轮换需持久化 | 审核周期与权限门槛最高；未上线应用仅创建者测试账号可用；回调地址需与开放平台登记一致，若无法登记本地回调则采用 `oob` 手动粘贴授权码兜底；需处理频次限制与退避重试 | 第三阶段或按需 |
| 备选路径 | 通过 Alist/OpenList 等将百度网盘、Google Drive 挂载为 WebDAV | 无需新增适配，直接使用第一阶段的 WebDAV 能力 | 依赖用户自行部署；作为不注册开放平台时的现实替代 | 可与第一阶段并行说明 |

说明：

- 应用注册入口：
  - Google Drive：Google Cloud Console `https://console.cloud.google.com/` → 创建项目 → `APIs & Services / Library` 启用 `Google Drive API` → 配置 `OAuth consent screen` → `Credentials` 创建 `OAuth client ID`（桌面端选 `Desktop app`；Android / iOS 各自另建客户端并填写包名 + 签名指纹 / Bundle ID）。
  - 百度网盘：百度网盘开放平台 `https://pan.baidu.com/union/`（点「申请接入」）→ 完成个人/企业实名认证 → 控制台 `https://pan.baidu.com/union/console` 创建「软件」类应用 → 在应用详情「安全设置」登记回调地址 → 凭证页获取 AppKey / SecretKey。个人认证可创建 1 个应用；应用用途分「个人使用」（免审核、限 10 个用户）与「公开发布」（需上线审核）。
- Google Drive 与百度网盘的 OAuth 客户端凭据由谁提供需要确认：项目统一注册并内置，或允许用户在设置中填写自己的 AppKey/SecretKey（自带凭据）。后者可绕开上线审核，但配置成本转嫁给用户。
- 不引入 `google_sign_in` 等原生插件，统一用 `dio` + `url_launcher` + `HttpServer` 实现，减少桌面端插件支持不完整带来的风险。
- 同一远端目录下按设备分文件：`vynody/backups/<deviceId>/latest.json` 加时间戳历史文件，避免多设备互相覆盖；`deviceId` 首次生成后持久化。

## 4. 改动方法

### 4.1 新增模块 `lib/player/backup/`

- `backup_models.dart`：备份包、manifest、各段 payload 的序列化与版本迁移入口。
- `backup_settings_policy.dart`：设置键的纳入/排除分类清单（集中维护），以及导出前过滤、导入后写入。
- `backup_export_service.dart`：分别从设置、歌词仓库、歌单服务收集数据并组装备份包。
- `backup_import_service.dart`：解析备份包，生成预览摘要；按范围应用设置、歌词、歌单，返回统计与冲突结果。
- `backup_target.dart`：抽象接口 `BackupTarget`（`test` / `upload` / `download` / `list` / `delete`），统一远端路径与错误类型。
- `targets/webdav_backup_target.dart`、`smb_backup_target.dart`、`gdrive_backup_target.dart`、`baidu_backup_target.dart`。
- `oauth/`：OAuth 授权会话抽象；桌面回环回调、移动端自定义 scheme、手动输码三种回调方式；令牌存储使用 `AppSecureStorage` 新前缀。
- `backup_service.dart`：编排打包、上传、保留策略、下载与恢复预览。

### 4.2 设置存储与 UI

- 备份目标配置（类型、关联的服务器 ID 或 OAuth 账号、远端目录、保留份数、勾选范围）存于 `SharedPreferences`；令牌与密钥走 `AppSecureStorage`。
- `SettingsSection` 新增 `backup`（建议归入 `tools` 分组），并补齐枚举各 switch 分支（编译期强制）。
- 新增 `lib/pages/settings/sections/backup_section.dart`、目标配置对话框、恢复预览与冲突处理对话框；同步 `settings_search_registry.dart` 与各语言 arb（至少 zh / en，其余语言按现有流程补齐）。
- 凭据、远程服务器配置不进入备份范围；备份目标自身配置属于设备本地状态，跨设备需重新连接。

### 4.3 恢复语义

- 歌词：复用 `scanBackup` 的冲突判定（按 `updatedAtMillis` 与内容差异），冲突项由用户选择保留本地 / 采用云端。
- 歌单：匹配结果先预览后写入；同名冲突按用户选择处理。
- 设置：写入后不尝试热重载，明确提示「部分设置需重启应用后生效」；若后续需要免重启，可为 `SettingsService` 增加集中重建入口，但涉及面较大，不纳入首版。

### 4.4 测试

- 备份包序列化/反序列化往返、版本号校验、损坏文件处理。
- 设置键分类：断言敏感键、设备键不在导出结果中（钉住策略，新增设置键时若误入会有测试暴露）。
- 歌单还原：命中/未命中/多候选、同名合并/覆盖/副本。
- 歌词导入冲突分支（已有逻辑的接入测试）。
- `BackupTarget` 路径拼接与保留策略；WebDAV/SMB 目标用 mock `Dio` / 连接池替身验证上传下载流程；OAuth 回调解析与 state 校验。

## 5. 风险与待确认事项

1. **备份范围是否包含凭据**：默认不备份 API Key、服务器口令等；如确需包含，需额外的口令加密方案，不建议首版做。
2. **Google Drive / 百度网盘的 OAuth 凭据来源**：项目统一注册（需要开发者账号与审核）还是用户自带 AppKey。
3. **百度网盘是否进入首版**：开放平台权限审核与上线流程较长，若首版依赖它会阻塞发布；可先以 WebDAV 挂载方案作为替代。
4. **歌词时间线历史版本与逐曲歌词源选择**是否纳入备份。
5. **多设备写入同一远端时的策略**：按设备分目录（推荐），还是共用 `latest` 覆盖。
6. **设置恢复需重启**是否可接受，或需要另行实现免重启重载。
7. **是否需要自动备份**（如退出时或数据变更后延迟上传），以及是否与 Pro 权益相关。

## 6. 分阶段计划

- **第一阶段**：备份包格式、三类数据导出/导入、设置页备份分组、WebDAV 与 SMB 目标、保留策略、单元测试。
- **第二阶段**：Google Drive OAuth 与上传下载。
- **第三阶段**：百度网盘 OAuth 与上传三步流程（视开放平台审核情况与第 5 节决策调整）。
- **后续可选**：自动备份、端到端加密、评分/播放统计纳入范围、备份包体积优化。

## 7. 实现进度（2026-12-23）

- 实际文件与第 4 节草案命名略有差异：核心落在 `lib/player/backup/`（`backup_models.dart`、`backup_settings_policy.dart`、`backup_data_service.dart`、`backup_coordinator.dart`、`backup_target.dart`、`backup_target_factory.dart`），目标实现在 `targets/`，OAuth 在 `oauth/`；页面为 `lib/pages/settings/sections/backup_section.dart`。
- 四个目标均已接入：WebDAV / SMB（口令）、Google Drive（桌面回环 OAuth + PKCE，`drive.file` 范围）、百度网盘（桌面回环 OAuth，固定回调端口 51800，`/apps/<应用名>/` 目录，三步分片上传）。
- OAuth 应用凭据均不入库，通过 `--dart-define-from-file=.env` 注入，变量清单见 `.env.example`。
- 其余语言（de/es/fr/ja/ko/tr）新增文案暂未翻译，交由后续统一补齐。
