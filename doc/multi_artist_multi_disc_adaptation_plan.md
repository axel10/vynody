# 多艺术家与多碟专辑适配问题梳理及改造方案

> 适用范围：Vynody 本地曲库、WebDAV / SMB 远程扫描、Navidrome（Subsonic / OpenSubsonic）与 Jellyfin / Emby 远程媒体库
> 关联提交：`42b4c316`、`dbc23a8d`、`f89d7c35`
> 编写日期：2026-12-21

## 1. 现状结论

- **多碟**：模型、标签解析、路径兜底、本地专辑列表排序、本地专辑详情页 Disc 分组已经起步，但主扫描链路与远程映射存在断点，导致碟号字段在多数真实路径下写不进去或读不出来；艺术家 / 流派 / 年份等复用 `AlbumSection` 的页面仍未适配多碟。
- **多艺术家**：数据模型仍是 `artist` + `albumArtist` 两个字符串，没有艺术家列表；艺术家页只看 `song.artist` 且只按 `;` 拆分，专辑聚合对 `albumArtist` 写法不一致很敏感；远程侧只消费旧的单字符串字段，OpenSubsonic 的 `artists[]` / `displayArtist` 等结构化信息基本未使用。

## 2. 发现的问题

### 2.1 多碟：数据链路断点

| 编号 | 严重度 | 问题 | 位置 | 影响 |
| --- | --- | --- | --- | --- |
| D1 | P0 | 本地批量扫描结果写入 `SongMetadata` 时未带 `discNumber` / `discTotal` | `lib/player/scanner/scanner_scan_pipeline.dart:261-304` | 主扫描流程下标签碟号丢失，只能靠路径兜底；同目录仅靠 `TPOS` / `DISCNUMBER` 区分的多碟专辑不会分组 |
| D2 | P0 | WebDAV 首次扫描新建 `SongMetadata` 的分支漏写 `discNumber` / `discTotal` | `lib/player/remote/services/webdav_metadata_helper.dart:283-307` | 首次扫描碟号为空，只有第二次扫描走到 `existing != null` 分支后才会补上 |
| D3 | P0 | Subsonic / Jellyfin 曲目构造 `MusicFile` 时未映射碟号 | `lib/player/remote/proxy/remote_media_resolver.dart:404`、`:479` | 远程专辑详情拿不到碟号；其中 Jellyfin 客户端已在 `jellyfin_client.dart:487` 归一化出 `discNumber`，但未被消费 |
| D4 | P0 | WebDAV 通用 `buildMusicFile` 未带 `albumArtist`、`discNumber`、`discTotal` | `lib/player/remote/proxy/remote_media_resolver.dart:536-558` | 远程文件夹浏览、下载复用该构造器时再次丢失这些字段 |
| D4b | P0 | `buildMusicFileFromSmb` 是独立实现，并未复用 `buildMusicFile`，同时缺失 `albumArtist`、`discNumber`、`discTotal`、`year`、`genres` | `lib/player/remote/proxy/remote_media_resolver.dart:568-588` | SMB 下载等路径（`remote_download_service.dart:670`）拿到的 `MusicFile` 字段比 WebDAV 更残缺；仅修 `buildMusicFile` 覆盖不到它 |
| D5 | P1 | SMB 元数据助手未解析 `albumArtist`、`year`、`discNumber`、`discTotal` 等基础字段 | `lib/player/remote/services/smb_metadata_helper.dart`（`SongMetadata` 构造处） | SMB 扫描入库的曲目在专辑聚合、多碟、多艺术家中都缺少依据 |
| D6 | P1 | 艺术家分组构造 `MusicFile` 时未带 `discNumber` / `discTotal`（同时缺 `year` / `genres`） | `lib/player/library/artist_library.dart:215-234` | 艺术家详情页拿不到碟号，即使后续排序修好也无法生效 |

### 2.2 多碟：排序、分组与展示

| 编号 | 严重度 | 问题 | 位置 | 影响 |
| --- | --- | --- | --- | --- |
| D7 | P1 | `AlbumSection` 曲目排序只按 `trackNumber`，忽略碟号 | `lib/widgets/album_sections.dart:260-272` | 艺术家详情、流派 / 年份详情、远程艺术家 / 流派详情中，多碟专辑按轨号交错（Disc1-01、Disc2-01、Disc1-02…） |
| D8 | P1 | 只有本地专辑详情页做 Disc 分组，其他使用 `AlbumSectionSliver` 的页面无碟分组 | `lib/widgets/album_sections.dart:329`、`lib/pages/artist_detail_page.dart:724`、`lib/pages/remote/remote_artist_detail_page.dart:1149`、`lib/pages/remote/remote_genre_detail_page.dart:637` | 多碟专辑在多数列表页只能看到一条平铺曲目流 |
| D9 | P1 | 远程专辑详情页无 Disc 分组，直接平铺服务端曲目 | `lib/pages/remote/remote_album_detail_page.dart:527-536` | 远程多碟专辑缺少分碟标题，且轨道顺序完全依赖服务端返回顺序 |
| D10 | P1 | 专辑详情 Disc 分组只合并“相邻且碟号相同”的曲目；修复时若只在渲染层按碟号重排/聚合，又会让展示顺序与播放顺序脱节 | `lib/pages/album_detail_page.dart:428-443`（另有 `:323-359` 的 `index`/`allSongs` 使用） | 上游顺序未按碟排好（例如从艺术家页兜底构造专辑）时会出现重复小标题；若仅按碟号建映射后升序渲染，界面顺序会与 `playPlaylist`/上一首下一首/多选区间的 `songs` 顺序不一致 |
| D11 | P1 | 专辑详情曲目序号用全专辑下标 `index + 1` | `lib/pages/album_detail_page.dart:1101` | 第二碟第一首显示为 `13`，而不是每碟 `01` 或标签 `trackNumber`；与 `AlbumSongTile` 的 `song.trackNumber ?? trackIndex` 口径不一致 |
| D12 | P2 | Disc 小标题写死英文 `'Disc $discNumber'`，未走本地化，也未使用 `discTotal` | `lib/pages/album_detail_page.dart:1271-1273` | 非英文界面仍是英文；无法显示 `Disc 2/2` |
| D13 | P2 | 专辑详情曲目行的艺术家回退未考虑 `albumArtist` | `lib/pages/album_detail_page.dart:1195-1201` | 只有专辑艺术家、没有曲目艺术家的曲目会显示为“未知艺术家”，与 `AlbumSongTile` 行为不一致 |

### 2.3 多艺术家：建模、聚合与远程映射

| 编号 | 严重度 | 问题 | 位置 | 影响 |
| --- | --- | --- | --- | --- |
| A1 | P0/P2 | 多值艺术家标签被 TagLib 拼成单字符串，而应用只按 `;` 拆分 | `lib/player/library/artist_library.dart:285-294`；TagLib `tag.cpp:193-196` 用 `" / "` 连接，MP4 `mp4tag.cpp:352` 用 `", "` 连接 | 标准多值 `ARTIST` 在艺术家页显示为 `A / B` 或 `A, B` 单个条目 |
| A2 | P1 | 艺术家页只看 `song.artist`，完全不看 `albumArtist` | `lib/player/library/artist_library.dart:82` | 只有专辑艺术家没有曲目艺术家的曲目不会进入艺术家页；`Various Artists` 合辑不会形成对应艺术家；只以专辑艺术家署名的合作专辑归不到艺术家名下 |
| A3 | P1 | 专辑聚合适配多艺术家能力弱，且目录级专辑艺术家兜底存在“后者覆盖前者” | `lib/player/library/album_library.dart:67-110`，尤其 `:78` | 同一专辑各曲 `albumArtist` 写法不同会被拆成多张卡片；无 `albumArtist` 且各碟分目录、曲目艺术家不同时，每个目录各算一个“多数艺术家”，同一专辑会裂成两张；`folderAlbumToArtist[folderAlbumKey] = declaredAlbumArtist` 在遍历到多个不同 `albumArtist` 时由遍历顺序决定结果，不稳定 |
| A4 | P2 | 合辑无 `albumArtist` 时，专辑艺术家退化为“该目录出现次数最多的曲目艺术家” | `lib/player/library/album_library.dart:100-104` | 合辑显示成某位曲目艺术家，而不是各种艺术家 / `Various Artists` |
| A5 | P1 | 远程曲目只消费旧 `artist` 单字符串，忽略结构化多艺术家字段 | `lib/player/remote/proxy/remote_media_resolver.dart:404-445`、`lib/player/remote/clients/jellyfin_client.dart:421-424` | OpenSubsonic 的 `artists[]`、`displayArtist` 未使用；Jellyfin 的 `Artists` 直接 `", "` 拼成单串 |
| A6 | P1 | 远程专辑列表 / 详情页头只读取 `album['artist']` | `lib/pages/remote/remote_album_detail_page.dart:338-340` | 忽略 OpenSubsonic `displayArtist` / `albumArtists`，多艺术家专辑只能显示旧字段的合并字符串 |
| A7 | 已修复 | 远程曲目右键“查看艺术家”原先把整串 `song.artist` 当 `artistName` 且 `artistId` 为空 | 已在提交 `7a27f078` 修复（补 `artistId` 映射，id 缺失时按名称精确匹配 / 回退） | 本轮不再处理；后续使用 `displayArtist` 时注意多歌手下 `artistId` 仍只对应主歌手 |
| A8 | P2 | 多个页面直接展示未拆分的 `artist` 拼接串（专辑卡片、专辑详情页头、曲目行等） | 多处 | 多艺术家没有分角色 / 可点击的展示形式 |

## 3. 修改目标

### 3.1 总目标

1. **碟号数据全链路可落库、可读取**：本地批量扫描、单文件扫描、WebDAV / SMB 扫描、Subsonic / Jellyfin 远程曲目都能稳定得到 `discNumber`，能拿到时一并得到 `discTotal`。
2. **排序口径统一**：所有专辑曲目列表统一按“碟号 → 轨号 → 标题 → 路径”排序，缺失标签时从路径兜底。
3. **多碟展示一致**：本地专辑详情页、远程专辑详情页以及 `AlbumSection` 复用的详情页都能按碟分组，标题本地化并尽可能显示总碟数；曲目序号按碟内序号或标签轨号显示。
4. **多艺术家口径统一**：只按 `;` 与 `feat.` 拆分；专辑署名按确认规则（有 `ALBUMARTIST` 用之，否则去重曲目艺术家 ≤3 用 `; ` 拼接、>3 用 `Various Artists`）；修正专辑聚合，保证同一张专辑不因多艺术家写法被拆裂；本轮不引入结构化多艺术家模型。

### 3.2 分阶段验收目标

- **P0（数据链路修复）**：`scanner_scan_pipeline`、WebDAV 新建分支、Subsonic / Jellyfin / WebDAV / SMB 的 `MusicFile` 构造全部补齐目标字段；新增单元测试固定行为。
- **P1（多碟体验闭环）**：共享曲目排序器；`AlbumSectionSliver` 与远程专辑详情支持 Disc 分组；Disc 标题本地化并使用 `discTotal`；专辑详情曲目序号不再跨碟连续；`_buildDiscSections` 不再依赖相邻性。
- **P2（多艺术家修正）**：统一多艺术家拆分函数（`;`、`feat.`）并覆盖本地与专辑聚合场景；专辑署名按确认规则（`ALBUMARTIST` 优先，否则 ≤3 拼接、>3 用 `Various Artists`）；艺术家页纳入 `albumArtist`；远程 `displayArtist` 作为可选优化；本轮不引入结构化 `artists` 模型。

## 4. 修改方法

### 4.1 P0：补齐碟号与基础字段链路

1. **本地批量扫描写入碟号**
   - 文件：`lib/player/scanner/scanner_scan_pipeline.dart`
   - 改动：在 `base.copyWith(...)` 中加入：
     - `discNumber: scanned.discNumber ?? (hasError ? existing?.discNumber : null) ?? base.discNumber`
     - `discTotal: scanned.discTotal ?? (hasError ? existing?.discTotal : null) ?? base.discTotal`
   - 说明：与 `trackNumber` 的错误保留策略保持一致；旧数据无需改表结构，重新扫描即可回填。

2. **WebDAV 首次扫描补碟号**
   - 文件：`lib/player/remote/services/webdav_metadata_helper.dart:283-307`
   - 改动：新建 `SongMetadata(...)` 时补 `discNumber: resolvedDiscNumber`、`discTotal: resolvedDiscTotal`。
   - 同时检查新建分支是否还有其它已解析但漏传字段。

3. **远程曲目构造器映射碟号与多艺术家显示字段**
   - 文件：`lib/player/remote/proxy/remote_media_resolver.dart`
   - `buildMusicFileFromSubsonic`（`:404`）：
     - 映射 `discNumber: trackJson['discNumber'] as int?`；
     - `artist` 优先取 OpenSubsonic `displayArtist`（非空时），回退 `artist`；
     - 若接口提供 `discTotal` / `totalDiscs` 则映射，否则留空，由专辑详情页按曲目去重推导。
   - `buildMusicFileFromJellyfin`（`:479`）：
     - 映射 `discNumber: trackJson['discNumber'] as int?`（`normalizeSongItem` 已提供）；
     - 可在 `normalizeSongItem` 中补充 `discTotal`（若 Jellyfin 数据源有对应字段），否则留空。
   - **WebDAV / SMB 通用构造器** `buildMusicFile`（`:536-558`，`buildMusicFileFromWebDav` 在 `:561-565` 委托给它）：补 `albumArtist: metadata?.albumArtist`、`discNumber: metadata?.discNumber`、`discTotal: metadata?.discTotal`（已有的 `year` / `genres` 保持不变）。
   - **SMB 独立构造器** `buildMusicFileFromSmb`（`:568-588`）：它是独立实现，并没有复用 `buildMusicFile`，且当前只映射 `title/artist/album/trackNumber/duration/thumbnailPath/artworkPath`，缺失 `albumArtist`、`discNumber`、`discTotal`、`year`、`genres`。必须一并补齐；建议抽出共享私有构造器（如 `_buildRemoteMusicFile({required String uri, required String name, required SongMetadata? metadata})`）让 `buildMusicFile` 与 `buildMusicFileFromSmb` 共用同一套字段映射，避免日后再分叉。消费方包括远程文件夹浏览/下载（`buildMusicFileFromWebDav` 经 `remote_download_service.dart:554`）与 SMB 下载（`buildMusicFileFromSmb` 经 `remote_download_service.dart:670`）。

4. **SMB 元数据助手补齐基础字段**
   - 文件：`lib/player/remote/services/smb_metadata_helper.dart`
   - 改动：读取 `tagData.albumArtist`、`tagData.year`、`tagData.discNumber`、`tagData.discTotal` 并写入 `SongMetadata`；可复用 `parseDiscNumberFromPath(virtualUri)` 做路径兜底。
   - 建议与 `WebDavMetadataHelper.mergeTagData` 的合并策略对齐（先读旧记录再增量合并），避免覆盖已有字段。

5. **艺术家分组保留碟号**
   - 文件：`lib/player/library/artist_library.dart:215-234`
   - 改动：`_ArtistGroup.addSong` 构造 `MusicFile` 时补 `discNumber`、`discTotal`、`year`、`genres`。

### 4.2 P1：统一排序与多碟展示

1. **抽取共享排序器**
   - 建议位置：`lib/player/metadata/disc_number_utils.dart` 或新文件 `lib/player/library/album_track_order.dart`
   - 提供：
     - `int effectiveDiscNumber(MusicFile song)`：`discNumber ?? parseDiscNumberFromPath(path) ?? 1`
     - `int compareAlbumTracks(MusicFile a, MusicFile b)`：碟号 → `trackNumber`（缺失排后）→ 标题 → 路径
   - 替换 `lib/widgets/album_sections.dart:260-272` 的 `_compareAlbumSongs` 与 `lib/player/library/album_library.dart:186-213` 的 `_compareAlbumMusicFiles`，保证两处口径一致。

2. **专辑详情页入口统一排序，再按碟分组**
   - 文件：`lib/pages/album_detail_page.dart`
   - 原则：**展示顺序、播放顺序、下标顺序必须是同一个列表顺序**。不能只在渲染层按 `effectiveDiscNumber` 建 `Map<int, List<int>>` 再按碟升序渲染而仍让播放/多选使用原始 `songs` 下标——若上游曲目未按碟排好，会出现“界面看到的顺序”和“点击播放 / 上一首下一首 / 多选拖动范围的顺序”不一致。
   - 改动：在 `AlbumDetailPage` 入口把 `widget.album.songs` 用共享排序器统一排序并缓存为 `_orderedSongs`（按 `album.id` 与曲目列表变化重新计算）。列表渲染、`buildSongItem` 的 `index`、`playPlaylist`、`onTap` 传入的 `allSongs: songs`、多选的 `selectedSongs/toggleSelectAllSongs`、拖拽等**全部**改用 `_orderedSongs` 作为唯一数据源。
   - 分碟分组：输入已有序后，`_buildDiscSections` 可继续用相邻段分组，或按 `Map<int, List<int>>` 按碟升序生成 section；`indices` 必须指向 `_orderedSongs`，从而保证每个展示位置的下标、播放顺序与多选区间一致。可将“排序 + 分碟”抽成纯函数，测试“乱序输入 → 排序后只有一个 Disc 标题且各碟连续、顺序与播放列表一致”。
   - 曲目序号（`:1101`）：多碟场景下优先显示 `song.trackNumber`，缺失时用“该碟内序号”；单碟场景保持现有显示不变，避免无谓回归。

3. **Disc 标题本地化与总碟数**
   - 文件：`lib/pages/album_detail_page.dart:1245-1290`、`lib/l10n/app_zh.arb` / `app_en.arb` 等
   - 新增 l10n key（如 `discNumberLabel`: `"Disc {number}"` / `"第 {number} 碟"`，及带总数的变体）。
   - 每个 section 从曲目中取最大 `discTotal`（或全专辑统一值），存在且 `> 1` 时显示 `Disc 2/2`。
   - 后续可选：支持 `DISCSUBTITLE` / `MEDIA` 等碟副标题标签（当前未建模，先不做）。

4. **`AlbumSectionSliver` 支持按碟分组**
   - 文件：`lib/widgets/album_sections.dart:329-666`
   - 改动：在 `_buildSongList` 中检测该 section 是否存在多个不同 `effectiveDiscNumber`，存在时在曲目之间插入 Disc 小标题；`trackIndex` 传入改为碟内局部序号（并继续让 `AlbumSongTile` 优先显示 `song.trackNumber`）。
   - 同步更新 `AlbumSection` 搜索过滤后的 `copyWithSongs`：过滤后仍按新排序器排序，并保持 `startIndex` 正确。

5. **远程专辑详情页支持 Disc 分组**
   - 文件：`lib/pages/remote/remote_album_detail_page.dart:527-536`
   - 改动：解析后的 `_tracks` 先用共享排序器排序并作为渲染、`playPlaylist`、多选、高亮定位的唯一数据源（同样不允许只重排展示层）；存在多个碟号时复用与本地一致的 `SliverMainAxisGroup` + Disc 标题结构；曲目序号沿用 `song.trackNumber ?? 碟内序号`。
   - `remote_artist_detail_page.dart` 中的 `_RemoteAlbumSectionData.songs` 在映射碟号后交给共享排序器排序，再生成 `AlbumSection`，即可复用 `AlbumSectionSliver` 的分碟能力。

### 4.3 P2：多艺术家口径与聚合修正

> 2026-12-21 口径已确认：拆分仅按 `;` 与 `feat.`；专辑署名有 `ALBUMARTIST` 用 `ALBUMARTIST`，否则按去重曲目艺术家数量 ≤3 用 `; ` 拼接、>3 用 `Various Artists`；远程“查看艺术家”已由 `7a27f078` 修复；本轮不做结构化建模；SMB 纳入 P0。

1. **统一艺术家拆分函数**
   - 文件：`lib/player/library/artist_library.dart:285-294`
   - 现状仅按 `;` 拆分。拆分规则（已确认）：**只按 `;` 与 `feat.` 拆分**；其他形式（TagLib 多值合并产生的 `" / "`、`&`、`,`、`×` 等）一律不拆，保持原始字符串。
     - 实现细节：`feat.` 不区分大小写，允许前后有空白（如 `A feat. B`、`A feat.B`）；拆分结果去重、去空白项；`;` 拆分沿用现有空格裁剪行为。
     - 远程侧若接口提供 OpenSubsonic `artists[]` 结构化名称，可直接使用结构化名称，不依赖对显示串再做正则拆分。
   - 拆分结果用于艺术家聚合索引 / 导航；曲目行是否仍展示原始完整署名串默认保持现状（不改写标签数据），如需拆分后展示再单独调整。

2. **艺术家页纳入 `albumArtist`**
   - 文件：`lib/player/library/artist_library.dart:77-113`
   - 改动：
     - 将 `albumArtist` 也按拆分规则解析后加入对应艺术家的歌曲集合（同曲去重）；
     - 对没有 `artist` 的曲目回退使用 `albumArtist`；
     - 合辑艺术家 `Various Artists` 仅作为专辑署名，不作为艺术家页独立条目；曲目歌手仍按拆分规则各自成条目（沿用此前建议）。
   - 该改动会影响艺术家数量、歌曲计数与 `ArtistSummary.songs`，需同步检查 `countArtistAlbums` 与艺术家页排序 / 搜索。

3. **专辑艺术家署名与聚合键（已确认口径）**
   - 文件：`lib/player/library/album_library.dart:67-110`
   - 署名规则（整张专辑统一计算一次，结果作为 `AlbumSummary.artist` 用于专辑卡片、专辑详情页头与播放来源名）：
     1. **有 `ALBUMARTIST`**：显示 `ALBUMARTIST`（同一专辑若出现多个不同非空值，先按去重集合处理：≤3 用 `; ` 拼接，>3 显示 `Various Artists`）。
     2. **没有 `ALBUMARTIST`**：收集全专辑曲目艺术家，按拆分规则（`;`、`feat.`）拆开并去重，按首次出现顺序排列：去重后数量 **≤3** 时用 `"; "` 连接展示全部艺术家；**>3** 时显示 `Various Artists`。
   - 聚合改动：
     - 必须在**整张专辑范围**内先汇总曲目再计算专辑署名，不能在单个目录内独立求众数（多碟分 `CD1/`、`CD2/` 或多文件夹存储时，否则各目录得出不同署名，同一专辑会裂成多张卡片）；需要实现跨碟子目录的专辑归并识别（例如同一专辑名、同层父目录且曲目/碟号连续时合并为同一专辑候选集）。
     - 使用统一计算出的专辑署名参与聚合键与 `AlbumSummary.artist`，保证同一张专辑不因 `albumArtist` 缺失或写法差异被拆开。
     - 删除当前 `folderAlbumToArtist[folderAlbumKey] = declaredAlbumArtist`（`:78`）的“后者覆盖前者”逻辑，改为收集去重集合后统一决策，聚合结果与曲目遍历顺序无关。
   - 注意 `AlbumSummary.id` 与 `albumPlaybackSource` 的 id 生成规则依赖 `title::artist`，调整聚合键时需保持播放来源与专辑上下文菜单的关联一致。
   - 测试补充：有 / 无 `ALBUMARTIST`、艺术家数 2 / 3 / 4 的拼接与 `Various Artists` 切换、多碟分目录归并、不同遍历顺序结果一致。

4. **远程多艺术家字段与查看艺术家**
   - **查看艺术家**：已由提交 `7a27f078` 修复（远程专辑 / 歌单 / 洞察等入口补 `artistId` 映射，id 缺失时按名称精确匹配并回退），本轮不再重复改动。后续若改用 `displayArtist`，注意多歌手下 `artistId` 仍对应主歌手，避免展示名与跳转目标不一致。
   - **展示字段（低优先级可选）**：远程专辑列表 / 详情页头、曲目行在接口提供 `displayArtist` 时优先使用，回退 `artist` / `albumArtist`；不阻塞 P0 / P1，可排入 P2。
   - Jellyfin `normalizeSongItem` 已把 `Artists` 用 `", "` 拼成单串；如需按多艺术家展示或聚合，需保留原始列表或额外输出结构化 `artists`。

5. **结构化艺术家列表：本轮不做（已确认）**
   - 本轮采用轻量方案：现有字符串字段 + 统一拆分规则 + 专辑署名规则 + 聚合修正，不新增 `artists` 列表字段 / 关联表 / 角色建模。
   - 后续如确实需要（多个可点击歌手、区分主唱 / 客串、按服务器歌手 id 精确关联），再单独立项评估。

## 5. 测试计划

### 5.1 单元测试

- `scanner_scan_pipeline`：`ScannedFileMetadata` 带 `discNumber` / `discTotal` 时写入 `SongMetadata`；读取失败时保留旧值。
- `WebDavMetadataHelper.mergeTagData`：首次记录（`existing == null`）写入碟号与专辑艺术家；已有记录增量合并。
- `RemoteMediaResolver.buildMusicFileFromSubsonic` / `buildMusicFileFromJellyfin`：`discNumber`、`albumArtist`、`displayArtist` 映射正确。
- `RemoteMediaResolver.buildMusicFileFromSmb` / `buildMusicFile`：`albumArtist`、`discNumber`、`discTotal`、`year`、`genres` 均正确映射；两条路径字段映射保持一致（共享构造器抽取后可直接对比同一 `SongMetadata` 的产出）。
- 共享排序器：按碟号 → 轨号 → 标题 → 路径排序；标签缺失时使用路径兜底。
- `buildAlbumSummaries`：多碟 + 多艺术家写法一致时仍聚合为一张专辑；同目录同专辑名下出现多个不同 `albumArtist` 时结果与输入顺序无关（打乱输入得到相同分组）。
- `artist_library`：`albumArtist` 纳入、仅专辑艺术家曲目进入艺术家页、拆分规则用例（含 `;`、`" / "`、`feat.`、乐队名保护）。
- `buildAlbumSections` / `filterAlbumSections`：多碟排序、搜索过滤后顺序与 `startIndex` 正确。
- 专辑详情排序与分碟（纯函数）：乱序输入经入口排序后只生成每个碟号一个 section，各碟连续且展示下标与播放列表下标一致（`_orderedSongs[i]` 即播放 `i` 对应的曲目）。

### 5.2 Widget / 回归测试

- 本地专辑详情页：多碟显示本地化 Disc 标题与总碟数；第二碟曲目序号从 `01` 开始；单碟页面保持原有展示。
- 远程专辑详情页：多碟曲目分组展示。
- `AlbumSectionSliver`：多碟分组与单碟无额外标题。
- 既有测试：`test/player/metadata/disc_number_utils_test.dart`、`test/player/library/album_library_disc_sort_test.dart`、`test/player/artist_library_test.dart`、`test/widgets/album_sections_filter_test.dart`；若调整拆分口径，同步更新断言。

### 5.3 手工验收用例

1. 多碟专辑全部文件在同一目录，仅靠 `TPOS` / `DISCNUMBER` 标签区分：本地扫描后专辑详情出现 Disc 分组，顺序正确。
2. 多碟专辑按 `CD1/`、`CD2/` 分目录，标签缺失：路径兜底生效。
3. 多碟文件无标签且路径无 `CD/Disc/Disk` 字样：不错误分组，行为退化到单碟。
4. 合辑 `ALBUMARTIST=Various Artists`，各曲艺术家不同：专辑不被拆裂，艺术家页行为符合口径。
5. 多值 `ARTIST` 标签（ID3 / FLAC / M4A）：艺术家页拆分与展示符合约定。
6. Navidrome 多碟、多专辑艺术家专辑：远程专辑详情碟号、排序、页头署名正确。
7. Jellyfin 多碟专辑：`ParentIndexNumber` 映射为碟号并正确分组。
8. 上游曲目乱序的多碟专辑（如从艺术家页兜底构造后进入专辑详情）：Disc 标题不重复，界面顺序与播放列表、上一首/下一首、多选拖动范围完全一致。
9. 有 `ALBUMARTIST`：专辑卡片 / 专辑详情页头显示该值，不因曲目艺术家数量改写。
10. 无 `ALBUMARTIST`：曲目艺术家去重后 2 / 3 位时显示 `A; B` / `A; B; C`；4 位及以上显示 `Various Artists`；多碟分目录时同一专辑仍只出现一张卡片、署名一致。

## 6. 风险与兼容性

- **数据库**：`songs` / `remote_songs` 已有 `discNumber`、`discTotal` 列（schemaVersion 53），P0 / P1 无需新增迁移；历史数据需用户重新扫描一次才会回填碟号。
- **扫描回归**：补齐 `copyWith` 字段时沿用现有“读取失败保留旧值”的策略，避免一次失败把已有碟号清空。
- **远程缓存**：远程媒体库存在 `remote_library_cache`（专辑 / 艺术家详情缓存），改造后旧缓存里的曲目 JSON 可能缺字段，需要版本失效或允许后台刷新覆盖。
- **艺术家计数变化**：艺术家页纳入 `albumArtist` 后，艺术家数量、歌曲数、专辑数会变化，属于预期修正，但需在更新说明中提示。
- **多碟排序影响范围**：`buildAlbumSummaries` 已按碟排序；共享排序器接入 `AlbumSection` 后，可能改变部分旧多碟专辑在艺术家 / 流派 / 年份页的既有顺序，属于修正而非回归。
- **未建模项（暂不处理）**：碟副标题（`DISCSUBTITLE` 等）、分碟封面、每碟独立的年份 / 流派等。

## 7. 已确认口径

> 2026-12-21 全部待确认事项已确认，无阻塞项。

1. **多艺术家拆分**：只按 `;` 与 `feat.` 拆分；TagLib 合并的 `" / "`、`&`、`,`、`×` 等其余分隔形式一律不拆。默认只用于艺术家聚合 / 索引与专辑署名计算，不改写标签原文，曲目行保持原始完整署名串。
2. **专辑艺术家署名**：有 `ALBUMARTIST` 显示 `ALBUMARTIST`；没有则收集全专辑曲目艺术家去重，数量 ≤3 时用 `; ` 连接展示全部艺术家，>3 时显示 `Various Artists`。`Various Artists` 不作为艺术家页独立条目（沿用建议）。
3. **远程“查看艺术家”**：已由 `7a27f078` 修复，本轮关闭；`displayArtist` 优先展示作为低优先级可选优化，不阻塞 P0 / P1。
4. **结构化 `artists` 建模**：本轮不做，先用轻量字符串方案。
5. **SMB**：并入 P0 一起修（`smb_metadata_helper` 字段补齐 + `buildMusicFileFromSmb` 与共享构造器对齐）。

## 8. 修订记录

- 2026-12-21 文档审查修订：
  - **D4 拆分出 D4b**：补充 `buildMusicFileFromSmb` 是独立实现、未复用 `buildMusicFile`，且同时缺 `albumArtist`、`discNumber`、`discTotal`、`year`、`genres`；P0 修改方法改为同时补齐两条路径，或抽共享构造器。
  - **D10 方案修正**：不再建议仅在渲染层按碟号聚合后保留原始下标；改为在专辑详情入口用共享排序器统一排序，`_orderedSongs` 作为渲染/播放/多选的唯一数据源，再按碟分组，确保展示顺序与播放顺序一致。
  - **A3 补充**：明确 `album_library.dart:78` 的 `folderAlbumToArtist[folderAlbumKey] = declaredAlbumArtist` 存在后者覆盖前者的遍历顺序依赖，纳入 P2 聚合修正。
  - 同步补充对应单元测试与手工验收项。
- 2026-12-21 口径确认：
  - 拆分规则确定为只拆 `;` 与 `feat.`；其他分隔形式不拆。
  - 专辑署名确定为：有 `ALBUMARTIST` 用 `ALBUMARTIST`，否则去重曲目艺术家 ≤3 用 `; ` 拼接、>3 用 `Various Artists`；`Various Artists` 不作为艺术家页独立条目。
  - 远程“查看艺术家”确认为已在 `7a27f078` 修复，A7 关闭；`displayArtist` 展示保留为可选优化。
  - 结构化 `artists` 建模本轮不做；SMB 纳入 P0 一并修复。
