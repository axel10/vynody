# 搜索功能高优修复计划

## 一、背景与现状问题

在对应用内搜索相关模块（本地媒体库全局搜索、本地目录搜索、远程媒体库搜索、远程目录搜索、数据库查询层）进行审计后，发现以下高优先级问题：

1. **远程目录深搜篡改全局会话路径**
   - `lib/pages/remote/remote_folder_search_page.dart` 在深搜遍历子目录时调用 `updateWebDavState(currentPath: dir, items: list)`。
   - `ActiveRemoteSessionNotifier.updateWebDavState` 会同步把 `state.initialPath` 覆写为传入的 `currentPath`，导致深搜结束后全局会话路径停留在最后一个被扫描的深层子目录。

2. **远程搜索与本地搜索缺少错误状态处理**
   - `lib/player/remote/clients/jellyfin_client.dart` 的 `search()` 对三个并行请求各自使用 `.catchError((_) => <String, dynamic>{})`，接口报错时直接返回空结果。
   - `lib/pages/remote/remote_library_page.dart` 的 `_onSearchChanged` 在 `catch (e)` 中静默吞掉异常，只复位 `_isSearching`，UI 误显示「无匹配结果」；同时回写 `updateNavidromeSearch` 时传入了未 `trim()` 的原始 `query`。
   - `lib/pages/library_search_page.dart` 的 `_runSearch` 缺少 `try/catch`，数据库查询异常时 `_isSearching` 会永久停留在 `true`。

3. **SQL `LIKE` 未转义通配符**
   - `lib/player/metadata/metadata_drift_database.dart` 的 `searchSongs` 与 `searchFolderPaths` 直接拼接 `'%$query%'`。
   - 搜索包含 `%`、`_`、`\` 的关键词时，SQLite 会把 `%` / `_` 当作通配符，返回大量无关结果（输入 `%` 会命中全库）。

4. **本地子目录搜索重复执行两次全表 `LIKE` 查询**
   - `lib/pages/folder_search_page.dart` 在子目录模式下同时调用了 `searchSongs(query, folderPath: targetFolder.path)` 和 `searchSongs(query)`（全量），再在内存里剔除当前目录歌曲，造成一次完全冗余的查询。

5. **`RemoteSearchBar` 搜索中隐藏了清除按钮**
   - `lib/pages/remote/widgets/remote_library_toolbar_widgets.dart` 在 `trailing != null` 时直接替换 `suffixIcon`，导致远程搜索请求进行时清除按钮消失，网络较慢时用户无法点击清除按钮取消搜索。

6. **本地媒体库搜索静默截断，数量文案不准确**
   - `lib/pages/library_search_page.dart` 对歌曲（60 条）和实体（20 条）做了 `.take(...)` 截断，但分组标题仍直接显示截断后的长度（如 `歌曲 (60)`），用户无法得知是否还有更多匹配结果。

## 二、理想状态

- **状态隔离**：远程目录深搜仅写入目录缓存，绝不修改全局会话的 `initialPath`。
- **错误可见且可恢复**：网络异常、服务错误或本地数据库异常不会伪装成「无匹配结果」；搜索页不会因异常永久停留在加载中；远程搜索失败时提供明确的错误提示与重试按钮。
- **查询准确**：`%`、`_`、`\` 在本地搜索中按字面量匹配；本地目录搜索不再发起冗余的重复查询。
- **交互连贯**：远程搜索加载中依然可以直接点击清除按钮取消/清空输入；本地搜索结果被截断时，分组标题清晰标明仍有更多结果（例如 `60+` / `20+`）。

## 三、改动方法

| 模块 | 文件 | 具体改动 |
|---|---|---|
| 远程会话状态 | `lib/player/remote/remote_server_riverpod.dart` | 新增 `cacheWebDavDirectory(String path, List<WebDavFile> items)`，仅更新 `webDavDirectoryCache`，不修改 `initialPath`。 |
| 远程目录深搜 | `lib/pages/remote/remote_folder_search_page.dart` | 将深搜时的 `updateWebDavState(...)` 替换为 `cacheWebDavDirectory(dir, list)`。 |
| Jellyfin 搜索客户端 | `lib/player/remote/clients/jellyfin_client.dart` | 记录各并行请求的错误；当所有请求均失败时抛出首个异常，不再全部吞掉返回空列表。 |
| 远程媒体库搜索 | `lib/pages/remote/remote_library_page.dart`、`lib/pages/remote/widgets/remote_library_search_tab.dart` | 增加 `_searchError` 状态与 `_retrySearch()`；回写会话缓存时使用 `trimmed`；在 `RemoteLibrarySearchView` 中增加错误提示与重试按钮。 |
| 远程搜索框 | `lib/pages/remote/widgets/remote_library_toolbar_widgets.dart` | 当 `trailing != null && hasText` 时同时渲染 `trailing`（加载指示器）和清除按钮。 |
| 本地数据库搜索 | `lib/player/metadata/metadata_drift_database.dart` | 新增 `_escapeLikePattern(String input)`，在 `searchSongs` 与 `searchFolderPaths` 的关键词 `LIKE` 条件中使用 `ESCAPE '\'`。 |
| 本地目录搜索 | `lib/pages/folder_search_page.dart` | 子目录模式改为单次 `searchSongs(query)`，在内存按 `ScannerPathUtils.pathContains(targetPath, s.path)` 拆分为当前目录与全局两组。 |
| 本地全局搜索 | `lib/pages/library_search_page.dart` | `_runSearch` 补齐 `try/catch` 与错误态；记录各类结果是否被截断并在分组标题显示 `N+`（如 `60+` / `20+`）。 |

## 四、验证方式

1. 补充/更新相关单元测试（覆盖 SQL `LIKE` 转义、`cacheWebDavDirectory` 不修改 `initialPath`、子目录单次查询、截断标题等）。
2. 执行 `flutter analyze lib`。
3. 执行相关搜索测试集合：
   - `test/pages/library_search_page_test.dart`
   - `test/pages/folder_search_page_test.dart`
   - `test/pages/remote/remote_library_search_tab_test.dart`
   - `test/pages/remote_folder_search_page_test.dart`
