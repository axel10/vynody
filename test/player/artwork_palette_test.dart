import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/settings/theme_color_helper.dart';
import 'package:vynody/utils/artwork_signature.dart';

class _FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _FakePathProviderPlatform(this.tempDir);

  final Directory tempDir;

  @override
  Future<String?> getApplicationSupportPath() async => tempDir.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('artwork hash helpers', () {
    test('extractArtworkHashFromPath extracts lowercase md5 from thumb and webp', () {
      const lower = '0123456789abcdef0123456789abcdef';
      const upper = '0123456789ABCDEF0123456789ABCDEF';

      expect(
        extractArtworkHashFromPath('/cache/thumbnails/${lower}_thumb.jpg'),
        lower,
      );
      expect(
        extractArtworkHashFromPath('C:\\cache\\artworks\\$upper.webp'),
        lower,
      );
      expect(
        extractArtworkHashFromPath('/cache/thumbnails/ios_12345.jpg'),
        isNull,
      );
      expect(
        extractArtworkHashFromPath('/cache/thumbnails/remote_abc.bin'),
        isNull,
      );
      expect(extractArtworkHashFromPath(''), isNull);
      expect(extractArtworkHashFromPath(null), isNull);
    });

    test('artworkBytesMd5 matches crypto md5 lowercase hex', () {
      final bytes = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]);
      expect(artworkBytesMd5(bytes), md5.convert(bytes).toString());
    });

    test('resolveArtworkHashSync prefers path hash over bytes md5', () {
      const hash = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';
      final bytes = Uint8List.fromList([9, 8, 7]);
      expect(
        resolveArtworkHashSync(
          thumbnailPath: '/tmp/${hash}_thumb.jpg',
          artworkBytes: bytes,
        ),
        hash,
      );
      expect(
        resolveArtworkHashSync(
          thumbnailPath: '/tmp/ios_999.jpg',
          artworkBytes: bytes,
        ),
        artworkBytesMd5(bytes),
      );
      expect(
        resolveArtworkHashSync(thumbnailPath: '/tmp/ios_999.jpg'),
        isNull,
      );
    });

    test('resolveArtworkHashAsync falls back to fileReader for non-md5 paths', () async {
      final bytes = Uint8List.fromList([42, 43, 44, 45]);
      final expectedHash = artworkBytesMd5(bytes);

      final hash = await resolveArtworkHashAsync(
        artworkPath: '/local/custom_cover.png',
        fileReader: (path) async {
          expect(path, '/local/custom_cover.png');
          return bytes;
        },
      );
      expect(hash, expectedHash);

      final remoteSkipped = await resolveArtworkHashAsync(
        artworkPath: 'subsonic://server/cover/1',
        fileReader: (_) async {
          fail('remote URI should not be passed to fileReader');
        },
      );
      expect(remoteSkipped, isNull);

      final missing = await resolveArtworkHashAsync(
        thumbnailPath: '/local/missing.jpg',
        fileReader: (_) async => null,
      );
      expect(missing, isNull);
    });
  });

  group('ThemeColorHelper - pure profile encoding & algo fallback', () {
    test('encodePaletteProfile and decodePaletteProfile round-trip cleanly', () {
      const profile = SongPaletteProfile(
        meshActive: PaletteChoice.ai,
        blendedActive: PaletteChoice.custom,
        aiMeshSchemes: [
          SavedMeshPaletteScheme(
            name: 'Nightfall',
            description: 'Deep blue mood',
            colors: [
              Color(0xFF102030),
              Color(0xFF203040),
              Color(0xFF304050),
              Color(0xFF405060),
            ],
            tone: PaletteTone.dark,
            isPrimary: true,
          ),
        ],
        activeAiMeshIndex: 0,
        aiBlendedSchemes: [
          SavedBlendedPaletteScheme(
            name: 'Soft Haze',
            colors: BlendedPaletteColors(
              landscapeNear: Color(0xFF111111),
              landscapeFar: Color(0xFF222222),
              portraitNear: Color(0xFF333333),
              portraitFar: Color(0xFF444444),
            ),
            tone: PaletteTone.dark,
          ),
        ],
        activeAiBlendedIndex: 0,
        customMeshColors: [
          Color(0xFF010203),
          Color(0xFF040506),
          Color(0xFF070809),
          Color(0xFF0A0B0C),
        ],
        customBlendedColors: BlendedPaletteColors(
          landscapeNear: Color(0xFFAA1122),
          landscapeFar: Color(0xFFBB2233),
          portraitNear: Color(0xFFCC3344),
          portraitFar: Color(0xFFDD4455),
        ),
      );

      final encoded = ThemeColorHelper.encodePaletteProfile(profile);
      final decoded = ThemeColorHelper.decodePaletteProfile(encoded);

      expect(decoded.meshActive, PaletteChoice.ai);
      expect(decoded.blendedActive, PaletteChoice.custom);
      expect(decoded.aiMeshSchemes.length, 1);
      expect(decoded.aiMeshSchemes.first.name, 'Nightfall');
      expect(decoded.aiMeshSchemes.first.tone, PaletteTone.dark);
      expect(decoded.aiMeshSchemes.first.isPrimary, isTrue);
      expect(decoded.aiMeshSchemes.first.colors, profile.aiMeshSchemes.first.colors);
      expect(decoded.aiBlendedSchemes.length, 1);
      expect(decoded.customMeshColors, profile.customMeshColors);
      expect(decoded.customBlendedColors?.landscapeNear, const Color(0xFFAA1122));
      expect(decoded.customBlendedColors?.portraitFar, const Color(0xFFDD4455));
      // 确保纯 profile blob 中不混入顶层单曲颜色键
      expect(ThemeColorHelper.blobToColors(encoded), isEmpty);
    });

    test('resolveActiveColors preserves base mesh1/mesh2 as algoMesh1/algoMesh2 when algoMeshColors is null', () {
      const baseColors = {
        'mesh1': Color(0xFF112233),
        'mesh2': Color(0xFF445566),
        'mesh3': Color(0xFF778899),
        'mesh4': Color(0xFFAABBCC),
      };

      const aiProfile = SongPaletteProfile(
        meshActive: PaletteChoice.ai,
        aiMeshSchemes: [
          SavedMeshPaletteScheme(
            name: 'AI',
            colors: [
              Color(0xFFFF0000),
              Color(0xFF00FF00),
              Color(0xFF0000FF),
              Color(0xFFFFFF00),
            ],
          ),
        ],
      );
      final aiResolved = ThemeColorHelper.resolveActiveColors(
        baseColors,
        aiProfile,
      );
      expect(aiResolved['mesh1'], const Color(0xFFFF0000));
      expect(aiResolved[ThemeColorHelper.algoMesh1Key], const Color(0xFF112233));
      expect(aiResolved[ThemeColorHelper.algoMesh2Key], const Color(0xFF445566));

      const customProfile = SongPaletteProfile(
        meshActive: PaletteChoice.custom,
        customMeshColors: [
          Color(0xFF101010),
          Color(0xFF202020),
          Color(0xFF303030),
          Color(0xFF404040),
        ],
      );
      final customResolved = ThemeColorHelper.resolveActiveColors(
        baseColors,
        customProfile,
      );
      expect(customResolved['mesh1'], const Color(0xFF101010));
      expect(customResolved[ThemeColorHelper.algoMesh1Key], const Color(0xFF112233));
      expect(customResolved[ThemeColorHelper.algoMesh2Key], const Color(0xFF445566));
    });
  });

  group('MetadataDatabase - artwork_palettes CRUD', () {
    late Directory tempDir;

    setUpAll(() async {
      tempDir = await Directory.systemTemp.createTemp('artwork_palettes_test_');
      PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir);
    });

    tearDownAll(() async {
      try {
        if (tempDir.existsSync()) {
          await tempDir.delete(recursive: true);
        }
      } catch (_) {}
    });

    test('upsert, get, getAll, update, delete artwork palette', () async {
      final db = MetadataDatabase();
      const hash1 = '11111111111111111111111111111111';
      const hash2 = '22222222222222222222222222222222';

      await db.deleteArtworkPalette(hash1);
      await db.deleteArtworkPalette(hash2);
      expect(await db.getArtworkPalette(hash1), isNull);

      final profile1 = ThemeColorHelper.encodePaletteProfile(
        const SongPaletteProfile(
          meshActive: PaletteChoice.custom,
          customMeshColors: [
            Color(0xFF110000),
            Color(0xFF220000),
            Color(0xFF330000),
            Color(0xFF440000),
          ],
        ),
      );
      final profile2 = ThemeColorHelper.encodePaletteProfile(
        const SongPaletteProfile(
          blendedActive: PaletteChoice.custom,
          customBlendedColors: BlendedPaletteColors(
            landscapeNear: Color(0xFF001100),
            landscapeFar: Color(0xFF002200),
            portraitNear: Color(0xFF003300),
            portraitFar: Color(0xFF004400),
          ),
        ),
      );

      await db.upsertArtworkPalette(hash1, profile1);
      await db.upsertArtworkPalette(hash2, profile2);

      final fetched1 = await db.getArtworkPalette(hash1);
      expect(fetched1, isNotNull);
      expect(
        ThemeColorHelper.decodePaletteProfile(fetched1).meshActive,
        PaletteChoice.custom,
      );

      final all = await db.getAllArtworkPalettes();
      expect(all.containsKey(hash1), isTrue);
      expect(all.containsKey(hash2), isTrue);

      await db.upsertArtworkPalette(hash1, profile2);
      final updated1 = await db.getArtworkPalette(hash1);
      expect(
        ThemeColorHelper.decodePaletteProfile(updated1).blendedActive,
        PaletteChoice.custom,
      );

      await db.deleteArtworkPalette(hash1);
      expect(await db.getArtworkPalette(hash1), isNull);
      await db.deleteArtworkPalette(hash2);
    });

    test('auto-saved AI schemes persist both modes and survive enabling only one mode', () async {
      final db = MetadataDatabase();
      const hash = '33333333333333333333333333333333';
      await db.deleteArtworkPalette(hash);

      const baseProfile = SongPaletteProfile(
        meshActive: PaletteChoice.custom,
        blendedActive: PaletteChoice.algorithm,
        customMeshColors: [
          Color(0xFF010203),
          Color(0xFF040506),
          Color(0xFF070809),
          Color(0xFF0A0B0C),
        ],
      );
      const meshSchemes = [
        SavedMeshPaletteScheme(
          name: 'Auto Mesh',
          colors: [
            Color(0xFF101010),
            Color(0xFF202020),
            Color(0xFF303030),
            Color(0xFF404040),
          ],
          tone: PaletteTone.dark,
          isPrimary: true,
        ),
      ];
      const blendedSchemes = [
        SavedBlendedPaletteScheme(
          name: 'Auto Blended',
          colors: BlendedPaletteColors(
            landscapeNear: Color(0xFF112233),
            landscapeFar: Color(0xFF223344),
            portraitNear: Color(0xFF334455),
            portraitFar: Color(0xFF445566),
          ),
          tone: PaletteTone.dark,
          isPrimary: true,
        ),
      ];

      final savedProfile = baseProfile.withSavedAiSchemes(
        aiMeshSchemes: meshSchemes,
        aiBlendedSchemes: blendedSchemes,
      );
      await db.upsertArtworkPalette(
        hash,
        ThemeColorHelper.encodePaletteProfile(savedProfile),
      );

      final loadedAfterAutoSave = ThemeColorHelper.decodePaletteProfile(
        await db.getArtworkPalette(hash),
      );
      expect(loadedAfterAutoSave.meshActive, PaletteChoice.custom);
      expect(loadedAfterAutoSave.blendedActive, PaletteChoice.algorithm);
      expect(loadedAfterAutoSave.hasAiMesh, isTrue);
      expect(loadedAfterAutoSave.hasAiBlended, isTrue);
      expect(loadedAfterAutoSave.aiMeshSchemes.first.name, 'Auto Mesh');
      expect(loadedAfterAutoSave.aiBlendedSchemes.first.name, 'Auto Blended');

      // 模拟用户仅启用动态流变（mesh）模式：融合封面自动保存的方案仍应保留
      final onlyMeshApplied = loadedAfterAutoSave.copyWith(
        meshActive: PaletteChoice.ai,
        activeAiMeshIndex: 0,
      );
      await db.upsertArtworkPalette(
        hash,
        ThemeColorHelper.encodePaletteProfile(onlyMeshApplied),
      );

      final loadedAfterPartialApply = ThemeColorHelper.decodePaletteProfile(
        await db.getArtworkPalette(hash),
      );
      expect(loadedAfterPartialApply.meshActive, PaletteChoice.ai);
      expect(loadedAfterPartialApply.blendedActive, PaletteChoice.algorithm);
      expect(loadedAfterPartialApply.aiBlendedSchemes.length, 1);
      expect(
        loadedAfterPartialApply.aiBlendedSchemes.first.name,
        'Auto Blended',
      );
      expect(
        loadedAfterPartialApply.customMeshColors,
        baseProfile.customMeshColors,
      );

      await db.deleteArtworkPalette(hash);
    });
  });

  group('SongPaletteProfile.withSavedAiSchemes', () {
    test('preserves active choices and custom palettes while overwriting AI lists', () {
      const initial = SongPaletteProfile(
        meshActive: PaletteChoice.custom,
        blendedActive: PaletteChoice.ai,
        activeAiMeshIndex: 2,
        activeAiBlendedIndex: 1,
        aiMeshSchemes: [
          SavedMeshPaletteScheme(
            name: 'Old Mesh',
            colors: [
              Color(0xFF000000),
              Color(0xFF111111),
              Color(0xFF222222),
              Color(0xFF333333),
            ],
          ),
        ],
        aiBlendedSchemes: [
          SavedBlendedPaletteScheme(
            name: 'Old Blended',
            colors: BlendedPaletteColors(
              landscapeNear: Color(0xFF000000),
              landscapeFar: Color(0xFF111111),
              portraitNear: Color(0xFF222222),
              portraitFar: Color(0xFF333333),
            ),
          ),
        ],
        customMeshColors: [
          Color(0xFFAA0000),
          Color(0xFFBB0000),
          Color(0xFFCC0000),
          Color(0xFFDD0000),
        ],
        customBlendedColors: BlendedPaletteColors(
          landscapeNear: Color(0xFF00AA00),
          landscapeFar: Color(0xFF00BB00),
          portraitNear: Color(0xFF00CC00),
          portraitFar: Color(0xFF00DD00),
        ),
      );

      final updated = initial.withSavedAiSchemes(
        aiMeshSchemes: const [
          SavedMeshPaletteScheme(
            name: 'New Mesh',
            colors: [
              Color(0xFF112233),
              Color(0xFF223344),
              Color(0xFF334455),
              Color(0xFF445566),
            ],
          ),
        ],
        aiBlendedSchemes: const [
          SavedBlendedPaletteScheme(
            name: 'New Blended',
            colors: BlendedPaletteColors(
              landscapeNear: Color(0xFF556677),
              landscapeFar: Color(0xFF667788),
              portraitNear: Color(0xFF778899),
              portraitFar: Color(0xFF8899AA),
            ),
          ),
        ],
      );

      expect(updated.hasSavedAiPalette, isTrue);
      expect(updated.meshActive, PaletteChoice.custom);
      expect(updated.blendedActive, PaletteChoice.ai);
      expect(updated.customMeshColors, initial.customMeshColors);
      expect(
        updated.customBlendedColors?.landscapeNear,
        initial.customBlendedColors?.landscapeNear,
      );
      expect(updated.aiMeshSchemes.single.name, 'New Mesh');
      expect(updated.activeAiMeshIndex, 0);
      expect(updated.aiBlendedSchemes.single.name, 'New Blended');
      expect(updated.activeAiBlendedIndex, 0);
    });
  });
}
