# 大屏融合封面背景（Blended Artwork Background）工作计划

## 一、现状与痛点

当前 Vynody 播放页提供四类背景模式：`0` 模糊封面、`1` 动态流变（`mesh_gradient`）、`2` 纯色、`3` 自定义图片、`4` 动态流变 v2（`mesh_flow`）。与 Apple Music TV 版的大屏融合封面相比，存在以下差距与局限：

1. **视觉层次单一，缺少无界贴边融合感**：现有背景模式下，前景始终渲染带圆角和阴影的悬浮封面卡片，底层再铺设整屏模糊或流变背景，难以呈现大屏场景下封面自然融化入侧边/底部色域的沉浸构图。
2. **单一边缘色在复杂封面上易翻车**：
   - 若直接提取全图高饱和主色铺满文字区，遇到「黑边亮心」（如四周纯黑、中心为星环或人像）的封面时，交界处会出现生硬黑灰断层；
   - 若仅取边缘单色，黑边封面会让右侧或底部一整片陷入死黑，观感沉闷压抑；
   - 写实复杂照片直接做线性透明度渐隐时，过渡区容易残留锐利线条与视觉折痕（Mach bands）；
   - 高亮度浅色封面（如亮黄、浅蓝、白底）会削弱白色歌词与控件的可读性。
3. **前景悬浮封面与背景贴边封面冲突**：若仅在底层增加融合封面而不退让前景圆角封面，画面会出现「底层一张贴边清晰封面、上层又叠着一张圆角小封面」的重影观感。
4. **窗口形态与屏幕比例限制**：`1:1` 封面在窄窗口或 `4:3` 屏幕下强行贴边铺开容易挤压歌词与控件空间。此外，新款带刘海菜单栏的 MacBook（13"/14"/15"/16"）物理长宽比约为 `1.538~1.547`，若严格以 `1.60` 为阈值会导致设备被误判拦截。

## 二、理想状态

新增播放页背景选项 `5`（融合封面，`kPlaybackBackgroundBlendedArtwork`），归入 **Pro 专属特性**（`ProFeature.blendedArtworkBackground`），达成以下体验目标：

1. **双色近远端氛围渐变 + 预模糊柔焦接缝**：
   - **近端衔接色（`seamColor` / `settledNearColor`）**：直接从封面交界边缘带采样（横屏最右侧 `12%` 宽度、竖屏最底部 `12%` 高度），采用抗高光极值均值避免角落小字污染纯黑边缘。接缝处零色差咬合；进入文字排版区后，对过高亮度（`computeLuminance() > 0.48`）的颜色保持色相并平滑压低明度，保障纯白文字清晰度。
   - **远端氛围色（`farColor`）**：优先从整图调色盘与 `64×64` 缩略图高彩度桶中选取代表色并塑形至舒适氛围明度/饱和度区间。暗边亮心封面在远端漫出主题氛围光，告别死黑压抑；纯色封面维持同色系柔和过渡；纯黑白灰封面在极暗时微提至深岩灰保留空间呼吸感。
   - **三层零实时模糊合成**：底层双色线性渐变 + 中层离屏预光栅化柔焦羽化衔接带（复用 `StaticBlurredArtwork`）+ 上层 7 段 smoothstep 非线性 `dstIn` 渐隐清晰封面。
2. **按视口比例自动生效，其余形态无缝回退**：
   - **桌面端**：非小窗模式，不限制是否最大化/全屏或显示器物理比例；扣除右侧播放队列抽屉宽度后，实际可见视口为横向且宽高比 `>= 1.45` 时生效（兼容带侧边 Dock 的 MacBook 非全屏最大化窗口及 `3:2` 横窗，拦截 `4:3` 及更窄窗口），不符合条件时自动回退为模糊封面（保留用户偏好设置）。
   - **移动端**：非系统分屏/悬浮窗全屏状态，且长短边之比 `>= 1.53` 时生效（手机横竖屏均适用，iPad `4:3` 及分屏自动回退）。
3. **前景退让与交互协调**：
   - **横屏普通模式**：前景圆角封面视觉隐藏（保留点击切歌词、左右滑切歌、右键导出热区），左侧贴边融合封面，右侧展示信息与控件。
   - **横屏歌词模式（方案 A）**：前景圆角封面隐藏（热区收限在左上方，不遮挡左下交互）；曲目信息与控制栏锚定左侧偏下，配局部柔和暗角衬底；当用户静止无操作（`settings.isUserInactive == true`）时，左侧下方控制栏与局部衬底平滑淡出（`250ms`），呈现纯粹的大屏画框效果。
   - **竖屏普通模式**：前景圆角封面隐藏（保留热区），上半屏贴边融合封面，下半屏双色渐变区承载信息与控件。
   - **竖屏歌词模式（方案 B）**：进入歌词模式时，背景贴边封面与柔焦层随转场平滑淡出为纯双色氛围背景，同时前景左上角 `80×80` 小圆角封面平滑淡入，保证全屏歌词阅读行数充足。
   - **封面飞行协调**：前景大封面隐藏时暂停迷你播放器源封面隐藏与 FLIP 飞行变换；竖屏歌词模式小封面可见时保持原有飞行体验。

## 三、改动方法与涉及模块

| 模块 | 文件路径 | 主要改动 |
| --- | --- | --- |
| 窗口最大化状态 | `lib/player/audio/audio_riverpod.dart`、`lib/pages/main_layout.dart`、`lib/widgets/desktop_window_title_bar.dart` | 新增 `isWindowMaximizedProvider` 并在启动、`onWindowMaximize`/`Unmaximize`/`Resized` 与标题栏同步状态 |
| 融合封面核心组件 | `lib/widgets/playback/blended_artwork_background.dart`（新建） | 导出背景类型常量 `5`、生效判定纯函数 `isBlendedArtworkLayoutEligible`、边缘采样器 `BlendedArtworkEdgeSampler`、双色算法 `BlendedArtworkPalette` 与三层合成背景组件 `BlendedArtworkBackground` |
| Pro 权限与设置 | `lib/player/pro/pro_models.dart`、`lib/player/pro/pro_license_service.dart`、`lib/dialogs/upgrade_to_pro_dialog.dart`、`lib/dialogs/visualizer_options_dialog.dart` | 新增 `ProFeature.blendedArtworkBackground`，在 `effectivePlaybackBackgroundTypeProvider` 中拦截回退，外观下拉新增选项与生效条件提示 |
| 多语言文案 | `lib/l10n/app_*.arb` 及生成代码 | 新增 `blendedArtwork`、`blendedArtworkRequirementHint`、`proFeatureBlendedArtworkBackgroundTitle`、`proFeatureBlendedArtworkBackgroundDesc` |
| 播放页与封面飞行 | `lib/widgets/playback/playback_cover_flight.dart`、`lib/pages/playback_page.dart`、`lib/widgets/playback_hero_card.dart` | 支持抑制封面飞行、背景分支与遮罩避让、横屏方案 A 锚定与静止淡出控制栏、竖屏方案 B 封面显隐切换 |
| 测试覆盖 | `test/player/pro_license_service_test.dart`、`test/widgets/blended_artwork_background_test.dart`（新建） | 覆盖 Pro 门控、比例/窗口生效判定、双色算法典型场景、横竖屏布局显隐与静止淡出交互 |

## 四、验证计划

1. 执行 `flutter gen-l10n` 重新生成全部语种本地化代码。
2. 执行 `flutter analyze lib` 确保主项目零警告、零错误。
3. 执行相关测试套件：
   - `test/player/pro_license_service_test.dart`
   - `test/widgets/blended_artwork_background_test.dart`
   - `test/widgets/playback_mesh_backgrounds_test.dart`
   - `test/widgets/playback_cover_flight_test.dart`
