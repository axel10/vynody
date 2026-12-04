# scoped_file_access 当前不变量

> 这份文件只写**现在成立、违反就会出错**的约束，不记历史。
> 重构过程、审计基线、已完成的整改见 `scoped_file_access_*.md` 与 `apple_file_access_round4_plan.md`；
> 那些文档里的「现状」是当时的快照，**不要当作当前状态**。

## 一、唯一入口

| 主题 | 唯一入口 / 规则 |
|---|---|
| 文件 I/O | 一切外部文件读写都经 `ScopedFileAccess` 门面；业务层不直接调 platform channel |
| 长驻租约 | `ScopedAccessClient`（`hold` / `holdExclusive` / `sync` / `release`），generation 防乱序异步 |
| 一次性读写 | `withReadAccess` / `withWriteAccess` / `withWritableFile`，begin/end 在内部 finally 配对 |
| holder 身份 | Dart 侧 `ScopedAccessHolder` enum → Pigeon `AppleAccessHolder` → Swift `scopeHolderId`；三处 exhaustive switch 是编译期单一来源 |

## 二、租约配对

- `begin` / `end` 必须**同 holder**：native 按 `(scopeKey, holder)` 分账，`end` 跨 holder 是 no-op。
- 首次获取与刷新是两条不同路径，在 `SecurityScopedFileAccessCoordinator` 各有唯一实现，禁在调用点重写配对逻辑：
  - `acquireScopeLocked(forKey:url:)`：仅在 `startedSecurityScope != true` 时 start，stale 时配对归还旧句柄；用于 `retainAccess` / `syncHolderPaths`。
  - `replaceStartedScopeLocked(forKey:with:)`：调用方已成功 start 新 URL 后归还旧句柄（stale 配对归还 / 非 stale 直接 stop），无 holder 则归还新 URL；用于 `refreshActiveScopes` / `forceRefreshScope`。
- 同一 holder 重复 `begin` 幂等；`release` 幂等（`ScopedAccessLease.release()` 内部有 `_released` 闸）。
- 常驻 holder（`scanner` / `playback` / `sharing`）用**路径集**，瞬态 holder（`reader` / `writer` / `fallback`）用**引用计数**；两者不可互换。
- 分类判定在 Dart `ScopedAccessHolder.isPersistent` 与 Swift `AppleAccessHolder.isPersistent` 各有一份 **exhaustive switch**，必须逐 case 一致；Swift 的 `transientHolders` 由 `allCases.filter { !$0.isPersistent }` 派生，禁再手写白名单。新增 holder 时这两处编译失败是预期行为，不要靠默认值绕过——Dart 默认 transient、Swift 默认 persistent 会让两侧账本结构静默错配。
- 所有 holder 归零才 `stopAccessing`；任一 holder 仍在就不许停。
- 分享目录与其子文件共享同一 scope key：`sharing` 的 `finally` 只 end 真正 begin 成功的那条路径，两个都 end 会打掉 scanner 那份。

## 三、失权不等于没人要

- `refreshActiveScopes` / `forceRefreshScope` 失败时只 `markScopeStaleLocked`，**保留 holder 账本和上次 URL**；禁 `releaseAllAccessLocked`。
- 下次 `retainAccess` / `syncHolderPaths` 真正重开成功后，先 `releaseStaleURLIfNeededLocked` 归还旧句柄，再写新 URL——否则每次重试叠一层引用计数。
- 播放前 `songExists` 判 false 不能直接删库：iOS/macOS 先 `forceRefreshScope` 再探一次；删库只归扫描器 `purgeMissingSongPaths`。

## 四、路径与书签

- Apple 路径归一化只走 `AppleScopedFileAccessBackend.normalizeApplePath`：`/private/var` ↔ `/var` 等价、`file://` 剥离、去尾斜杠。
- security-scope 由**系统 picker 返回的原始 URL** 生成；`standardizedFileURL` / `resolvingSymlinksInPath` 会丢掉 scope token，存出的 bookmark 下次启动一定失效。
- iOS 只能用 `.minimalBookmark` 建书签；空 option 解析出无 scope 的 URL。
- `remember` 只给单文件书签做 LRU，目录根永不淘汰。
- 判定目录用 `directoryExists`，判定文件用 `fileExists`——后者对目录恒返回 false。

## 五、写入

- 下载 / 导出这类「中途失败会留半截文件」的场景用 `WriteMode.atomic`；转码这类「失败就不产出」用默认 `WriteMode.directOrStage`。
- 临时文件中转保留目标扩展名（ffmpeg / TagLib 靠扩展名推断容器）。
- `commitTempFile` 必须成功，否则目标可能是旧内容或半截新内容。

## 六、编译期防错（改动时别退化）

- 新增 / 改名 holder 时，`ScopedAccessHolder.pigeon`、`ScopedAccessHolder.fromWire`、Swift `AppleAccessHolder.scopeHolderId` 三处 exhaustive switch 必须同时更新；漏一处编译失败是**预期行为**，不要靠 default 分支绕过。
- 不要在业务层写 `Platform.isIOS` 判断来选 holder；租约原语在所有平台内部自行 no-op。
- 不要用裸字符串当 holder 传给 HostApi；测试 fake 也走 `AppleAccessHolder`。

## 七、有意保留的边界（不要「统一」掉）

- `audio_core` 播放侧独占租约、scanner / sharing 常驻租约不能改成一次性 `withReadAccess`——它们跨越多次调用与异步边界，closure 型原语会把授权提前释放。
- `syncHeldPaths` 先获取新 scope 再释放旧 scope，避免切歌 / 切根目录出现授权空窗。
- native `SecurityScopedFileAccessCoordinator` 内部仍用 String holder id（由插件层从 enum 转换）；这是边界，不是遗漏。
- 系统媒体库只有 Android 有，iOS / macOS 完全没适配；`scanSystemMedia()` 在 `!Platform.isAndroid` 时直接 return。
