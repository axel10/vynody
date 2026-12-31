# 配色方案按封面签名全局生效重构计划

## 现状与痛点

1. 配色方案（算法备份、AI 方案、自定义配色及当前启用项）目前序列化在单曲的 `songs.themeColorsBlob` 中，按 `song.path` 独立存储和生效。
2. 弹窗中虽提供“同时应用至同专辑曲目”选项，但匹配规则仅限 `album` + `albumArtist`/`artist`，无法覆盖合辑、单曲与专辑共用封面等场景，且后续新入库的同封面曲目不会自动继承。
3. 多首同封面曲目重复存储同一份 AI 配色 JSON，且 `applyPaletteChoicesToSong` 在同步至同专辑时未复制 `aiMeshSchemes` / `aiBlendedSchemes`，导致未单独生成过 AI 配色的同专辑曲目被静默跳过。

## 理想状态

1. 配色方案与封面内容签名（32 位小写 hex MD5，与 Rust 端 `generate_track_artwork` 生成的 `<md5>_thumb.jpg` / `<md5>.webp` 一致）绑定，独立存储在数据库表 `artwork_palettes` 中。
2. `songs.themeColorsBlob` 仅保留纯净的算法取色结果，不再混入单曲级别的 AI/自定义配色状态。
3. 任何同封面曲目（包括后续新导入/新扫描进来的曲目）均自动沿用该封面的配色方案，切换或重置即时生效。
4. 移除弹窗中“同时应用至同专辑曲目”的选项。
5. 该功能尚未上线，不做旧数据迁移。

## 改动方法

1. **`lib/utils/artwork_signature.dart`**：新增 `extractArtworkHashFromPath`、`artworkBytesMd5`、`resolveArtworkHashSync`、`resolveArtworkHashAsync`。
2. **`lib/player/metadata/metadata_drift_database.dart` & `metadata_database.dart`**：新增 `artwork_palettes` 表（`schemaVersion` 54 -> 55）及 CRUD 方法，并运行 `build_runner`。
3. **`lib/player/settings/theme_color_helper.dart`**：新增 `encodePaletteProfile` / `decodePaletteProfile`，并在 `resolveActiveColors` 中支持 `algoMeshColors` 为空时从 `baseColors['mesh1'/'mesh2']` 保留 `algoMesh1` / `algoMesh2`。
4. **`lib/player/audio/audio_service.dart`**：维护 `_artworkPaletteProfiles` 内存缓存；在 `_applyThemeColors` 中按封面 MD5 叠加配色档案；重构 `applyAiPaletteToSong` / `applyPaletteChoicesToSong` / `resetSongThemeColorsToDefault` 为按封面 MD5 读写 `artwork_palettes`，移除 `_resolvePaletteTargetPaths` 与 `applyToSameAlbum` 参数。
5. **`lib/dialogs/palette_scheme_picker_dialog.dart` & `lib/dialogs/ai_palette_suggestion_dialog.dart`**：改为从 `audioService.getPaletteProfileForSong` 读取封面配色档案，移除同专辑复选框与相关分支。
6. **单元测试**：新增 `test/player/artwork_palette_test.dart`，覆盖 MD5 提取、纯 Profile 编解码、`resolveActiveColors` 兜底及 Drift `artwork_palettes` CRUD。

## 验证方案

1. `dart run build_runner build --delete-conflicting-outputs`
2. `flutter analyze lib`
3. `flutter analyze test/player/artwork_palette_test.dart test/player/theme_color_helper_test.dart`
4. `flutter test test/player/artwork_palette_test.dart test/player/theme_color_helper_test.dart test/player/metadata/theme_colors_blob_test.dart`
