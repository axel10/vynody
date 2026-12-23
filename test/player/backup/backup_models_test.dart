import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/models/lyric_line.dart';
import 'package:vynody/player/backup/backup_models.dart';
import 'package:vynody/player/lyrics/lyrics_cache_models.dart';

void main() {
  test('BackupPackage encode/decode 往返保留三类数据', () {
    final now = DateTime(2026, 12, 23, 9, 30);
    final package = BackupPackage(
      schemaVersion: BackupPackage.currentSchemaVersion,
      manifest: BackupManifest(
        createdAtMillis: now.millisecondsSinceEpoch,
        appVersion: '3.11.7+1',
        platform: 'windows',
        deviceId: 'dev1234',
        deviceName: 'PC',
        scopes: const [
          BackupScope.settings,
          BackupScope.lyrics,
          BackupScope.playlists,
        ],
        settingsCount: 2,
        lyricsCount: 1,
        translationCount: 1,
        playlistCount: 1,
      ),
      settings: const BackupSettingsSection(
        values: {
          'theme_mode': 'dark',
          'custom_list': ['a', 'b'],
          'album_zoom_scale': 1.5,
          'enable_fade_effect': true,
        },
      ),
      lyrics: BackupLyricsSection(
        caches: [
          LyricsCacheRecord(
            cacheKey: 'title|artist|album|123',
            source: LyricsCacheSource.manualAdjust,
            isSynced: true,
            syncedLyrics: '[00:01.00]line',
            syncedLines: const [
              LyricLine(text: 'line', timestamp: Duration(seconds: 1)),
            ],
            timelineOffsetMillis: 50,
            updatedAtMillis: 1000,
          ),
        ],
        translations: const [
          LyricsTranslationCacheRecord(
            cacheKey: 'title|artist|album|123',
            languageCode: 'zh',
            translatedText: '译文',
            translatedLines: ['译文'],
            provider: 'ai',
            updatedAtMillis: 1001,
          ),
        ],
      ),
      playlists: const BackupPlaylistsSection(
        playlists: [
          BackupPlaylist(
            id: 'favorites',
            name: '收藏',
            createdAtMillis: 10,
            updatedAtMillis: 20,
            songs: [
              BackupSong(
                path: r'D:\Music\a.flac',
                title: 'A',
                artist: 'B',
                album: 'C',
                durationMillis: 123456,
              ),
            ],
          ),
        ],
      ),
    );

    final decoded = BackupPackage.decode(package.encode());

    expect(decoded.schemaVersion, 1);
    expect(decoded.manifest.createdAtMillis, now.millisecondsSinceEpoch);
    expect(decoded.manifest.scopes, [
      BackupScope.settings,
      BackupScope.lyrics,
      BackupScope.playlists,
    ]);
    expect(decoded.settings.values['theme_mode'], 'dark');
    expect(decoded.settings.values['custom_list'], ['a', 'b']);
    expect(decoded.settings.values['album_zoom_scale'], 1.5);
    expect(decoded.settings.values['enable_fade_effect'], true);
    expect(decoded.lyrics.caches, hasLength(1));
    expect(decoded.lyrics.caches.single.syncedLines.single.text, 'line');
    expect(decoded.lyrics.caches.single.timelineOffsetMillis, 50);
    expect(decoded.lyrics.translations.single.translatedLines, ['译文']);
    expect(decoded.playlists.playlists.single.songs.single.title, 'A');
    expect(
      decoded.playlists.playlists.single.songs.single.path,
      r'D:\Music\a.flac',
    );
    expect(decoded.includes(BackupScope.lyrics), isTrue);
  });

  test('不支持的 schemaVersion 与损坏 JSON 抛出 FormatException', () {
    expect(
      () => BackupPackage.decode('not-json'),
      throwsA(isA<FormatException>()),
    );
    expect(
      () => BackupPackage.decode('{"schemaVersion": 2}'),
      throwsA(isA<FormatException>()),
    );
  });
}
