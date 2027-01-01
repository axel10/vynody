# 跨设备元数据同步（歌词 / 配色方案 / 自定义封面 / 视频封面）工作计划

> 本文档为 **v3 跨设备元数据同步协议（最终收敛版）** 的技术设计与分阶段实施依据。所有业务边界与冲突交互已对齐确认，待审阅后按 P1–P4 实施。
>
> 核心设计要点：
> - **轻量握手 + 预检冲突汇总（方案 A，支持逐条勾选）**：接收端只在握手时弹一次「接受」确认并签发 `session_token`；随后发送端提交仅含指纹/元数据的 `preflight` 请求（零 DB 写入），有冲突时仅在**发送端**弹一次统一汇总框（按类目独立选「智能合并 / 全部覆盖 / 全部跳过」，且可展开逐条勾选），点「中止」干净无残留。
> - **按需最小集合传输**：`resolve` 回传经确认后的最小上传集合（`needed_lyrics_keys`、`needed_palette_hashes`、`needed_artworks`、`needed_videos`），未匹配或被跳过的歌词正文、配色 blob 与媒体文件一概不传。
> - **静态封面聚焦自定义/补全封面**：首版仅同步 `artworkSource IN (1, 2)` 的自定义与补全封面，不把全曲库普通曲目塞进默认预估与补缺；写回源文件导致 `artworkPath` 被删除的自定义封面，通过 `ArtworkResolver.findRawArtwork` 读取内嵌原图，绝不用 500px `_thumb.jpg` 冒充大图。
> - **历史数据安全回填**：Drift `schemaVersion 55 → 56` 自动将历史 `videoCoverPath IS NOT NULL` 回填为 `artworkSource = 3`，将历史 `artworkPath IS NOT NULL AND videoCoverPath IS NULL` 回填为 `artworkSource = 1`。
> - **砍掉视频 `.frame.jpg` Sidecar 与 `videoCoverFirstFrameHash` 列**：现有 UI 保证静态封面与视频封面互斥，带视频封面的曲目其 `artworkPath` 已保存 `<first_frame_md5>.webp`，视频首帧直接复用静态封面 `artwork` Blob 通道与 `expected_artwork_hash`。
> - **零 Rust 改动、零二次 WebP 重编码落盘**：收到已编码 `.webp` Blob（`blob_md5 != expected_artwork_hash`）时，直接原子写入 `<support>/artworks/<expectedHash>.webp`，仅调用 `_buildArtworkFiles(..., saveLarge: false)` 生成缩略图、`themeColorsBlob` 与宽高，将临时缩略图原子重命名为 `<expectedHash>_thumb.jpg`，再写入一条干净的 `artwork_cache`（主键 `expectedHash`）。
> - **复用现有刷新管线并一并修复 4 处现有缺陷**：直接复用 `AudioService.applyUpdatedSongMetadata` 与 `ScannerService.updateMetadataForPath`；补齐 `playback_album_art.dart` 入口并修复 §2.2 中的明显 Bug。

---

## 1. 已确认的需求边界

1. **同步范围（4 个独立维度 `LanMetadataScope`）**：
   - `lyrics`：歌词正文、逐字行、时间轴偏移与多语言译文。
   - `palettes`：封面配色方案（`artwork_palettes` 表，按封面原始字节 MD5 全局共享）。
   - `customArtwork`：静态封面——仅包含「用户显式自定义封面（`artworkSource = 1`）」或「封面补全来源（如 MusicBrainz / AcoustID，`artworkSource = 2`）」。接收端仅落库至 App 封面缓存并更新数据库封面字段，**不改写原始音频文件**。
   - `videoCover`：动态视频封面及其对应的首帧静态封面（`.webp`）。
2. **同步方向（仅推送）**：
   - 仅支持**推送至目标设备**，与当前局域网互联的推送模型保持一致。
3. **入口与发送前预估**：
   - 将设备操作菜单中的「同步歌词至该设备」升级为**「同步元数据至该设备」**。
   - 点击后弹出配置对话框，勾选状态用 `SharedPreferences` 记忆；本机实时统计各维度预计条目数、去重 Blob 数与预计传输字节数。
4. **冲突交互（方案 A：预检汇总 + 按类目独立 + 可展开逐条勾选）**：
   - **无冲突**时零打扰，直接静默完成传输。
   - **有冲突**时仅在**发送端**弹出一次汇总冲突框：
     - 按有冲突的类目分组（`lyrics` / `palettes` / `customArtwork` / `videoCover`），**不同类目互不影响**。
     - 每个类目顶部提供快捷策略：**智能合并（默认）/ 全部覆盖 / 全部跳过**。
     - 每个类目可展开**逐条勾选**（勾选 = 覆盖，取消勾选 = 跳过），展示曲名/艺术家、双方时间戳与来源等比对信息；对于配色/封面/视频，发送端就地用自身 `artwork_hash` / `sender_path` 解析缩略图或关联曲名辅助识别，无需额外网络往返。
     - 底部操作：**继续同步** / **中止同步**（中止时尚未写入数据库，干净无残留）。
5. **向下兼容**：
   - 保留现有 v1 / v2 歌词导入路由（`POST /api/lyrics/import`）。
   - 向旧版本设备（`syncProtocol < 3`）推送时，弹窗仅启用「歌词与译文」并显示降级提示，确认后走既有 `POST /api/lyrics/import` 流程。

---

## 2. 现状、真实约束与顺手修复的现有缺陷

### 2.1 真实约束（代码已核实）

1. **配色 Hash 的真实来源**：
   - `artwork_palettes.artworkHash` 是**封面原始输入字节的 MD5**（32 位小写 hex）。
   - Rust `generate_track_artwork`（`audio_core/rust/src/api/simple/metadata.rs:87-163`）接收原始字节后按原始 MD5 命名，但落盘的大图是重编码的 `<md5>.webp`、缩略图是 `<md5>_thumb.jpg`。
   - 播放链路 `resolveArtworkHashSync`（`lib/utils/artwork_signature.dart:89-114`）优先从文件名提取该原始 MD5。接收端若把缓存 `.webp` 直接交给普通 `saveArtworkAndThumbnail`，会按 `.webp` 字节算出新 MD5，导致配色失配。
2. **`isAppModified` 不能当作自定义封面标记**：
   - `MetadataHelper.saveSelectedSongMetadata` 在纯文本修改或写回失败降级时也会置 `isAppModified = true`，写回源文件成功后反而会清回 `false`。
   - 同步落库封面时**不能修改 `isAppModified`**，发送端筛选也不能依赖它。
3. **写回源文件后 `artworkPath` 会被清理**：
   - `MetadataHelper`（`lib/player/metadata/metadata_helper.dart:670-681`）在写回源文件成功后会删掉 `artworkPath` 并置 `null`。常规扫描则全程 `saveLarge: false`（只有 500px `_thumb.jpg`，见 `lib/player/metadata/artwork_constants.dart:1`）。
   - 对于 `artworkSource IN (1, 2)` 但 `artworkPath == null` 的曲目，发送端应通过 `ArtworkResolver.findRawArtwork` 读取内嵌原图发送（此时正好是原始字节，无 Hash 漂移），绝不降级发送 500px 缩略图冒充大图。
4. **配色表与内存缓存现状**：
   - 现有 `upsertArtworkPalette` 强制写入 `now()`，`getAllArtworkPalettes` 不返回时间戳；需新增保留时间戳的批量查询/写入接口。
   - `AudioService._artworkPaletteProfiles` 仅首次懒加载，同步后需提供可等待、带世代保护的重载入口。
5. **协议体积与超时限制**：
   - `lan_sync_protocol.dart` 当前 `kLanSyncProtocolVersion = 2`，单块 JSON 预算 2MB，整请求读超时 45 秒。大封面/视频必须脱离 JSON 走按需二进制流，且大文件传输需使用「无进展超时」而非固定 45 秒总超时。
6. **曲目匹配与远程曲目限制**：
   - `RemoteSongMatcher` 可能返回多候选（同名不同版本）；封面/视频属覆盖性写入，多义命中跳过并计入 `ambiguous`。
   - `subsonic://`、`webdav://`、`jellyfin://`、`emby://`、`smb://` 等远程 URI 曲目跳过封面/视频本地落库。
7. **视频封面与静态封面在代码内本就互斥**：
   - `lib/dialogs/song_tag_edit_dialog.dart:406-411, 576-580`：修改或清除静态封面时强制置 `_videoCoverPath = null`。
   - `lib/widgets/playback/playback_album_art.dart:205`：导入静态封面时强制置 `videoCoverPath: null` 并清理视频。
   - 带视频封面的曲目其 `artworkPath` 本身就是 `<first_frame_md5>.webp`，无需额外维护 `.frame.jpg` sidecar。

### 2.2 纳入 P1 一并修复的现有明显缺陷

1. **`AudioService._updatePalette()` 覆盖定制配色结果**（`lib/player/audio/audio_service.dart:3696-3703`）：
   - `_applyThemeColors(colorsMap)` 刚根据 `_artworkPaletteProfiles[artworkHash]` 写入定制后的 `_dynamicStartColor` / `_dynamicEndColor`，紧接着第 3699–3700 行又用原始 `colorsMap` 将其盖回。
2. **播放页导入静态封面漏写 `themeColorsBlob` 与宽高**（`lib/widgets/playback/playback_album_art.dart:192-215`）：
   - 该入口绕过 `saveSelectedSongMetadata` 直接调用 `saveArtworkAndThumbnail` + `db.insertOrUpdateSong`，未更新 `themeColorsBlob`、`artworkWidth`、`artworkHeight`（本次同时补齐 `artworkSource = 1` 与 `artworkUpdatedAt`）。
3. **修改/清除封面时直接物理删除共享 MD5 缓存文件**（`lib/player/metadata/metadata_helper.dart:437-446, 581-601, 670-681`）：
   - `artworks/<md5>.webp` 和 `thumbnails/<md5>_thumb.jpg` 是同专辑多首歌共享的，直接 `deleteSync()` 不检查其他曲目引用会导致同专辑其他歌封面失效。本次抽出引用检查安全删除辅助函数（对齐 `VideoCoverService.deleteIfUnreferenced`）。
4. **`VideoCoverService.importVideoCoverForSong` 漏写 `themeColorsBlob` 与宽高**（`lib/player/metadata/video_cover_service.dart:207-215`）：
   - 更新 `songs` 时未写入 `saveArtworkAndThumbnail` 返回的 `themeColorsBlob`、`artworkWidth`、`artworkHeight`。

---

## 3. 理想状态

1. 用户在局域网设备菜单点击「同步元数据至该设备」后，配置弹窗展示四类数据的预计条目数、去重 Blob 数与预计传输字节数，底部说明「预估为本地候选上限，实际传输量在对端曲目匹配、冲突裁决与内容去重后更小」。
2. 确认后发起轻量握手，接收端**只弹一次确认框**并签发短时 `session_token`。
3. 发送端提交纯指纹/元数据的 `preflight` 请求，接收端在内存中完成曲目匹配与冲突识别（零 DB 写入）：
   - **无冲突**：直接通过 `resolve` 拿最小上传集合并静默传输落库。
   - **有冲突**：仅在**发送端**弹出一次汇总冲突框，按类目独立选「智能合并 / 全部覆盖 / 全部跳过」，或展开逐条勾选覆盖项；若点「中止」，调用 `abort` 干净结束双方会话，数据库零改动。
4. 仅传输真正需要且通过裁决的歌词正文、配色 blob 与缺失媒体文件，全程展示阶段状态与字节进度，支持取消。
5. `finish` 阶段完成绑定、缓存与当前播放曲目刷新，双方收到按类别拆分的统一回执。

---

## 4. 数据模型与封面来源设计

### 4.1 Drift Schema 迁移（55 → 56）

`lib/player/metadata/metadata_drift_database.dart` 当前 `schemaVersion => 55`，本次升级至 `56`，在 `songs` 表（及 Freezed `SongMetadata`、companions/mappers）新增两列：

| 列名 | 类型 | 默认值 | 说明 |
| --- | --- | --- | --- |
| `artworkSource` | `INTEGER NOT NULL` | `0` | 封面来源标识 |
| `artworkUpdatedAt` | `INTEGER NULL` | `NULL` | 封面最后一次设置/修改的 Unix 毫秒时间戳 |

**明确不新增** `videoCoverFirstFrameHash` 列，**不创建** `.frame.jpg` sidecar 文件。

`artworkSource` 取值定义：

| 值 | 含义 | 是否主动同步静态封面 | 自动扫描能否覆盖静态封面 |
| --- | --- | --- | --- |
| `0` | 自动来源/未知（内嵌、目录封面、系统媒体库等） | 否 | 是，按现有扫描策略 |
| `1` | 用户显式自定义静态封面（含同步接收的自定义封面） | 是 | 否 |
| `2` | 封面补全来源（MusicBrainz / AcoustID） | 是 | 否 |
| `3` | 视频封面首帧静态图 | 否（由 `videoCover` 维度负责） | 否，除非视频封面被清除或用户另改封面 |

### 4.2 历史数据回填（55 → 56 迁移 SQL，已确认）

全工程 `saveLarge: true` 仅出现在手动导入封面、视频封面、MusicBrainz 补全和编辑标签降级路径，常规扫描从不写入 `artworkPath`，因此历史数据按以下规则安全回填：

- `videoCoverPath IS NOT NULL AND videoCoverPath != ''` → `artworkSource = 3`，`artworkUpdatedAt = COALESCE(metadataImgScanned, lastModifiedTime, createdAt)`。
- `artworkPath IS NOT NULL AND artworkPath != '' AND (videoCoverPath IS NULL OR videoCoverPath = '')` → `artworkSource = 1`，`artworkUpdatedAt = COALESCE(metadataImgScanned, lastModifiedTime, createdAt)`。
- 其余记录保持 `artworkSource = 0`。

### 4.3 全写入入口维护规则

1. `MetadataHelper.saveSelectedSongMetadata`：
   - 新增可选参数 `int? artworkSource`（编辑标签默认传 `1`，MusicBrainz / AcoustID 补全传 `2`）。
   - **仅在本次真的修改或清除封面时**更新 `artworkSource` 与 `artworkUpdatedAt`（改封面置指定来源 + `now`；清封面置 `0` + `null`）；纯文本编辑保持原值不变。
2. `lib/widgets/playback/playback_album_art.dart`（静态封面导入入口）：
   - 更新 `artworkPath` / `thumbnailPath` / `artworkWidth` / `artworkHeight` / `themeColorsBlob` / `artworkSource = 1` / `artworkUpdatedAt = now`（建议收敛至 `MetadataHelper` 公共辅助方法）。
3. `VideoCoverService.importVideoCoverForSong`：
   - 一并写入 `themeColorsBlob`、`artworkWidth`、`artworkHeight`、`artworkSource = 3`、`artworkUpdatedAt`（同步调用可传入指定时间戳）。
   - 同步调用路径**不置 `isAppModified = true`**，避免整行标签自动扫描被永久跳过。
4. `VideoCoverService.clearVideoCoverForSong`：
   - 清除视频封面时重置 `artworkSource = 0`。
5. `MetadataHelper.processMetadata`：
   - 当 `existing.artworkSource` 为 `1` / `2` / `3` 时，自动扫描不覆盖静态封面字段。

---

## 5. 精简协议与传输设计（v3）

### 5.1 协议版本与能力协商

- `kLanSyncProtocolVersion` 升级为 `3`。
- `LanDevice` 新增 `bool get supportsMetadataSync => syncProtocol >= 3`。
- mDNS TXT 属性 `sync=3` 与 HTTP 响应头 `X-Vynody-Sync-Version: 3` 共同回告能力；`sharing_service.dart:1186` 将 `/api/metadata/` 前缀纳入响应头设置。
- 对端 `syncProtocol < 3` 时自动降级为仅推送歌词（走既有 `POST /api/lyrics/import`）。

### 5.2 发送前体积预估（`MetadataSyncSummary`）

完全在发送端本地统计，按维度输出候选条目数、去重 Blob 数与预计字节数：

- `lyrics`：轻量统计有效歌词条目数与估算 JSON 体积，正式发送时再收集完整包。
- `palettes`：`artwork_palettes` 全表行数与 `profileBlob` 总字节数。
- `customArtwork`：仅筛选 `artworkSource IN (1, 2)` 的曲目，按 `artwork_hash` 去重：
  - `artworkPath` 存在且文件可读 → 累加实际 `.webp` 文件大小；
  - `artworkPath == null`（如已写回源文件）→ 标记为需从内嵌原图提取（提示「含内嵌原图待读取」），**不将 500px `_thumb.jpg` 计入或冒充大图**。
- `videoCover`：筛选 `videoCoverPath` 非空且文件存在的曲目，按 `video_cover_hash` 去重累加视频文件大小，同时按其 `artworkPath` 的 `artwork_hash` 去重累加首帧 `.webp` 文件大小。

### 5.3 各类目冲突判定定义

接收端在 `preflight` 阶段**仅在内存中**计算以下冲突（零 DB 写入）：

| 类目 | 构成冲突的条件 | 自动行为（非冲突） | 默认建议 `default_action` |
| --- | --- | --- | --- |
| `lyrics` | 本地曲目命中 + 本地已有歌词 + `incoming.content_hash != localContentHash` | 本地无词→新增；指纹相同→跳过 | 复用现有 `decideLyricsImport` 结果（`overwrite` / `skip`） |
| `palettes` | 本地 `artwork_palettes` 已有同 `artwork_hash` + `incoming.profile_md5 != localProfileMd5` | 本地缺失→新增；字节 MD5 相同→跳过 | `incoming.updated_at_millis > local.updated_at_millis ? overwrite : skip` |
| `customArtwork` | 本地曲目命中 + 无活跃 `videoCoverPath` 阻挡 + 本地 `artworkSource IN (1, 2)` + `localArtworkHash != incomingArtworkHash` | 本地 `artworkSource == 0`（含无封面）且 Hash 不同→直接应用；Hash 相同→跳过；本地有活跃视频封面（未被本次视频替换）→跳过 | `incoming.updated_at_millis > (local.artworkUpdatedAt ?? 0) ? overwrite : skip` |
| `videoCover` | 本地曲目命中 + 本地已有不同视频（`localVideoHash != incomingVideoHash`） | 本地无视频→新增；同视频 Hash→视频本体秒传（首帧 Hash 不同时补拉首帧） | `incoming.updated_at_millis > (local.artworkUpdatedAt ?? 0) ? overwrite : skip` |

> 同曲同时命中 `videoCover` 与 `customArtwork` 时**视频优先**，静态项不列入冲突、直接计入 `skipped`。
>
> **强制覆盖时的时间戳语义**（避免下次同步被旧时间反压回去）：
> - 歌词：`LyricsPackageImporter.import(..., forceOverwrite: true)`（可选参数，默认 `false` 保持独立 v1/v2 行为不变）。
> - 配色 / 封面 / 视频：落库时间戳取 `max(incomingUpdatedAt, now)`（若仍不大于本地则取 `localUpdatedAt + 1`），确保用户当次显式确认的覆盖不会被下一次同步误判为「旧数据」。

### 5.4 协议端点与交互流程（6 个薄端点 + 复用 `/api/lyrics/import`）

所有请求沿用 `TlsCertificateService.createPinnedHttpClient`（TLS）与边读边限长的 JSON 读取逻辑。

#### 步骤 1：轻量握手确认 `POST /api/metadata/sync/request`

- 载荷：`{ version: 3, sender_id, sender_name, scopes, summary }`。
- 接收端：
  - 同一 `sender_id` 同时仅允许一个活动 `MetadataSyncSession`，冲突返回 `409`。
  - 仅用 `summary` 弹一次确认框（**超时 60 秒**；发送端该请求超时设为 **90 秒**）。
  - 拒绝或超时返回 `403 { accepted: false }` 并清理待确认状态（迟到点击无效）。
  - 接受后创建 `MetadataSyncSession`（`session_token` 由 `Random.secure()` 生成，TTL 10 分钟，每次有效请求刷新 `lastTouched`），启动接收进度 UI，返回 `{ accepted: true, session_token }`。

#### 步骤 2：预检冲突检测 `POST /api/metadata/sync/preflight`

- 载荷（单次 gzip JSON，**不含任何歌词正文、配色 blob 或图片/视频字节**）：
  - `session_token`
  - `lyrics`: `[{ key, sender_path, title, artist, album, duration_ms, content_hash, source, updated_at_millis, translation_count }]`
  - `palettes`: `[{ artwork_hash, profile_md5, size_bytes, updated_at_millis }]`
  - `artworks`: `[{ title, artist, album, duration_ms, sender_path, artwork_hash, artwork_source, updated_at_millis, blob_md5, size_bytes, is_raw_original, ext }]`
  - `video_covers`: `[{ title, artist, album, duration_ms, sender_path, video_cover_hash, video_size_bytes, video_ext, updated_at_millis, first_frame_artwork_hash, first_frame_blob_md5, first_frame_size_bytes, first_frame_is_raw, first_frame_ext }]`
- 接收端：按「本机 `sender_path` 精确匹配（文件存在）→ `RemoteSongMatcher.matchByMetadata`」匹配曲目（多候选记 `ambiguous`，远程 URI 记 `skipped`），在会话中缓存匹配结果与规划快照（**不写 DB**），返回：
  - `non_conflict_counts`: 各类目将自动新增/更新/跳过/未匹配/多义的统计
  - `conflicts`: 按类目分组的冲突明细列表（每条含唯一 `key`、曲名/艺术家/展示标签、`default_action`、双方 `source`/`updated_at_millis`、本地与远端摘要信息如译文数等）。
- 若 `conflicts` 全为空 → 发送端直接用全部默认项进入步骤 3（**零额外弹窗**）。
- 若 `conflicts` 非空 → 发送端弹出 `metadata_sync_conflict_dialog.dart`：
  - 用户按类目切换「智能合并 / 全部覆盖 / 全部跳过」，或展开逐条勾选覆盖项；
  - 若用户点击「中止同步」→ 调用 `POST /api/metadata/sync/abort { session_token }`，双方清理会话与进度，**数据库零改动**。

#### 步骤 3：提交裁决并获取最小上传集合 `POST /api/metadata/sync/resolve`

- 载荷：`{ session_token, overwrite_keys: { lyrics: [...], palettes: [...], customArtwork: [...], videoCover: [...] }, skip_keys: { ... } }`。
- 接收端将裁决写入会话状态（同时标记哪些冲突项需要 `forceOverwrite`），计算并返回最小上传集合：
  - `needed_lyrics_keys`: 仅包含「自动新增 + 用户确认覆盖」的歌词 key。
  - `needed_palette_hashes`: 仅包含「自动新增 + 用户确认覆盖」的配色 hash。
  - `needed_artworks`: 仅包含实际缺失的静态封面与视频首帧去重 Blob 描述。
  - `needed_videos`: 仅包含实际缺失的视频本体去重 Blob 描述。
- 接收端同时校验：被跳过的冲突项直接计入对应类目 `skipped`；已有相同视频文件的项视频本体秒传，仅在其首帧 Hash 不一致时把首帧放入 `needed_artworks`。

#### 步骤 4：按最小集合并行/顺序传输数据

1. **歌词**（`needed_lyrics_keys` 非空）：复用现有 `POST /api/lyrics/import` v2 分块流程，附带 `session_token`（与只包含 `needed_lyrics_keys` 的包体）。接收端校验 `session_token` 后跳过确认框，对 `resolve` 中批准覆盖的 key 传 `forceOverwrite: true`，结果汇入会话而不单独弹回执。
2. **配色方案**（`needed_palette_hashes` 非空）：`POST /api/metadata/sync/palettes`（单次 gzip JSON，校验单条 ≤256KB 与 JSON Map 可解析性），保留时间戳（强制覆盖项按 §5.3 提升时间戳）批量写入 `artwork_palettes`，结果汇入会话。
3. **封面与视频 Blob**（`needed_artworks` / `needed_videos` 非空）：`POST /api/metadata/sync/media/blob?session_token=...&type=artwork|video&hash=...`
   - 仅支持 **2 种 Blob 类型**：`artwork` 与 `video`。
   - 严格校验 `session_token`、32 位小写 hex `hash` 与白名单匹配；**扩展名、期望大小、`blob_md5` / SHA-256 期望值全部从服务端会话白名单读取**。
   - 边读边写会话临时目录 `.tmp` 并增量计算 Hash；单文件上限：静态封面/首帧 **30MB**，视频 **200MB**，单会话累计上限 **4GB**。
   - 校验失败/大小不符删除 `.tmp` 并返回 `400`/`422`；超限返回 `413`（标记该项失败，其余继续）。
   - 校验通过：视频原子移至 `video_covers/<video_cover_hash>.<ext>`（已存在则复用）；封面暂存在会话目录等待 `finish`。**Blob 阶段不写 `songs` 表**；重复上传已完成项幂等返回 `200`。
   - 客户端按流写入进度维护**无进展超时（30–45 秒无字节写出才取消）**而非固定 45 秒整请求超时；用户取消时立即 abort 当前 HTTP 请求并调 `abort`（失败则由服务端 TTL 兜底），不调用 `finish`。

#### 步骤 5：收口落地 `POST /api/metadata/sync/finish`

- 载荷：`{ session_token }`（`allow_partial` 固定 `true`：未就绪/失败 Blob 对应条目不绑定，其余成功项正常落库并逐项统计）。
- 幂等保护：锁定状态为 `committing`（进行中重复请求返回 `409`）；完成后缓存回执，重复请求直接返回原回执。
- 执行顺序：
  1. 绑定就绪的视频封面与静态封面（若某视频本体已就绪但所需首帧失败且本地也无一致 Hash，则不绑定该视频并计入 `failed`，保证配色一致）。
  2. 刷新 `AudioService` 与 `ScannerService`：
     - 调用 `AudioService.reloadArtworkPalettes()`（等待进行中的加载并带世代保护）；
     - 队列中或当前播放曲目被更新时调用现有 `AudioService.applyUpdatedSongMetadata(updated)`；其余被更新曲目调用 `AudioService.invalidateCachedArtwork(path)` 与 `ArtworkResolver.invalidateCacheForPath(path)`；
     - 批量调用现有 `ScannerService.updateMetadataForPath(updated, notify: false)` 后统一触发一次通知刷新。
  3. 汇总四类 `LanSyncOutcome` 生成分 scope `LanSyncReceipt`，本机发布并返回给发送端，清理会话与临时目录。

#### 辅助中止端点 `POST /api/metadata/sync/abort`

- 载荷：`{ session_token }`。
- 立即清理接收端会话、`.tmp` 临时文件与接收进度 UI，幂等返回 `200`。

---

## 6. 封面零重编码按期望 Hash 落盘细节

新增 `MetadataHelper.saveArtworkWithExpectedHash(Uint8List bytes, String expectedArtworkHash, {required bool isPreEncodedWebp})`：

1. 若 `artwork_cache` 已存在 `md5 == expectedArtworkHash` 且大图与缩略图文件均存在 → 直接复用返回。
2. 若 `!isPreEncodedWebp`（发送端提取的是内嵌原图，此时 `md5(bytes) == expectedArtworkHash`）→ 直接调用现有 `saveArtworkAndThumbnail(songPath, bytes, saveLarge: true)`。
3. 若 `isPreEncodedWebp`（发送端传输的是缓存 `<expectedHash>.webp`，`blob_md5 != expectedHash`）：
   - 将 `bytes` 原子写入 `<support>/artworks/<expectedArtworkHash>.webp`（**零二次 WebP 编码，零画质损失**）；
   - 调用 `_buildArtworkFiles(songPath: ..., data: bytes, supportDirPath: ..., saveLarge: false)` 生成临时缩略图、`width`、`height` 与 `themeColorsBlob`（**不向 `artwork_cache` 写入 `<blob_md5>` 脏行**）；
   - 将生成的临时缩略图原子重命名为 `<support>/thumbnails/<expectedArtworkHash>_thumb.jpg`（目标已存在则删除临时文件）；
   - 向 `artwork_cache` 写入一条干净的 `ArtworkCacheRecord(md5: expectedArtworkHash, artworkPath: ..., thumbnailPath: ..., artworkWidth: ..., artworkHeight: ..., themeColorsBlob: ..., updatedAtMillis: now)`。

**曲目绑定更新（专用局部 DB 方法）**：
- 仅更新 `artworkPath`、`thumbnailPath`、`artworkWidth`、`artworkHeight`、`hasArtwork = true`、`themeColorsBlob`、`artworkSource`、`artworkUpdatedAt`（以及视频封面的 `videoCoverPath`）。
- **保持** `title` / `artist` / `album` 等文本字段、`isAppModified`、`lastModifiedTime` 原样不变。

---

## 7. 安全护栏与分 Scope 回执模型

### 7.1 安全护栏

- 沿用现有 TLS pinned client；`session_token` 由 `Random.secure()` 生成并绑定 `sender_id`。
- 发送端沿用 `_runSyncExclusive`（新增 `LanSyncKind.metadata`）；接收端同一 `sender_id` 同时仅允许一个活动会话。
- 接收端确认弹窗 60 秒超时；发送端冲突弹窗不强制 60 秒短超时，但保持 `session_token` TTL（10 分钟，也可在弹窗打开期间定期刷新或关闭/超时后明确提示重新发起）。
- 路径移动/重命名前校验 `p.isWithin`，所有 Hash 校验严格 32 位小写 hex。
- gzip 解压边解压边计数限制最大尺寸，防止解压炸弹。

### 7.2 分 Scope 回执

在 `LanSyncKind` 新增 `metadata`，扩展 `LanSyncReceipt` / `LanSyncOutcome` 支持按 scope（`lyrics` / `palettes` / `customArtwork` / `videoCover`）拆分的子项统计（`matched / added / updated / skipped / missing / ambiguous / failed` 及有限样本），并保留总耗时、设备名与方向。

- 用户在冲突框取消勾选跳过或因视频优先级跳过的静态封面计入 `skipped`。
- Blob 校验失败、413、超时或首帧缺失导致未绑定的条目计入 `failed`。
- `LanSyncProgress` 增加可选字节进度字段（`bytesProcessed` / `bytesTotal`）。

---

## 8. 改动文件清单

### 新增文件

- `lib/player/sharing/metadata_sync_models.dart`：`LanMetadataScope`、`MetadataSyncSummary`、预检/冲突/裁决模型、分 scope 回执与确认请求模型。
- `lib/player/sharing/metadata_sync_collector.dart`：发送端 `collectSummary` 预估、`preflight` 轻量指纹收集、歌词/配色/自定义封面（支持 `ArtworkResolver.findRawArtwork` 内嵌回退）与视频封面收集。
- `lib/player/sharing/metadata_sync_importer.dart`：接收端 `preflight` 冲突计算、`resolve` 最小集合规划、配色合并、静态/视频封面 `finish` 绑定与缓存刷新。
- `lib/player/sharing/metadata_sync_session_store.dart`：`MetadataSyncSession` 管理、预检匹配缓存、`needed_*` 白名单、Blob 暂存与 `.tmp` 清理、TTL/lastTouched 清扫、commit 幂等缓存。
- `lib/dialogs/metadata_sync_dialog.dart`：发送前配置与预估弹窗（含旧端降级提示与勾选持久化）。
- `lib/dialogs/metadata_sync_conflict_dialog.dart`：方案 A 统一冲突汇总弹窗（按类目独立策略、可展开逐条勾选、本机缩略图/曲名辅助识别、继续/中止）。

### 修改文件

- `lib/player/metadata/metadata_drift_database.dart`、`metadata_database.dart`（及生成产物）：schemaVersion `55 → 56`，新增 `artworkSource`、`artworkUpdatedAt` 及历史回填；新增保留时间戳的配色批量查询/upsert、封面字段专用局部更新接口、共享封面引用检查查询。
- `lib/player/metadata/metadata_helper.dart`：维护 `artworkSource`/`artworkUpdatedAt`；自动扫描保护来源 `1/2/3`；新增 `saveArtworkWithExpectedHash`；共享封面文件 `deleteSync()` 替换为引用检查安全删除。
- `lib/player/metadata/video_cover_service.dart`：导入时补齐 `themeColorsBlob`/`width`/`height`/`artworkSource`/`artworkUpdatedAt`；同步路径不置 `isAppModified = true`；清除视频时重置 `artworkSource = 0`。
- `lib/widgets/playback/playback_album_art.dart`：补齐导入静态封面的 `themeColorsBlob`/`width`/`height`/`artworkSource = 1`/`artworkUpdatedAt`。
- `lib/player/metadata/musicbrainz_tag_completion_service.dart`、`lib/dialogs/song_tag_completion_riverpod.dart`：调用 `saveSelectedSongMetadata` 时传入 `artworkSource: 2`。
- `lib/player/sharing/lyrics_package_importer.dart`：新增可选参数 `bool forceOverwrite = false`（仅在冲突框显式选择覆盖时为 `true`）。
- `lib/player/audio/audio_service.dart`：新增带世代保护的 `reloadArtworkPalettes()`；修复 `_updatePalette()` 覆盖定制 `_dynamicStartColor`/`_dynamicEndColor` 的 Bug；对非当前曲目的封面更新接入 `invalidateCachedArtwork`。
- `lib/player/sharing/lan_sync_protocol.dart`、`lan_device.dart`、`lan_sync_models.dart`、`lan_sync_progress.dart`：升级协议版本为 `3`、`supportsMetadataSync`、上限与校验函数、分 scope 回执与可选字节进度。
- `lib/player/sharing/sharing_service.dart`：注册 `/api/metadata/sync/request`、`preflight`、`resolve`、`palettes`、`media/blob`、`finish`、`abort` 路由；`/api/metadata/` 前缀回告版本头；`/api/lyrics/import` 支持可选 `session_token` 免弹窗并支持 `forceOverwrite` 汇入会话；接入 v3 推送编排、无进展超时与取消中断。
- `lib/pages/sharing_page.dart`、`lib/l10n/app_*.arb`：菜单升级为「同步元数据至该设备」，接入配置弹窗、冲突弹窗、字节进度、取消、分 scope 回执与多语言文案。

---

## 9. 分阶段实施计划与测试策略

### P1：Schema 迁移、写入入口维护与现有缺陷修复
- 完成 `schemaVersion 55 → 56` 迁移（含历史回填）及生成代码；补齐配色时间戳读写与封面局部更新接口。
- 维护 `saveSelectedSongMetadata`、`playback_album_art.dart`、`VideoCoverService`、`MusicBrainz` / `AcoustID` 补全的 `artworkSource`/`artworkUpdatedAt` 与自动扫描保护。
- 修复 `_updatePalette()` 覆盖定制色、共享封面文件无引用检查直接删除、静态/视频封面导入漏写 `themeColorsBlob` 与宽高。
- 实现 `AudioService.reloadArtworkPalettes()`、`LyricsPackageImporter(forceOverwrite)` 与协议/回执模型更新。

### P2：收集器、冲突计算、零重编码落盘与导入器 + 单元测试
- 实现 `metadata_sync_collector.dart`、`metadata_sync_importer.dart`、`MetadataHelper.saveArtworkWithExpectedHash`。
- 单元测试重点覆盖：
  1. **零重编码 Hash 一致性**：传输 `.webp`（`blob_md5 != expectedHash`）后直接落盘为 `<expectedHash>.webp`，`resolveArtworkHashSync` 与 `artwork_cache.md5` 均等于 `expectedHash`，无 `<blob_md5>` 脏缓存行。
  2. **内嵌原图回退**：`artworkSource = 1` 但 `artworkPath == null` 时能从原文件提取原图，不把 500px 缩略图当大图发。
  3. **冲突识别与逐条裁决**：四类冲突判定准确（`artworkSource == 0` 不算冲突、同 Hash 不算冲突）；按类目独立「全部覆盖 / 全部跳过 / 智能合并」与逐条覆盖/跳过均正确计算 `needed_*`；强制覆盖旧时间戳项后落库时间戳正确提升，避免下次同步被反压。
  4. **历史回填迁移**：验证 55 → 56 迁移准确区分 `artworkSource` 为 `0` / `1` / `3`。
  5. **引用检查安全删除**：同专辑两首曲目共用同一 MD5 封面时，更换其中一首不会删掉物理缓存文件。
  6. **同曲优先级与去重秒传**：同曲同时命中视频与静态封面时视频优先；视频文件已存在时秒传视频本体，首帧 Hash 不一致时仍拉取首帧。
  7. **配色合并与 `_updatePalette()` 修复**：保留传入时间戳（不被改成 `now()`）；`_updatePalette()` 不会覆盖已套用的定制色。

### P3：v3 服务端路由、会话 store、流式传输与旧端降级 + 集成测试
- 实现 `metadata_sync_session_store.dart`，接入 7 个协作点（6 个新路由 + `/api/lyrics/import` token 分支）。
- 集成测试覆盖：
  - 单次确认签发 token、无冲突零弹窗直通、有冲突 `preflight` 零 DB 写入 + `abort` 干净回滚；
  - `resolve` 只传最小集合（跳过的歌词/配色不传输），歌词 v2 复用免二次弹窗且 `forceOverwrite` 生效；
  - 拒绝/60s 超时清理、非白名单/非法 Hash/假大小/坏校验返回 4xx 且不留 `.tmp`；
  - 大视频有进展超 45s 仍成功、无进展超时与取消中止、部分失败后 `finish` 准确统计与幂等重试；
  - `syncProtocol < 3` 降级仅歌词。

### P4：UI 弹窗、字节进度、列表刷新与多语言
- 实现 `metadata_sync_dialog.dart` 与 `metadata_sync_conflict_dialog.dart`，改造 `sharing_page.dart` 菜单、字节进度与分 scope 回执，补齐 ARB 并重新生成 l10n。
- 验证同步完成后无需重启或切歌，曲库缩略图、文件夹封面、播放页封面与当前主题色立即更新。

### 验收命令

```powershell
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter analyze lib
flutter test test/player/sharing/
flutter test test/player/metadata/
```
