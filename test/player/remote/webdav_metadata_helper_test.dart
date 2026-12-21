import 'package:flutter_taglib/flutter_taglib.dart' as taglib;
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/player/metadata/metadata_database.dart';
import 'package:vynody/player/remote/services/remote_metadata_scan_state.dart';
import 'package:vynody/player/remote/services/webdav_metadata_helper.dart';

void main() {
  group('RemoteMetadataHelper.mergeTagData', () {
    test('populates albumArtist and audio properties for a new song', () {
      const tagData = taglib.BatchTagMetadata(
        path: 'http://example.com/music/01.flac',
        title: '0932',
        artist: '陈小春',
        albumArtist: '陈小春',
        album: '算你狠',
        genre: 'Pop; Mandopop',
        year: 2003,
        track: 1,
        discNumber: 1,
        discTotal: 2,
        duration: Duration(milliseconds: 245000),
        bitrate: 900,
        sampleRate: 44100,
        channels: 2,
        bitDepth: 16,
        format: 'FLAC',
        hasCover: false,
        success: true,
      );

      final result = RemoteMetadataHelper.mergeTagData(
        existing: null,
        virtualUri: 'webdav://srv/music/01.flac',
        fileName: '0932 - 陈小春.flac',
        tagData: tagData,
        lastModifiedTime: 1700000000000,
        scannedAt: 1700000001000,
        imgScannedAt: 1700000001000,
        sourceFlags: SongSourceFlags.remote,
      );

      expect(result.title, '0932');
      expect(result.artist, '陈小春');
      expect(result.albumArtist, '陈小春');
      expect(result.album, '算你狠');
      expect(result.genres, ['Pop', 'Mandopop']);
      expect(result.year, 2003);
      expect(result.trackNumber, 1);
      expect(result.discNumber, 1);
      expect(result.discTotal, 2);
      expect(result.duration, 245000);
      expect(result.bitrate, 900);
      expect(result.sampleRate, 44100);
      expect(result.channels, 2);
      expect(result.bitDepth, 16);
      expect(result.format, 'FLAC');
      expect(result.metadataTextScanned, 1700000001000);
      expect(result.metadataImgScanned, 1700000001000);
    });

    test('falls back to path disc number for a new song when tag has no disc', () {
      const tagData = taglib.BatchTagMetadata(
        path: 'http://example.com/music/Album/CD2/01.flac',
        title: 'CD2 Track',
        artist: 'Artist A',
        albumArtist: 'Artist A',
        album: 'Album',
        genre: '',
        year: 0,
        track: 1,
        duration: Duration(milliseconds: 180000),
        bitrate: 0,
        sampleRate: 0,
        channels: 0,
        hasCover: false,
        success: true,
      );

      final result = RemoteMetadataHelper.mergeTagData(
        existing: null,
        virtualUri: 'webdav://srv/music/Album/CD2/01.flac',
        fileName: '01.flac',
        tagData: tagData,
        lastModifiedTime: 0,
        scannedAt: 0,
        imgScannedAt: null,
        sourceFlags: SongSourceFlags.remote,
      );

      expect(result.discNumber, 2);
      expect(result.discTotal, isNull);
    });

    test('preserves unreturned existing columns when merging', () {
      const existing = SongMetadata(
        id: 42,
        path: 'webdav://srv/music/01.flac',
        title: 'Old Title',
        artist: 'Old Artist',
        album: 'Old Album',
        albumArtist: 'Various Artists',
        duration: 245000,
        trackNumber: 3,
        year: 2020,
        bitrate: 1000,
        sampleRate: 48000,
        channels: 2,
        bitDepth: 24,
        format: 'FLAC',
        codec: 'flac',
        createdAt: 1600000000000,
        fileRating: 4,
        thumbnailPath: '/cache/thumb.jpg',
        artworkPath: '/cache/art.jpg',
        artworkWidth: 500,
        artworkHeight: 500,
        lastModifiedTime: 1650000000000,
        metadataImgScanned: 1650000000000,
        sourceFlags: SongSourceFlags.remote,
      );

      const tagData = taglib.BatchTagMetadata(
        path: 'http://example.com/music/01.flac',
        title: 'New Title',
        artist: 'Track Artist',
        albumArtist: '',
        album: 'Compilation',
        genre: '',
        year: 0,
        track: 0,
        duration: Duration.zero,
        bitrate: 0,
        sampleRate: 0,
        channels: 0,
        bitDepth: null,
        format: '',
        hasCover: false,
        success: true,
      );

      final result = RemoteMetadataHelper.mergeTagData(
        existing: existing,
        virtualUri: 'webdav://srv/music/01.flac',
        fileName: '01.flac',
        tagData: tagData,
        lastModifiedTime: 0,
        scannedAt: 1700000001000,
        imgScannedAt: 1700000001000,
        sourceFlags: SongSourceFlags.remote,
      );

      expect(result.id, 42);
      expect(result.title, 'New Title');
      expect(result.artist, 'Track Artist');
      expect(result.album, 'Compilation');
      expect(result.albumArtist, 'Various Artists');
      expect(result.duration, 245000);
      expect(result.trackNumber, 3);
      expect(result.year, 2020);
      expect(result.bitrate, 1000);
      expect(result.sampleRate, 48000);
      expect(result.channels, 2);
      expect(result.bitDepth, 24);
      expect(result.format, 'FLAC');
      expect(result.codec, 'flac');
      expect(result.createdAt, 1600000000000);
      expect(result.fileRating, 4);
      expect(result.thumbnailPath, '/cache/thumb.jpg');
      expect(result.artworkPath, '/cache/art.jpg');
      expect(result.lastModifiedTime, 1650000000000);
    });

    test('preserves existing metadata and marks retry on partial readError', () {
      const existing = SongMetadata(
        path: 'webdav://srv/music/02.flac',
        title: 'Saved Title',
        artist: 'Saved Artist',
        albumArtist: 'Saved Album Artist',
        album: 'Saved Album',
        trackNumber: 5,
        duration: 210000,
        genres: ['Rock'],
        metadataTextScanned: 1650000000000,
        metadataImgScanned: 1650000000000,
        sourceFlags: SongSourceFlags.remote,
      );

      const partialTagData = taglib.BatchTagMetadata(
        path: 'http://example.com/music/02.flac',
        title: '',
        artist: '',
        albumArtist: '',
        album: '',
        genre: '',
        year: 0,
        track: 0,
        duration: Duration(milliseconds: 210000),
        bitrate: 0,
        sampleRate: 0,
        channels: 0,
        hasCover: false,
        success: true,
        readError: true,
      );

      final result = RemoteMetadataHelper.mergeTagData(
        existing: existing,
        virtualUri: 'webdav://srv/music/02.flac',
        fileName: '02.flac',
        tagData: partialTagData,
        lastModifiedTime: 0,
        scannedAt: 1700000001000,
        imgScannedAt: null,
        sourceFlags: SongSourceFlags.remote,
      );

      expect(result.title, 'Saved Title');
      expect(result.artist, 'Saved Artist');
      expect(result.albumArtist, 'Saved Album Artist');
      expect(result.album, 'Saved Album');
      expect(result.trackNumber, 5);
      expect(result.genres, ['Rock']);
      expect(result.metadataTextScanned, kRemoteMetadataNotFullyRead);
      expect(result.metadataImgScanned, 1650000000000);
    });
  });

  group('RemoteMetadataHelper.buildFailureMetadata', () {
    test('preserves existing song fields on read failure', () {
      const existing = SongMetadata(
        path: 'webdav://srv/music/03.flac',
        title: 'Existing Song',
        artist: 'Existing Artist',
        albumArtist: 'Existing Album Artist',
        album: 'Existing Album',
        trackNumber: 2,
        duration: 180000,
        bitrate: 850,
        createdAt: 1600000000000,
        sourceFlags: SongSourceFlags.remote,
      );

      final result = RemoteMetadataHelper.buildFailureMetadata(
        existing: existing,
        virtualUri: 'webdav://srv/music/03.flac',
        fileName: '03.flac',
        lastModifiedTime: 0,
        failureMarker: -1700000000000,
        sourceFlags: SongSourceFlags.remote,
      );

      expect(result.title, 'Existing Song');
      expect(result.artist, 'Existing Artist');
      expect(result.albumArtist, 'Existing Album Artist');
      expect(result.album, 'Existing Album');
      expect(result.trackNumber, 2);
      expect(result.duration, 180000);
      expect(result.bitrate, 850);
      expect(result.createdAt, 1600000000000);
      expect(result.metadataTextScanned, -1700000000000);
    });

    test('falls back to filename when no existing row exists', () {
      final result = RemoteMetadataHelper.buildFailureMetadata(
        existing: null,
        virtualUri: 'webdav://srv/music/track.flac',
        fileName: 'track.flac',
        lastModifiedTime: 1700000000000,
        failureMarker: -1700000000000,
        sourceFlags: SongSourceFlags.remote,
      );

      expect(result.title, 'track');
      expect(result.artist, 'Unknown');
      expect(result.album, 'Unknown');
      expect(result.trackNumber, isNull);
      expect(result.metadataTextScanned, -1700000000000);
    });
  });
}
