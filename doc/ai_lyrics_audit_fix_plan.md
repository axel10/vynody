# AI 歌词生成与翻译审计修复计划

## 背景

在排查 AI 歌词生成、时间轴、逐字歌词（Karaoke）与翻译链路时，除已知的报错文案问题（另行建 issue 跟踪）外，共梳理出 11 项代码缺陷与设计隐患，分布在：

- `lib/player/lyrics/lyrics_ai_service.dart`
- `lib/player/lyrics/lyrics_ai_openrouter.dart`
- `lib/player/lyrics/lyrics_ai_doubao.dart`
- `lib/player/lyrics/lyrics_controller_generation.dart`
- `lib/player/lyrics/lyrics_controller_translation.dart`

为避免零散改动引入回归，先通过本文档明确现状、理想状态、改动方法与待确认的产品决策。

---

## 一、现状与痛点

### 高优先级（真实 Bug）

1. **Google AI Studio 空 `fallbackModelId` 导致 429/5xx 后请求空模型路径并重试 3 次**
   - `lyrics_ai_service.dart` 的 `_generateWithGoogleAiStudio` 传入 `fallbackModelId: ''`。
   - `_generateWithUploadedFileUri` 中 `modelCandidates` 仅判断 `if (modelId == primaryModelId) fallbackModelId`，未过滤空字符串，实际变成 `[modelId, '']`。
   - 遇到 429 或 5xx 时，会将界面模型标签更新为 `Google AI Studio · `，并对空模型 ID 发起最多 3 次无效请求。
   - 同时，内部的同厂商 `fallbackModelId` 与 `openRouterFallbackGenerator`（实际恒为 `null`）均属于与上层 `candidates` 循环重叠的历史残留。

2. **OpenRouter / OpenAI 兼容通道吞掉取消异常，可能导致取消后仍继续请求备用模型**
   - `lyrics_ai_openrouter.dart` 的 `generateLyricsFromFile`、`generateTimelineFromLyrics`、`generateKaraokeLyricsFromLyrics` 在 `catch (e)` 中未对 `CancelToken.isCancel(e)` 执行 `rethrow`，而是将其包装为 `LyricsGenerationResult.failure(...)` 返回。
   - `lyrics_ai_service.dart` 中三个任务的 `for (final candidate in candidates)` 循环也未检查 `cancelToken?.isCancelled`。
   - 用户主动取消后，如果配置了备用模型，任务仍会继续尝试备用模型，并把取消异常当成普通失败报错返回。

3. **已提取的纯文本流式结果被 `_streamParser.extractText()` 二次解析**
   - 出现在 `lyrics_ai_service.dart`（Google AI Studio 生成）与 `lyrics_ai_openrouter.dart`（生成、时间轴、逐字歌词三处）。
   - `generatedBuffer` 累加的是已经从 SSE JSON 中提取出的纯文本歌词，而非原始 JSON。
   - `extractText` 中存在正则兜底 `"text"\s*:\s*"..."`；若歌词正文偶然出现类似片段，最终歌词会被截断为该片段。

4. **流式 chunk 回调无节流、无串行化地 `unawaited` 写 SQLite**
   - `lyrics_controller_translation.dart` 的 `_syncTranslatedLyricsToSong` 与 `lyrics_controller_generation.dart` 的 `_runLyricsGeneration` 在每次 `onProgress` 时均直接发起 `unawaited` 写库。
   - 高频流式输出会触发大量并发 SQLite 写入；若较早的写入晚于较新的写入完成，可能将较新的缓存内容覆盖回旧版本。

### 中优先级（逻辑隐患 / 行为不一致）

5. **豆包歌词生成硬编码了旧 prompt**
   - `lyrics_ai_doubao.dart` 的 `generateLyricsFromFile` 未复用 `LyricsAiPromptBuilder.buildGenerateLyricsPrompt`，丢失了“`mm:ss.ms` 第一位是分不是秒、未满 1 分钟分钟位必须为 `00`”等关键约束。
   - 同文件的时间轴和逐字歌词方法已复用 `LyricsAiPromptBuilder`。

6. **401 / 403 状态码判断兜底过于宽松**
   - `lyrics_ai_openrouter.dart` 的 `isOpenRouter401Unauthorized` 与 `isOpenRouter403Forbidden` 最终使用 `error.toString().contains('401')` / `contains('403')` 判断。
   - 请求 ID、端口、路径或异常文本中只要包含 `401` / `403` 子串，就会被误判为 API Key 无效或地区不支持。

7. **取消翻译/生成时仍将半截结果写入数据库**
   - `lyrics_controller_translation.dart` 与 `lyrics_controller_generation.dart` 在用户主动取消（或中途报错）时，只要 `lastProgressText` / `latestTranslatedText` 非空，就会写入数据库。
   - 用户可能在不知情的情况下把残缺歌词或半截译文当作完整缓存保存下来。

8. **`_generateFromUploadedFile` 文件上传分支漏传 `originalLyrics`**
   - `lyrics_ai_service.dart` 在文件上传成功后的 `_normalizeGenerationResult` 调用中漏传 `originalLyrics: originalLyrics`（目前依赖外层 `_generateWithGoogleAiStudio` 二次 normalize 兜底，但属于明显隐患）。

### 低优先级（细节问题）

9. **逐字歌词（Karaoke）进度文案未区分任务类型**
   - `lyrics_controller_generation.dart` 的 `_generationTaskKind` 仅识别“时间轴 / timeline”，其余均返回“歌词”，导致逐字歌词转换时状态文案显示为“正在生成歌词 / 正在重试生成歌词”。

10. **Google AI Studio 翻译请求硬编码 `thinkingConfig` 与 `googleSearch` tool**
    - `lyrics_ai_service.dart` 的 `_translateWithGoogleAiStudio` 无条件携带 `thinkingLevel: 'MINIMAL'` 与 `googleSearch: {}`。
    - 当用户使用自定义 Gemini 兼容代理或不支持搜索工具的模型时，可能直接触发 400 错误。

11. **`_prepareAudioFile` 在 TagLib 不可用时无条件重转码 MP3**
    - `lyrics_ai_service.dart` 仅在成功读取到 `0 < bitrate <= 128` 时跳过转码，若平台不支持 TagLib 或读取失败，会无条件将 MP3 再次转码。

---

## 二、理想状态

1. **降级链路单一清晰**：主/备模型切换完全由上层 `candidates` 循环负责，内部不再残留空的 `fallbackModelId` 或恒为 `null` 的回退闭包。
2. **取消语义严格一致**：所有通道（Google AI Studio / OpenRouter / OpenAI 兼容 / 豆包）在取消时立即 `rethrow`，上层候选循环收到取消后立即中止，不触发备用模型、不返回错误文案。
3. **流式文本处理无二次误解析**：SSE 解码层负责一次 `extractText`，汇总缓冲区始终按纯文本处理，仅经过歌词清洗与规范化。
4. **数据库写入可控且有序**：流式过程中不再逐 chunk 并发写库，而是只在完成时写入（或经节流/串行写入），杜绝旧内容回写覆盖。
5. **跨通道行为一致**：豆包歌词生成与其它通道统一复用 `LyricsAiPromptBuilder`；HTTP 401/403 仅基于明确的 HTTP 状态码或结构化错误字段判断；逐字歌词任务展示对应的状态文案。

---

## 三、改动方法（分批实施）

### 第一批：高优先级 Bug 修复（低风险、收益最高）

1. **清理 Google AI Studio 空 `fallbackModelId`**
   - 在 `lyrics_ai_service.dart` 的 `modelCandidates` 中过滤空字符串（或直接移除多余的内部 `fallbackModelId` / `openRouterFallbackGenerator` 参数，统一交给上层 `candidates` 循环）。
2. **统一取消信号传播**
   - `lyrics_ai_openrouter.dart` 三个音频生成方法的 `catch (e)` 增加 `if (e is DioException && CancelToken.isCancel(e)) rethrow;`。
   - `lyrics_ai_service.dart` 的生成、时间轴、逐字歌词 `for (final candidate in candidates)` 循环开头及返回后检查 `cancelToken?.isCancelled == true`，并捕获取消异常直接中止。
3. **移除对纯文本 `generatedBuffer` 的二次 `extractText` 调用**
   - 在 `lyrics_ai_service.dart` 和 `lyrics_ai_openrouter.dart` 的 4 处收尾位置，直接对 `generatedBuffer.toString()` 执行 `cleanGeneratedLyricsText` 与 `normalizeGeneratedLyricsText`。
4. **收敛流式写库**
   - 在流式 `onProgress` 期间仅更新内存与 UI；仅在任务正常完成时写库（或按需加防抖+串行队列）。**需先确认下方第 1 个待决问题。**

### 第二批：中低优先级一致性修复

5. **豆包复用 `LyricsAiPromptBuilder.buildGenerateLyricsPrompt`**。
6. **收紧 401/403 判断**：仅检查 `DioException.response?.statusCode` 及 `responseData['error']['code']` / `responseData['code']`，移除 `error.toString().contains('401'/'403')` 的宽泛兜底。
7. **补全 `_generateFromUploadedFile` 的 `originalLyrics` 传递**。
8. **扩展 `_generationTaskKind` 识别逐字歌词任务**（如需新增文案则同步更新 `lib/l10n/` 的 zh/en ARB）。
9. **按需调整取消时的部分结果落库策略**与 **`thinkingConfig` / `googleSearch` 携带策略**（均待确认）。

### 测试验证

- 为已有的 `test/player/lyrics_ai_openrouter_test.dart`、`test/player/lyrics_ai_stream_parser_test.dart` 等补充用例：
  - 歌词正文含 `"text": "hello"` 时不被截断；
  - OpenRouter 取消时抛出取消异常且不触发备用模型；
  - 错误文本含 `401` / `403`（但非 HTTP 状态码）时不误判为鉴权/地区错误；
  - Google AI Studio 空 `fallbackModelId` 在 429/5xx 后不请求空模型路径。
- 执行 `flutter analyze lib` 与相关单测确认通过。

---

## 四、待确认的设计决策

动手前请确认以下三项（其余均为无争议修复）：

1. **取消或中途出错时，是否还要保存已生成/已翻译的半截结果？**
   - 方案 A（推荐）：**不保存**，仅保留在内存供当前界面查看（或直接不入库），只有完整成功才写入缓存，避免污染歌词/译文库。
   - 方案 B：维持现状仍保存半截结果，但去掉流式逐 chunk 写库，改为取消/失败时只写最后一次。
2. **Google AI Studio 翻译的 `thinkingConfig` 和 `googleSearch` tool 如何处理？**
   - 方案 A（推荐）：仅在官方 `generativelanguage.googleapis.com` 端点（或默认非自定义通道）携带，自定义 Gemini 兼容代理不强行附带。
   - 方案 B：保持现状（避免影响现有依赖联网搜索意译的效果）。
3. **是否只做第一批 + 第二批的无争议修复，还是顺带处理 `_prepareAudioFile` 在无 TagLib 时的跳过策略？**
