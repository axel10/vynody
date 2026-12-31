# AI 配色建议功能实现方案

## 目标

为播放页提供按需触发的「AI 配色建议」能力：当用户对当前歌曲的算法取色结果不满意时，可由用户在「界面与行为」设置页自行配置支持图像识别的 AI 模型（复用现有内置/自定义 AI 服务商与密钥，亦可弹出配置向导），将缩放后的封面图及真实采样边缘色/当前配色发送给模型，一次生成 **2 套**明暗区分鲜明的配色方案（1 套深邃暗调 + 1 套明快亮调），同时覆盖：

- **流变 Mesh 背景（4 色）**：`mesh1`、`mesh2`、`mesh3`、`mesh4`
- **融合封面 · 横屏（2 色）**：`blendedLandscapeNear`、`blendedLandscapeFar`
- **融合封面 · 竖屏（2 色）**：`blendedPortraitNear`、`blendedPortraitFar`

## 改动方法

### 1. 配色键、来源标记与读取逻辑
- [theme_color_helper.dart](file:///d:/project/vynody/lib/player/settings/theme_color_helper.dart)
  - 新增融合封面横/竖屏配色键常量与 `'__paletteSource'` 元数据标记（值为 `'ai'` 时视为 AI 锁定配色）。
  - `blobToColors` 继续只提取 `int` 类型色值，对字符串元字段天然兼容，无需修改数据库表结构。
  - 提供 `colorsMapToBlob(..., source: ...)`、`readPaletteSource(blob)`、`isAiLockedPaletteBlob(blob)`。
- [blended_artwork_background.dart](file:///d:/project/vynody/lib/widgets/playback/blended_artwork_background.dart)
  - `BlendedArtworkPalette.resolve` 支持可选参数 `isLandscape`。
  - 当对应方向存在 AI 配色键（`blendedLandscapeNear`/`Far` 或 `blendedPortraitNear`/`Far`）时，**保留封面边缘实时采样的 `seamColor`** 以维持零色差衔接，近端与远端采用 AI 色值并经过亮度上限夹取（保障白字可读性）；缺失时平滑回退至既有算法。

### 2. 防重扫覆盖与单曲/同专辑应用
- [track_artwork_theme_service.dart](file:///d:/project/vynody/lib/player/settings/track_artwork_theme_service.dart) 与 [scanner_service.dart](file:///d:/project/vynody/lib/player/scanner/scanner_service.dart)
  - 自动生成/恢复缩略图主题色时，若现有 `themeColorsBlob` 已被 AI 锁定且非显式重置，则保留原有 `themeColorsBlob`。
- [audio_service.dart](file:///d:/project/vynody/lib/player/audio/audio_service.dart)
  - 新增 `applyAiPaletteToSong`：将选中方案合并进现有 `themeColorsBlob`（保留 `dominant`/`vibrant` 等基础键供其余控件使用）并写入 `'__paletteSource': 'ai'`；支持可选 `applyToSameAlbum` 批量同步同专辑曲目（基于现有数据库记录做增量更新，避免字段丢失）。
  - 新增 `resetSongThemeColorsToDefault`：忽略锁定重新计算默认算法取色并覆盖保存（移除 `'__paletteSource'` 标记）。

### 3. 设置项与配置向导
- [settings_service.dart](file:///d:/project/vynody/lib/player/settings/settings_service.dart)
  - 在 `LyricsAiModelPurpose` 中新增 `palette`（图像识别/配色建议用途）。
  - 新增 `palettePrimaryModel`（`palette_primary_provider` / `palette_primary_model_id` / `palette_primary_custom_provider_id`），在 `hasApiKeyForSelection`、`_cleanupModelSelectionsFor*`、`_setDefaultModelIfMissing` 中保持一致。
- [lyrics_model_catalog_service.dart](file:///d:/project/vynody/lib/player/ai/lyrics_model_catalog_service.dart)
  - OpenRouter 按 `input_modalities` 包含 `image` 且 `output_modalities` 包含 `text` 筛选视觉模型；Google AI Studio / 豆包 / 自定义渠道沿用可用模型列表（自定义与通用渠道在界面提示需选择支持图像输入的模型）；DeepSeek 暂不支持图像输入，从视觉模型选择中排除。
- [custom_ai_protocol.dart](file:///d:/project/vynody/lib/player/ai/custom_ai_protocol.dart)
  - 新增 `googleGenerateContentUrl`（非流式 JSON 响应），用于视觉配色请求。
- [ai_guide_dialog.dart](file:///d:/project/vynody/lib/dialogs/ai_guide_dialog.dart)
  - 新增 `ensurePaletteAiConfigured(context, ref)`：若未配置可用渠道或未选定配色模型，复用现有配置向导与 `LyricsModelPickerDialog` 引导完成设置。
- [general_section.dart](file:///d:/project/vynody/lib/pages/settings/sections/general_section.dart) & [settings_search_registry.dart](file:///d:/project/vynody/lib/pages/settings/settings_search_registry.dart)
  - 在「界面与行为」设置页新增「AI 配色建议」卡片（受 `AppFeatures.enableAi` 控制），支持选择视觉模型、查看渠道凭证状态及快捷打开 AI 服务商配置（或在无渠道时引导至配置向导）。

### 4. AI 配色生成服务与预览弹窗
- 新增 `lib/player/ai/ai_palette_service.dart`
  - 使用 `package:image` 将封面缩放至最大边 512px 并编码为 JPEG（减小 Token 与网络体积）。
  - 通过 `BlendedArtworkEdgeSampler` 采样 `rightEdgeColor` / `bottomEdgeColor`，连同当前 4 个 `mesh` 色作为反例参考一并写入 Prompt，明确播放器全屏背景约束（低至中等明度、保障前景白色歌词可读性、禁止按钮强调色）。
  - 支持 Google AI Studio（`inlineData`）、OpenRouter / OpenAI 兼容协议（`image_url` data URI）及豆包兼容协议；解析容错支持去除 Markdown 代码块包裹、严格校验 `#RRGGBB` 格式，并对 2 套方案执行可读性亮度夹取。
- 新增 `lib/dialogs/ai_palette_suggestion_dialog.dart`
  - 入口先检查封面与 `ensurePaletteAiConfigured`。
  - 展示加载态 / 错误重试态 / 2 套方案卡片（一暗一亮，含方案名称、风格说明、Mesh 4 色流变预览、融合封面横/竖屏双色预览）。
  - 支持点击实时预览（弹窗关闭前若未应用则自动还原原背景色）、重新生成、「应用到当前歌曲」、「同时应用到同专辑」、以及在已有 AI 配色时提供「恢复默认取色」。

### 5. 播放页入口与多语言
- [playback_album_art.dart](file:///d:/project/vynody/lib/widgets/playback/playback_album_art.dart)：封面轮播图右键/长按菜单增加「AI 配色建议」（无封面时置灰）以及在当前歌曲已使用 AI 配色时显示「恢复默认取色」。
- [playback_track_info.dart](file:///d:/project/vynody/lib/widgets/playback/playback_track_info.dart)：补充融合封面模式下（传统轮播图隐藏时）的同名菜单入口，确保所有背景模式均可触发。
- `lib/l10n/app_zh.arb`、`lib/l10n/app_en.arb`：补齐新增文案（书面化表达），并运行 `flutter gen-l10n`。

### 6. 单元测试
- 扩展 `test/player/theme_color_helper_test.dart`：验证 `'__paletteSource'` 序列化/兼容/锁定判定与融合封面色键读取。
- 扩展 `test/widgets/blended_artwork_background_test.dart`：验证 `BlendedArtworkPalette.resolve` 在横/竖屏有 AI 配色时保留 `seamColor`、使用对应方向 AI 近远端色并执行亮度夹取，无 AI 配色时回退默认算法。
- 新增 `test/player/ai/ai_palette_service_test.dart`：验证 Prompt 构建、多协议请求载荷构造、JSON 解析容错（含代码围栏与非法色值过滤）以及封面缩放编码。
