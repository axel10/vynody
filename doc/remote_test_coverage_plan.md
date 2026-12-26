# 远程媒体库与远程目录测试补全计划

## 一、现状与痛点

现有远程模块已有约 56 个测试文件，对 Subsonic / Jellyfin / Emby 的 Mock 协议层及部分历史缺陷回归覆盖较扎实，但仍存在以下明显盲区：

1. **缺乏真实服务端契约测试**：所有测试均基于 Mock 或本地假服务，从未验证 `AGENTS.md` 中配置的 5 台真实测试服务器（Navidrome / Jellyfin / Emby / WebDAV / SMB），无法拦截真实响应字段差异、认证流程、Range 流读取与依赖包升级引起的回归。
2. **远程目录（WebDAV / SMB）与本地流式代理链路薄弱**：
   - `LocalStreamProxy` 未覆盖完整的 HTTP `HEAD` / `200` / `206`（含超过 2MB 分片流）/ `416` / `404` / `500` 响应链路。
   - `WebDavClient` 的 `/` 回退 `/dav` 逻辑、`testConnection`、`getFileContent` 缺少单元测试。
   - `RemoteDirectoryScanner` 缺少 SMB 扫描与取消路径（`cancelRoot` / `cancelServer`）覆盖。
3. **下载队列控制、服务器生命周期与上报胶水层缺口**：
   - `RemoteDownloadNotifier` 缺少 WebDAV / SMB 入队与下载、并发上限、取消、暂停/恢复、重试及清理逻辑的测试。
   - `RemoteServersNotifier` / `RemoteServerStorage` / `ActiveRemoteSessionNotifier` / `RemotePlaybackReporter` 缺少系统测试。
4. **核心远程 UI 缺少组件测试**：
   - `RemoteFolderBrowserPage`（名义上的 `webdav_browser_test.dart` 仅含模型单测）与 `AddEditRemoteServerDialog` 的表单校验、自动识别、连接测试、类型错配拦截及编辑回填缺少 Widget 测试。
5. **已发现的代码缺陷**：
   - `LocalStreamProxy` 单例长期持有独立的 `RemoteServerStorage` 实例，其 `_passwordCache` 在 `RemoteServersNotifier.updateServer` / `deleteServers` 修改或删除凭据后不会被清除，导致后续经由本地代理的 SMB 播放、标签读取与下载持续使用旧密码直至重启。

## 二、理想状态

构建三层防回归体系：

1. **开关控制的真实服务端契约测试**（默认 `flutter test` 跳过，显式传 `--dart-define=RUN_LIVE_REMOTE_TESTS=true` 触发）：严格只读、不污染测试服务器数据，覆盖 5 台真实服务器的连通性、读取、封面/歌词拉取与 Range 流读取（含 SMB 经 `LocalStreamProxy` 端到端校验）。
2. **高风险离线单元测试**：补齐 `LocalStreamProxy` HTTP 全分支（含密码更新后缓存失效回归）、服务器与会话生命周期、`RemotePlaybackReporter` 路由、`RemoteDownloadNotifier` 队列控制、`WebDavClient` 回退逻辑及 SMB 目录扫描/取消测试。
3. **核心 UI 组件测试**：覆盖 `RemoteFolderBrowserPage`（列表过滤、目录钻取与面包屑返回、`/dav` 探测、错误重试、SMB 共享入口）与 `AddEditRemoteServerDialog`（URL 自动识别、表单校验、默认命名、连接测试与自动回填、类型错配拦截、编辑模式）。

## 三、改动方法

### 1. 生产代码最小修复与测试注入点
- `lib/player/remote/remote_server_storage.dart`：新增 `invalidatePasswordCache([String? serverId])`。
- `lib/player/remote/proxy/local_stream_proxy.dart`：新增 `invalidateStorageCache([String? serverId])`；提供 `@visibleForTesting` 的 `debugStorageOverride`、`debugByteSourceOverride`、`resetDebugOverrides()` 以便离线覆盖完整 HTTP 响应路径。
- `lib/player/remote/remote_server_riverpod.dart`：在 `updateServer` 与 `deleteServers` 中同步清理 `LocalStreamProxy` 凭据缓存（删除时同步关闭 SMB 连接池）。
- `lib/player/remote/services/remote_playback_reporter.dart`：`reportFromRef` 支持可选 `clientFactory` 参数（默认 `RemoteMediaLibraryClient.create`）。
- `lib/pages/remote/remote_folder_browser_page.dart`：增加可选 `@visibleForTesting` 参数 `debugClient` 与 `disableBackgroundProbes`（默认 `false`），确保 Widget 测试确定且不触发本地 SQLite / 原生 TagLib FFI。

### 2. 新增 / 补充测试文件
- `test/player/remote/live_remote_servers_contract_test.dart`（5 台真实服务器契约测试，默认跳过）
- `test/player/remote/local_stream_proxy_http_test.dart`
- `test/player/remote/remote_server_lifecycle_test.dart`
- `test/player/remote/remote_download_queue_control_test.dart`
- `test/player/remote/webdav_and_smb_client_unit_test.dart`
- `test/player/remote/remote_directory_scanner_test.dart`（补充 SMB 与取消用例）
- `test/pages/remote/remote_folder_browser_page_test.dart`
- `test/dialogs/add_edit_remote_server_dialog_test.dart`

## 四、验收标准

1. `flutter analyze lib` 及所有新增/修改的测试文件分析零错误、零警告。
2. 离线测试套件通过，且 `live_remote_servers_contract_test.dart` 在未传开关时正常跳过。
3. 执行 `flutter test --dart-define=RUN_LIVE_REMOTE_TESTS=true test/player/remote/live_remote_servers_contract_test.dart`，5 台测试服务器全部通过（或暴露需跟进的真实协议缺陷）。
