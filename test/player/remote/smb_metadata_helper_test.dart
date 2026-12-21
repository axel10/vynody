import 'package:flutter_taglib/flutter_taglib.dart' as taglib;
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/remote/services/smb_metadata_helper.dart';

void main() {
  group('SmbMetadataHelper.mergeTagData', () {
    test('populates album artist, year and disc fields for a new song', () {
      const tagData = taglib.BatchTagMetadata(
        path: 'smb://srv/music/Album/CD2/02.flac',
        title: 'Second Disc Track',
        artist: 'Artist A',
        albumArtist: 'Album Artist',
        album: 'Double Album',
        genre: 'Rock; Pop',
        year: 2024,
        track: 2,
        discNumber: 2,
        discTotal: 2,
        duration: Duration(milliseconds: 180000),
        bitrate: 900,
        sampleRate: 44100,
        channels: 2,
        bitDepth: 16,
        format: 'FLAC',
        hasCover: true,
        success: true,
      );

      final result = SmbMetadataHelper.mergeTagData(
        existing: null,
        virtualUri: 'smb://srv/music/Album/CD2/02.flac',
        fileName: '02.flac',
        tagData: tagData,
        savedThumbnailPath: '/cache/thumb.jpg',
        lastModifiedTime: 1700000000000,
      );

      expect(result.title, 'Second Disc Track');
      expect(result.artist, 'Artist A');
      expect(result.albumArtist, 'Album Artist');
      expect(result.album, 'Double Album');
      expect(result.year, 2024);
      expect(result.trackNumber, 2);
      expect(result.discNumber, 2);
      expect(result.discTotal, 2);
      expect(result.genres, ['Rock', 'Pop']);
      expect(result.duration, 180000);
      expect(result.thumbnailPath, '/cache/thumb.jpg');
      expect(result.sourceFlags, SongSourceFlags.remote);
    });

    test('preserves existing columns and falls back to path disc number', () {
      const existing = SongMetadata(
        id: 7,
        path: 'smb://srv/music/Album/CD2/01.flac',
        title: 'Saved Title',
        artist: 'Saved Artist',
        albumArtist: 'Saved Album Artist',
        album: 'Saved Album',
        duration: 200000,
        trackNumber: 1,
        discTotal: 2,
        year: 2020,
        genres: ['Jazz'],
        thumbnailPath: '/cache/old_thumb.jpg',
        artworkPath: '/cache/old_art.jpg',
        bitrate: 1000,
      );

      const tagData = taglib.BatchTagMetadata(
        path: 'smb://srv/music/Album/CD2/01.flac',
        title: '',
        artist: '',
        albumArtist: '',
        album: '',
        genre: '',
        year: 0,
        track: 0,
        duration: Duration.zero,
        bitrate: 0,
        sampleRate: 0,
        channels: 0,
        hasCover: false,
        success: true,
      );

      final result = SmbMetadataHelper.mergeTagData(
        existing: existing,
        virtualUri: 'smb://srv/music/Album/CD2/01.flac',
        fileName: '01.flac',
        tagData: tagData,
        lastModifiedTime: 0,
      );

      expect(result.id, 7);
      expect(result.title, 'Saved Title');
      expect(result.artist, 'Saved Artist');
      expect(result.albumArtist, 'Saved Album Artist');
      expect(result.album, 'Saved Album');
      expect(result.duration, 200000);
      expect(result.trackNumber, 1);
      expect(result.discNumber, 2);
      expect(result.discTotal, 2);
      expect(result.year, 2020);
      expect(result.genres, ['Jazz']);
      expect(result.thumbnailPath, '/cache/old_thumb.jpg');
      expect(result.artworkPath, '/cache/old_art.jpg');
      expect(result.bitrate, 1000);
    });
  });
}
