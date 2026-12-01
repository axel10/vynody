# Jellyfin 曲库加载与分页问题整改计划

## 一、现状是什么

目前客户端通过 [JellyfinClient](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/player/remote/clients/jellyfin_client.dart) 接入 Jellyfin 服务，并通过 [RemoteLibraryPage](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/remote_library_page.dart) 与 Subsonic / Navidrome 共用同一套远程媒体库 UI 与会话缓存。

对照 Jellyfin 服务端源码（[ItemsController.cs](file:///D:/project/jellyfin/Jellyfin.Api/Controllers/ItemsController.cs#L381-L391)、[Folder.cs](file:///D:/project/jellyfin/MediaBrowser.Controller/Entities/Folder.cs#L919-L943)），`/Users/{userId}/Items` 在无 `SearchTerm` 时完全支持 `StartIndex` 与 `Limit` 分页，不存在 500 条硬上限。当前客户端侧的具体实现如下：

1. **歌曲列表（Songs Tab）**：
   - `_loadSongs`（[remote_library_page.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/remote_library_page.dart#L1419-L1450)）固定按 `pageSize = 500` 分页，首屏只拉取 `offset = 0, count = 500`。
   - 只有进入「歌曲」Tab 并手动滚动到距离底部 300px 以内，或点击底部的「加载更多」按钮时，才会触发 `_loadSongs(loadMore: true)`（[remote_library_songs_tab.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/widgets/remote_library_songs_tab.dart#L386-L395)）。
   - 概览页的「歌曲」数量与歌曲 Tab 顶部统计均直接展示已加载列表长度 `_songs.length`（[remote_library_page.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/remote_library_page.dart#L1932)、[remote_library_songs_tab.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/widgets/remote_library_songs_tab.dart#L315-L316)），未读取服务端返回的 `TotalRecordCount`。
   - 歌曲 Tab 内的搜索框与「只看收藏」筛选只在内存中的 `_songs` 上执行（[remote_library_page.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/remote_library_page.dart#L555-L560)）。
   - 本地数据库缓存（`MetadataDatabase`）仅在 `!loadMore` 时写入，因此本地只缓存前 500 首（[remote_library_page.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/remote_library_page.dart#L1456-L1462)）。
2. **「播放全部」回调缺陷**：
   - 点击「播放全部」会调用 [playAllRemoteSongs](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/utils/remote_library_playback.dart#L202-L275) 逐批拉取剩余曲目，每批回调 [_appendSongs](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/remote_library_page.dart#L2142-L2149)，而 `_appendSongs` 在首轮回调时即无条件将 `_hasMoreSongs = false`。
3. **专辑列表（Albums Tab）**：
   - `_loadAlbums` 与 `_revalidateAlbums`（[remote_library_page.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/remote_library_page.dart#L975)、[L1074](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/remote_library_page.dart#L1074)）固定调用 `getAlbumList(type: _albumSortType, size: 500)`，无分页逻辑。
4. **艺术家详情页（Artist Detail）**：
   - [JellyfinClient.getArtist](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/player/remote/clients/jellyfin_client.dart#L709) 硬编码 `'Limit': 200`，单艺术家曲目超过 200 首时会被截断。

---

## 二、痛点是什么

1. **强误导性（用户以为“只加载了前 500 首歌”）**：
   - 连接后概览页与歌曲页直接显示“500 首”，不反映服务端真实总曲目数；用户不手动翻到底部就不会触发后续加载。
2. **页内搜索 / 排序 / 筛选不完整**：
   - 未滑到底部加载全库前，歌曲 Tab 内的搜索、按歌手/专辑排序和“只看收藏”只能覆盖前 500 首，导致后半部分曲库“搜不到、看不到”。
3. **冷启动回退与状态损坏**：
   - 每次重启 App 从缓存恢复又回到 500 首；若在「播放全部」加载浮层中途取消，`_hasMoreSongs` 已被置为 `false`，后续连触底加载更多也会失效。
4. **专辑与艺术家存在真实硬截断**：
   - 曲库超过 500 张专辑时，专辑 Tab 永远无法看到第 501 张及以后的专辑。
   - 单个艺术家曲目超过 200 首时，艺术家详情页会丢失超出部分。

---

## 三、理想状态是什么

1. **真实总数可见**：概览页与歌曲/专辑页优先展示服务端真实总数（或明确区分“已加载 / 服务端总数”），不再用首页分片长度冒充全库总数。
2. **全库可用且首屏流畅**：
   - 首屏迅速渲染第一批数据，随后在不阻塞 UI 的前提下完成剩余分片加载（或提供清晰的后台同步进度与完整分页），使页内搜索、排序与过滤覆盖完整曲库。
   - 本地缓存与会话状态能正确记录分页进度与全量/已加载列表，避免每次重启退回 500 首。
3. **无硬性截断与状态破坏**：
   - 专辑 Tab 支持完整分页加载，突破 500 张限制。
   - 艺术家详情页突破 200 首硬限制（分页拉取或按需续拉）。
   - 「播放全部」中途取消不再破坏 `_hasMoreSongs` 状态。

---

## 四、改动方法是什么

### 阶段 1：接口层补齐真实总数与分页能力（`JellyfinClient` & `RemoteMediaLibraryClient`）
- **改动文件**：
  - [jellyfin_client.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/player/remote/clients/jellyfin_client.dart)
  - [remote_media_library_client.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/player/remote/clients/remote_media_library_client.dart)
- **具体做法**：
  1. 新增或扩展获取曲库统计/分页结果的方法，在解析 `/Users/{userId}/Items` 响应时保留并透传 `TotalRecordCount`（例如新增 `getLibraryStats()` 或返回带 `totalCount` 的分页结果结构，兼顾 Subsonic 兼容）。
  2. 解除 `JellyfinClient.getArtist` 中 `'Limit': 200` 的硬截断，改为安全分页循环拉取（参照 [remote_genre_detail_page.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/remote_genre_detail_page.dart#L224-L253) 的分页去重与终止条件，设置合理页大小与最大页数保护）。

### 阶段 2：修复歌曲列表状态与后台续拉 / 缓存机制（`RemoteLibraryPage`）
- **改动文件**：
  - [remote_library_page.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/remote_library_page.dart)
  - [remote_library_songs_tab.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/widgets/remote_library_songs_tab.dart)
  - [remote_library_dashboard_view.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/remote_library_dashboard_view.dart)
- **具体做法**：
  1. **修正 `_appendSongs` Bug**：将 `onBatchLoaded` 改为仅追加已加载曲目并更新 `_songOffset`，不再无条件将 `_hasMoreSongs` 设为 `false`；仅在 `playAllRemoteSongs` 确认已拉取至末页（`rawSongs.length < pageSize` 或返回空）或由调用方明确传入 `hasMore` 时更新 `_hasMoreSongs`。
  2. **接入真实总数展示**：在页面状态中维护服务端真实曲目总数（`_serverTotalSongCount`）与专辑总数（`_serverTotalAlbumCount`），概览页与歌曲页统计优先展示真实总数（同步中可显示已加载/总数或加载指示）。
  3. **首屏秒开 + 后台自动续拉全库（推荐，或可配置上限）**：
     - 首屏仍拉取第 1 页（500 首）保证快速可交互；若 `hasMore == true`，在后台低优先级逐页静默续拉剩余曲目（带页面销毁/切换服务器时的取消令牌，避免并发冲突与内存泄漏）。
     - 在合理的曲库规模内（或分批合并后）更新会话缓存与 `MetadataDatabase` 缓存，避免冷启动总是退回 500 首。

### 阶段 3：为专辑 Tab 补齐分页加载
- **改动文件**：
  - [remote_library_page.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/remote/remote_library_page.dart)
  - `lib/pages/remote/widgets/remote_library_albums_tab.dart`
- **具体做法**：
  1. 在 `RemoteLibraryPage` 中为专辑增加 `_albumOffset`、`_hasMoreAlbums`、`_isLoadingMoreAlbums` 状态与 `_loadAlbums(loadMore: true)` 分页路径（与歌曲 Tab 对齐，或同样在首屏后后台自动续拉）。
  2. 在专辑 Tab 视图接入触底加载与底部「加载更多」按钮，彻底解除 500 张专辑上限。

### 阶段 4：单元测试与静态分析验证
- **测试覆盖**：
  1. 为 `JellyfinClient` 补充单元测试：验证 `getSongs` 分页参数（`StartIndex` / `Limit`）、`TotalRecordCount` 解析，以及 `getArtist` 超过 200 首歌曲时的多页合并与去重逻辑。
  2. 为 `playAllRemoteSongs` / 分页状态流转补充测试：验证中途取消不会错误清除 `hasMore` 状态。
- **验证命令**：
  - `flutter analyze lib`
  - `flutter test`（针对新增及远程库相关测试）
