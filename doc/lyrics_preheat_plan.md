# 歌词批量预加载（预热）功能工作计划

## 一、目标与用户体验

为本地与远程媒体库中的各类歌曲集合（专辑、艺术家、歌单、流派、年份、文件夹 / WebDAV 文件夹）及多选面板统一提供「**预加载歌词**」入口：

1. **入口覆盖（方案 A，本地 + 远程同步支持）**：
   - 本地实体右键菜单 / 底部操作面板：`entity_context_menu.dart`（覆盖专辑、艺术家、歌单、流派、年份）。
   - 本地文件夹右键菜单 / 底部操作面板：`folder_bottom_sheet.dart`。
   - 远程集合右键菜单 / 底部操作面板：`remote_context_menu_utils.dart`（覆盖 Subsonic/Navidrome/Jellyfin 专辑、艺术家、歌单，以及 WebDAV/SMB 文件夹）。
   - 统一多选面板：`library_selection_panel.dart`（并同步接入 `remote_song_selection_panel.dart`、`remote_library_selection_actions.dart`、`remote_folder_browser_page.dart`）。
2. **确认与配置弹窗（`LyricsPreheatDialog`）**：
   - 快速扫描选中曲目的 SQLite 缓存情况，展示总曲目数、已有歌词缓存数、待查找数。
   - 遵循当前歌词与 AI 设置，提供两个独立开关：
     - **未找到歌词时使用 AI 生成**（受 `AppFeatures.enableAi`、Pro 权限及 API Key 可用性控制）。
     - **同时生成歌词翻译**（使用当前目标译文语言与翻译模型，同样受 AI / Pro / API Key 控制）。
   - 说明已有歌词与对应语种译文会自动跳过；若当前已有后台预加载任务在运行，则提示新曲目会追加至队列。
3. **后台执行流程（与播放页歌词面板一致）**：
   - 不依赖播放队列与当前播放曲目，直接复用底层 `LyricsCacheRepository`、`LyricsService`、`LyricsAiService`。
   - 单曲处理顺序：SQLite 缓存命中（并补落盘内嵌双语译文）→ 常规分层检索（服务端 / 旁挂 LRC / 内嵌标签 / lrclib 在线兜底，命中后统一落库并补落盘双语译文与时间线快照）→ 未命中且开启 AI 回退时调用 `generateLyricsFromFile` 落库 → 开启翻译且缺少目标语种译文时调用 `translateLyricsStream` 落库。
   - 常规在线检索之间加入轻度间隔（默认 150ms）避免瞬时限流；AI 请求通过共享的 `LyricsAiTaskQueue` 严格串行执行，且播放页手动触发的 AI 请求拥有更高优先级。
4. **全局进度反馈与取消（复用 `LyricsTaskStatusBanner`）**：
   - 将 `LyricsTaskStatusBanner` 从 `PlaybackPage` 提升至 `MainLayout` 根 `Stack`，使媒体库浏览与播放页均可看到任务进度并随时取消。
   - 当播放页有手动 AI 任务时优先展示播放页任务（队列计数叠加后台待处理数）；否则展示后台预热任务（检索阶段展示进度与来源说明，AI 阶段展示模型与重试信息）。
   - 预加载完成或取消时，在 `MainLayout` 监听 `lastCompletedSummary` 并弹出一次书面化的 `AppSnackBar` 结果汇总。

---

## 二、架构与数据流

```text
集合右键/长按菜单 & 多选面板
        │
        ▼
LyricsPreheatDialog（扫描缓存统计 + 选项确认）
        │ enqueue(songs, useAiFallback, generateTranslation)
        ▼
LyricsPreheatController (lyricsPreheatProvider)
  ├─ 常规检索：LyricsCacheRepository / LyricsService
  ├─ AI 生成与翻译：共享 LyricsAiTaskQueue (normal lane) ──► LyricsAiService
  │                   ▲
  │                   │ priority lane（手动请求优先插队）
  │         LyricsController (播放页歌词面板)
  │
  ├─► 全局 LyricsTaskStatusBanner (MainLayout 顶部悬浮)
  └─► lastCompletedSummary ──► MainLayout 完成/取消提示 SnackBar
```

---

## 三、改动文件清单

- **任务队列与依赖**：
  - `lib/player/lyrics/lyrics_ai_task_queue.dart`（增加高优先级队列通道 `enqueuePriority`）
  - `lib/player/lyrics/lyrics_riverpod.dart`（新增 `lyricsAiTaskQueueProvider` 与 `lyricsPreheatProvider`）
  - `lib/player/lyrics/lyrics_controller_context.dart`（支持注入共享 `LyricsAiTaskQueue`）
  - `lib/player/lyrics/lyrics_controller.dart`（传入 `lyricsAiTaskQueueProvider`）
  - `lib/player/lyrics/lyrics_controller_generation.dart`（改用 `enqueuePriority`）
  - `lib/player/lyrics/lyrics_controller_translation.dart`（改用 `enqueuePriority`）
- **预加载引擎**：
  - `lib/player/lyrics/lyrics_preheat_controller.dart`（状态模型、队列调度、单曲流水线、缓存统计、取消与结果汇总）
- **全局状态栏与完成提示**：
  - `lib/player/lyrics/lyrics_task_queue_summary.dart`（新增可选 `queuePillLabel` 与 `isPreheat`）
  - `lib/widgets/lyrics_task_status_banner.dart`（兼容展示预热进度与取消）
  - `lib/pages/playback_page.dart`（移除原局部挂载）
  - `lib/pages/main_layout.dart`（全局挂载与完成监听提示）
- **配置弹窗与菜单入口**：
  - `lib/dialogs/lyrics_preheat_dialog.dart`（新增确认弹窗）
  - `lib/widgets/entity_context_menu.dart`
  - `lib/widgets/folder_bottom_sheet.dart`
  - `lib/widgets/library_selection_panel.dart`
  - `lib/utils/remote_context_menu_utils.dart`
  - `lib/pages/remote/widgets/remote_song_selection_panel.dart`
  - `lib/pages/remote/widgets/remote_library_selection_actions.dart`
  - `lib/pages/remote/remote_folder_browser_page.dart`
- **多语言文案**：
  - `lib/l10n/app_*.arb` 及重新生成的 `app_localizations*.dart`
- **测试**：
  - `test/player/lyrics/lyrics_ai_task_queue_test.dart`
  - `test/player/lyrics/lyrics_preheat_controller_test.dart`
  - `test/widgets/lyrics_task_status_banner_test.dart`

---

## 四、验证清单

1. `flutter gen-l10n` 无报错通过。
2. `flutter analyze lib` 0 issues。
3. `flutter test test/player/lyrics/ test/widgets/lyrics_task_status_banner_test.dart` 全部通过。
