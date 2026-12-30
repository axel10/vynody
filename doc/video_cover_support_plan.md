# 动态视频封面（H.264 / MP4）适配工作计划

> 本文档已按确认后的需求定稿。

## 已确认的需求边界

1. **导入入口**：
   - 播放页封面右键菜单（[playback_album_art.dart](file:///d:/project/vynody/lib/widgets/playback/playback_album_art.dart)）增加「导入封面」选项（支持图片和 `.mp4` 视频）。
   - 歌曲标签编辑面板（[song_tag_edit_dialog.dart](file:///d:/project/vynody/lib/dialogs/song_tag_edit_dialog.dart)）支持导入 `.mp4` 视频封面。
   - **不做**同级目录 `cover.mp4` / 同名 `.mp4` 的自动扫描。
2. **展示范围**：
   - **仅在播放页主封面（[cover_carousel.dart](file:///d:/project/vynody/lib/widgets/cover_carousel.dart) 当前居中曲目）**播放视频。
   - 列表、网格、迷你播放器、拖拽封面、导出等其余位置**全部保持静态封面**。
3. **缩略图与取色**：
   - 导入视频封面时**抽取首帧**，保存为静态图并写入现有封面/缩略图/取色链路，不改动任何静态封面组件。

---

## 1. 现状与痛点

1. **数据库与模型层**：`Songs` 表（[metadata_drift_database.dart](file:///d:/project/vynody/lib/player/metadata/metadata_drift_database.dart)，当前 `schemaVersion = 53`）、`SongMetadata` 和 `MusicFile` 目前只有静态封面字段（`artworkPath`、`thumbnailPath`、`artworkBytes`），没有视频封面路径字段（如 `videoCoverPath`）。
2. **播放页封面右键菜单**：[playback_album_art.dart](file:///d:/project/vynody/lib/widgets/playback/playback_album_art.dart) 的 `_showCoverContextMenu` 目前只有「复制封面」和「导出封面」，没有「导入封面」。
3. **标签编辑面板**：[song_tag_edit_dialog.dart](file:///d:/project/vynody/lib/dialogs/song_tag_edit_dialog.dart) 的 `_pickArtwork` 目前仅允许 `['jpg', 'jpeg', 'png', 'webp', 'bmp']`，预览区也只支持 `Image.file` / `Image.memory`。
4. **底层插件现状**：
   - 主项目 [pubspec.yaml](file:///d:/project/vynody/pubspec.yaml) 已安装 `video_player: ^2.14.1`（Android / iOS / macOS）与 `video_player_win: ^3.3.2`（Windows）。
   - Linux 本地插件 [vynody_video_player_linux](file:///d:/project/vynody/vynody_video_player_linux) 目前仅是模板代码，尚未接入 FFmpeg；[vynody_video_player_linux/pubspec.yaml](file:///d:/project/vynody/vynody_video_player_linux/pubspec.yaml) 的 Dart SDK 约束（`^3.12.2`）与主项目（`^3.11.1`）不一致。
   - [audio_core/build-ffmpeg-linux.sh](file:///d:/project/vynody/audio_core/build-ffmpeg-linux.sh) 仍开启 `--disable-everything` + `--enable-small`，未启用 `--enable-decoder=h264` 及 H.264 相关 BSF；[audio_core/linux/CMakeLists.txt](file:///d:/project/vynody/audio_core/linux/CMakeLists.txt) 已将 `build/ffmpeg-linux/install/lib/*.so*` 全部打入 bundle。

---

## 2. 理想状态

- 用户在播放页右键菜单或标签编辑面板导入 `.mp4`（H.264）作为封面后：
  1. 视频文件被拷贝至应用私有目录持久化保存（避免原文件移动、删除或 Apple/Android 沙盒权限失效），路径写入 `videoCoverPath`。
  2. 自动抽取视频首帧，生成静态大图、500px 缩略图并触发取色/主题色更新——**所有列表、网格、迷你播放器、模糊背景、复制/导出封面零改动直接生效**。
  3. 仅在播放页当前居中曲目循环静音播放视频（不抢音频焦点），首帧就绪前显示抽取的静态首帧图，无闪烁；切歌/切后台/不可见/解码失败时自动暂停或回退静态图。
- 移除或替换为静态图片封面时，自动清理对应 `videoCoverPath` 与不再被引用的私有视频文件。

---

## 3. 核心设计方案

### 3.1 数据与存储设计（最关键的简化）

- **Drift Schema 升级（`53 → 54`）**：在 `Songs` 表新增可空列 `videoCoverPath TEXT`。
- 同步在 `SongMetadata` 与 `MusicFile` 增加 `String? videoCoverPath`（修改表/模型后运行 `dart run build_runner build --delete-conflicting-outputs`）。
- **私有目录托管**：导入视频时将文件拷贝到应用支持目录下的 `video_covers/<hash>.mp4`（同一视频可去重复用），既避免原文件失效，也省去跨会话维护外部 `ScopedFileAccess` bookmark 的复杂度。
- **首帧复用现有静态链路**：
  - 导入时抽取首帧字节（JPEG/PNG），调用现有的 `MetadataHelper.saveArtworkAndThumbnail(...)` 写入 `thumbnailPath` / `artworkPath`，并刷新取色与内存/UI 状态。
  - 注意：写入静态封面时**不要**强行把 MP4 塞进音频文件的内嵌图片标签（ID3/FLAC PICTURE），也不要改写现有的 `findDirectoryCoverAsync`。

### 3.2 视频封面服务（`VideoCoverService`）

负责统一封装：
- `importVideoCover(song, sourcePath)`：读取/拷贝 `.mp4` 到私有目录 → 抽取首帧 → 保存静态缩略图与大图 → 更新 DB `videoCoverPath` → 刷新播放队列/当前曲目状态。
- `clearVideoCover(song)`：清空 DB `videoCoverPath`，按需删除无引用的私有视频文件。
- `extractFirstFrame(videoPath)`：按平台抽取首帧 JPEG/PNG 字节（见下节）。

### 3.3 跨平台首帧抽取方案

| 平台 | 实现方式 | 说明 |
| --- | --- | --- |
| **Linux** | `vynody_video_player_linux` 插件（FFmpeg） | 复用意图中的 H.264 解码 + `swscale`，直接提供 `extractFirstFrame(path)` MethodChannel，输出 PNG/JPEG 字节或直接落盘到目标路径。 |
| **Android** | 系统 `MediaMetadataRetriever`（`getFrameAtTime(0)`） | 零额外依赖，支持硬件解码首帧。 |
| **iOS / macOS** | 系统 `AVAssetImageGenerator` | 零额外依赖，原生支持 H.264 MP4。 |
| **Windows** | 系统 `Windows.Media.Editing.MediaComposition` / `MediaFoundation` 或 Shell 缩略图接口 | 零额外依赖；具体走 `IMFSourceReader` 还是 `IShellItemImageFactory` 实现时确认。 |

> 以上各平台均**仅在导入瞬间调用一次**，运行期间不产生任何额外 CPU/内存开销。

### 3.4 跨平台视频播放组件（`VideoCoverView`）

- **Android / iOS / macOS**：`video_player`
  - 使用 `VideoPlayerOptions(mixWithOthers: true)`，确保不抢占音频焦点（AudioFocus / AVAudioSession）。
  - 初始化后 `setVolume(0)` + `setLooping(true)` + `play()`。
- **Windows**：`video_player_win`
  - 初始化后 `setVolume(0)` + `setLooping(true)` + `play()`。
- **Linux**：`vynody_video_player_linux`
  - 基于 `FlPixelBufferTexture` + 双缓冲 RGBA 帧 + 解码线程按 `pts` 控帧率，通过 `Texture(textureId: ...)` 渲染。
- **通用行为**：
  - 首帧就绪前持续显示 `fallback` 静态首帧图，就绪后平滑淡入。
  - 监听 `AppLifecycleState` 和 `TickerMode`，后台/不可见时自动 `pause()`，恢复时 `play()`。
  - 任何错误静默回退到 `fallback`，记录日志。

---

## 4. 分阶段改动步骤

1. **阶段 1 — Linux FFmpeg 启用 H.264**
   - 修改 [audio_core/build-ffmpeg-linux.sh](file:///d:/project/vynody/audio_core/build-ffmpeg-linux.sh)：移除 `--enable-small`，增加 `--enable-decoder=h264`、`--enable-bsf=h264_mp4toannexb`、`--enable-bsf=extract_extradata`（不开 `vaapi`）。
2. **阶段 2 — 实现 `vynody_video_player_linux`**
   - 对齐 Dart SDK 约束（`^3.11.1`）。
   - `CMakeLists.txt` 链接 `audio_core/build/ffmpeg-linux/install/lib`（设置 `RPATH=$ORIGIN`，不重复打包 `.so`）。
   - 实现 C++ `FlPixelBufferTexture` 循环播放器 + `extractFirstFrame` 方法。
   - 在主项目 [pubspec.yaml](file:///d:/project/vynody/pubspec.yaml) 添加 `vynody_video_player_linux` path 依赖。
3. **阶段 3 — 数据库与模型扩展**
   - `Songs` 表新增 `videoCoverPath`（`schemaVersion: 53 -> 54`），同步更新 `SongMetadata`、`MusicFile` 及相关读写方法。
   - 运行 `dart run build_runner build --delete-conflicting-outputs`。
4. **阶段 4 — 首帧抽取通道与 `VideoCoverService`**
   - 封装跨平台 `extractFirstFrame`（Linux 走 `vynody_video_player_linux`，Android/Apple/Windows 走各自系统 API）。
   - 实现 `VideoCoverService`（拷贝托管、去重、抽首帧、生成缩略图、更新 DB、替换/清理）。
5. **阶段 5 — 播放组件与播放页接入**
   - 实现 `VideoCoverView`（静音、混音不抢焦点、生命周期暂停、错误回退）。
   - 接入 [cover_carousel.dart](file:///d:/project/vynody/lib/widgets/cover_carousel.dart) 当前居中项。
6. **阶段 6 — 导入入口 UI**
   - [playback_album_art.dart](file:///d:/project/vynody/lib/widgets/playback/playback_album_art.dart)：右键菜单新增「导入封面」（支持图片与 `.mp4`；选图片走静态导入，选 `.mp4` 走 `VideoCoverService.importVideoCover`）。
   - [song_tag_edit_dialog.dart](file:///d:/project/vynody/lib/dialogs/song_tag_edit_dialog.dart)：扩展文件选择支持 `mp4`；预览区可展示视频（或首帧+视频角标）；保存时持久化 `videoCoverPath` 并同步首帧缩略图；更换为静态图或清除封面时同步清理 `videoCoverPath`。
   - 补充中英文 ARB 文案（`lib/l10n/`）。
7. **阶段 7 — 验证与测试**
   - 单元测试：`VideoCoverService` 导入/去重/替换/清理逻辑与 DB 迁移测试。
   - Widget 测试：`VideoCoverView` 加载、就绪、回退、暂停行为。
   - `flutter analyze lib` 及插件分析通过。
   - 用 `HUMAN.mp4` 在可用平台做实机冒烟测试。

---

## 5. 需要留意的小风险

- **多平台构建**：当前开发机是 Windows，Linux 端 FFmpeg 编译和 `vynody_video_player_linux` 真机运行需要在 Linux 环境（或 WSL/CI）验证；Apple 端原生首帧抽取（Swift）需要在 macOS 环境编译验证。
- **批量编辑标签**：在 `SongTagEditDialog` 批量选中多首歌曲导入视频封面时，私有视频文件按内容哈希去重，多首歌共享同一路径即可；删除时需确认没有其他歌曲仍引用该 `videoCoverPath`。
- **Android / iOS 音频焦点**：务必实测 `video_player` 播放静音 MP4 时不会触发音乐暂停或降低音量（`mixWithOthers: true`）。
