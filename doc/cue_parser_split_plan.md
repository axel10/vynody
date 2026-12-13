# CUE 解析与音频分割功能工作计划

## 1. 背景、现状与痛点

### 1.1 现状
- **目录扫描与展示**：[scanner_directory_scanner.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/player/scanner/scanner_directory_scanner.dart) 仅按 `MusicFileUtils.supportedExtensionsWithoutDot` 发现音频文件；[folder_detail_view.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/pages/folder_detail_view.dart) 仅展示已入库的子目录与音频条目，`.cue` 索引文件在目录页不可见。
- **音频转换能力**：项目已集成基于 Rust FFmpeg 的转码链路（[audio_converter.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/audio_core/lib/src/audio_converter.dart)、[models.rs](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/audio_core/rust/src/api/audio_converter/models.rs)、[transcoder.rs](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/audio_core/rust/src/audio_converter_internal/transcoder.rs)），上层已有 [transcode_service.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/transcode/transcode_service.dart) 与 [transcode_dialog.dart](file:///c:/Users/Administrator/Desktop/projects/player_project/vynody/lib/dialogs/transcode_dialog.dart)，且支持 `ScopedFileAccess.withWritableFile` 跨平台安全写入与 `flutter_taglib` 元数据写入。
- **底层限制**：当前的 `ConvertRequest` / `AndroidConvertRequest` 仅支持整文件转换，尚不支持按时间区间（`startMs` / `endMs`）裁剪输出。

### 1.2 痛点
- 本地音乐库中存在大量“整轨无损音频 + `.cue` 分轨文件”（如 `.flac/.ape/.wav/.wv + .cue`）。
- 用户在文件夹视图里看不到 `.cue` 文件，无法预览曲目列表与时间信息，也无法在应用内直接将其切分为独立单曲以加入曲库、歌单或编辑单曲标签。

---

## 2. 理想状态与已确认原则

根据已确认的需求边界，本功能遵循以下三项核心原则：
1. **原文件严格不动**：原始 `.cue` 与整轨音频文件保持只读，不修改、不移动、不删除；也不改造现有 `Songs` 表结构去强行虚拟化整轨播放，保持曲库与播放内核零侵入。
2. **仅在目录页视图展示入口**：仅在本地目录页视图（`FolderDetailView`）轻量列举并展示当前目录的 `.cue` 文件；右键菜单（及移动端长按/操作入口）提供「解析」菜单项，点击后弹出窗口（桌面端 Dialog）或抽屉（移动端 BottomSheet）展示解析结果并执行分割。
3. **支持用户自由选择导出格式**：支持复用现有全部转码输出格式（FLAC、WAV、ALAC、MP3、AAC、M4A、Opus、OGG 等）及对应质量/采样率/声道/码率配置，默认推荐无损导出（如 FLAC）。

---

## 3. 详细改动方案

### 模块 1：纯 Dart CUE 解析层（`lib/player/cue/`）
新建独立、无 UI/数据库依赖的解析模块，便于完整单元测试：
- **`lib/player/cue/cue_models.dart`**：
  - 定义 `CueSheet`、`CueTrack`、`CueFileRef`、`CueAudioMatchResult`、`CueEncodingOption` 等不可变数据模型。
  - 字段涵盖专辑级与分轨级：`title`、`performer`、`albumArtist`、`date`/`year`、`genre`、`discNumber`、`rem` 扩展信息、关联音频文件名、音轨号、`index00Millis`（pregap）、`index01Millis`（起始时间）、`endMillis`（由下一轨计算或由源音频总时长补全）。
- **`lib/player/cue/cue_parser.dart`**：
  - 实现标准及常见非标 `.cue` 语法解析（容错引号、多空格、`REM` 注释字段、单/多 `FILE` 指令、`TRACK nn AUDIO`、`TITLE`、`PERFORMER`、`INDEX 00/01`）。
  - **时间精度**：严格按 CD 扇区帧率 **75 frames/sec** 换算 `MM:SS:FF` 为毫秒。
  - **多编码支持**：自动检测 UTF-8 / UTF-16 BOM 及 UTF-8 合法性，支持回退至 GBK/GB18030、Shift-JIS、Big5、Latin-1 等常见编码；支持显式传入指定编码重新解析（供弹窗切换编码使用）。
- **`lib/player/cue/cue_audio_matcher.dart`**：
  - 通过 `ScopedFileAccess` 检查 `.cue` 声明的 `FILE` 路径在同目录是否存在。
  - 针对常见“转码后未改 `.cue` 内 `FILE` 后缀”（如写了 `.wav` 实际存在 `.flac`/`.ape`/`.wv`）做同目录同名音频后缀回退匹配。
  - 读取匹配到的物理音频总时长（通过 `audio_core` / `TagLib`），用于补齐最后一轨（或每个 `FILE` 段落最后一轨）的结束时间与时长校验。

### 模块 2：`audio_core` 音频区间裁剪能力
在现有转码链路中扩展可选起止时间参数，复用已有的格式编码器与 `ScopedFileAccess` 权限封装：
- **`audio_core/rust/src/api/audio_converter/models.rs`**：
  - 在 `AndroidConvertRequest` 新增可选字段：`start_ms: Option<i64>`、`end_ms: Option<i64>`（`camelCase` 序列化为 `startMs` / `endMs`）。
- **`audio_core/rust/src/audio_converter_internal/transcoder.rs`**：
  - 若指定 `start_ms > 0`，打开输入后调用 FFmpeg seek 定位到起始位置附近（适当回退并精确丢弃 `start_ms` 之前的解码帧/采样），确保切分点不丢字、无爆音。
  - 解码阶段持续追踪当前采样/帧时间，达到 `end_ms` 时按精确采样偏移截断最后一帧并触发正常 EOF 冲刷（`flush_filter` + `send_eof_to_encoder` + `write_trailer`）。
  - 进度上报按区间总时长（`end_ms - start_ms`）归一化计算 `0.0 ~ 1.0`。
- **`audio_core/lib/src/audio_converter.dart`**：
  - `ConvertRequest` 与转换调用方法透传可选 `startMs` / `endMs`，无需新增底层入口即可同时兼容现有整轨转码与单轨区间导出。

### 模块 3：分割编排服务（`lib/player/cue/cue_split_service.dart`）
- 串联 `CueSheet`、`TranscodeService` / `AudioConverter` 与标签写入流程：
  - **目标目录与命名**：默认在目标目录（默认为源目录或以专辑名命名的子目录，支持用户修改）按安全文件名模板生成输出路径（如 `01 - 曲目名.ext`），避免非法文件名字符与重名覆盖冲突。
  - **逐轨转换与进度控制**：按用户勾选的曲目顺序执行分割，暴露整体进度（当前轨索引、总轨数、单轨百分比、状态消息）并支持用户中途取消（取消时清理未完成的临时/半成品文件）。
  - **元数据与封面写入**：每轨导出成功后，通过 `flutter_taglib` 写入该轨的 `title`、`artist`、`album`、`albumArtist`、`trackNumber`、`year`、`genres`，并从源整轨音频或同目录封面继承写入专辑封面。
  - **曲库刷新**：全部或部分分割成功后，触发 `ScannerService` 增量刷新目标输出目录（若输出目录属于已扫描根目录），使切分出的新单曲立即在曲库与目录页可见。

### 模块 4：目录页集成与预览/分割弹窗 UI
- **目录页 `.cue` 轻量展示（`lib/pages/folder_detail_view.dart` 及配套 Sliver）**：
  - 在 `FolderDetailView` 中，针对本地真实目录（**排除 `system` / `system/*` 虚拟系统媒体库目录**），通过 `ScopedFileAccess.streamEntries(..., recursive: false, extensions: ['cue'])` 轻量列举当前目录的 `.cue` 文件，不写入 `Songs` 数据库表，也不影响现有 `FolderSubfoldersSliver` / `FolderSongsSliver` 的缩放与多选分区逻辑。
  - 为 `.cue` 条目提供独立列表区域（例如放在子目录与歌曲之间的轻量分区或歌曲列表下方），显示文件名与 `.cue` 标识图标。
  - 右键点击（桌面端 `onSecondaryTapDown`）及移动端更多/长按菜单提供 **「解析」** 菜单项（点击条目本身也可直接触发解析）。
- **解析预览与分割窗口/抽屉（`lib/dialogs/cue_parse_split_dialog.dart`）**：
  - 桌面端以 `Dialog` 呈现，移动端以 `BottomSheet`（抽屉）呈现。
  - **头部信息区**：展示专辑标题、表演者、年份、匹配到的源音频路径与缺失警告（支持手动重选源音频），并提供**文本编码切换下拉框**（切换后即时重解析，解决乱码问题）。
  - **分轨列表区**：带复选框（默认全选、支持全选/反选），展示曲号、标题、艺术家、起止时间（`MM:SS`）与单轨时长，支持用户按需勾选或行内编辑标题/艺术家。
  - **导出配置区**：复用 `TranscodeDialog` 的格式与参数模型，支持自由选择输出格式（FLAC、WAV、ALAC、MP3、AAC、M4A、Opus、OGG 等）、质量预设/码率/采样率/声道，以及输出目录选择与“按专辑名创建子目录”开关。
  - **执行状态区**：展示分割进度条、当前处理曲目、取消按钮与完成摘要（成功/失败数）。

### 模块 5：国际化与测试
- **国际化（`lib/l10n/`）**：补齐中英文等 ARB 文案（如「解析」「CUE 解析与分割」「文本编码」「关联音频文件」「按专辑创建子目录」「开始分割」等）并生成本地化代码。
- **测试（`test/player/cue/` + Rust 单元测试）**：
  - Dart 单测覆盖：标准/非标 CUE 语法、75fps 时间换算、`INDEX 00/01`、多 `FILE` 段落、常见编码识别与重解析、音频后缀回退匹配、文件名合法化。
  - Rust 单测/集成验证：校验 `start_ms` / `end_ms` 区间裁剪的时长精度与正常写入 trailer。

---

## 4. 分阶段实施与验证计划

1. **Phase 1：CUE 解析器与单元测试**
   - 实现 `lib/player/cue/cue_models.dart`、`cue_parser.dart`、`cue_audio_matcher.dart`。
   - 编写 `test/player/cue/cue_parser_test.dart` 并运行 `flutter test test/player/cue/`。
2. **Phase 2：`audio_core` 区间裁剪能力**
   - 修改 `audio_core` Rust `models.rs`、`transcoder.rs` 与 Dart `audio_converter.dart`。
   - 编译 Rust 动态库/静态库并通过区间裁剪测试验证输出文件时长、音质与无爆音边界。
3. **Phase 3：分割编排服务**
   - 实现 `lib/player/cue/cue_split_service.dart`，完成切分调度、TagLib 元数据/封面写入、取消清理与目录刷新。
4. **Phase 4：目录页集成、UI 与全量校验**
   - 接入 `FolderDetailView` `.cue` 轻量列表与右键「解析」菜单，完成 `CueParseSplitDialog` 与 `l10n` 文案。
   - 运行 `flutter analyze lib` 与 `flutter test` 确保零警告、全绿通过。

---

## 5. 已确认的技术选型（非 UTF-8 编码解码）

野生态 `.cue` 文件大量使用 GBK/GB18030、Shift-JIS、Big5 等非 UTF-8 编码，Dart 标准库 `dart:convert` 原生仅内置 `utf8`、`latin1`、`ascii`，因此需要选择一种多编码解码方案：

| 方案 | 实现方式 | 优点 | 缺点 |
| :--- | :--- | :--- | :--- |
| **方案 1：引入 Dart `charset` 包（已选定）** | 在 `pubspec.yaml` 引入纯 Dart 的 `charset` 包，由 `cue_parser.dart` 直接完成字节解码与编码探测。 | 纯 Dart 零跨语言开销；解析器保持 100% 纯 Dart，单元测试可直接 `flutter test` 运行，无需启动 Rust 动态库；支持 GBK、Shift-JIS、EUC-KR、Big5、UTF-16 等主流编码。 | 增加一个轻量纯 Dart 依赖包。 |
| **方案 2：Rust `encoding_rs` + FRB 桥接** | 在 `audio_core/rust/Cargo.toml` 引入 `encoding_rs`（或结合 `chardetng`），通过 `flutter_rust_bridge` 暴露解码函数给 Dart。 | 编码检测准确率（`chardetng`）极高，不增加 Dart 依赖。 | 增加 Rust/FRB 接口生成维护成本；纯 Dart 解析器及单元测试会强依赖 Rust 原生库初始化；仍需更新 Cargo 依赖并重新编译全平台产物。 |

> **选型确认**：已确认采用 **方案 1（引入纯 Dart `charset` 包）** 并按阶段推进实现。
