part of 'metadata_database.dart';

@DriftDatabase(
  tables: [
    Songs,
    SongRoots,
    SongPlayHistories,
    LyricsCaches,
    AcoustidCaches,
    ReleaseCoverCaches,
    LyricsTranslationCaches,
    ArtistCaches,
    ArtistImageCaches,
    ArtworkCaches,
    RemoteSongs,
    FolderEntries,
    RemoteLibraryCaches,
    LyricsHistories,
    SongRatings,
    ArtworkPalettes,
    ScrobbleQueues,
  ],
)
class MetadataDriftDatabase extends _$MetadataDriftDatabase {
  MetadataDriftDatabase._() : super(_openConnection());

  static final MetadataDriftDatabase instance = MetadataDriftDatabase._();

  @override
  int get schemaVersion => 56;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA busy_timeout = 5000');

      if (Platform.isIOS) {
        await _ensureIosDirectories();
        unawaited(
          healIosSandboxPaths().catchError((Object e, StackTrace st) {
            debugPrint('[PathMigration] Failed to heal iOS sandbox paths: $e\n$st');
          }),
        );
      }

      final migrator = createMigrator();
      for (final table in allTables) {
        final exists = await _tableExists(table.actualTableName);
        if (!exists) {
          debugPrint(
            '[Database] Table ${table.actualTableName} is missing, recreating...',
          );
          await migrator.createTable(table as TableInfo<Table, dynamic>);
        }
      }

      await _repairLegacyLyricsCacheRows();
      await _repairLegacyArtistCacheRows();
      await purgeLegacyAcoustIDCacheRows();
      // 删数据只在 freelist 留空洞，文件不会自己缩小，必须在这里主动回收。
      await _maintainDatabaseSpace();

      // folder_entries 需要按根批量删/查，rootPath 建索引。
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_folder_entries_root ON folder_entries(rootPath)',
      );

      // song_roots 主键以 song_path 打头，按 root_path 查归属必须另建索引。
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_song_roots_root ON song_roots(root_path)',
      );

      // Clean up sourceFlags (remove external flag 4 if combined with rootScan or systemMedia)
      if (await _columnExists('songs', 'sourceFlags')) {
        await customStatement('''
          UPDATE songs
          SET sourceFlags = sourceFlags - 4
          WHERE sourceFlags IS NOT NULL
            AND (sourceFlags & 3) != 0
            AND (sourceFlags & 4) != 0
        ''');
      }
    },
    onCreate: (m) async {
      // 必须在建表之前设置，才会写进库头。新库从此支持 incremental_vacuum，
      // 删除的页可以归还文件系统，不会像旧库那样只涨不缩。
      await customStatement('PRAGMA auto_vacuum = INCREMENTAL');
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await _addColumnIfMissing(m, 'songs', 'artworkWidth', 'INTEGER');
        await _addColumnIfMissing(m, 'songs', 'artworkHeight', 'INTEGER');
      }
      if (from < 3) {
        await _addColumnIfMissing(m, 'songs', 'trackNumber', 'INTEGER');
      }
      if (from < 4) {
        await _addColumnIfMissing(m, 'songs', 'themeColorsBlob', 'BLOB');
      }
      if (from < 5) {
        await _addColumnIfMissing(m, 'songs', 'waveformBlob', 'BLOB');
      }
      if (from < 6) {
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS lyrics_cache (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            cacheKey TEXT UNIQUE,
            filePath TEXT,
            title TEXT,
            artist TEXT,
            album TEXT,
            duration INTEGER,
            source TEXT,
            trackId INTEGER,
            score REAL,
            isSynced INTEGER,
            instrumental INTEGER,
            plainLyrics TEXT,
            syncedLyrics TEXT,
            syncedLinesJson TEXT,
            rawJson TEXT,
            updatedAtMillis INTEGER
          )
        ''');
      }
      if (from < 7) {
        await _addColumnIfMissing(m, 'songs', 'thumbnailPath', 'TEXT');
      }
      if (from < 8) {
        await _addColumnIfMissing(m, 'songs', 'lastModifiedTime', 'INTEGER');
      }
      if (from < 9) {
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS acoustid_cache (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            fingerprint TEXT UNIQUE,
            durationSeconds INTEGER,
            resultsJson TEXT,
            updatedAtMillis INTEGER
          )
        ''');
      }
      if (from < 10) {
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS release_cover_cache (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            releaseId TEXT UNIQUE,
            largeUrl TEXT,
            thumbnailUrl TEXT,
            updatedAtMillis INTEGER
          )
        ''');
      }
      if (from < 11) {
        await _addColumnIfMissing(m, 'songs', 'genres', 'TEXT');
      }
      if (from < 12) {
        await _addColumnIfMissing(m, 'songs', 'createdAt', 'INTEGER');
      }
      if (from < 13) {
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS lyrics_translation_cache (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            cacheKey TEXT,
            languageCode TEXT,
            translatedText TEXT,
            translatedLinesJson TEXT,
            provider TEXT,
            updatedAtMillis INTEGER,
            UNIQUE(cacheKey, languageCode)
          )
        ''');
      }
      if (from < 14) {
        await _addColumnIfMissing(m, 'lyrics_cache', 'cacheKey', 'TEXT');
      }
      if (from < 15) {
        await m.database.customStatement(
          'DROP TABLE IF EXISTS lyrics_translation_cache',
        );
        await m.database.customStatement('''
          CREATE TABLE lyrics_translation_cache (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            cacheKey TEXT,
            languageCode TEXT,
            translatedText TEXT,
            translatedLinesJson TEXT,
            provider TEXT,
            updatedAtMillis INTEGER,
            UNIQUE(cacheKey, languageCode)
          )
        ''');
      }
      if (from < 16) {
        await m.database.customStatement('DROP TABLE IF EXISTS acoustid_cache');
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS acoustid_cache (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            fingerprint TEXT UNIQUE,
            durationSeconds INTEGER,
            resultsJson TEXT,
            updatedAtMillis INTEGER
          )
        ''');
      }
      if (from < 17) {
        await _addColumnIfMissing(
          m,
          'lyrics_cache',
          'timelineOffsetMillis',
          'INTEGER',
        );
        await _repairLegacyLyricsCacheRows();
      }
      if (from < 18) {
        await _addColumnIfMissing(m, 'songs', 'metadataTextScanned', 'INTEGER');
        await _addColumnIfMissing(m, 'songs', 'metadataImgScanned', 'INTEGER');
      }
      if (from < 19) {
        await _addColumnIfMissing(m, 'songs', 'sourceFlags', 'INTEGER');
      }
      if (from < 20) {
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS artist_cache (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            queryKey TEXT UNIQUE,
            artistId TEXT,
            artistName TEXT,
            sortName TEXT,
            disambiguation TEXT,
            country TEXT,
            imageFileTitle TEXT,
            imageUrl TEXT,
            thumbnailUrl TEXT,
            areaName TEXT,
            beginDate TEXT,
            endDate TEXT,
            tagsJson TEXT,
            rawSearchJson TEXT,
            rawDetailJson TEXT,
            noData INTEGER,
            updatedAtMillis INTEGER
          )
        ''');
      }
      if (from < 21) {
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS artist_image_cache (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            artistId TEXT UNIQUE,
            imagePath TEXT,
            sourceUrl TEXT,
            width INTEGER,
            height INTEGER,
            updatedAtMillis INTEGER
          )
        ''');
      }
      if (from < 22) {
        await _addColumnIfMissing(
          m,
          'artist_cache',
          'imageFetchCompleted',
          'INTEGER',
        );
        await m.database.customStatement('''
          UPDATE artist_cache
          SET imageFetchCompleted = 0
          WHERE imageFetchCompleted IS NULL
        ''');
      }
      if (from < 23) {
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS song_play_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            songPath TEXT NOT NULL,
            playedAt INTEGER NOT NULL,
            playedDurationMillis INTEGER,
            songDurationMillis INTEGER,
            source TEXT
          )
        ''');
        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_song_play_history_song_path_played_at
          ON song_play_history(songPath, playedAt DESC)
        ''');
        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_song_play_history_played_at
          ON song_play_history(playedAt DESC)
        ''');
      }
      if (from < 24) {
        await _addColumnIfMissing(
          m,
          'songs',
          'lastSeenRootScanSessionId',
          'INTEGER',
        );
      }
      if (from < 25) {
        await _addColumnIfMissing(
          m,
          'songs',
          'lastSeenRootScanToken',
          'INTEGER',
        );
        await _addColumnIfMissing(m, 'songs', 'missingReason', 'TEXT');
        await _addColumnIfMissing(m, 'songs', 'deletedAt', 'INTEGER');
      }
      if (from < 27) {
        if (await _columnExists('songs', 'isSoftDeleted')) {
          final rows = await customSelect(
            '''
            SELECT thumbnailPath
            FROM songs
            WHERE isSoftDeleted = 1
              AND deletedAt IS NULL
            ''',
            readsFrom: {songs},
          ).get();
          final deletedAtMillis = DateTime.now().millisecondsSinceEpoch;
          await customStatement('''
            UPDATE songs
            SET deletedAt = $deletedAtMillis,
                thumbnailPath = NULL
            WHERE isSoftDeleted = 1
              AND deletedAt IS NULL
          ''');
          await _deleteThumbnailFiles(
            rows.map((row) => row.read<String?>('thumbnailPath')),
          );
        }
      }
      if (from < 28) {
        await _addColumnIfMissing(m, 'songs', 'isAppModified', 'INTEGER');
        await m.database.customStatement('''
          UPDATE songs
          SET isAppModified = 0
          WHERE isAppModified IS NULL
        ''');
      }
      if (from < 29) {
        await m.database.customStatement('ALTER TABLE lyrics_cache RENAME TO lyrics_cache_old;');
        await m.database.customStatement('''
          CREATE TABLE lyrics_cache (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            cacheKey TEXT NOT NULL,
            source TEXT NOT NULL,
            languageCode TEXT NOT NULL DEFAULT '',
            isSynced INTEGER NOT NULL,
            syncedLyrics TEXT,
            syncedLinesJson TEXT NOT NULL,
            timelineOffsetMillis INTEGER NOT NULL,
            updatedAtMillis INTEGER NOT NULL,
            UNIQUE(cacheKey, source, languageCode)
          )
        ''');
        await m.database.customStatement('''
          INSERT INTO lyrics_cache (
            id, cacheKey, source, languageCode, isSynced, syncedLyrics,
            syncedLinesJson, timelineOffsetMillis, updatedAtMillis
          )
          SELECT 
            id, cacheKey, source, '', isSynced, syncedLyrics,
            syncedLinesJson, timelineOffsetMillis, updatedAtMillis
          FROM lyrics_cache_old;
        ''');
        await m.database.customStatement('DROP TABLE lyrics_cache_old;');
      }
      if (from < 30) {
        await _addColumnIfMissing(m, 'songs', 'mediaId', 'INTEGER');
      }
      if (from < 32) {
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS remote_songs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            serverId TEXT NOT NULL,
            remoteId TEXT NOT NULL,
            virtualUri TEXT NOT NULL,
            title TEXT,
            album TEXT,
            artist TEXT,
            duration INTEGER,
            artworkPath TEXT,
            thumbnailPath TEXT,
            artworkWidth INTEGER,
            artworkHeight INTEGER,
            trackNumber INTEGER,
            themeColorsBlob BLOB,
            waveformBlob BLOB,
            coverArtId TEXT,
            suffix TEXT,
            bitRate INTEGER,
            cachedFilePath TEXT,
            createdAt INTEGER,
            updatedAt INTEGER,
            deletedAt INTEGER,
            UNIQUE(virtualUri)
          )
        ''');
        await m.database.customStatement('''
          CREATE INDEX IF NOT EXISTS idx_remote_songs_server_id
          ON remote_songs(serverId)
        ''');
      }
      if (from < 33) {
        await _addColumnIfMissing(m, 'songs', 'albumArtist', 'TEXT');
        await _addColumnIfMissing(m, 'remote_songs', 'albumArtist', 'TEXT');
      }
      if (from < 34) {
        final migrator = createMigrator();
        // v34 引入的是「目录级派生数据」表，v45 起由 folder_entries 承担。
        final exists = await _tableExists(folderEntries.actualTableName);
        if (!exists) {
          await migrator.createTable(folderEntries);
        }
      }
      if (from < 35) {
        await _addColumnIfMissing(m, 'songs', 'hasArtwork', 'INTEGER');
      }
      if (from < 36) {
        final migrator = createMigrator();
        final exists = await _tableExists(remoteLibraryCaches.actualTableName);
        if (!exists) {
          await migrator.createTable(remoteLibraryCaches);
        }
      }
      if (from < 37) {
        await _addColumnIfMissing(m, 'songs', 'bitrate', 'INTEGER');
        await _addColumnIfMissing(m, 'songs', 'sampleRate', 'INTEGER');
        await _addColumnIfMissing(m, 'songs', 'channels', 'INTEGER');
        await _addColumnIfMissing(m, 'songs', 'bitDepth', 'INTEGER');
        await _addColumnIfMissing(m, 'songs', 'format', 'TEXT');
        await _addColumnIfMissing(m, 'songs', 'codec', 'TEXT');
      }
      if (from < 38) {
        final exists = await _tableExists(lyricsHistories.actualTableName);
        if (!exists) {
          await m.createTable(lyricsHistories);
        }
      }
      if (from < 40) {
        await _migrateLyricsCacheToPathKey(m);
      }
      if (from < 41) {
        final exists = await _tableExists(songRatings.actualTableName);
        if (!exists) {
          await m.createTable(songRatings);
        }
      }
      if (from < 42) {
        await _addColumnIfMissing(m, 'songs', 'fileRating', 'INTEGER');
      }
      if (from < 43) {
        await _addColumnIfMissing(m, 'songs', 'year', 'INTEGER');
        await _addColumnIfMissing(m, 'remote_songs', 'year', 'INTEGER');
        await m.database.customStatement('''
          UPDATE songs
          SET metadataTextScanned = NULL
          WHERE metadataTextScanned IS NOT NULL
            AND (isAppModified = 0 OR isAppModified IS NULL)
        ''');
      }
      if (from < 44) {
        await m.database.customStatement('''
          UPDATE songs
          SET metadataTextScanned = NULL
          WHERE metadataTextScanned IS NOT NULL
            AND genres IS NULL
            AND (isAppModified = 0 OR isAppModified IS NULL)
        ''');
      }
      if (from < 45) {
        // folder_covers → folder_entries：目录级派生数据（统计 + 封面）收敛到一张表。
        // 统计列先留 0 且 statsValid = 0，作为「未知」标记，由本次启动后的扫描回填；
        // 封面列直接从旧表 + songs 表抄过来，保证升级后封面立刻可用。
        await m.database.customStatement('''
          CREATE TABLE IF NOT EXISTS folder_entries (
            folderPath TEXT NOT NULL,
            rootPath TEXT NOT NULL DEFAULT '',
            songCount INTEGER NOT NULL DEFAULT 0,
            totalDurationMs INTEGER NOT NULL DEFAULT 0,
            coverSongPath TEXT,
            coverThumbnailPath TEXT,
            coverArtworkPath TEXT,
            updatedAtMillis INTEGER NOT NULL,
            statsValid INTEGER NOT NULL DEFAULT 0,
            PRIMARY KEY (folderPath)
          )
        ''');
        if (await _tableExists('folder_covers')) {
          await m.database.customStatement('''
            INSERT OR IGNORE INTO folder_entries (
              folderPath, rootPath, songCount, totalDurationMs,
              coverSongPath, coverThumbnailPath, coverArtworkPath,
              updatedAtMillis, statsValid
            )
            SELECT
              c.folderPath,
              COALESCE((
                SELECT sr.root_path FROM song_roots sr
                WHERE sr.song_path = c.songPath LIMIT 1
              ), ''),
              0, 0,
              c.songPath,
              s.thumbnailPath,
              s.artworkPath,
              c.updatedAtMillis,
              0
            FROM folder_covers c
            LEFT JOIN songs s ON s.path = c.songPath
          ''');
          await m.database.customStatement('DROP TABLE IF EXISTS folder_covers');
        }
      }
      if (from < 47) {
        // 远程元数据「读了但没读全」的修复。
        //
        // 老版本把 TagLib 的截断结果当成解析成功：标题回落成文件名、艺术家/专辑
        // 是 Unknown、没有封面，但扫描标记写的是正数时间戳，于是浏览页与队列补全器
        // 都认为「已解析」，用户把文件下载到本地、刷新目录也不会再触发解析
        // （典型场景：OneDrive 占位文件第一次被浏览时还没脱水完）。
        //
        // 这里把这类行改成负数标记（= 没读全，见 remote_metadata_scan_state.dart），
        // 下次打开目录会自动重试；真读全了就写回正数，不再反复联网。
        await m.database.customStatement('''
          UPDATE songs
          SET metadataTextScanned = -1, metadataImgScanned = NULL
          WHERE (path LIKE 'smb://%' OR path LIKE 'webdav://%'
                 OR path LIKE 'jellyfin://%' OR path LIKE 'emby://%'
                 OR path LIKE 'subsonic://%')
            AND (artist IS NULL OR artist = '' OR artist = 'Unknown')
            AND (album IS NULL OR album = '' OR album = 'Unknown')
            AND (thumbnailPath IS NULL OR thumbnailPath = '')
            AND (isAppModified = 0 OR isAppModified IS NULL)
        ''');
      }
      if (from < 48) {
        // 歌词译文语言选择：每首歌记住"当前展示哪一种译文"。
        // 空串 = 跟随全局设置，因此老库不需要回填。
        //
        // 必须带上 `NOT NULL DEFAULT ''`：_addColumnIfMissing 只做裸 ALTER，
        // 否则既有行拿到 NULL，而 drift 生成的 LyricsCache 把该列当非空 String
        // 读取，一读就抛类型错误。
        await _addColumnIfMissing(
          m,
          'lyrics_cache',
          'selectedTranslationLanguage',
          "TEXT NOT NULL DEFAULT ''",
        );
      }
      if (from < 49) {
        // 删除从未被赋值过的 lyrics_cache.languageCode（「歌词本体语言」）。
        // 全项目没有任何构造点传过非空值，它唯一参与的「来源 + 语言」精确
        // 匹配分支因为这张表是 UNIQUE(cacheKey) 而不可能命中。
        await _dropLyricsCacheLanguageCodeColumn(m);
      }
      if (from < 50) {
        await _addColumnIfMissing(m, 'songs', 'trackLufs', 'REAL');
        await _addColumnIfMissing(m, 'songs', 'trackPeak', 'REAL');
        await _addColumnIfMissing(m, 'songs', 'albumLufs', 'REAL');
        await _addColumnIfMissing(m, 'songs', 'albumPeak', 'REAL');
        await _addColumnIfMissing(m, 'songs', 'loudnessSource', 'INTEGER');
        await _addColumnIfMissing(m, 'songs', 'loudnessAnalyzedAt', 'INTEGER');
      }
      if (from < 52) {
        await _repairCollapsedIpodLibraryUris();
      }
      if (from < 53) {
        await _addColumnIfMissing(m, 'songs', 'discNumber', 'INTEGER');
        await _addColumnIfMissing(m, 'songs', 'discTotal', 'INTEGER');
        await _addColumnIfMissing(m, 'remote_songs', 'discNumber', 'INTEGER');
        await _addColumnIfMissing(m, 'remote_songs', 'discTotal', 'INTEGER');
      }
      if (from < 54) {
        await _addColumnIfMissing(m, 'songs', 'videoCoverPath', 'TEXT');
      }
      if (from < 55) {
        await m.createTable(artworkPalettes);
      }
      if (from < 56) {
        await _addColumnIfMissing(
          m,
          'songs',
          'artworkSource',
          'INTEGER NOT NULL DEFAULT 0',
        );
        await _addColumnIfMissing(m, 'songs', 'artworkUpdatedAt', 'INTEGER');
        await m.database.customStatement('''
          UPDATE songs
          SET artworkSource = 3,
              artworkUpdatedAt = COALESCE(metadataImgScanned, lastModifiedTime, createdAt)
          WHERE videoCoverPath IS NOT NULL AND videoCoverPath != ''
        ''');
        await m.database.customStatement('''
          UPDATE songs
          SET artworkSource = 1,
              artworkUpdatedAt = COALESCE(metadataImgScanned, lastModifiedTime, createdAt)
          WHERE artworkPath IS NOT NULL AND artworkPath != ''
            AND (videoCoverPath IS NULL OR videoCoverPath = '')
        ''');
      }
    },
  );

  static String _legacyNormalizeText(String? value) {
    if (value == null) return '';
    var text = value.toLowerCase().trim();
    if (text.isEmpty) return '';

    text = text.replaceAll(RegExp(r'[\u2013\u2014]'), '-');
    text = text.replaceAll(RegExp(r'[\(\[\{（【][^\)\]\}）】]*[\)\]\}）】]'), ' ');
    text = text.replaceAll(RegExp(r'\b(feat|ft|featuring)\b.*$'), ' ');
    text = text.replaceAll(
      RegExp(
        r'\b(live|remaster(?:ed)?|radio edit|album version|instrumental|karaoke|mono|stereo|official audio|edit)\b',
      ),
      ' ',
    );
    text = text.replaceAll(RegExp(r'[\p{P}\p{S}]+', unicode: true), ' ');
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text;
  }

  static String _legacyNormalizeForKey(String? value) {
    return _legacyNormalizeText(value).replaceAll(' ', '_');
  }

  Future<void> _migrateLyricsCacheToPathKey(Migrator m) async {
    final exists = await _tableExists('lyrics_cache');
    if (!exists) return;

    // 0. 从 songs 表中构建旧缓存键前缀到真实规范化路径的映射表
    final legacyKeyToRealPath = <String, String>{};
    if (await _tableExists('songs')) {
      final songRows = await customSelect('SELECT path FROM songs WHERE path IS NOT NULL').get();
      for (final row in songRows) {
        final path = row.data['path'] as String?;
        if (path == null || path.trim().isEmpty) continue;
        final normPath = ScannerPathUtils.normalizePath(path);
        if (normPath.isEmpty) continue;

        final legacyKey = _legacyNormalizeForKey(path);
        if (legacyKey.isNotEmpty) {
          legacyKeyToRealPath[legacyKey] = normPath;
        }
      }
    }

    String resolveNormalizedKey(String rawKey) {
      if (rawKey.isEmpty) return '';
      final parts = rawKey.split('|');
      final firstPart = parts.first.trim();
      if (firstPart.isEmpty) return '';

      // 1) 优先检查是否命中 songs 表还原出的真实物理路径
      final mappedPath = legacyKeyToRealPath[firstPart];
      if (mappedPath != null && mappedPath.isNotEmpty) {
        return mappedPath;
      }

      // 2) 如果本身就是 URI 或物理路径格式，直接规范化
      return ScannerPathUtils.normalizeLyricCacheKey(firstPart);
    }

    // 1. 读取旧表所有数据并在内存中按规范化路径规整去重
    final rows = await customSelect('SELECT * FROM lyrics_cache').get();

    int getSourcePriority(String? s) {
      switch (s) {
        case 'manual_adjust':
          return 7;
        case 'external':
          return 6;
        case 'embedded':
          return 5;
        case 'ai_timeline':
          return 4;
        case 'ai_karaoke':
          return 3;
        case 'ai_generate':
          return 2;
        case 'ai':
          return 1;
        case 'lrclib':
          return 0;
        default:
          return -1;
      }
    }

    final bestByPath = <String, Map<String, dynamic>>{};
    for (final row in rows) {
      final data = Map<String, dynamic>.from(row.data);
      final rawKey = (data['cacheKey'] as String?) ?? '';
      final normKey = resolveNormalizedKey(rawKey);
      if (normKey.isEmpty) continue;

      data['cacheKey'] = normKey;
      final existing = bestByPath[normKey];
      if (existing == null) {
        bestByPath[normKey] = data;
      } else {
        final curPrio = getSourcePriority(data['source'] as String?);
        final existPrio = getSourcePriority(existing['source'] as String?);
        if (curPrio > existPrio) {
          bestByPath[normKey] = data;
        } else if (curPrio == existPrio) {
          final curTime = (data['updatedAtMillis'] as int?) ?? 0;
          final existTime = (existing['updatedAtMillis'] as int?) ?? 0;
          if (curTime > existTime) {
            bestByPath[normKey] = data;
          }
        }
      }
    }

    // 2. 创建新表并批量插入最佳记录
    await customStatement('DROP TABLE IF EXISTS lyrics_cache_new');
    await customStatement('''
      CREATE TABLE lyrics_cache_new (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cacheKey TEXT NOT NULL,
        source TEXT NOT NULL,
        languageCode TEXT NOT NULL DEFAULT '',
        isSynced INTEGER NOT NULL,
        syncedLyrics TEXT,
        syncedLinesJson TEXT NOT NULL,
        timelineOffsetMillis INTEGER NOT NULL,
        updatedAtMillis INTEGER NOT NULL,
        UNIQUE(cacheKey)
      )
    ''');

    for (final entry in bestByPath.values) {
      await customStatement(
        '''
        INSERT INTO lyrics_cache_new (
          cacheKey, source, languageCode, isSynced, syncedLyrics,
          syncedLinesJson, timelineOffsetMillis, updatedAtMillis
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        ''',
        [
          entry['cacheKey'],
          entry['source'] ?? 'lrclib',
          entry['languageCode'] ?? '',
          entry['isSynced'] ?? 0,
          entry['syncedLyrics'],
          entry['syncedLinesJson'] ?? '[]',
          entry['timelineOffsetMillis'] ?? 0,
          entry['updatedAtMillis'] ?? DateTime.now().millisecondsSinceEpoch,
        ],
      );
    }

    await customStatement('DROP TABLE lyrics_cache');
    await customStatement('ALTER TABLE lyrics_cache_new RENAME TO lyrics_cache');
    await customStatement('CREATE INDEX IF NOT EXISTS idx_lyrics_cache_key ON lyrics_cache(cacheKey)');

    // 3. 规整 lyrics_history 表
    if (await _tableExists('lyrics_history')) {
      final historyRows = await customSelect('SELECT * FROM lyrics_history').get();
      await customStatement('DROP TABLE IF EXISTS lyrics_history_new');
      await customStatement('''
        CREATE TABLE lyrics_history_new (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          cacheKey TEXT NOT NULL,
          actionType TEXT NOT NULL,
          description TEXT NOT NULL,
          lyrics TEXT NOT NULL,
          translation TEXT,
          timelineOffsetMillis INTEGER NOT NULL DEFAULT 0,
          createdAtMillis INTEGER NOT NULL
        )
      ''');
      for (final row in historyRows) {
        final data = row.data;
        final rawKey = (data['cacheKey'] as String?) ?? '';
        final normKey = resolveNormalizedKey(rawKey);
        if (normKey.isEmpty) continue;
        await customStatement(
          '''
          INSERT INTO lyrics_history_new (
            id, cacheKey, actionType, description, lyrics, translation, timelineOffsetMillis, createdAtMillis
          ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            data['id'],
            normKey,
            data['actionType'] ?? 'manual_edit',
            data['description'] ?? '',
            data['lyrics'] ?? '',
            data['translation'],
            data['timelineOffsetMillis'] ?? 0,
            data['createdAtMillis'] ?? DateTime.now().millisecondsSinceEpoch,
          ],
        );
      }
      await customStatement('DROP TABLE lyrics_history');
      await customStatement('ALTER TABLE lyrics_history_new RENAME TO lyrics_history');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_lyrics_history_key ON lyrics_history(cacheKey)');
    }

    // 4. 规整 lyrics_translation_cache 表
    if (await _tableExists('lyrics_translation_cache')) {
      final transRows = await customSelect('SELECT * FROM lyrics_translation_cache').get();
      await customStatement('DROP TABLE IF EXISTS lyrics_translation_cache_new');
      await customStatement('''
        CREATE TABLE lyrics_translation_cache_new (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          cacheKey TEXT NOT NULL,
          languageCode TEXT NOT NULL DEFAULT 'zh',
          translatedText TEXT NOT NULL,
          translatedLinesJson TEXT NOT NULL,
          provider TEXT,
          updatedAtMillis INTEGER NOT NULL,
          UNIQUE(cacheKey, languageCode)
        )
      ''');

      final bestTrans = <String, Map<String, dynamic>>{};
      for (final row in transRows) {
        final data = Map<String, dynamic>.from(row.data);
        final rawKey = (data['cacheKey'] as String?) ?? '';
        final normKey = resolveNormalizedKey(rawKey);
        if (normKey.isEmpty) continue;

        data['cacheKey'] = normKey;
        final lang = (data['languageCode'] as String?) ?? 'zh';
        final compoundKey = '$normKey\$$lang';
        final existing = bestTrans[compoundKey];
        if (existing == null) {
          bestTrans[compoundKey] = data;
        } else {
          final curTime = (data['updatedAtMillis'] as int?) ?? 0;
          final existTime = (existing['updatedAtMillis'] as int?) ?? 0;
          if (curTime >= existTime) {
            bestTrans[compoundKey] = data;
          }
        }
      }

      for (final data in bestTrans.values) {
        await customStatement(
          '''
          INSERT INTO lyrics_translation_cache_new (
            id, cacheKey, languageCode, translatedText, translatedLinesJson, provider, updatedAtMillis
          ) VALUES (?, ?, ?, ?, ?, ?, ?)
          ''',
          [
            data['id'],
            data['cacheKey'],
            data['languageCode'] ?? 'zh',
            data['translatedText'] ?? '',
            data['translatedLinesJson'] ?? '[]',
            data['provider'],
            data['updatedAtMillis'] ?? DateTime.now().millisecondsSinceEpoch,
          ],
        );
      }
      await customStatement('DROP TABLE lyrics_translation_cache');
      await customStatement('ALTER TABLE lyrics_translation_cache_new RENAME TO lyrics_translation_cache');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_lyrics_trans_key ON lyrics_translation_cache(cacheKey)');
    }
  }

  @visibleForTesting
  Future<void> repairCollapsedIpodLibraryUrisForTest() =>
      _repairCollapsedIpodLibraryUris();

  /// 修复历史版本因 `p.normalize` 误将 `ipod-library://` 折叠为单斜杠
  /// `ipod-library:/` 而写入数据库的路径。
  Future<void> _repairCollapsedIpodLibraryUris() async {
    const uniqueKeyTables = <(String, String)>[
      ('songs', 'path'),
      ('song_roots', 'song_path'),
      ('lyrics_cache', 'cacheKey'),
      ('lyrics_translation_cache', 'cacheKey'),
      ('song_ratings', 'songPath'),
    ];
    for (final (table, column) in uniqueKeyTables) {
      if (!await _tableExists(table)) continue;
      await customStatement('''
        UPDATE OR IGNORE $table
        SET $column = 'ipod-library://' || substr($column, 15)
        WHERE $column LIKE 'ipod-library:/%'
          AND $column NOT LIKE 'ipod-library://%'
      ''');
      await customStatement('''
        DELETE FROM $table
        WHERE $column LIKE 'ipod-library:/%'
          AND $column NOT LIKE 'ipod-library://%'
      ''');
    }

    const nonUniqueTables = <(String, String)>[
      ('song_play_history', 'songPath'),
      ('lyrics_history', 'cacheKey'),
      ('folder_entries', 'coverSongPath'),
      ('scrobble_queue', 'songPath'),
    ];
    for (final (table, column) in nonUniqueTables) {
      if (!await _tableExists(table)) continue;
      await customStatement('''
        UPDATE $table
        SET $column = 'ipod-library://' || substr($column, 15)
        WHERE $column LIKE 'ipod-library:/%'
          AND $column NOT LIKE 'ipod-library://%'
      ''');
    }
  }

  Future<void> _addColumnIfMissing(
    Migrator m,
    String table,
    String column,
    String sqlType,
  ) async {
    // 表不存在时不建列：PRAGMA table_info 对缺失的表返回空结果，
    // 若不加此判断会被误判成「列缺失」，进而对不存在的表执行 ALTER 直接抛异常。
    if (!await _tableExists(table)) {
      return;
    }
    if (await _columnExists(table, column)) {
      return;
    }
    await m.database.customStatement(
      'ALTER TABLE $table ADD COLUMN $column $sqlType',
    );
  }

  Future<bool> _columnExists(String table, String column) async {
    final rows = await customSelect('PRAGMA table_info($table)').get();
    return rows.any((row) => row.data['name'] == column);
  }

  /// schema 49：删除 `lyrics_cache.languageCode`。
  ///
  /// 不走 `Migrator.dropColumn` —— 它只在 SQLite 3.35+ 可用，而本项目没有
  /// 引入 `sqlite3_flutter_libs`（pubspec 里只有 sqlite3 的 Dart 绑定），
  /// Android 12 及更早的系统 SQLite 低于该版本，升级时会直接抛错。
  /// 这里统一走「建新表 → 拷贝 → 删旧表 → 换名」，全版本兼容。
  ///
  /// 幂等：列不存在（新库、已迁移库）时直接返回。
  Future<void> _dropLyricsCacheLanguageCodeColumn(Migrator m) async {
    if (!await _columnExists('lyrics_cache', 'languageCode')) return;

    await m.database.customStatement('''
      CREATE TABLE lyrics_cache_migrated (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cacheKey TEXT NOT NULL,
        source TEXT NOT NULL,
        selectedTranslationLanguage TEXT NOT NULL DEFAULT '',
        isSynced INTEGER NOT NULL,
        syncedLyrics TEXT,
        syncedLinesJson TEXT NOT NULL,
        timelineOffsetMillis INTEGER NOT NULL,
        updatedAtMillis INTEGER NOT NULL,
        UNIQUE(cacheKey)
      )
    ''');
    await m.database.customStatement('''
      INSERT INTO lyrics_cache_migrated (
        id, cacheKey, source, selectedTranslationLanguage,
        isSynced, syncedLyrics, syncedLinesJson,
        timelineOffsetMillis, updatedAtMillis
      )
      SELECT
        id, cacheKey, source, selectedTranslationLanguage,
        isSynced, syncedLyrics, syncedLinesJson,
        timelineOffsetMillis, updatedAtMillis
      FROM lyrics_cache
    ''');
    await m.database.customStatement('DROP TABLE lyrics_cache');
    await m.database.customStatement(
      'ALTER TABLE lyrics_cache_migrated RENAME TO lyrics_cache',
    );
  }

  Future<bool> _tableExists(String table) async {
    final rows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type='table' AND name = ?",
      variables: [Variable(table)],
    ).get();
    return rows.isNotEmpty;
  }

  Future<void> _repairLegacyLyricsCacheRows() async {
    if (!await _columnExists('lyrics_cache', 'timelineOffsetMillis')) {
      return;
    }

    await customStatement('''
      UPDATE lyrics_cache
      SET timelineOffsetMillis = 0
      WHERE timelineOffsetMillis IS NULL
    ''');
  }

  Future<void> _repairLegacyArtistCacheRows() async {
    if (await _columnExists('artist_cache', 'noData')) {
      await customStatement('''
        UPDATE artist_cache
        SET noData = 0
        WHERE noData IS NULL
      ''');
    }

    if (await _columnExists('artist_cache', 'imageFetchCompleted')) {
      await customStatement('''
        UPDATE artist_cache
        SET imageFetchCompleted = 0
        WHERE imageFetchCompleted IS NULL
      ''');
    }
  }

  Future<void> _deleteThumbnailFiles(Iterable<String?> thumbnailPaths) async {
    for (final thumbnailPath in thumbnailPaths) {
      await _deleteThumbnailFile(thumbnailPath);
    }
  }

  Future<void> _deleteThumbnailFile(String? thumbnailPath) async {
    final normalizedPath = thumbnailPath?.trim();
    if (normalizedPath == null || normalizedPath.isEmpty) {
      return;
    }

    try {
      // 避免当同一首歌曲在多个根目录里有副本时，因其中一个副本被清理而导致共用的缩略图文件被删掉。
      // 仅当没有其他有效（未被彻底删除）的歌曲记录引用该缩略图时，才物理删除文件。
      final query = select(songs)
        ..where((t) => t.thumbnailPath.equals(normalizedPath) & t.deletedAt.isNull());
      final count = await query.get().then((rows) => rows.length);
      if (count > 0) {
        return;
      }
    } catch (e) {
      debugPrint('[Database] Failed to query thumbnail reference count: $e');
    }

    try {
      final file = File(normalizedPath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint(
        '[Database] Failed to delete thumbnail file $normalizedPath: $e',
      );
    }
  }

  Stream<List<SongMetadata>> watchAllSongMetadata() {
    return customSelect(
      '''
      SELECT *
      FROM songs
      WHERE deletedAt IS NULL
      ORDER BY LOWER(path) ASC
      ''',
      readsFrom: {songs},
    ).watch().map(
      (rows) => rows.map(_songFromQueryRow).toList(growable: false),
    );
  }

  Future<List<SongMetadata>> getAllSongMetadata() async {
    final rows = await customSelect(
      '''
      SELECT *
      FROM songs
      WHERE deletedAt IS NULL
      ORDER BY LOWER(path) ASC
      ''',
      readsFrom: {songs},
    ).get();
    return rows.map(_songFromQueryRow).toList(growable: false);
  }

  Future<List<SongMetadata>> getSongsUnderPath(String rootPath) async {
    final normalized = _normalizePath(rootPath);
    if (normalized.isEmpty) return const [];
    if (normalized == 'system') {
      return getSystemMediaSongs();
    }
    if (normalized.startsWith('system/')) {
      final relativePath = normalized.substring('system/'.length);
      final separator = Platform.isWindows ? '\\' : '/';
      final prefixPattern = relativePath.endsWith(separator) ? '$relativePath%' : '$relativePath$separator%';
      final rows = await customSelect(
        '''
        SELECT *
        FROM songs
        WHERE (sourceFlags & ?) != 0
          AND (path = ? OR path LIKE ? OR path = ? OR path LIKE ?)
          AND deletedAt IS NULL
        ORDER BY LOWER(path) ASC
        ''',
        variables: [
          Variable(SongSourceFlags.systemMedia),
          Variable(relativePath),
          Variable(prefixPattern),
          Variable(normalized),
          Variable('$normalized%'),
        ],
        readsFrom: {songs},
      ).get();
      return rows.map(_songFromQueryRow).toList(growable: false);
    }

    if (RemoteMediaResolver.isRemoteUri(normalized)) {
      // 远程歌曲只写 songs、不写 song_roots，仍按虚拟 URI 前缀取。
      final prefixPattern =
          normalized.endsWith('/') ? '$normalized%' : '$normalized/%';
      final rows = await customSelect(
        '''
        SELECT *
        FROM songs
        WHERE (path = ? OR path LIKE ?)
          AND deletedAt IS NULL
        ORDER BY LOWER(path) ASC
        ''',
        variables: [Variable(normalized), Variable(prefixPattern)],
        readsFrom: {songs},
      ).get();
      return rows.map(_songFromQueryRow).toList(growable: false);
    }

    // 本地路径：归属以 song_roots 为准，不再仅凭路径前缀推断。
    // 路径前缀仍保留，是为了支持传入子目录（调用方确实会这么传）时收窄范围。
    final separator = Platform.isWindows ? '\\' : '/';
    final prefixPattern = normalized.endsWith(separator) ? '$normalized%' : '$normalized$separator%';
    final rows = await customSelect(
      '''
      SELECT s.*
      FROM songs s
      WHERE (s.path = ? OR s.path LIKE ?)
        AND s.deletedAt IS NULL
        AND EXISTS (
          SELECT 1 FROM song_roots sr
          WHERE sr.song_path = s.path
        )
      ORDER BY LOWER(s.path) ASC
      ''',
      variables: [Variable(normalized), Variable(prefixPattern)],
      readsFrom: {songs, songRoots},
    ).get();
    return rows.map(_songFromQueryRow).toList(growable: false);
  }

  Future<void> updateSongLoudness({
    required String path,
    double? trackLufs,
    double? trackPeak,
    double? albumLufs,
    double? albumPeak,
    required int loudnessSource,
    int? loudnessAnalyzedAt,
  }) async {
    final normalized = _normalizePath(path);
    if (normalized.isEmpty) return;
    final timestamp =
        loudnessAnalyzedAt ?? DateTime.now().millisecondsSinceEpoch;
    await (update(songs)..where((t) => t.path.equals(normalized))).write(
      SongsCompanion(
        trackLufs: Value(trackLufs),
        trackPeak: Value(trackPeak),
        albumLufs: Value(albumLufs),
        albumPeak: Value(albumPeak),
        loudnessSource: Value(loudnessSource),
        loudnessAnalyzedAt: Value(timestamp),
      ),
    );
  }

  Future<List<SongMetadata>> getLocalSongsNeedingLoudnessAnalysis({
    bool includeFailed = false,
  }) async {
    final condition = includeFailed
        ? '(loudnessSource IS NULL OR loudnessSource <= 0)'
        : '(loudnessSource IS NULL OR loudnessSource = 0)';
    final rows = await customSelect(
      '''
      SELECT *
      FROM songs
      WHERE deletedAt IS NULL
        AND $condition
      ORDER BY albumArtist ASC, album ASC, discNumber ASC, trackNumber ASC, path ASC
      ''',
      readsFrom: {songs},
    ).get();
    return rows
        .map(_songFromQueryRow)
        .where((song) => !RemoteMediaResolver.isRemoteUri(song.path))
        .toList(growable: false);
  }

  Future<({int total, int analyzed, int failed})> getLocalLoudnessStats() async {
    final rows = await customSelect(
      '''
      SELECT path, loudnessSource
      FROM songs
      WHERE deletedAt IS NULL
      ''',
      readsFrom: {songs},
    ).get();
    var total = 0;
    var analyzed = 0;
    var failed = 0;
    for (final row in rows) {
      final path = row.read<String?>('path');
      if (path == null || RemoteMediaResolver.isRemoteUri(path)) {
        continue;
      }
      total++;
      final source = row.read<int?>('loudnessSource');
      if (source != null && source > 0) {
        analyzed++;
      } else if (source != null && source < 0) {
        failed++;
      }
    }
    return (total: total, analyzed: analyzed, failed: failed);
  }

  Future<int> getSongCountUnderPath(String rootPath) async {
    final normalized = _normalizePath(rootPath);
    if (normalized.isEmpty) return 0;
    if (normalized.startsWith('system/')) {
      final relativePath = normalized.substring('system/'.length);
      final separator = Platform.isWindows ? '\\' : '/';
      final prefixPattern = relativePath.endsWith(separator) ? '$relativePath%' : '$relativePath$separator%';
      final row = await customSelect(
        '''
        SELECT COUNT(*) AS c
        FROM songs
        WHERE (sourceFlags & ?) != 0
          AND (path = ? OR path LIKE ? OR path = ? OR path LIKE ?)
          AND deletedAt IS NULL
        ''',
        variables: [
          Variable(SongSourceFlags.systemMedia),
          Variable(relativePath),
          Variable(prefixPattern),
          Variable(normalized),
          Variable('$normalized%'),
        ],
        readsFrom: {songs},
      ).getSingle();
      return row.read<int>('c');
    }

    if (RemoteMediaResolver.isRemoteUri(normalized)) {
      final prefixPattern =
          normalized.endsWith('/') ? '$normalized%' : '$normalized/%';
      final row = await customSelect(
        '''
        SELECT COUNT(*) AS c
        FROM songs
        WHERE (path = ? OR path LIKE ?)
          AND deletedAt IS NULL
        ''',
        variables: [Variable(normalized), Variable(prefixPattern)],
        readsFrom: {songs},
      ).getSingle();
      return row.read<int>('c');
    }

    final separator = Platform.isWindows ? '\\' : '/';
    final prefixPattern = normalized.endsWith(separator) ? '$normalized%' : '$normalized$separator%';
    final row = await customSelect(
      '''
      SELECT COUNT(*) AS c
      FROM songs s
      WHERE (s.path = ? OR s.path LIKE ?)
        AND s.deletedAt IS NULL
        AND EXISTS (
          SELECT 1 FROM song_roots sr
          WHERE sr.song_path = s.path
        )
      ''',
      variables: [Variable(normalized), Variable(prefixPattern)],
      readsFrom: {songs, songRoots},
    ).getSingle();
    return row.read<int>('c');
  }

  Future<int> getSongDurationUnderPath(String rootPath) async {
    final normalized = _normalizePath(rootPath);
    if (normalized.isEmpty) return 0;
    if (normalized.startsWith('system/')) {
      final relativePath = normalized.substring('system/'.length);
      final separator = Platform.isWindows ? '\\' : '/';
      final prefixPattern = relativePath.endsWith(separator) ? '$relativePath%' : '$relativePath$separator%';
      final row = await customSelect(
        '''
        SELECT SUM(duration) AS s
        FROM songs
        WHERE (sourceFlags & ?) != 0
          AND (path = ? OR path LIKE ? OR path = ? OR path LIKE ?)
          AND deletedAt IS NULL
        ''',
        variables: [
          Variable(SongSourceFlags.systemMedia),
          Variable(relativePath),
          Variable(prefixPattern),
          Variable(normalized),
          Variable('$normalized%'),
        ],
        readsFrom: {songs},
      ).getSingle();
      return row.read<int?>('s') ?? 0;
    }

    if (RemoteMediaResolver.isRemoteUri(normalized)) {
      final prefixPattern =
          normalized.endsWith('/') ? '$normalized%' : '$normalized/%';
      final row = await customSelect(
        '''
        SELECT SUM(duration) AS s
        FROM songs
        WHERE (path = ? OR path LIKE ?)
          AND deletedAt IS NULL
        ''',
        variables: [Variable(normalized), Variable(prefixPattern)],
        readsFrom: {songs},
      ).getSingle();
      return row.read<int?>('s') ?? 0;
    }

    final separator = Platform.isWindows ? '\\' : '/';
    final prefixPattern = normalized.endsWith(separator) ? '$normalized%' : '$normalized$separator%';
    final row = await customSelect(
      '''
      SELECT SUM(s.duration) AS s
      FROM songs s
      WHERE (s.path = ? OR s.path LIKE ?)
        AND s.deletedAt IS NULL
        AND EXISTS (
          SELECT 1 FROM song_roots sr
          WHERE sr.song_path = s.path
        )
      ''',
      variables: [Variable(normalized), Variable(prefixPattern)],
      readsFrom: {songs, songRoots},
    ).getSingle();
    return row.read<int?>('s') ?? 0;
  }

  /// 取 `rootPath` 下第一首**已带缩略图**的歌。
  ///
  /// 与 [getRepresentativeSongUnderPath] 的区别：后者读的是 `folder_entries`
  /// 的 `coverSongPath`，而远程扫描只写 `songs`、不写目录表，那条路对远程目录
  /// 恒为空。这里直接按路径前缀在 `songs` 里找，只用于给远程目录凑一张代表封面。
  Future<SongMetadata?> getFirstSongWithArtworkUnderPath(
    String rootPath,
  ) async {
    final normalized = _normalizePath(rootPath);
    if (normalized.isEmpty) return null;
    final separator = RemoteMediaResolver.isRemoteUri(normalized)
        ? '/'
        : (Platform.isWindows ? '\\' : '/');
    final prefixPattern =
        normalized.endsWith(separator) ? '$normalized%' : '$normalized$separator%';

    final rows = await customSelect(
      '''
      SELECT *
      FROM songs
      WHERE (path = ? OR path LIKE ?)
        AND thumbnailPath IS NOT NULL
        AND thumbnailPath <> ''
        AND deletedAt IS NULL
      ORDER BY LOWER(path) ASC
      LIMIT 1
      ''',
      variables: [Variable(normalized), Variable(prefixPattern)],
      readsFrom: {songs},
    ).get();
    if (rows.isEmpty) return null;
    return _songFromQueryRow(rows.first);
  }

  Future<SongMetadata?> getRepresentativeSongUnderPath(
    String rootPath, {
    SortCriteria criteria = SortCriteria.filename,
    SortOrder order = SortOrder.ascending,
  }) async {
    final normalized = _normalizePath(rootPath);
    if (normalized.isEmpty) return null;
    return getFolderRepresentativeMetadata(normalized);
  }

  Future<List<SongMetadata>> getSystemMediaSongs() async {
    final rows = await customSelect(
      '''
      SELECT *
      FROM songs
      WHERE (sourceFlags & ?) != 0
        AND deletedAt IS NULL
      ORDER BY path ASC
      ''',
      variables: [Variable(SongSourceFlags.systemMedia)],
      readsFrom: {songs},
    ).get();
    return rows.map(_songFromQueryRow).toList();
  }

  static String _escapeLikePattern(String input) =>
      input.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  Future<List<SongMetadata>> searchSongs(
    String query, {
    String? folderPath,
  }) async {
    final pattern = '%${_escapeLikePattern(query)}%';
    if (folderPath != null && folderPath.isNotEmpty) {
      final normalizedFolder = _normalizePath(folderPath);
      if (normalizedFolder == 'system') {
        final rows = await customSelect(
          '''
          SELECT *
          FROM songs
          WHERE (sourceFlags & ?) != 0
            AND (title LIKE ? ESCAPE '\\' OR artist LIKE ? ESCAPE '\\' OR album LIKE ? ESCAPE '\\' OR path LIKE ? ESCAPE '\\')
            AND deletedAt IS NULL
          ORDER BY LOWER(path) ASC
          ''',
          variables: [
            Variable(SongSourceFlags.systemMedia),
            Variable(pattern),
            Variable(pattern),
            Variable(pattern),
            Variable(pattern),
          ],
          readsFrom: {songs},
        ).get();
        return rows.map(_songFromQueryRow).toList(growable: false);
      } else if (normalizedFolder.startsWith('system/')) {
        final relativePath = normalizedFolder.substring('system/'.length);
        final separator = Platform.isWindows ? '\\' : '/';
        final prefixPattern = relativePath.endsWith(separator)
            ? '$relativePath%'
            : '$relativePath$separator%';
        final rows = await customSelect(
          '''
          SELECT *
          FROM songs
          WHERE (sourceFlags & ?) != 0
            AND (path = ? OR path LIKE ? OR path = ? OR path LIKE ?)
            AND (title LIKE ? ESCAPE '\\' OR artist LIKE ? ESCAPE '\\' OR album LIKE ? ESCAPE '\\' OR path LIKE ? ESCAPE '\\')
            AND deletedAt IS NULL
          ORDER BY LOWER(path) ASC
          ''',
          variables: [
            Variable(SongSourceFlags.systemMedia),
            Variable(relativePath),
            Variable(prefixPattern),
            Variable(normalizedFolder),
            Variable('$normalizedFolder%'),
            Variable(pattern),
            Variable(pattern),
            Variable(pattern),
            Variable(pattern),
          ],
          readsFrom: {songs},
        ).get();
        return rows.map(_songFromQueryRow).toList(growable: false);
      } else {
        final separator = Platform.isWindows ? '\\' : '/';
        final prefixPattern = normalizedFolder.endsWith(separator)
            ? '$normalizedFolder%'
            : '$normalizedFolder$separator%';
        final rows = await customSelect(
          '''
          SELECT *
          FROM songs
          WHERE (path = ? OR path LIKE ?)
            AND (title LIKE ? ESCAPE '\\' OR artist LIKE ? ESCAPE '\\' OR album LIKE ? ESCAPE '\\' OR path LIKE ? ESCAPE '\\')
            AND deletedAt IS NULL
          ORDER BY LOWER(path) ASC
          ''',
          variables: [
            Variable(normalizedFolder),
            Variable(prefixPattern),
            Variable(pattern),
            Variable(pattern),
            Variable(pattern),
            Variable(pattern),
          ],
          readsFrom: {songs},
        ).get();
        return rows.map(_songFromQueryRow).toList(growable: false);
      }
    }

    final rows = await customSelect(
      '''
      SELECT *
      FROM songs
      WHERE (title LIKE ? ESCAPE '\\' OR artist LIKE ? ESCAPE '\\' OR album LIKE ? ESCAPE '\\' OR path LIKE ? ESCAPE '\\')
        AND deletedAt IS NULL
      ORDER BY LOWER(path) ASC
      ''',
      variables: [
        Variable(pattern),
        Variable(pattern),
        Variable(pattern),
        Variable(pattern),
      ],
      readsFrom: {songs},
    ).get();
    return rows.map(_songFromQueryRow).toList(growable: false);
  }

  Future<List<String>> searchFolderPaths(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final pattern = '%${_escapeLikePattern(trimmed)}%';
    final rows = await customSelect(
      '''
      SELECT DISTINCT path
      FROM songs
      WHERE path LIKE ? ESCAPE '\\'
        AND deletedAt IS NULL
      ORDER BY LOWER(path) ASC
      ''',
      variables: [Variable(pattern)],
      readsFrom: {songs},
    ).get();

    final distinctDirs = <String>{};
    final lowercaseQuery = trimmed.toLowerCase();

    for (final row in rows) {
      final filePath = row.read<String>('path');
      var dirPath = p.dirname(filePath);
      while (dirPath.isNotEmpty && dirPath != p.rootPrefix(dirPath)) {
        final dirName = p.basename(dirPath);
        if (dirName.toLowerCase().contains(lowercaseQuery)) {
          distinctDirs.add(dirPath);
        }
        final parent = p.dirname(dirPath);
        if (parent == dirPath) break;
        dirPath = parent;
      }
    }
    return distinctDirs.toList(growable: false);
  }

  Stream<SongMetadata?> watchSongMetadata(String path) {
    final normalizedPath = _normalizePath(path);
    if (normalizedPath.isEmpty) {
      return Stream<SongMetadata?>.value(null);
    }
    if (RemoteMediaResolver.isRemoteUri(normalizedPath)) {
      return customSelect(
        '''
        SELECT *
        FROM remote_songs
        WHERE virtualUri = ?
          AND deletedAt IS NULL
        LIMIT 1
        ''',
        variables: [Variable(normalizedPath)],
        readsFrom: {remoteSongs},
      ).watchSingleOrNull().map(
        (row) => row == null ? null : _songFromRemoteRow(row),
      );
    }
    return customSelect(
      '''
      SELECT *
      FROM songs
      WHERE path = ?
        AND deletedAt IS NULL
      LIMIT 1
      ''',
      variables: [Variable(normalizedPath)],
      readsFrom: {songs},
    ).watchSingleOrNull().map(
      (row) => row == null ? null : _songFromQueryRow(row),
    );
  }

  Future<SongMetadata?> getRemoteSongMetadata(String virtualUri) async {
    final normalized = virtualUri.trim();
    if (normalized.isEmpty) return null;
    var row = await customSelect(
      '''
      SELECT *
      FROM remote_songs
      WHERE virtualUri = ?
        AND deletedAt IS NULL
      LIMIT 1
      ''',
      variables: [Variable(normalized)],
      readsFrom: {remoteSongs},
    ).getSingleOrNull();

    if (row == null) {
      String decoded = normalized;
      try {
        decoded = Uri.decodeFull(normalized);
      } catch (_) {}
      final encoded = Uri.encodeFull(normalized);
      final fallbackUri = decoded != normalized ? decoded : encoded;
      if (fallbackUri != normalized) {
        row = await customSelect(
          '''
          SELECT *
          FROM remote_songs
          WHERE virtualUri = ?
            AND deletedAt IS NULL
          LIMIT 1
          ''',
          variables: [Variable(fallbackUri)],
          readsFrom: {remoteSongs},
        ).getSingleOrNull();
      }
    }
    return row == null ? null : _songFromRemoteRow(row);
  }

  Future<SongMetadata?> getSongMetadata(String path) async {
    final normalizedPath = _normalizePath(path);
    if (normalizedPath.isEmpty) {
      return null;
    }
    final row = await customSelect(
      '''
      SELECT *
      FROM songs
      WHERE path = ?
        AND deletedAt IS NULL
      LIMIT 1
      ''',
      variables: [Variable(normalizedPath)],
      readsFrom: {songs},
    ).getSingleOrNull();
    if (row != null) {
      return _songFromQueryRow(row);
    }
    if (RemoteMediaResolver.isRemoteUri(normalizedPath)) {
      return getRemoteSongMetadata(normalizedPath);
    }
    return null;
  }

  Future<Map<String, SongMetadata>> getSongMetadataByPaths(
    Iterable<String> paths,
  ) async {
    final normalizedPaths = paths
        .map(_normalizePath)
        .where((path) => path.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (normalizedPaths.isEmpty) {
      return {};
    }

    final localPaths = <String>[];
    final remotePaths = <String>[];
    for (final p in normalizedPaths) {
      if (RemoteMediaResolver.isRemoteUri(p)) {
        remotePaths.add(p);
      } else {
        localPaths.add(p);
      }
    }

    final result = LinkedHashMap<String, SongMetadata>(
      equals: (a, b) => _pathLookupKey(a) == _pathLookupKey(b),
      hashCode: (a) => _pathLookupKey(a).hashCode,
    );
    const batchSize = 500;
    await transaction(() async {
      for (var i = 0; i < localPaths.length; i += batchSize) {
        if (i > 0 && i % 2000 == 0) {
          await Future<void>.delayed(Duration.zero);
        }
        final chunk = localPaths.sublist(
          i,
          i + batchSize > localPaths.length
              ? localPaths.length
              : i + batchSize,
        );
        final rows = await customSelect(
          '''
          SELECT *
          FROM songs
          WHERE path IN (${List.filled(chunk.length, '?').join(', ')})
            AND deletedAt IS NULL
          ''',
          variables: chunk.map(Variable.new).toList(growable: false),
          readsFrom: {songs},
        ).get();

        for (final row in rows) {
          final rowPath = row.read<String>('path');
          result[rowPath] = _songFromQueryRow(row);
        }
      }

      for (var i = 0; i < remotePaths.length; i += batchSize) {
        if (i > 0 && i % 2000 == 0) {
          await Future<void>.delayed(Duration.zero);
        }
        final chunk = remotePaths.sublist(
          i,
          i + batchSize > remotePaths.length
              ? remotePaths.length
              : i + batchSize,
        );
        final rows = await customSelect(
          '''
          SELECT *
          FROM remote_songs
          WHERE virtualUri IN (${List.filled(chunk.length, '?').join(', ')})
            AND deletedAt IS NULL
          ''',
          variables: chunk.map(Variable.new).toList(growable: false),
          readsFrom: {remoteSongs},
        ).get();

        for (final row in rows) {
          final rowUri = row.read<String>('virtualUri');
          result[rowUri] = _songFromRemoteRow(row);
        }
      }
    });
    return result;
  }

  Future<List<SongMetadata>> findRemoteSongsByRemoteId(String remoteId) async {
    final cleanRemoteId = remoteId.trim();
    if (cleanRemoteId.isEmpty) return [];
    final withSlash = cleanRemoteId.startsWith('/') ? cleanRemoteId : '/$cleanRemoteId';
    final withoutSlash = cleanRemoteId.startsWith('/') ? cleanRemoteId.substring(1) : cleanRemoteId;
    final lastComponent = cleanRemoteId.contains('/') ? cleanRemoteId.split('/').last : cleanRemoteId;
    final suffixPattern = '%/$lastComponent';

    final rows = await customSelect(
      '''
      SELECT *
      FROM remote_songs
      WHERE (remoteId = ? OR remoteId = ? OR remoteId LIKE ? OR virtualUri LIKE ?)
        AND deletedAt IS NULL
      LIMIT 10
      ''',
      variables: [
        Variable(withSlash),
        Variable(withoutSlash),
        Variable(suffixPattern),
        Variable(suffixPattern),
      ],
      readsFrom: {remoteSongs},
    ).get();
    return rows.map(_songFromRemoteRow).toList(growable: false);
  }

  /// 按标题 + 艺术家查歌。
  ///
  /// [artist] 为空时退化为只按标题查（调用方没有艺术家信息，不能因此排除）。
  /// 给了 [artist] 时，SQL 里必须真的过滤 —— 此前的实现只按标题查、用 artist
  /// 给结果排个序，导致同名不同艺术家、时长又接近时错配到别人的歌上。这是
  /// 歌单同步的最后一层匹配兜底，错得最隐蔽。
  ///
  /// 艺术家比较用双向 `LIKE`：`A feat. B` 与 `A, B` 这类写法差异下，全等会
  /// 漏配。艺术家为空的本地记录不排除（老库可能没写 artist）。
  Future<List<SongMetadata>> findSongsByTitleAndArtist({
    required String title,
    String? artist,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return [];

    final cleanArtist = (artist ?? '').trim().toLowerCase();
    final hasArtistFilter = cleanArtist.isNotEmpty;

    final artistClause = hasArtistFilter
        ? '''
          AND (
            artist IS NULL
            OR TRIM(artist) = ''
            OR LOWER(artist) LIKE ?
            OR ? LIKE '%' || LOWER(artist) || '%'
          )'''
        : '';

    final titleVariable = Variable(cleanTitle.toLowerCase());
    final variables = hasArtistFilter
        ? [
            titleVariable,
            Variable('%$cleanArtist%'),
            Variable(cleanArtist),
          ]
        : [titleVariable];

    final localRows = await customSelect(
      '''
      SELECT *
      FROM songs
      WHERE LOWER(title) = ?
        AND deletedAt IS NULL
        $artistClause
      LIMIT 10
      ''',
      variables: variables,
      readsFrom: {songs},
    ).get();

    final results = localRows.map(_songFromQueryRow).toList();

    final remoteRows = await customSelect(
      '''
      SELECT *
      FROM remote_songs
      WHERE LOWER(title) = ?
        AND deletedAt IS NULL
        $artistClause
      LIMIT 10
      ''',
      variables: variables,
      readsFrom: {remoteSongs},
    ).get();

    results.addAll(remoteRows.map(_songFromRemoteRow));

    return results;
  }

  Future<void> insertOrUpdateRemoteSong(
    SongMetadata song, {
    String? coverArtId,
    String? suffix,
    int? bitRate,
    String? cachedFilePath,
  }) async {
    final virtualUri = song.path.trim();
    if (virtualUri.isEmpty) return;

    final existing = await (select(remoteSongs)
          ..where((t) => t.virtualUri.equals(virtualUri))
          ..limit(1))
        .getSingleOrNull();

    final companion = _remoteSongCompanion(
      song,
      coverArtId: coverArtId ?? existing?.coverArtId,
      suffix: suffix ?? existing?.suffix,
      bitRate: bitRate ?? existing?.bitRate,
      cachedFilePath: cachedFilePath ?? existing?.cachedFilePath,
    );

    if (existing != null) {
      await (update(remoteSongs)
            ..where((t) => t.virtualUri.equals(existing.virtualUri)))
          .write(companion);
      return;
    }

    await into(remoteSongs).insert(companion);
  }

  Future<void> deleteRemoteSongsByServerId(String serverId) async {
    final cleanServerId = serverId.trim();
    if (cleanServerId.isEmpty) return;
    final lowerServerId = cleanServerId.toLowerCase();

    final rows = await (select(remoteSongs)
          ..where((t) =>
              t.serverId.equals(cleanServerId) |
              t.serverId.equals(lowerServerId)))
        .get();
    await _deleteThumbnailFiles(rows.map((r) => r.thumbnailPath));

    await (delete(remoteSongs)
          ..where((t) =>
              t.serverId.equals(cleanServerId) |
              t.serverId.equals(lowerServerId)))
        .go();
  }

  Future<List<SongMetadata>> getRemoteSongsByServerId(String serverId) async {
    final cleanServerId = serverId.trim();
    if (cleanServerId.isEmpty) return const [];
    final lowerServerId = cleanServerId.toLowerCase();

    final rows = await (select(remoteSongs)
          ..where((t) =>
              (t.serverId.equals(cleanServerId) |
                  t.serverId.equals(lowerServerId)) &
              t.deletedAt.isNull()))
        .get();
    return rows.map(_songFromRemoteTableRow).toList(growable: false);
  }

  Future<void> insertOrUpdateSong(
    SongMetadata song, {
    int? rootScanSessionId,
  }) async {
    final normalizedPath = _normalizePath(song.path);
    if (normalizedPath.isEmpty) return;

    final isIndexedRemote = (song.sourceFlags != null &&
        (song.sourceFlags! & SongSourceFlags.remote) != 0);

    if (RemoteMediaResolver.isRemoteUri(normalizedPath) && !isIndexedRemote) {
      await insertOrUpdateRemoteSong(song.copyWith(path: normalizedPath));
      return;
    }

    // 这次读只服务两件「必须先读」的事：sourceFlags 合并、整行写入告警。
    // 千万不能拿它当「要不要 insert」的判据，见下面的 upsert 注释。
    final existing =
        await (select(songs)
              ..where((t) => t.path.equals(normalizedPath))
              ..limit(1))
            .getSingleOrNull();
    final mergedSourceFlags = _mergeSourceFlags(
      existing?.sourceFlags,
      song.sourceFlags,
    );

    final updatedSong = song.copyWith(
      path: normalizedPath,
      sourceFlags: mergedSourceFlags,
    );

    if (existing != null) {
      _debugWarnColumnWipe(
        source: 'insertOrUpdateSong',
        path: normalizedPath,
        before: _songFromTableRow(existing),
        after: updatedSong,
      );
    }

    final companion = _songCompanion(
      updatedSong,
      lastSeenRootScanSessionId: rootScanSessionId,
    );

    // 【必须 upsert，不能「读到 null 就 insert」】
    // 「读 → 写」之间没有事务：启动期 scanSystemMedia() 会被权限检查、scan()、
    // 媒体观察者等多条入口各触发一次，每次都以 4 路并发重读全部系统媒体条目。
    // 两个并发任务同时读到 null 时，后写的那次直接撞 UNIQUE(path)，抛
    // SqliteException(2067)，整条元数据被丢弃（processMetadata 会 catch 成 null）。
    // 交给 SQLite 自己判冲突，与 insertOrUpdateSongsMerged 保持一致。
    await into(songs).insert(
      companion,
      onConflict: DoUpdate((old) => companion, target: [songs.path]),
    );
  }

  Future<void> insertOrUpdateSongsMerged(
    Iterable<SongMetadata> songsList, {
    int? rootScanSessionId,
  }) async {
    final dedupedByPath = <String, SongMetadata>{};
    for (final song in songsList) {
      final normalizedPath = _normalizePath(song.path);
      if (normalizedPath.isEmpty) continue;
      dedupedByPath[_pathLookupKey(normalizedPath)] = song.copyWith(
        path: normalizedPath,
      );
    }

    final normalizedSongs = dedupedByPath.values.toList(growable: false);
    if (normalizedSongs.isEmpty) return;
    final existingRows =
        await (select(songs)..where(
              (t) => t.path.isIn(
                normalizedSongs.map((song) => song.path).toList(),
              ),
            ))
            .get();
    final existingByPath = {
      for (final row in existingRows)
        _pathLookupKey(row.path): _songFromTableRow(row),
    };

    await transaction(() async {
      for (final song in normalizedSongs) {
        final existing = existingByPath[_pathLookupKey(song.path)];
        if (existing != null) {
          _debugWarnColumnWipe(
            source: 'insertOrUpdateSongsMerged',
            path: song.path,
            before: existing,
            after: song,
          );
        }
        final mergedCompanion = _songCompanion(
          song.copyWith(
            sourceFlags: _mergeSourceFlags(
              existing?.sourceFlags,
              song.sourceFlags,
            ),
          ),
          lastSeenRootScanSessionId: rootScanSessionId,
        );
        await into(songs).insert(
          mergedCompanion,
          onConflict: DoUpdate((old) => mergedCompanion, target: [songs.path]),
        );
      }
    });
  }

  Future<void> recordSongPlayback({
    required String songPath,
    required int playedAt,
    int? playedDurationMillis,
    int? songDurationMillis,
    String? source,
  }) async {
    final normalizedPath = _normalizePath(songPath);
    if (normalizedPath.isEmpty) return;

    await into(songPlayHistories).insert(
      SongPlayHistoriesCompanion.insert(
        songPath: normalizedPath,
        playedAt: playedAt,
        playedDurationMillis: Value(playedDurationMillis),
        songDurationMillis: Value(songDurationMillis),
        source: Value(source?.trim().isEmpty == true ? null : source?.trim()),
      ),
    );
  }

  Stream<List<LibraryInsightSongRecord>> watchRecentlyAddedSongs({
    int? startAtMillis,
    int? limit = 500,
  }) {
    final buffer = StringBuffer()
      ..writeln('SELECT')
      ..writeln('  s.id,')
      ..writeln('  s.path,')
      ..writeln('  s.title,')
      ..writeln('  s.album,')
      ..writeln('  s.artist,')
      ..writeln('  s.duration,')
      ..writeln('  s.artworkPath,')
      ..writeln('  s.thumbnailPath,')
      ..writeln('  s.videoCoverPath,')
      ..writeln('  s.artworkWidth,')
      ..writeln('  s.artworkHeight,')
      ..writeln('  s.trackNumber,')
      ..writeln('  s.sourceFlags,')
      ..writeln('  s.themeColorsBlob,')
      ..writeln('  s.waveformBlob,')
      ..writeln('  s.lastModifiedTime,')
      ..writeln('  s.metadataTextScanned,')
      ..writeln('  s.metadataImgScanned,')
      ..writeln('  s.createdAt,')
      ..writeln('  s.genres,')
      ..writeln('  s.isAppModified,')
      ..writeln('  s.artworkSource,')
      ..writeln('  s.artworkUpdatedAt,')
      ..writeln('  0 AS playCount,')
      ..writeln('  NULL AS lastPlayedAt')
      ..writeln('FROM songs s')
      ..writeln('WHERE s.createdAt IS NOT NULL')
      ..writeln('  AND s.deletedAt IS NULL');

    final variables = <Variable<Object>>[];
    if (startAtMillis != null) {
      buffer.writeln('  AND s.createdAt >= ?');
      variables.add(Variable.withInt(startAtMillis));
    }

    buffer
      ..writeln('ORDER BY s.createdAt DESC,')
      ..writeln("LOWER(COALESCE(s.title, '')) ASC,")
      ..writeln('LOWER(s.path) ASC');

    if (limit != null && limit > 0) {
      buffer.writeln('LIMIT ?');
      variables.add(Variable.withInt(limit));
    }

    return customSelect(
      buffer.toString(),
      variables: variables,
      readsFrom: {songs},
    ).watch().map(
      (rows) => rows
          .map((row) => _libraryInsightSongRecordFromRow(row))
          .toList(growable: false),
    );
  }

  Stream<List<LibraryInsightSongRecord>> watchMostPlayedSongs({
    int? startAtMillis,
    int? limit = 500,
  }) {
    final buffer = StringBuffer()
      ..writeln('SELECT')
      ..writeln('  s.id,')
      ..writeln('  s.path,')
      ..writeln('  s.title,')
      ..writeln('  s.album,')
      ..writeln('  s.artist,')
      ..writeln('  s.duration,')
      ..writeln('  s.artworkPath,')
      ..writeln('  s.thumbnailPath,')
      ..writeln('  s.videoCoverPath,')
      ..writeln('  s.artworkWidth,')
      ..writeln('  s.artworkHeight,')
      ..writeln('  s.trackNumber,')
      ..writeln('  s.sourceFlags,')
      ..writeln('  s.themeColorsBlob,')
      ..writeln('  s.waveformBlob,')
      ..writeln('  s.lastModifiedTime,')
      ..writeln('  s.metadataTextScanned,')
      ..writeln('  s.metadataImgScanned,')
      ..writeln('  s.createdAt,')
      ..writeln('  s.genres,')
      ..writeln('  s.isAppModified,')
      ..writeln('  s.artworkSource,')
      ..writeln('  s.artworkUpdatedAt,')
      ..writeln('  COUNT(h.id) AS playCount,')
      ..writeln('  MAX(h.playedAt) AS lastPlayedAt')
      ..writeln('FROM songs s')
      ..writeln('JOIN song_play_history h ON h.songPath = s.path')
      ..writeln('WHERE s.deletedAt IS NULL');

    final variables = <Variable<Object>>[];
    if (startAtMillis != null) {
      buffer.writeln('  AND h.playedAt >= ?');
      variables.add(Variable.withInt(startAtMillis));
    }

    buffer
      ..writeln('GROUP BY s.path')
      ..writeln('ORDER BY playCount DESC,')
      ..writeln('lastPlayedAt DESC,')
      ..writeln("LOWER(COALESCE(s.title, '')) ASC,")
      ..writeln('LOWER(s.path) ASC');

    if (limit != null && limit > 0) {
      buffer.writeln('LIMIT ?');
      variables.add(Variable.withInt(limit));
    }

    return customSelect(
      buffer.toString(),
      variables: variables,
      readsFrom: {songs, songPlayHistories},
    ).watch().map(
      (rows) => rows
          .map((row) => _libraryInsightSongRecordFromRow(row))
          .toList(growable: false),
    );
  }

  Stream<List<LibraryInsightSongRecord>> watchRecentlyPlayedSongs({
    int? startAtMillis,
    int? limit = 500,
  }) {
    final buffer = StringBuffer()
      ..writeln('SELECT')
      ..writeln('  s.id,')
      ..writeln('  s.path,')
      ..writeln('  s.title,')
      ..writeln('  s.album,')
      ..writeln('  s.artist,')
      ..writeln('  s.duration,')
      ..writeln('  s.artworkPath,')
      ..writeln('  s.thumbnailPath,')
      ..writeln('  s.videoCoverPath,')
      ..writeln('  s.artworkWidth,')
      ..writeln('  s.artworkHeight,')
      ..writeln('  s.trackNumber,')
      ..writeln('  s.sourceFlags,')
      ..writeln('  s.themeColorsBlob,')
      ..writeln('  s.waveformBlob,')
      ..writeln('  s.lastModifiedTime,')
      ..writeln('  s.metadataTextScanned,')
      ..writeln('  s.metadataImgScanned,')
      ..writeln('  s.createdAt,')
      ..writeln('  s.genres,')
      ..writeln('  s.isAppModified,')
      ..writeln('  s.artworkSource,')
      ..writeln('  s.artworkUpdatedAt,')
      ..writeln('  COUNT(h.id) AS playCount,')
      ..writeln('  MAX(h.playedAt) AS lastPlayedAt')
      ..writeln('FROM songs s')
      ..writeln('JOIN song_play_history h ON h.songPath = s.path')
      ..writeln('WHERE s.deletedAt IS NULL');

    final variables = <Variable<Object>>[];
    if (startAtMillis != null) {
      buffer.writeln('  AND h.playedAt >= ?');
      variables.add(Variable.withInt(startAtMillis));
    }

    buffer
      ..writeln('GROUP BY s.path')
      ..writeln('ORDER BY lastPlayedAt DESC,')
      ..writeln("LOWER(COALESCE(s.title, '')) ASC,")
      ..writeln('LOWER(s.path) ASC');

    if (limit != null && limit > 0) {
      buffer.writeln('LIMIT ?');
      variables.add(Variable.withInt(limit));
    }

    return customSelect(
      buffer.toString(),
      variables: variables,
      readsFrom: {songs, songPlayHistories},
    ).watch().map(
      (rows) => rows
          .map((row) => _libraryInsightSongRecordFromRow(row))
          .toList(growable: false),
    );
  }

  Future<void> deleteSongByPath(String path) async {
    final normalizedPath = _normalizePath(path);
    if (normalizedPath.isEmpty) return;

    final row =
        await (select(songs)
              ..where((t) => t.path.equals(normalizedPath))
              ..limit(1))
            .getSingleOrNull();
    if (row != null) {
      await (update(songs)..where((t) => t.path.equals(normalizedPath))).write(
        SongsCompanion(
          deletedAt: Value(DateTime.now().millisecondsSinceEpoch),
          thumbnailPath: const Value(null),
        ),
      );
      await _deleteThumbnailFile(row.thumbnailPath);
    }

    if (RemoteMediaResolver.isRemoteUri(normalizedPath)) {
      final remoteRow = await (select(remoteSongs)
            ..where((t) => t.virtualUri.equals(normalizedPath))
            ..limit(1))
          .getSingleOrNull();
      if (remoteRow != null) {
        await (update(remoteSongs)
              ..where((t) => t.virtualUri.equals(normalizedPath)))
            .write(
          RemoteSongsCompanion(
            deletedAt: Value(DateTime.now().millisecondsSinceEpoch),
            thumbnailPath: const Value(null),
          ),
        );
        await _deleteThumbnailFile(remoteRow.thumbnailPath);
      }
    }
  }

  Future<void> softDeleteSongsUnderPath(
    String rootPath, {
    int? maxCreatedAt,
  }) async {
    final normalized = _normalizePath(rootPath);
    if (normalized.isEmpty) return;

    final separator = RemoteMediaResolver.isRemoteUri(normalized)
        ? '/'
        : (Platform.isWindows ? '\\' : '/');
    final prefixPattern = normalized.endsWith(separator) ? '$normalized%' : '$normalized$separator%';

    final isRemote = RemoteMediaResolver.isRemoteUri(normalized);
    final now = DateTime.now().millisecondsSinceEpoch;

    final createdAtCondition = maxCreatedAt != null ? ' AND (createdAt IS NULL OR createdAt <= ?)' : '';
    final baseSelectVariables = [
      Variable(normalized),
      Variable(prefixPattern),
      if (maxCreatedAt != null) Variable(maxCreatedAt),
    ];
    final baseUpdateVariables = [
      Variable(now),
      Variable(normalized),
      Variable(prefixPattern),
      if (maxCreatedAt != null) Variable(maxCreatedAt),
    ];

    await transaction(() async {
      // 1. 获取即将被软删除的歌曲的缩略图路径，以便后续清理文件
      final songRows = await customSelect(
        '''
        SELECT thumbnailPath
        FROM songs
        WHERE (path = ? OR path LIKE ?)
          AND deletedAt IS NULL
          $createdAtCondition
        ''',
        variables: baseSelectVariables,
        readsFrom: {songs},
      ).get();

      final List<String?> thumbnailPaths = songRows
          .map((r) => r.read<String?>('thumbnailPath'))
          .where((p) => p != null && p.isNotEmpty)
          .toList();

      // 2. 批量软删除 songs 表
      await customUpdate(
        '''
        UPDATE songs
        SET deletedAt = ?, thumbnailPath = NULL
        WHERE (path = ? OR path LIKE ?)
          AND deletedAt IS NULL
          $createdAtCondition
        ''',
        variables: baseUpdateVariables,
        updates: {songs},
      );

      // 3. 如果是远程歌曲，同时批量软删除 remoteSongs 表
      if (isRemote) {
        final remoteRows = await customSelect(
          '''
          SELECT thumbnailPath
          FROM remote_songs
          WHERE (virtualUri = ? OR virtualUri LIKE ?)
            AND deletedAt IS NULL
            $createdAtCondition
          ''',
          variables: baseSelectVariables,
          readsFrom: {remoteSongs},
        ).get();

        for (final r in remoteRows) {
          final thumb = r.read<String?>('thumbnailPath');
          if (thumb != null && thumb.isNotEmpty) {
            thumbnailPaths.add(thumb);
          }
        }

        await customUpdate(
          '''
          UPDATE remote_songs
          SET deletedAt = ?, thumbnailPath = NULL
          WHERE (virtualUri = ? OR virtualUri LIKE ?)
            AND deletedAt IS NULL
            $createdAtCondition
          ''',
          variables: baseUpdateVariables,
          updates: {remoteSongs},
        );
      }

      // 4. 异步清理磁盘缩略图文件，不阻塞事务提交
      if (thumbnailPaths.isNotEmpty) {
        _deleteThumbnailFiles(thumbnailPaths).ignore();
      }
    });
  }

  Future<void> clearAllSongs() async {
    final rows = await select(songs).get();
    await delete(songs).go();
    await delete(folderEntries).go();
    await _deleteThumbnailFiles(rows.map((row) => row.thumbnailPath));
  }

  Future<void> clearSongsExceptExternal() async {
    final rows =
        await (select(songs)..where(
              (t) =>
                  t.sourceFlags.isNull() |
                  t.sourceFlags
                      .bitwiseAnd(Variable(SongSourceFlags.external))
                      .equals(0),
            ))
            .get();
    await (delete(songs)..where(
          (t) =>
              t.sourceFlags.isNull() |
              t.sourceFlags
                  .bitwiseAnd(Variable(SongSourceFlags.external))
                  .equals(0),
        ))
        .go();
    await _deleteThumbnailFiles(rows.map((row) => row.thumbnailPath));
  }

  Future<void> clearWaveformCache() async {
    await customStatement(
      'UPDATE songs SET waveformBlob = NULL WHERE waveformBlob IS NOT NULL',
    );
  }

  Future<void> markRootScanSeenWithToken(
    Iterable<String> paths, {
    required int scanToken,
    required int sourceMask,
  }) async {
    final normalizedPaths = paths
        .map(_normalizePath)
        .where((path) => path.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (normalizedPaths.isEmpty) {
      return;
    }

    const batchSize = 200;
    await transaction(() async {
      for (var start = 0; start < normalizedPaths.length; start += batchSize) {
        if (start > 0 && start % 2000 == 0) {
          await Future<void>.delayed(Duration.zero);
        }
        final end = start + batchSize < normalizedPaths.length
            ? start + batchSize
            : normalizedPaths.length;
        final chunk = normalizedPaths.sublist(start, end);
        await customStatement(
          '''
          UPDATE songs
          SET sourceFlags = CASE
                WHEN sourceFlags IS NULL OR sourceFlags = 0 THEN ?
                ELSE sourceFlags | ?
              END,
              lastSeenRootScanSessionId = ?,
              deletedAt = NULL
          WHERE path IN (${List.filled(chunk.length, '?').join(', ')})
          ''',
          <Object>[sourceMask, sourceMask, scanToken, ...chunk],
        );
      }
    });
    notifyUpdates({TableUpdate.onTable(songs)});
  }

  Future<int> syncSongSourcePresence({
    required int sourceMask,
    required Iterable<String> presentPaths,
    Iterable<String>? scopeRoots,
  }) async {
    final normalizedPresentPaths = presentPaths
        .map(_normalizePath)
        .where((path) => path.isNotEmpty)
        .map((path) => Platform.isWindows ? path.toLowerCase() : path)
        .toSet();
    final normalizedScopeRoots = scopeRoots == null
        ? const <String>[]
        : scopeRoots
              .map(_normalizePath)
              .where((path) => path.isNotEmpty)
              .toList(growable: false);

    var changedCount = 0;
    final thumbnailPathsToDelete = <String?>[];
    await transaction(() async {
      final rows = await select(songs).get();
      for (final row in rows) {
        final normalizedPath = _normalizePath(row.path);
        if (normalizedScopeRoots.isNotEmpty &&
            !_isWithinAnyRoot(normalizedPath, normalizedScopeRoots)) {
          continue;
        }

        final normalizedLookup = Platform.isWindows
            ? normalizedPath.toLowerCase()
            : normalizedPath;
        final currentFlags = row.sourceFlags ?? 0;
        final shouldHaveSource = normalizedPresentPaths.contains(
          normalizedLookup,
        );
        final hasSource = currentFlags == 0
            ? true
            : (currentFlags & sourceMask) != 0;

        int? nextFlags;
        if (shouldHaveSource) {
          nextFlags = currentFlags | sourceMask;
        } else if (hasSource) {
          nextFlags = currentFlags & ~sourceMask;
        }

        if (nextFlags == null || nextFlags == currentFlags) {
          continue;
        }

        if (nextFlags == 0) {
          thumbnailPathsToDelete.add(row.thumbnailPath);
          await (delete(songs)..where((t) => t.path.equals(row.path))).go();
        } else {
          await (update(songs)..where((t) => t.path.equals(row.path))).write(
            SongsCompanion(sourceFlags: Value(nextFlags)),
          );
        }
        changedCount++;
      }
    });
    await _deleteThumbnailFiles(thumbnailPathsToDelete);

    return changedCount;
  }

  Future<RootScanSweepResult> sweepRootScanState({
    required int scanToken,
    required int sourceMask,
    required Iterable<String> activeRoots,
  }) async {
    final normalizedActiveRoots = activeRoots
        .map(_normalizePath)
        .where((path) => path.isNotEmpty)
        .toList(growable: false);
    final candidateRows = await customSelect(
      '''
      SELECT path, sourceFlags, lastSeenRootScanSessionId, thumbnailPath
      FROM songs
      WHERE sourceFlags IS NULL
         OR sourceFlags = 0
         OR (sourceFlags & ?) != 0
      ''',
      variables: [Variable(sourceMask)],
      readsFrom: {songs},
    ).get();

    if (candidateRows.isEmpty) {
      return const RootScanSweepResult(
        deletedPaths: <String>[],
        softDeletedPaths: <String>[],
      );
    }

    final deletedPaths = <String>[];
    final softDeletedPaths = <String>[];
    final thumbnailPathsToDelete = <String?>[];
    final deletedAtMillis = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      for (final row in candidateRows) {
        final path = row.read<String>('path');
        final currentFlags = row.read<int?>('sourceFlags') ?? 0;
        final seenToken = row.read<int?>('lastSeenRootScanSessionId');
        final thumbnailPath = row.read<String?>('thumbnailPath');
        if (seenToken == scanToken) {
          continue;
        }

        if (_isWithinAnyRoot(path, normalizedActiveRoots)) {
          await (update(songs)..where((t) => t.path.equals(path))).write(
            SongsCompanion(
              deletedAt: Value(deletedAtMillis),
              thumbnailPath: const Value(null),
            ),
          );
          softDeletedPaths.add(path);
          thumbnailPathsToDelete.add(thumbnailPath);
          continue;
        }

        final nextFlags = currentFlags == 0 ? 0 : currentFlags & ~sourceMask;
        if (nextFlags == 0) {
          thumbnailPathsToDelete.add(thumbnailPath);
          await (delete(songs)..where((t) => t.path.equals(path))).go();
        } else {
          await (update(songs)..where((t) => t.path.equals(path))).write(
            SongsCompanion(
              sourceFlags: Value(nextFlags),
              deletedAt: const Value(null),
            ),
          );
        }
        deletedPaths.add(path);
      }
    });
    await _deleteThumbnailFiles(thumbnailPathsToDelete);

    return RootScanSweepResult(
      deletedPaths: deletedPaths,
      softDeletedPaths: softDeletedPaths,
    );
  }

  Future<void> bindSongToRoot(String songPath, String rootPath) async {
    final normSong = _normalizePath(songPath);
    final normRoot = _normalizePath(rootPath);
    if (normSong.isEmpty || normRoot.isEmpty) return;
    await into(songRoots).insert(
      SongRootsCompanion.insert(
        songPath: normSong,
        rootPath: normRoot,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> bindSongsToRootBatch(
    Iterable<String> songPaths,
    String rootPath,
  ) async {
    final normRoot = _normalizePath(rootPath);
    if (normRoot.isEmpty) return;
    final normalizedSongPaths = songPaths
        .map(_normalizePath)
        .where((p) => p.isNotEmpty)
        .toList(growable: false);
    if (normalizedSongPaths.isEmpty) return;

    const chunkSize = 2500;
    for (var i = 0; i < normalizedSongPaths.length; i += chunkSize) {
      if (i > 0) {
        await Future<void>.delayed(Duration.zero);
      }
      final end = (i + chunkSize < normalizedSongPaths.length)
          ? i + chunkSize
          : normalizedSongPaths.length;
      final chunk = normalizedSongPaths.sublist(i, end);
      await batch((b) {
        b.insertAll(
          songRoots,
          chunk.map(
            (p) => SongRootsCompanion.insert(songPath: p, rootPath: normRoot),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      });
    }
  }

  Future<void> unbindRootPaths(Iterable<String> rootPaths) async {
    final normalizedRoots = rootPaths
        .map(_normalizePath)
        .where((p) => p.isNotEmpty)
        .toList(growable: false);
    if (normalizedRoots.isEmpty) return;

    await (delete(songRoots)
          ..where((t) => t.rootPath.isIn(normalizedRoots)))
        .go();
  }

  Future<RootScanSweepResult> sweepOrphanSongs({int chunkSize = 2000}) async {
    final candidateRows = await customSelect(
      '''
      SELECT s.path, s.sourceFlags, s.thumbnailPath
      FROM songs s
      LEFT JOIN song_roots r ON s.path = r.song_path
      WHERE r.song_path IS NULL
        AND (s.sourceFlags IS NULL OR (s.sourceFlags & ?) = 0)
        AND s.deletedAt IS NULL
      ''',
      variables: [Variable(SongSourceFlags.external)],
      readsFrom: {songs, songRoots},
    ).get();

    if (candidateRows.isEmpty) {
      return const RootScanSweepResult(
        deletedPaths: <String>[],
        softDeletedPaths: <String>[],
      );
    }

    final deletedPaths = <String>[];
    final thumbnailPathsToDelete = <String?>[];

    for (var i = 0; i < candidateRows.length; i += chunkSize) {
      final end = (i + chunkSize < candidateRows.length)
          ? i + chunkSize
          : candidateRows.length;
      final chunk = candidateRows.sublist(i, end);

      await transaction(() async {
        for (final row in chunk) {
          final path = row.read<String>('path');
          final thumbnailPath = row.read<String?>('thumbnailPath');

          await (delete(songs)..where((t) => t.path.equals(path))).go();
          deletedPaths.add(path);
          if (thumbnailPath != null) {
            thumbnailPathsToDelete.add(thumbnailPath);
          }
        }
      });

      await Future<void>.delayed(Duration.zero);
    }

    _deleteThumbnailFiles(thumbnailPathsToDelete).ignore();

    if (deletedPaths.isNotEmpty) {
      for (var i = 0; i < deletedPaths.length; i += chunkSize) {
        final end = (i + chunkSize < deletedPaths.length)
            ? i + chunkSize
            : deletedPaths.length;
        final chunk = deletedPaths.sublist(i, end);
        // 歌没了只失效封面，目录行与统计保留——统计由调用方随后重算。
        await (update(folderEntries)
              ..where((t) => t.coverSongPath.isIn(chunk)))
            .write(
          const FolderEntriesCompanion(
            coverSongPath: Value(null),
            coverThumbnailPath: Value(null),
            coverArtworkPath: Value(null),
          ),
        );
      }
    }

    return RootScanSweepResult(
      deletedPaths: deletedPaths,
      softDeletedPaths: const <String>[],
    );
  }

  Future<void> insertOrUpdateLyricsCache(LyricsCacheRecord record) async {
    final normalizedCacheKey = ScannerPathUtils.normalizeLyricCacheKey(record.cacheKey);
    if (normalizedCacheKey.isEmpty) return;

    await transaction(() async {
      // 整行写入（delete + insert）不能顺手把「用户选了哪种译文」洗成空：
      // 12 处 LyricsCacheRecord 构造点都不会填这个字段，保存歌词内容、切来源、
      // 接收分享、生成歌词都会走到这里。所以旧值在这里统一接住 —— 与 songs 表
      // 「重新构造而不是 copyWith 导致整列写成 NULL」是同一类事故。
      final previousSelectedLanguage =
          await (select(lyricsCaches)
                ..where((t) => t.cacheKey.equals(normalizedCacheKey)))
              .map((t) => t.selectedTranslationLanguage)
              .getSingleOrNull();

      await (delete(lyricsCaches)
            ..where((t) => t.cacheKey.equals(normalizedCacheKey)))
          .go();

      await into(lyricsCaches).insert(
        LyricsCachesCompanion(
          cacheKey: Value(normalizedCacheKey),
          source: Value(record.source.dbValue),
          selectedTranslationLanguage: Value(
            record.selectedTranslationLanguage.isNotEmpty
                ? record.selectedTranslationLanguage
                : (previousSelectedLanguage ?? ''),
          ),
          isSynced: Value(record.isSynced),
          syncedLyrics: Value(record.syncedLyrics),
          syncedLinesJson: Value(
            jsonEncode(
              record.syncedLines
                  .map((line) => line.toJson())
                  .toList(growable: false),
            ),
          ),
          timelineOffsetMillis: Value(record.timelineOffsetMillis),
          updatedAtMillis: Value(record.updatedAtMillis),
        ),
      );
    });
  }

  /// 只写「这首歌展示哪种译文」这一列，不整行重写。
  ///
  /// 传空串表示清除选择（回落全局设置）。行不存在时静默 no-op：还没有歌词
  /// 记录时选语言没有意义，等歌词落地后再写。
  Future<void> setSelectedTranslationLanguage(
    String cacheKey,
    String languageCode,
  ) async {
    final normalizedCacheKey = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalizedCacheKey.isEmpty) return;

    await (update(lyricsCaches)
          ..where((t) => t.cacheKey.equals(normalizedCacheKey)))
        .write(
          LyricsCachesCompanion(
            selectedTranslationLanguage: Value(languageCode.trim()),
          ),
        );
  }

  Future<String> getSelectedTranslationLanguage(String cacheKey) async {
    final normalizedCacheKey = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalizedCacheKey.isEmpty) return '';

    final value =
        await (select(lyricsCaches)
              ..where((t) => t.cacheKey.equals(normalizedCacheKey)))
            .map((t) => t.selectedTranslationLanguage)
            .getSingleOrNull();
    return value ?? '';
  }

  Future<LyricsCacheRecord?> getLyricsCache(String cacheKey) async {
    final normalizedCacheKey = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalizedCacheKey.isEmpty) return null;

    final row =
        await (select(lyricsCaches)
              ..where((t) => t.cacheKey.equals(normalizedCacheKey))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _lyricsCacheFromRow(row);
  }

  Stream<LyricsCacheRecord?> watchLyricsCache(String cacheKey) {
    final normalizedCacheKey = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalizedCacheKey.isEmpty) {
      return Stream.value(null);
    }

    return (select(lyricsCaches)
          ..where((t) => t.cacheKey.equals(normalizedCacheKey))
          ..limit(1))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _lyricsCacheFromRow(row));
  }

  Future<List<LyricsCacheRecord>> getLyricsCaches(String cacheKey) async {
    final normalizedCacheKey = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalizedCacheKey.isEmpty) return const [];

    final rows = await (select(lyricsCaches)
          ..where((t) => t.cacheKey.equals(normalizedCacheKey)))
        .get();
    return rows.map(_lyricsCacheFromRow).toList(growable: false);
  }

  /// 批量取歌词缓存，用于跨设备同步的发送端。
  ///
  /// 原先逐首歌调一次 `getLyricsCache`，3000 首就是 3000 次往返；这里按
  /// 500 个一批走 `IN (…)`，压到个位数。表上 `cacheKey` 唯一，出现多条时
  /// 取 `updatedAtMillis` 最大的一条（与 `getLyricsCaches` 的语义一致）。
  Future<Map<String, LyricsCacheRecord>> getLyricsCachesByKeys(
    Iterable<String> cacheKeys,
  ) async {
    final normalizedKeys = cacheKeys
        .map(ScannerPathUtils.normalizeLyricCacheKey)
        .where((key) => key.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (normalizedKeys.isEmpty) return const {};

    final result = <String, LyricsCacheRecord>{};
    const batchSize = 500;
    for (var i = 0; i < normalizedKeys.length; i += batchSize) {
      final end = i + batchSize > normalizedKeys.length
          ? normalizedKeys.length
          : i + batchSize;
      final chunk = normalizedKeys.sublist(i, end);
      final rows = await (select(
        lyricsCaches,
      )..where((t) => t.cacheKey.isIn(chunk))).get();
      for (final row in rows) {
        final record = _lyricsCacheFromRow(row);
        final previous = result[record.cacheKey];
        if (previous == null ||
            record.updatedAtMillis > previous.updatedAtMillis) {
          result[record.cacheKey] = record;
        }
      }
    }
    return result;
  }

  Future<List<LyricsCacheRecord>> getLyricsCachesByPrefix(String prefix) async {
    final normalized = ScannerPathUtils.normalizeLyricCacheKey(prefix);
    if (normalized.isEmpty) return const [];

    final rows = await (select(lyricsCaches)
          ..where((t) => t.cacheKey.like('$normalized%'))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAtMillis)]))
        .get();
    return rows.map(_lyricsCacheFromRow).toList(growable: false);
  }

  Stream<List<LyricsCacheRecord>> watchLyricsCaches(String cacheKey) {
    final normalizedCacheKey = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalizedCacheKey.isEmpty) {
      return Stream.value(const []);
    }

    return (select(lyricsCaches)
          ..where((t) => t.cacheKey.equals(normalizedCacheKey)))
        .watch()
        .map((rows) => rows.map(_lyricsCacheFromRow).toList(growable: false));
  }

  Future<void> clearLyricsCache() async {
    await delete(lyricsCaches).go();
  }

  Future<void> clearLyricsCacheByKey(String cacheKey) async {
    final normalizedCacheKey = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalizedCacheKey.isEmpty) return;

    await (delete(
      lyricsCaches,
    )..where((t) => t.cacheKey.equals(normalizedCacheKey))).go();
  }

  Future<int> insertLyricsHistory(LyricsHistoriesCompanion companion) async {
    final key = companion.cacheKey.value;
    final normalizedKey = ScannerPathUtils.normalizeLyricCacheKey(key);
    final finalCompanion = companion.copyWith(cacheKey: Value(normalizedKey));
    return into(lyricsHistories).insert(finalCompanion);
  }

  Future<List<LyricsHistory>> getLyricsHistories(
    String cacheKey, {
    int limit = 30,
  }) async {
    final normalized = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalized.isEmpty) return const [];
    return (select(lyricsHistories)
          ..where((t) => t.cacheKey.equals(normalized))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAtMillis)])
          ..limit(limit))
        .get();
  }

  Future<int> deleteLyricsHistoryById(int id) async {
    return (delete(lyricsHistories)..where((t) => t.id.equals(id))).go();
  }

  Future<void> trimLyricsHistories(String cacheKey, {int maxCount = 30}) async {
    final normalized = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalized.isEmpty) return;

    final all = await (select(lyricsHistories)
          ..where((t) => t.cacheKey.equals(normalized))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAtMillis)]))
        .get();

    if (all.length > maxCount) {
      final toDeleteIds = all.sublist(maxCount).map((e) => e.id).toList();
      await (delete(lyricsHistories)..where((t) => t.id.isIn(toDeleteIds))).go();
    }
  }

  Future<int> clearLyricsHistoriesByKey(String cacheKey) async {
    final normalized = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalized.isEmpty) return 0;
    return (delete(lyricsHistories)..where((t) => t.cacheKey.equals(normalized))).go();
  }

  Future<List<LyricsCacheRecord>> getAllLyricsCaches() async {
    final rows = await select(lyricsCaches).get();
    return rows.map(_lyricsCacheFromRow).toList(growable: false);
  }

  Future<void> insertOrUpdateLyricsTranslationCache(
    LyricsTranslationCacheRecord record,
  ) async {
    final normalizedCacheKey = ScannerPathUtils.normalizeLyricCacheKey(
      record.cacheKey,
    );
    final companion = LyricsTranslationCachesCompanion(
      cacheKey: Value(normalizedCacheKey),
      languageCode: Value(record.languageCode),
      translatedText: Value(record.translatedText),
      translatedLinesJson: Value(jsonEncode(record.translatedLines)),
      provider: Value(record.provider),
      updatedAtMillis: Value(record.updatedAtMillis),
    );

    // 必须是一条原子 upsert。旧的「先按 (cacheKey, languageCode) 删除、再 insert」
    // 会在两条语句之间给 watchLyricsTranslationCaches() 的订阅方送出一份空结果，
    // 订阅方（歌词面板）据此把内存里正在流式产出的译文整份覆盖成空 —— 表现为
    // 「每生成一行，所有已生成译文行都重新播放一次淡入动画」。
    // 另外 insertOnConflictUpdate() 生成的冲突目标是主键 id，命中不了
    // UNIQUE(cacheKey, languageCode)，并发写入会直接抛 UNIQUE constraint failed。
    await into(lyricsTranslationCaches).insert(
      companion,
      onConflict: DoUpdate(
        (old) => companion,
        target: [
          lyricsTranslationCaches.cacheKey,
          lyricsTranslationCaches.languageCode,
        ],
      ),
    );
  }

  Future<List<LyricsTranslationCacheRecord>> getLyricsTranslationCaches(
    String cacheKey,
  ) async {
    final normalizedCacheKey = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalizedCacheKey.isEmpty) {
      return const <LyricsTranslationCacheRecord>[];
    }

    final rows =
        await (select(lyricsTranslationCaches)
              ..where((t) => t.cacheKey.equals(normalizedCacheKey))
              ..orderBy([
                (t) => OrderingTerm(
                  expression: t.updatedAtMillis,
                  mode: OrderingMode.desc,
                ),
              ]))
            .get();
    return rows.map(_lyricsTranslationCacheFromRow).toList(growable: false);
  }

  /// 批量取多语言译文，键是 `cacheKey`，值按 `updatedAtMillis` 倒序。
  ///
  /// 与 [getLyricsCachesByKeys] 同因：发送端逐首查译文同样是 3N 次往返。
  Future<Map<String, List<LyricsTranslationCacheRecord>>>
  getLyricsTranslationCachesByKeys(Iterable<String> cacheKeys) async {
    final normalizedKeys = cacheKeys
        .map(ScannerPathUtils.normalizeLyricCacheKey)
        .where((key) => key.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (normalizedKeys.isEmpty) return const {};

    final result = <String, List<LyricsTranslationCacheRecord>>{};
    const batchSize = 500;
    for (var i = 0; i < normalizedKeys.length; i += batchSize) {
      final end = i + batchSize > normalizedKeys.length
          ? normalizedKeys.length
          : i + batchSize;
      final chunk = normalizedKeys.sublist(i, end);
      final rows = await (select(
        lyricsTranslationCaches,
      )..where((t) => t.cacheKey.isIn(chunk))).get();
      for (final row in rows) {
        final record = _lyricsTranslationCacheFromRow(row);
        (result[record.cacheKey] ??= <LyricsTranslationCacheRecord>[]).add(
          record,
        );
      }
    }

    for (final records in result.values) {
      records.sort((a, b) => b.updatedAtMillis.compareTo(a.updatedAtMillis));
    }
    return result;
  }

  Stream<List<LyricsTranslationCacheRecord>> watchLyricsTranslationCaches(
    String cacheKey,
  ) {
    final normalizedCacheKey = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalizedCacheKey.isEmpty) {
      return Stream.value(const <LyricsTranslationCacheRecord>[]);
    }

    return (select(lyricsTranslationCaches)
          ..where((t) => t.cacheKey.equals(normalizedCacheKey))
          ..orderBy([
            (t) => OrderingTerm(
              expression: t.updatedAtMillis,
              mode: OrderingMode.desc,
            ),
          ]))
        .watch()
        .map(
          (rows) =>
              rows.map(_lyricsTranslationCacheFromRow).toList(growable: false),
        );
  }

  Future<void> clearLyricsTranslationCache() async {
    await delete(lyricsTranslationCaches).go();
  }

  Future<void> clearLyricsTranslationCacheByKey(String cacheKey) async {
    final normalizedCacheKey = ScannerPathUtils.normalizeLyricCacheKey(cacheKey);
    if (normalizedCacheKey.isEmpty) return;

    await (delete(
      lyricsTranslationCaches,
    )..where((t) => t.cacheKey.equals(normalizedCacheKey))).go();
  }

  Future<List<LyricsTranslationCacheRecord>>
  getAllLyricsTranslationCaches() async {
    final rows = await select(lyricsTranslationCaches).get();
    return rows.map(_lyricsTranslationCacheFromRow).toList(growable: false);
  }

  /// 指纹缓存保留上限。指纹只由 20 秒音频决定，命中率极低但单条体积不小，
  /// 因此按 `updatedAtMillis` 只保留最近若干条，超出即淘汰。
  static const int kAcoustIDCacheMaxRows = 500;

  Future<void> insertOrUpdateAcoustIDCache(AcoustIDCacheRecord record) async {
    await into(acoustidCaches).insertOnConflictUpdate(
      AcoustidCachesCompanion(
        fingerprint: Value(record.fingerprint),
        durationSeconds: Value(record.durationSeconds),
        resultsJson: Value(record.resultsJson),
        updatedAtMillis: Value(record.updatedAtMillis),
      ),
    );
    await _pruneAcoustIDCache();
  }

  Future<void> _pruneAcoustIDCache() async {
    final stale =
        await (select(acoustidCaches)
              ..orderBy([(t) => OrderingTerm.desc(t.updatedAtMillis)])
              ..limit(-1, offset: kAcoustIDCacheMaxRows))
            .get();
    if (stale.isEmpty) return;

    final staleFingerprints = stale.map((row) => row.fingerprint).toList();
    await (delete(
      acoustidCaches,
    )..where((t) => t.fingerprint.isIn(staleFingerprints))).go();
    // 淘汰掉的页挂进 freelist 后不会自动还给文件系统，靠 incremental_vacuum 回收。
    await _incrementalVacuum();
  }

  /// 一次性清理旧版把整棵响应塞进 `raw` 的超大缓存行（新格式不再写 `raw`）。
  Future<int> purgeLegacyAcoustIDCacheRows() async {
    return customUpdate(
      'DELETE FROM acoustid_cache WHERE resultsJson LIKE \'%"raw":%\'',
    );
  }

  /// 空闲页达到这个量（4 KB/页，约 16 MB）就做一次整库 VACUUM，
  /// 低于它只做 incremental_vacuum —— 避免为了几 MB 在启动时付出全库重写。
  static const int kVacuumFreelistPageThreshold = 4096;

  /// `PRAGMA auto_vacuum` 的 INCREMENTAL 取值。
  static const int _autoVacuumIncremental = 2;

  /// SQLite 删除数据只把页挂进 freelist，文件本身从不缩小；而 `auto_vacuum = 0`
  /// 的库连 incremental_vacuum 都无效。所以空洞必须在代码里主动收：
  /// 1) 库不是 INCREMENTAL 模式就切过去（必须跟一次 VACUUM 才落地，一次性成本）；
  /// 2) 空闲页超过阈值时做整库 VACUUM；
  /// 3) 其余情况用 incremental_vacuum 把文件尾部的空闲页归还给文件系统。
  Future<void> _maintainDatabaseSpace() async {
    try {
      final modeRow = await customSelect('PRAGMA auto_vacuum').getSingle();
      final mode = modeRow.read<int>('auto_vacuum');
      final freeRow = await customSelect('PRAGMA freelist_count').getSingle();
      final freePages = freeRow.read<int>('freelist_count');

      if (mode != _autoVacuumIncremental ||
          freePages >= kVacuumFreelistPageThreshold) {
        await customStatement('PRAGMA auto_vacuum = INCREMENTAL');
        await customStatement('VACUUM');
        debugPrint(
          '[Database] VACUUM done: auto_vacuum $mode -> '
          '$_autoVacuumIncremental, freelist was $freePages pages',
        );
        return;
      }

      if (freePages > 0) {
        await _incrementalVacuum();
      }
    } catch (e) {
      debugPrint('[Database] space maintenance failed: $e');
    }
  }

  Future<void> _incrementalVacuum() async {
    try {
      await customStatement('PRAGMA incremental_vacuum');
    } catch (e) {
      debugPrint('[Database] incremental vacuum failed: $e');
    }
  }

  Future<AcoustIDCacheRecord?> getAcoustIDCache(String fingerprint) async {
    final row =
        await (select(acoustidCaches)
              ..where((t) => t.fingerprint.equals(fingerprint))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _acoustidCacheFromRow(row);
  }

  Future<void> insertOrUpdateReleaseCoverCache(
    ReleaseCoverCacheRecord record,
  ) async {
    await into(releaseCoverCaches).insertOnConflictUpdate(
      ReleaseCoverCachesCompanion(
        releaseId: Value(record.releaseId),
        largeUrl: Value(record.largeUrl),
        thumbnailUrl: Value(record.thumbnailUrl),
        updatedAtMillis: Value(record.updatedAtMillis),
      ),
    );
  }

  Future<ReleaseCoverCacheRecord?> getReleaseCoverCache(
    String releaseId,
  ) async {
    final row =
        await (select(releaseCoverCaches)
              ..where((t) => t.releaseId.equals(releaseId))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _releaseCoverCacheFromRow(row);
  }

  Future<void> insertOrUpdateArtworkCache(ArtworkCacheRecord record) async {
    await into(artworkCaches).insert(
      ArtworkCachesCompanion(
        md5: Value(record.md5),
        artworkPath: Value(record.artworkPath),
        thumbnailPath: Value(record.thumbnailPath),
        artworkWidth: Value(record.artworkWidth),
        artworkHeight: Value(record.artworkHeight),
        themeColorsBlob: Value(record.themeColorsBlob),
        updatedAtMillis: Value(record.updatedAtMillis),
      ),
      mode: InsertMode.insertOrReplace,
    );
  }

  Future<ArtworkCacheRecord?> getArtworkCache(String md5) async {
    final row = await (select(artworkCaches)
          ..where((t) => t.md5.equals(md5))
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : _artworkCacheFromRow(row);
  }

  Future<void> insertOrUpdateArtistCache(ArtistCacheRecord record) async {
    final normalizedKey = _normalizeArtistCacheKey(record.queryKey);
    final companion = ArtistCachesCompanion(
      queryKey: Value(normalizedKey),
      artistId: Value(record.artistId),
      artistName: Value(record.artistName),
      sortName: Value(record.sortName),
      disambiguation: Value(record.disambiguation),
      country: Value(record.country),
      imageFileTitle: Value(record.imageFileTitle),
      imageUrl: Value(record.imageUrl),
      thumbnailUrl: Value(record.thumbnailUrl),
      areaName: Value(record.areaName),
      beginDate: Value(record.beginDate),
      endDate: Value(record.endDate),
      tagsJson: Value(record.tagsJson),
      rawSearchJson: Value(record.rawSearchJson),
      rawDetailJson: Value(record.rawDetailJson),
      noData: Value(record.noData),
      imageFetchCompleted: Value(record.imageFetchCompleted),
      updatedAtMillis: Value(record.updatedAtMillis),
    );

    final existing = await getArtistCache(normalizedKey);
    if (existing != null) {
      await (update(
        artistCaches,
      )..where((t) => t.queryKey.equals(normalizedKey))).write(companion);
      return;
    }

    await into(artistCaches).insert(companion);
  }

  Future<void> insertOrUpdateArtistImageCache(
    ArtistImageCacheRecord record,
  ) async {
    await into(artistImageCaches).insertOnConflictUpdate(
      ArtistImageCachesCompanion(
        artistId: Value(record.artistId),
        imagePath: Value(record.imagePath),
        sourceUrl: Value(record.sourceUrl),
        width: Value(record.width),
        height: Value(record.height),
        updatedAtMillis: Value(record.updatedAtMillis),
      ),
    );
  }

  Future<ArtistCacheRecord?> getArtistCache(String queryKey) async {
    final normalized = _normalizeArtistCacheKey(queryKey);
    if (normalized.isEmpty) return null;
    final row =
        await (select(artistCaches)
              ..where((t) => t.queryKey.equals(normalized))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _artistCacheFromRow(row);
  }

  Future<ArtistImageCacheRecord?> getArtistImageCache(String artistId) async {
    final normalized = artistId.trim();
    if (normalized.isEmpty) return null;
    final row =
        await (select(artistImageCaches)
              ..where((t) => t.artistId.equals(normalized))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _artistImageCacheFromRow(row);
  }

  Future<Map<String, ArtistImageCacheRecord>> getArtistImageCachesByIds(
    Iterable<String> artistIds,
  ) async {
    final normalizedIds = artistIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (normalizedIds.isEmpty) return const {};

    final rows = await (select(
      artistImageCaches,
    )..where((t) => t.artistId.isIn(normalizedIds))).get();
    return {
      for (final row in rows) row.artistId: _artistImageCacheFromRow(row),
    };
  }

  Future<Map<String, ArtistCacheRecord>> getArtistCachesByKeys(
    Iterable<String> queryKeys,
  ) async {
    final normalizedKeys = queryKeys
        .map(_normalizeArtistCacheKey)
        .where((key) => key.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (normalizedKeys.isEmpty) return const {};

    final rows = await (select(
      artistCaches,
    )..where((t) => t.queryKey.isIn(normalizedKeys))).get();
    return {for (final row in rows) row.queryKey: _artistCacheFromRow(row)};
  }

  Future<List<ArtistCacheRecord>> getAllArtistCaches() async {
    final rows =
        await (select(artistCaches)..orderBy([
              (t) =>
                  OrderingTerm(expression: t.queryKey, mode: OrderingMode.asc),
            ]))
            .get();
    return rows.map(_artistCacheFromRow).toList(growable: false);
  }

  List<String> get songPaths => const [];

  SongMetadata _songFromQueryRow(QueryRow row) {
    final rawPath = row.read<String>('path');
    final rawArtwork = row.read<String?>('artworkPath');
    final rawThumbnail = row.read<String?>('thumbnailPath');
    final rawVideoCover = row.data.containsKey('videoCoverPath')
        ? row.read<String?>('videoCoverPath')
        : null;

    final effectivePath = ScopedFileAccess.resolvePathSync(rawPath);
    final effectiveArtwork = rawArtwork != null
        ? ScopedFileAccess.resolvePathSync(rawArtwork)
        : null;
    final effectiveThumbnail = rawThumbnail != null
        ? ScopedFileAccess.resolvePathSync(rawThumbnail)
        : null;
    final effectiveVideoCover = rawVideoCover != null
        ? ScopedFileAccess.resolvePathSync(rawVideoCover)
        : null;

    return SongMetadata(
      id: row.read<int?>('id'),
      mediaId: row.read<int?>('mediaId'),
      path: effectivePath,
      title: row.read<String?>('title') ?? 'Unknown',
      album: row.read<String?>('album') ?? 'Unknown',
      artist: row.read<String?>('artist') ?? 'Unknown',
      albumArtist: row.read<String?>('albumArtist'),
      duration: row.read<int?>('duration'),
      artworkPath: effectiveArtwork,
      thumbnailPath: effectiveThumbnail,
      videoCoverPath: effectiveVideoCover,
      artworkWidth: row.read<int?>('artworkWidth'),
      artworkHeight: row.read<int?>('artworkHeight'),
      trackNumber: row.read<int?>('trackNumber'),
      discNumber: row.read<int?>('discNumber'),
      discTotal: row.read<int?>('discTotal'),
      sourceFlags: row.read<int?>('sourceFlags'),
      themeColorsBlob: row.read<Uint8List?>('themeColorsBlob'),
      waveformBlob: row.read<Uint8List?>('waveformBlob'),
      lastModifiedTime: row.read<int?>('lastModifiedTime'),
      metadataTextScanned: row.read<int?>('metadataTextScanned'),
      metadataImgScanned: row.read<int?>('metadataImgScanned'),
      createdAt: row.read<int?>('createdAt'),
      deletedAt: row.read<int?>('deletedAt'),
      genres: _decodeGenres(row.read<String?>('genres')),
      isAppModified: row.read<bool?>('isAppModified') ?? false,
      hasArtwork: row.read<bool?>('hasArtwork'),
      bitrate: row.read<int?>('bitrate'),
      sampleRate: row.read<int?>('sampleRate'),
      channels: row.read<int?>('channels'),
      bitDepth: row.read<int?>('bitDepth'),
      format: row.read<String?>('format'),
      codec: row.read<String?>('codec'),
      fileRating: row.read<int?>('fileRating'),
      year: row.read<int?>('year'),
      trackLufs: row.read<double?>('trackLufs'),
      trackPeak: row.read<double?>('trackPeak'),
      albumLufs: row.read<double?>('albumLufs'),
      albumPeak: row.read<double?>('albumPeak'),
      loudnessSource: row.read<int?>('loudnessSource'),
      loudnessAnalyzedAt: row.read<int?>('loudnessAnalyzedAt'),
      artworkSource: row.read<int?>('artworkSource') ?? ArtworkSource.auto,
      artworkUpdatedAt: row.read<int?>('artworkUpdatedAt'),
    );
  }

  SongMetadata _songFromTableRow(Song row) {
    final effectivePath = ScopedFileAccess.resolvePathSync(row.path);
    final effectiveArtwork = row.artworkPath != null
        ? ScopedFileAccess.resolvePathSync(row.artworkPath!)
        : null;
    final effectiveThumbnail = row.thumbnailPath != null
        ? ScopedFileAccess.resolvePathSync(row.thumbnailPath!)
        : null;
    final effectiveVideoCover = row.videoCoverPath != null
        ? ScopedFileAccess.resolvePathSync(row.videoCoverPath!)
        : null;

    return SongMetadata(
      id: row.id,
      mediaId: row.mediaId,
      path: effectivePath,
      title: row.title ?? 'Unknown',
      album: row.album ?? 'Unknown',
      artist: row.artist ?? 'Unknown',
      albumArtist: row.albumArtist,
      duration: row.duration,
      artworkPath: effectiveArtwork,
      thumbnailPath: effectiveThumbnail,
      videoCoverPath: effectiveVideoCover,
      artworkWidth: row.artworkWidth,
      artworkHeight: row.artworkHeight,
      trackNumber: row.trackNumber,
      discNumber: row.discNumber,
      discTotal: row.discTotal,
      sourceFlags: row.sourceFlags,
      themeColorsBlob: row.themeColorsBlob,
      waveformBlob: row.waveformBlob,
      lastModifiedTime: row.lastModifiedTime,
      metadataTextScanned: row.metadataTextScanned,
      metadataImgScanned: row.metadataImgScanned,
      createdAt: row.createdAt,
      deletedAt: row.deletedAt,
      genres: _decodeGenres(row.genres),
      isAppModified: row.isAppModified,
      hasArtwork: row.hasArtwork,
      bitrate: row.bitrate,
      sampleRate: row.sampleRate,
      channels: row.channels,
      bitDepth: row.bitDepth,
      format: row.format,
      codec: row.codec,
      fileRating: row.fileRating,
      year: row.year,
      trackLufs: row.trackLufs,
      trackPeak: row.trackPeak,
      albumLufs: row.albumLufs,
      albumPeak: row.albumPeak,
      loudnessSource: row.loudnessSource,
      loudnessAnalyzedAt: row.loudnessAnalyzedAt,
      artworkSource: row.artworkSource,
      artworkUpdatedAt: row.artworkUpdatedAt,
    );
  }

  /// 把 [SongMetadata] 摊平成「整行写入」的 companion。
  ///
  /// 注意：除 `lastSeenRootScanSessionId` 外，所有列都是 `Value(...)`，
  /// 没有 `Value.absent()`。也就是说传进来的对象缺哪个字段，库里对应列就被
  /// 写成 NULL。调用方若需要「只改几列」，必须以 `existing.copyWith(...)`
  /// 为基底构造，不要用 `SongMetadata(...)` 重新拼一个。
  SongsCompanion _songCompanion(
    SongMetadata song, {
    int? lastSeenRootScanSessionId,
  }) {
    return SongsCompanion(
      path: Value(song.path),
      mediaId: Value(song.mediaId),
      title: Value(song.title),
      album: Value(song.album),
      artist: Value(song.artist),
      albumArtist: Value(song.albumArtist),
      duration: Value(song.duration),
      artworkPath: Value(song.artworkPath),
      thumbnailPath: Value(song.thumbnailPath),
      videoCoverPath: Value(song.videoCoverPath),
      artworkWidth: Value(song.artworkWidth),
      artworkHeight: Value(song.artworkHeight),
      trackNumber: Value(song.trackNumber),
      discNumber: Value(song.discNumber),
      discTotal: Value(song.discTotal),
      sourceFlags: Value(song.sourceFlags),
      themeColorsBlob: Value(song.themeColorsBlob),
      waveformBlob: Value(song.waveformBlob),
      lastModifiedTime: Value(song.lastModifiedTime),
      metadataTextScanned: Value(song.metadataTextScanned),
      metadataImgScanned: Value(song.metadataImgScanned),
      createdAt: Value(song.createdAt),
      deletedAt: Value(song.deletedAt),
      genres: Value(song.genres == null ? null : jsonEncode(song.genres)),
      isAppModified: Value(song.isAppModified),
      hasArtwork: Value(song.hasArtwork),
      bitrate: Value(song.bitrate),
      sampleRate: Value(song.sampleRate),
      channels: Value(song.channels),
      bitDepth: Value(song.bitDepth),
      format: Value(song.format),
      codec: Value(song.codec),
      fileRating: Value(song.fileRating),
      year: Value(song.year),
      trackLufs: Value(song.trackLufs),
      trackPeak: Value(song.trackPeak),
      albumLufs: Value(song.albumLufs),
      albumPeak: Value(song.albumPeak),
      loudnessSource: Value(song.loudnessSource),
      loudnessAnalyzedAt: Value(song.loudnessAnalyzedAt),
      artworkSource: Value(song.artworkSource),
      artworkUpdatedAt: Value(song.artworkUpdatedAt),
      lastSeenRootScanSessionId: lastSeenRootScanSessionId == null
          ? const Value.absent()
          : Value(lastSeenRootScanSessionId),
    );
  }

  static (String serverId, String remoteId) _parseRemoteUri(String uriString) {
    final info = RemoteMediaResolver.parseUri(uriString);
    if (info != null) {
      return (info.serverId, info.trackIdOrPath);
    }
    final uri = Uri.tryParse(uriString);
    if (uri != null) {
      final serverId = uri.host;
      final remoteId = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.join('/')
          : uri.path;
      return (serverId, remoteId);
    }
    return ('', uriString);
  }

  RemoteSongsCompanion _remoteSongCompanion(
    SongMetadata song, {
    String? coverArtId,
    String? suffix,
    int? bitRate,
    String? cachedFilePath,
  }) {
    final (serverId, remoteId) = _parseRemoteUri(song.path);
    final now = DateTime.now().millisecondsSinceEpoch;
    return RemoteSongsCompanion(
      id: song.id != null ? Value(song.id!) : const Value.absent(),
      serverId: Value(serverId),
      remoteId: Value(remoteId),
      virtualUri: Value(song.path),
      title: Value(song.title),
      album: Value(song.album),
      artist: Value(song.artist),
      albumArtist: Value(song.albumArtist),
      duration: Value(song.duration),
      artworkPath: Value(song.artworkPath),
      thumbnailPath: Value(song.thumbnailPath),
      artworkWidth: Value(song.artworkWidth),
      artworkHeight: Value(song.artworkHeight),
      trackNumber: Value(song.trackNumber),
      discNumber: Value(song.discNumber),
      discTotal: Value(song.discTotal),
      themeColorsBlob: Value(song.themeColorsBlob),
      waveformBlob: Value(song.waveformBlob),
      coverArtId: Value(coverArtId),
      suffix: Value(suffix),
      bitRate: Value(bitRate),
      cachedFilePath: Value(cachedFilePath),
      createdAt: Value(song.createdAt ?? now),
      updatedAt: Value(now),
      deletedAt: Value(song.deletedAt),
      year: Value(song.year),
    );
  }

  SongMetadata _songFromRemoteRow(QueryRow row) {
    return SongMetadata(
      id: row.read<int?>('id'),
      path: row.read<String>('virtualUri'),
      title: row.read<String?>('title') ?? 'Unknown',
      album: row.read<String?>('album') ?? 'Unknown',
      artist: row.read<String?>('artist') ?? 'Unknown',
      albumArtist: row.read<String?>('albumArtist'),
      duration: row.read<int?>('duration'),
      artworkPath: row.read<String?>('artworkPath'),
      thumbnailPath: row.read<String?>('thumbnailPath'),
      artworkWidth: row.read<int?>('artworkWidth'),
      artworkHeight: row.read<int?>('artworkHeight'),
      trackNumber: row.read<int?>('trackNumber'),
      discNumber: row.read<int?>('discNumber'),
      discTotal: row.read<int?>('discTotal'),
      themeColorsBlob: row.read<Uint8List?>('themeColorsBlob'),
      waveformBlob: row.read<Uint8List?>('waveformBlob'),
      createdAt: row.read<int?>('createdAt'),
      deletedAt: row.read<int?>('deletedAt'),
      year: row.read<int?>('year'),
    );
  }

  SongMetadata _songFromRemoteTableRow(RemoteSong row) {
    return SongMetadata(
      id: row.id,
      path: row.virtualUri,
      title: row.title ?? 'Unknown',
      album: row.album ?? 'Unknown',
      artist: row.artist ?? 'Unknown',
      albumArtist: row.albumArtist,
      duration: row.duration,
      artworkPath: row.artworkPath,
      thumbnailPath: row.thumbnailPath,
      artworkWidth: row.artworkWidth,
      artworkHeight: row.artworkHeight,
      trackNumber: row.trackNumber,
      discNumber: row.discNumber,
      discTotal: row.discTotal,
      themeColorsBlob: row.themeColorsBlob,
      waveformBlob: row.waveformBlob,
      createdAt: row.createdAt,
      deletedAt: row.deletedAt,
      year: row.year,
    );
  }

  LyricsCacheRecord _lyricsCacheFromRow(LyricsCache row) {
    return LyricsCacheRecord(
      id: row.id,
      cacheKey: row.cacheKey,
      source: LyricsCacheSource.fromDbValue(row.source),
      selectedTranslationLanguage: row.selectedTranslationLanguage,
      isSynced: row.isSynced,
      syncedLyrics: row.syncedLyrics,
      syncedLines: _decodeSyncedLines(row.syncedLinesJson),
      timelineOffsetMillis: row.timelineOffsetMillis,
      updatedAtMillis: row.updatedAtMillis,
    );
  }

  AcoustIDCacheRecord _acoustidCacheFromRow(AcoustidCache row) {
    return AcoustIDCacheRecord(
      id: row.id,
      fingerprint: row.fingerprint,
      durationSeconds: row.durationSeconds,
      resultsJson: row.resultsJson,
      updatedAtMillis: row.updatedAtMillis,
    );
  }

  ReleaseCoverCacheRecord _releaseCoverCacheFromRow(ReleaseCoverCache row) {
    return ReleaseCoverCacheRecord(
      id: row.id,
      releaseId: row.releaseId,
      largeUrl: row.largeUrl,
      thumbnailUrl: row.thumbnailUrl,
      updatedAtMillis: row.updatedAtMillis,
    );
  }

  ArtworkCacheRecord _artworkCacheFromRow(ArtworkCache row) {
    return ArtworkCacheRecord(
      id: row.id,
      md5: row.md5,
      artworkPath: row.artworkPath,
      thumbnailPath: row.thumbnailPath,
      artworkWidth: row.artworkWidth,
      artworkHeight: row.artworkHeight,
      themeColorsBlob: row.themeColorsBlob,
      updatedAtMillis: row.updatedAtMillis,
    );
  }

  ArtistCacheRecord _artistCacheFromRow(ArtistCache row) {
    return ArtistCacheRecord(
      id: row.id,
      queryKey: row.queryKey,
      artistId: row.artistId,
      artistName: row.artistName,
      sortName: row.sortName,
      disambiguation: row.disambiguation,
      country: row.country,
      imageFileTitle: row.imageFileTitle,
      imageUrl: row.imageUrl,
      thumbnailUrl: row.thumbnailUrl,
      areaName: row.areaName,
      beginDate: row.beginDate,
      endDate: row.endDate,
      tagsJson: row.tagsJson,
      rawSearchJson: row.rawSearchJson,
      rawDetailJson: row.rawDetailJson,
      noData: row.noData,
      imageFetchCompleted: row.imageFetchCompleted,
      updatedAtMillis: row.updatedAtMillis,
    );
  }

  ArtistImageCacheRecord _artistImageCacheFromRow(ArtistImageCache row) {
    return ArtistImageCacheRecord(
      id: row.id,
      artistId: row.artistId,
      imagePath: row.imagePath,
      sourceUrl: row.sourceUrl,
      width: row.width,
      height: row.height,
      updatedAtMillis: row.updatedAtMillis,
    );
  }

  LyricsTranslationCacheRecord _lyricsTranslationCacheFromRow(
    LyricsTranslationCache row,
  ) {
    return LyricsTranslationCacheRecord(
      id: row.id,
      cacheKey: row.cacheKey,
      languageCode: row.languageCode,
      translatedText: row.translatedText,
      translatedLines: _decodeTranslatedLines(row.translatedLinesJson),
      provider: row.provider,
      updatedAtMillis: row.updatedAtMillis,
    );
  }

  List<LyricLine> _decodeSyncedLines(String? rawValue) {
    if (rawValue == null || rawValue.trim().isEmpty) {
      return const <LyricLine>[];
    }
    final decodedValue = jsonDecode(rawValue);
    if (decodedValue is! List) return const <LyricLine>[];
    final lines = decodedValue
        .whereType<Map>()
        .map((item) => LyricLine.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
    return LrcUtils.refineWordDurations(lines);
  }

  List<String> _decodeTranslatedLines(String? rawValue) {
    if (rawValue == null || rawValue.trim().isEmpty) {
      return const <String>[];
    }
    final decodedValue = jsonDecode(rawValue);
    if (decodedValue is! List) return const <String>[];
    return decodedValue
        .map((item) => item?.toString() ?? '')
        .toList(growable: false);
  }

  /// 调试用：抓「整行写入把库里已有列洗成 NULL」的现行。
  ///
  /// `insertOrUpdateSong` / `insertOrUpdateSongsMerged` 都通过 [_songCompanion]
  /// 整行写入：每一列都是 `Value(...)`，没有 `Value.absent()`。因此用
  /// `SongMetadata(...)` 重新构造、而不是以库内记录为基底 `copyWith` 的调用方，
  /// 只要漏填某个字段，库里已有的值就会被一起写成 NULL
  /// （流派页整专辑消失、年份分组消失都是这个特征）。
  ///
  /// 正确写法见 `MetadataHelper.processMetadata`：`existing.copyWith(...)`，
  /// 未列出的列自动保持旧值。这里只在「旧值非空 → 新值变空」时告警，
  /// 用来兜住将来新增的写库调用方。
  ///
  /// 不检查 `artworkPath` / `thumbnailPath` / `waveformBlob` / `hasArtwork`：
  /// 这几列有合法的清空场景（封面被删、波形随元数据失效等）。
  void _debugWarnColumnWipe({
    required String source,
    required String path,
    required SongMetadata? before,
    required SongMetadata after,
  }) {
    if (before == null) return;

    final wiped = <String>[];
    void check(String name, Object? oldValue, Object? newValue) {
      if (oldValue == null) return;
      if (oldValue is String && oldValue.trim().isEmpty) return;
      if (oldValue is Iterable && oldValue.isEmpty) return;
      if (newValue == null || (newValue is String && newValue.trim().isEmpty)) {
        wiped.add(name);
      }
    }

    check('genres', before.genres, after.genres);
    check('year', before.year, after.year);
    check('albumArtist', before.albumArtist, after.albumArtist);
    check('duration', before.duration, after.duration);
    check('trackNumber', before.trackNumber, after.trackNumber);
    check('discNumber', before.discNumber, after.discNumber);
    check('discTotal', before.discTotal, after.discTotal);
    check('bitrate', before.bitrate, after.bitrate);
    check('sampleRate', before.sampleRate, after.sampleRate);
    check('channels', before.channels, after.channels);
    check('bitDepth', before.bitDepth, after.bitDepth);
    check('format', before.format, after.format);
    check('codec', before.codec, after.codec);
    check('fileRating', before.fileRating, after.fileRating);
    check('createdAt', before.createdAt, after.createdAt);
    if (wiped.isEmpty) return;

    final frames = StackTrace.current
        .toString()
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .take(18)
        .join('\n');
    AppLog.log(
      '[ColumnWipe] $source 整行写入把已有列清空: ${wiped.join(', ')}\n'
      '  path=$path\n'
      '$frames',
      mirrorToConsole: true,
    );
  }

  List<String>? _decodeGenres(String? rawValue) {
    if (rawValue == null || rawValue.trim().isEmpty) return null;
    final decoded = jsonDecode(rawValue);
    if (decoded is! List) return null;
    return decoded
        .map((item) => item?.toString() ?? '')
        .toList(growable: false);
  }

  LibraryInsightSongRecord _libraryInsightSongRecordFromRow(QueryRow row) {
    final rawPath = row.read<String>('path');
    final rawArtwork = row.read<String?>('artworkPath');
    final rawThumbnail = row.read<String?>('thumbnailPath');

    return LibraryInsightSongRecord(
      song: SongMetadata(
        id: row.read<int?>('id'),
        path: rawPath,
        title: row.read<String?>('title') ?? 'Unknown',
        album: row.read<String?>('album') ?? 'Unknown',
        artist: row.read<String?>('artist') ?? 'Unknown',
        duration: row.read<int?>('duration'),
        artworkPath: rawArtwork,
        thumbnailPath: rawThumbnail,
        artworkWidth: row.read<int?>('artworkWidth'),
        artworkHeight: row.read<int?>('artworkHeight'),
        trackNumber: row.read<int?>('trackNumber'),
        sourceFlags: row.read<int?>('sourceFlags'),
        themeColorsBlob: row.read<Uint8List?>('themeColorsBlob'),
        waveformBlob: row.read<Uint8List?>('waveformBlob'),
        lastModifiedTime: row.read<int?>('lastModifiedTime'),
        metadataTextScanned: row.read<int?>('metadataTextScanned'),
        metadataImgScanned: row.read<int?>('metadataImgScanned'),
        createdAt: row.read<int?>('createdAt'),
        genres: _decodeGenres(row.read<String?>('genres')),
        isAppModified: row.read<bool?>('isAppModified') ?? false,
        hasArtwork: row.read<bool?>('hasArtwork'),
        artworkSource: row.read<int?>('artworkSource') ?? ArtworkSource.auto,
        artworkUpdatedAt: row.read<int?>('artworkUpdatedAt'),
      ),
      playCount: row.read<int>('playCount'),
      lastPlayedAt: row.read<int?>('lastPlayedAt'),
    );
  }

  Future<void> _ensureIosDirectories() async {
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final currentSandbox = p.dirname(docDir.path);

      ScannerPathUtils.setIosSandboxDirs(
        docDir: docDir.path,
        libDir: p.join(currentSandbox, 'Library', 'Application Support'),
      );

      // Ensure the sharing directory is created so it's never grayed out in the files app!
      final sharingFolderPath = p.join(docDir.path, 'Vynody Music');
      final dir = Directory(sharingFolderPath);
      if (!dir.existsSync()) {
        try {
          dir.createSync(recursive: true);
          debugPrint(
            '[PathMigration] Created Vynody Music directory at: $sharingFolderPath',
          );
        } catch (e) {
          debugPrint(
            '[PathMigration] Failed to create Vynody Music directory: $e',
          );
        }
      }
    } catch (e) {
      debugPrint('[PathMigration] Failed to ensure iOS directories: $e');
    }
  }

  Future<void>? _healingSandboxPathsFuture;

  Future<void> healIosSandboxPaths() {
    if (!Platform.isIOS && !Platform.isMacOS) return Future.value();
    return _healingSandboxPathsFuture ??=
        _performHealIosSandboxPaths().whenComplete(() {
      _healingSandboxPathsFuture = null;
    });
  }

  Future<void> _performHealIosSandboxPaths() async {
    final healStopwatch = Stopwatch()..start();
    var healStage = 'init';
    final healTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      debugPrint('[PathMigration][Heartbeat] ${healStopwatch.elapsed.inSeconds}s | stage: $healStage');
    });
    try {
      healStage = 'getApplicationDocumentsDirectory';
      final docDir = await getApplicationDocumentsDirectory();
      final currentSandbox = p.dirname(docDir.path);

      healStage = 'SharedPreferences.getInstance';
      final prefs = await SharedPreferences.getInstance();
      final lastKnownSandbox = prefs.getString('last_known_sandbox_path');
      final lastKnownUuid = prefs.getString('last_vynody_sandbox_uuid') ??
          (lastKnownSandbox != null ? p.basename(lastKnownSandbox) : null);
      final currentUuid = p.basename(currentSandbox);

      final normalizedOldPrefixes = <String>{};

      if (lastKnownUuid == null) {
        // Initial install or legacy upgrade from a version without UUID tracking!
        // Sample thumbnail paths from database to safely harvest legacy Vynody UUIDs.
        healStage = 'sampling thumbnailPath for legacy UUIDs';
        debugPrint('[PathMigration] First run or legacy upgrade. Probing thumbnail paths for old UUIDs...');
        try {
          final rows = await customSelect(
            "SELECT DISTINCT thumbnailPath FROM songs "
            "WHERE thumbnailPath LIKE '%/Containers/Data/Application/%/Library/%/thumbnails/%' "
            "LIMIT 50",
          ).get();

          final uuidRegex = RegExp(r'/Containers/Data/Application/([^/]+)');
          final legacyUuids = <String>{};
          for (final row in rows) {
            final thumb = row.read<String?>('thumbnailPath');
            if (thumb == null) continue;
            final match = uuidRegex.firstMatch(thumb);
            if (match != null) {
              final oldUuid = match.group(1)!;
              if (oldUuid != currentUuid) {
                legacyUuids.add(oldUuid);
              }
            }
          }

          if (legacyUuids.isEmpty) {
            // Fresh install or no old Vynody data to heal
            await prefs.setString('last_vynody_sandbox_uuid', currentUuid);
            await prefs.setString('last_known_sandbox_path', currentSandbox);
            debugPrint('[PathMigration] No legacy sandbox UUIDs found. Set last_vynody_sandbox_uuid=$currentUuid.');
            return;
          }

          // Found verified historical Vynody UUIDs!
          ScopedFileAccess.addHistoricalSandboxUuids(legacyUuids);
          for (final oldUuid in legacyUuids) {
            normalizedOldPrefixes.add('/var/mobile/Containers/Data/Application/$oldUuid');
          }
        } catch (e) {
          debugPrint('[PathMigration] Failed to probe thumbnail paths: $e');
        }
      } else if (lastKnownUuid == currentUuid) {
        // Steady-state: UUID unchanged. Fast pass!
        debugPrint('[PathMigration] Sandbox UUID unchanged ($currentUuid). Nothing to heal.');
        return;
      } else {
        // Sandbox UUID rotated! (e.g. reinstall or backup restore)
        debugPrint('[PathMigration] Sandbox UUID rotated from $lastKnownUuid to $currentUuid.');
        ScopedFileAccess.addHistoricalSandboxUuids([lastKnownUuid]);
        normalizedOldPrefixes.add('/var/mobile/Containers/Data/Application/$lastKnownUuid');
      }

      if (normalizedOldPrefixes.isEmpty) {
        await prefs.setString('last_vynody_sandbox_uuid', currentUuid);
        await prefs.setString('last_known_sandbox_path', currentSandbox);
        debugPrint('[PathMigration] No old sandbox prefixes found. Finished.');
        return;
      }

      debugPrint(
        '[PathMigration] Healing sandbox UUID paths on iOS/macOS. Old: $normalizedOldPrefixes -> Current: $currentSandbox',
      );

      final prefixReplacements = <String, String>{
        for (final oldPrefix in normalizedOldPrefixes) oldPrefix: currentSandbox,
      };
      healStage = 'migrating prefix replacements';
      await migrateIosPathPrefixes(prefixReplacements);

      // Always save the current sandbox path and UUID on success
      await prefs.setString('last_vynody_sandbox_uuid', currentUuid);
      await prefs.setString('last_known_sandbox_path', currentSandbox);
      await prefs.remove('known_vynody_sandbox_uuids');
      debugPrint('[PathMigration] Path healing completed successfully.');
    } catch (e, st) {
      debugPrint(
        '[PathMigration] Error running iOS sandbox path healing: $e\n$st',
      );
    } finally {
      healTimer.cancel();
      healStopwatch.stop();
      debugPrint('[PathMigration] Path healing finished in ${healStopwatch.elapsedMilliseconds}ms.');
    }
  }

  /// Migrates persisted database rows, playlists, playback session, and
  /// `root_paths` on iOS/macOS when directory prefixes change (e.g. own sandbox
  /// UUID rotation or external app container UUID rotation after app update).
  Future<void> migrateIosPathPrefixes(
    Map<String, String> prefixReplacements,
  ) async {
    if ((!Platform.isIOS && !Platform.isMacOS) || prefixReplacements.isEmpty) {
      return;
    }

    final docDir = await getApplicationDocumentsDirectory();
    final currentSandbox = p.dirname(docDir.path);
    final prefs = await SharedPreferences.getInstance();

    final pairs = <(String, String)>[];
    final seenPairs = <String>{};
    for (final entry in prefixReplacements.entries) {
      final oldRaw = entry.key;
      final newRaw = entry.value;
      if (oldRaw.isEmpty || newRaw.isEmpty || oldRaw == newRaw) continue;

      final oldNoPrivate = oldRaw.replaceFirst(RegExp(r'^/private'), '');
      final oldWithPrivate = oldNoPrivate.startsWith('/')
          ? '/private$oldNoPrivate'
          : '/private/$oldNoPrivate';
      final newNoPrivate = newRaw.replaceFirst(RegExp(r'^/private'), '');
      final newWithPrivate = newNoPrivate.startsWith('/')
          ? '/private$newNoPrivate'
          : '/private/$newNoPrivate';

      void addPair(String o, String n) {
        if (o == n) return;
        final key = '$o\u0000$n';
        if (seenPairs.add(key)) {
          pairs.add((o, n));
        }
      }

      addPair(oldWithPrivate, newWithPrivate);
      addPair(oldNoPrivate, newNoPrivate);
    }

    if (pairs.isEmpty) return;

    // 1. Update SQLite tables in a single transaction using indexed prefix matching
    await transaction(() async {
      for (final pair in pairs) {
        final oldPrefix = pair.$1;
        final newPrefix = pair.$2;
        final oldLike = '$oldPrefix%';

        // A. songs: UPDATE OR IGNORE handles unique path collisions instantly in O(log N)
        await customStatement(
          'UPDATE OR IGNORE songs SET '
          'path = REPLACE(path, ?, ?), '
          'artworkPath = CASE WHEN artworkPath LIKE ? THEN REPLACE(artworkPath, ?, ?) ELSE artworkPath END, '
          'thumbnailPath = CASE WHEN thumbnailPath LIKE ? THEN REPLACE(thumbnailPath, ?, ?) ELSE thumbnailPath END '
          'WHERE path LIKE ?',
          <Object>[
            oldPrefix, newPrefix,
            oldLike, oldPrefix, newPrefix,
            oldLike, oldPrefix, newPrefix,
            oldLike,
          ],
        );
        // Delete old songs that collided with existing songs in target path
        await customStatement('DELETE FROM songs WHERE path LIKE ?', <Object>[oldLike]);
        // Catch any standalone artworkPath or thumbnailPath pointing to oldPrefix
        await customStatement('UPDATE songs SET artworkPath = REPLACE(artworkPath, ?, ?) WHERE artworkPath LIKE ?', <Object>[oldPrefix, newPrefix, oldLike]);
        await customStatement('UPDATE songs SET thumbnailPath = REPLACE(thumbnailPath, ?, ?) WHERE thumbnailPath LIKE ?', <Object>[oldPrefix, newPrefix, oldLike]);

        // B. song_play_history
        await customStatement('UPDATE song_play_history SET songPath = REPLACE(songPath, ?, ?) WHERE songPath LIKE ?', <Object>[oldPrefix, newPrefix, oldLike]);

        // C. song_ratings
        await customStatement('UPDATE OR IGNORE song_ratings SET songPath = REPLACE(songPath, ?, ?) WHERE songPath LIKE ?', <Object>[oldPrefix, newPrefix, oldLike]);
        await customStatement('DELETE FROM song_ratings WHERE songPath LIKE ?', <Object>[oldLike]);

        // D. lyrics_cache
        await customStatement('UPDATE OR IGNORE lyrics_cache SET cacheKey = REPLACE(cacheKey, ?, ?) WHERE cacheKey LIKE ?', <Object>[oldPrefix, newPrefix, oldLike]);
        await customStatement('DELETE FROM lyrics_cache WHERE cacheKey LIKE ?', <Object>[oldLike]);

        // E. lyrics_translation_cache
        await customStatement('UPDATE OR IGNORE lyrics_translation_cache SET cacheKey = REPLACE(cacheKey, ?, ?) WHERE cacheKey LIKE ?', <Object>[oldPrefix, newPrefix, oldLike]);
        await customStatement('DELETE FROM lyrics_translation_cache WHERE cacheKey LIKE ?', <Object>[oldLike]);

        // F. artist_image_cache
        await customStatement('UPDATE artist_image_cache SET imagePath = REPLACE(imagePath, ?, ?) WHERE imagePath LIKE ?', <Object>[oldPrefix, newPrefix, oldLike]);

        // G. folder_entries
        await customStatement(
          'UPDATE OR IGNORE folder_entries SET '
          'folderPath = REPLACE(folderPath, ?, ?), '
          'rootPath = REPLACE(rootPath, ?, ?), '
          'coverSongPath = REPLACE(coverSongPath, ?, ?), '
          'coverThumbnailPath = REPLACE(coverThumbnailPath, ?, ?), '
          'coverArtworkPath = REPLACE(coverArtworkPath, ?, ?) '
          'WHERE folderPath LIKE ? OR rootPath LIKE ? OR coverSongPath LIKE ? '
          'OR coverThumbnailPath LIKE ? OR coverArtworkPath LIKE ?',
          <Object>[
            oldPrefix, newPrefix,
            oldPrefix, newPrefix,
            oldPrefix, newPrefix,
            oldPrefix, newPrefix,
            oldPrefix, newPrefix,
            oldLike, oldLike, oldLike, oldLike, oldLike,
          ],
        );
        await customStatement(
          'DELETE FROM folder_entries WHERE folderPath LIKE ?',
          <Object>[oldLike],
        );

        // H. song_roots
        await customStatement('UPDATE OR IGNORE song_roots SET song_path = REPLACE(song_path, ?, ?), root_path = REPLACE(root_path, ?, ?) WHERE song_path LIKE ? OR root_path LIKE ?', <Object>[oldPrefix, newPrefix, oldPrefix, newPrefix, oldLike, oldLike]);
        await customStatement('DELETE FROM song_roots WHERE song_path LIKE ? OR root_path LIKE ?', <Object>[oldLike, oldLike]);
      }
    });

    String? replacePrefix(String value) {
      for (final pair in pairs) {
        if (value.startsWith(pair.$1)) {
          return '${pair.$2}${value.substring(pair.$1.length)}';
        }
      }
      return null;
    }

    // 2. Migrate playlists.json across all prefixes in a single pass
    try {
      final playlistsFile = File(
        p.join(
          currentSandbox,
          'Library',
          'Application Support',
          'playlists.json',
        ),
      );
      String? playlistsJson;
      if (await playlistsFile.exists()) {
        playlistsJson = await playlistsFile.readAsString();
      } else {
        playlistsJson = prefs.getString('playlists');
      }
      if (playlistsJson != null && playlistsJson.trim().isNotEmpty) {
        final List<dynamic> jsonList = jsonDecode(playlistsJson);
        bool changed = false;
        for (final playlist in jsonList) {
          if (playlist is Map<String, dynamic>) {
            final songs = playlist['songs'];
            if (songs is List) {
              for (final song in songs) {
                if (song is Map<String, dynamic>) {
                  final path = song['path'];
                  if (path is String) {
                    final nextPath = replacePrefix(path);
                    if (nextPath != null) {
                      song['path'] = nextPath;
                      changed = true;
                    }
                  }
                  final thumbnailPath = song['thumbnailPath'];
                  if (thumbnailPath is String) {
                    final nextThumb = replacePrefix(thumbnailPath);
                    if (nextThumb != null) {
                      song['thumbnailPath'] = nextThumb;
                      changed = true;
                    }
                  }
                }
              }
            }
          }
        }
        if (changed || !await playlistsFile.exists()) {
          final parent = playlistsFile.parent;
          if (!parent.existsSync()) {
            await parent.create(recursive: true);
          }
          final tmpFile = File('${playlistsFile.path}.tmp');
          await tmpFile.writeAsString(jsonEncode(jsonList), flush: true);
          if (await playlistsFile.exists()) {
            await playlistsFile.delete();
          }
          await tmpFile.rename(playlistsFile.path);
          debugPrint('[PathMigration] Migrated playlists file.');
        }
        if (prefs.containsKey('playlists')) {
          await prefs.remove('playlists');
        }
      }
    } catch (e) {
      debugPrint('[PathMigration] Failed to migrate playlists: $e');
    }

    // 3. Migrate playback_session.json across all prefixes in a single pass
    try {
      final sessionFile = File(
        p.join(
          currentSandbox,
          'Library',
          'Application Support',
          'playback_session.json',
        ),
      );
      String? rawSession;
      if (await sessionFile.exists()) {
        rawSession = await sessionFile.readAsString();
      } else {
        rawSession = prefs.getString('playback_session_v1');
      }
      if (rawSession != null && rawSession.trim().isNotEmpty) {
        final decoded = jsonDecode(rawSession);
        if (decoded is Map<String, dynamic>) {
          bool changed = false;
          final queue = decoded['queue'];
          if (queue is List) {
            for (final song in queue) {
              if (song is Map<String, dynamic>) {
                final path = song['path'];
                if (path is String) {
                  final nextPath = replacePrefix(path);
                  if (nextPath != null) {
                    song['path'] = nextPath;
                    changed = true;
                  }
                }
                final thumbnailPath = song['thumbnailPath'];
                if (thumbnailPath is String) {
                  final nextThumb = replacePrefix(thumbnailPath);
                  if (nextThumb != null) {
                    song['thumbnailPath'] = nextThumb;
                    changed = true;
                  }
                }
              }
            }
          }
          if (changed || !await sessionFile.exists()) {
            final parent = sessionFile.parent;
            if (!parent.existsSync()) {
              await parent.create(recursive: true);
            }
            final tmpFile = File('${sessionFile.path}.tmp');
            await tmpFile.writeAsString(jsonEncode(decoded), flush: true);
            if (await sessionFile.exists()) {
              await sessionFile.delete();
            }
            await tmpFile.rename(sessionFile.path);
            debugPrint('[PathMigration] Migrated playback_session file.');
          }
          if (prefs.containsKey('playback_session_v1')) {
            await prefs.remove('playback_session_v1');
          }
        }
      }
    } catch (e) {
      debugPrint('[PathMigration] Failed to migrate playback_session: $e');
    }

    // 4. Update root_paths in SharedPreferences
    try {
      final rootPaths = prefs.getStringList('root_paths');
      if (rootPaths != null) {
        final updatedRootPaths = rootPaths.map((root) {
          final replaced = replacePrefix(root);
          if (replaced != null) return replaced;
          return ScannerPathUtils.resolveIosSandboxPath(root);
        }).toList();
        final normalized =
            ScannerPathUtils.normalizeDeclaredRootPaths(updatedRootPaths);
        await prefs.setStringList('root_paths', normalized);
        ScannerPathUtils.setExternalRoots(normalized);
      }
    } catch (e) {
      debugPrint('[PathMigration] Failed to migrate root_paths: $e');
    }
  }
}

class Songs extends Table {
  @override
  String get tableName => 'songs';

  IntColumn get id => integer().autoIncrement().named('id')();
  IntColumn get mediaId => integer().nullable().named('mediaId')();
  TextColumn get path => text().named('path')();
  TextColumn get title => text().nullable().named('title')();
  TextColumn get album => text().nullable().named('album')();
  TextColumn get artist => text().nullable().named('artist')();
  TextColumn get albumArtist => text().nullable().named('albumArtist')();
  IntColumn get duration => integer().nullable().named('duration')();
  TextColumn get artworkPath => text().nullable().named('artworkPath')();
  TextColumn get thumbnailPath => text().nullable().named('thumbnailPath')();
  TextColumn get videoCoverPath => text().nullable().named('videoCoverPath')();
  IntColumn get artworkWidth => integer().nullable().named('artworkWidth')();
  IntColumn get artworkHeight => integer().nullable().named('artworkHeight')();
  IntColumn get trackNumber => integer().nullable().named('trackNumber')();
  IntColumn get discNumber => integer().nullable().named('discNumber')();
  IntColumn get discTotal => integer().nullable().named('discTotal')();
  IntColumn get sourceFlags => integer().nullable().named('sourceFlags')();
  BlobColumn get themeColorsBlob =>
      blob().nullable().named('themeColorsBlob')();
  BlobColumn get waveformBlob => blob().nullable().named('waveformBlob')();
  IntColumn get lastModifiedTime =>
      integer().nullable().named('lastModifiedTime')();
  IntColumn get metadataTextScanned =>
      integer().nullable().named('metadataTextScanned')();
  IntColumn get metadataImgScanned =>
      integer().nullable().named('metadataImgScanned')();
  IntColumn get createdAt => integer().nullable().named('createdAt')();
  IntColumn get deletedAt => integer().nullable().named('deletedAt')();
  TextColumn get genres => text().nullable().named('genres')();
  BoolColumn get isAppModified =>
      boolean().withDefault(const Constant(false)).named('isAppModified')();
  BoolColumn get hasArtwork =>
      boolean().nullable().named('hasArtwork')();
  IntColumn get bitrate => integer().nullable().named('bitrate')();
  IntColumn get sampleRate => integer().nullable().named('sampleRate')();
  IntColumn get channels => integer().nullable().named('channels')();
  IntColumn get bitDepth => integer().nullable().named('bitDepth')();
  TextColumn get format => text().nullable().named('format')();
  TextColumn get codec => text().nullable().named('codec')();
  IntColumn get fileRating => integer().nullable().named('fileRating')();
  IntColumn get year => integer().nullable().named('year')();
  RealColumn get trackLufs => real().nullable().named('trackLufs')();
  RealColumn get trackPeak => real().nullable().named('trackPeak')();
  RealColumn get albumLufs => real().nullable().named('albumLufs')();
  RealColumn get albumPeak => real().nullable().named('albumPeak')();
  IntColumn get loudnessSource => integer().nullable().named('loudnessSource')();
  IntColumn get loudnessAnalyzedAt =>
      integer().nullable().named('loudnessAnalyzedAt')();
  IntColumn get artworkSource =>
      integer().withDefault(const Constant(0)).named('artworkSource')();
  IntColumn get artworkUpdatedAt =>
      integer().nullable().named('artworkUpdatedAt')();
  IntColumn get lastSeenRootScanSessionId =>
      integer().nullable().named('lastSeenRootScanSessionId')();

  @override
  List<String> get customConstraints => const ['UNIQUE(path)'];
}

class SongRoots extends Table {
  @override
  String get tableName => 'song_roots';

  TextColumn get songPath => text().named('song_path')();
  TextColumn get rootPath => text().named('root_path')();

  @override
  Set<Column> get primaryKey => {songPath, rootPath};
}

class SongPlayHistories extends Table {
  @override
  String get tableName => 'song_play_history';

  IntColumn get id => integer().autoIncrement().named('id')();
  TextColumn get songPath => text().named('songPath')();
  IntColumn get playedAt => integer().named('playedAt')();
  IntColumn get playedDurationMillis =>
      integer().nullable().named('playedDurationMillis')();
  IntColumn get songDurationMillis =>
      integer().nullable().named('songDurationMillis')();
  TextColumn get source => text().nullable().named('source')();
}

class LyricsCaches extends Table {
  @override
  String get tableName => 'lyrics_cache';

  IntColumn get id => integer().autoIncrement().named('id')();
  TextColumn get cacheKey => text().named('cacheKey')();
  TextColumn get source => text().named('source')();

  /// 用户在这首歌上选中的**译文**展示语言；空 = 跟随全局设置。
  ///
  /// 只表示「要看哪种语言的译文」，与译文的 `languageCode`（那条译文本身是
  /// 什么语言）不是一回事。曾有同名 `languageCode` 列表示「歌词本体语言」，
  /// 因全项目从未赋值，已于 schema 49 删除。
  TextColumn get selectedTranslationLanguage =>
      text().withDefault(const Constant('')).named('selectedTranslationLanguage')();

  BoolColumn get isSynced => boolean().named('isSynced')();
  TextColumn get syncedLyrics => text().nullable().named('syncedLyrics')();
  TextColumn get syncedLinesJson => text().named('syncedLinesJson')();
  IntColumn get timelineOffsetMillis =>
      integer().named('timelineOffsetMillis')();
  IntColumn get updatedAtMillis => integer().named('updatedAtMillis')();

  @override
  List<String> get customConstraints => const ['UNIQUE(cacheKey)'];
}

class LyricsHistories extends Table {
  @override
  String get tableName => 'lyrics_history';

  IntColumn get id => integer().autoIncrement().named('id')();
  TextColumn get cacheKey => text().named('cacheKey')();
  TextColumn get actionType => text().named('actionType')();
  TextColumn get description => text().named('description')();
  TextColumn get lyrics => text().named('lyrics')();
  TextColumn get translation => text().nullable().named('translation')();
  IntColumn get timelineOffsetMillis =>
      integer().withDefault(const Constant(0)).named('timelineOffsetMillis')();
  IntColumn get createdAtMillis => integer().named('createdAtMillis')();
}

class AcoustidCaches extends Table {
  @override
  String get tableName => 'acoustid_cache';

  IntColumn get id => integer().autoIncrement().named('id')();
  TextColumn get fingerprint => text().named('fingerprint')();
  IntColumn get durationSeconds => integer().named('durationSeconds')();
  TextColumn get resultsJson => text().named('resultsJson')();
  IntColumn get updatedAtMillis => integer().named('updatedAtMillis')();

  @override
  List<String> get customConstraints => const ['UNIQUE(fingerprint)'];
}

class ReleaseCoverCaches extends Table {
  @override
  String get tableName => 'release_cover_cache';

  IntColumn get id => integer().autoIncrement().named('id')();
  TextColumn get releaseId => text().named('releaseId')();
  TextColumn get largeUrl => text().nullable().named('largeUrl')();
  TextColumn get thumbnailUrl => text().nullable().named('thumbnailUrl')();
  IntColumn get updatedAtMillis => integer().named('updatedAtMillis')();

  @override
  List<String> get customConstraints => const ['UNIQUE(releaseId)'];
}

class ArtistCaches extends Table {
  @override
  String get tableName => 'artist_cache';

  IntColumn get id => integer().autoIncrement().named('id')();
  TextColumn get queryKey => text().named('queryKey')();
  TextColumn get artistId => text().nullable().named('artistId')();
  TextColumn get artistName => text().nullable().named('artistName')();
  TextColumn get sortName => text().nullable().named('sortName')();
  TextColumn get disambiguation => text().nullable().named('disambiguation')();
  TextColumn get country => text().nullable().named('country')();
  TextColumn get imageFileTitle => text().nullable().named('imageFileTitle')();
  TextColumn get imageUrl => text().nullable().named('imageUrl')();
  TextColumn get thumbnailUrl => text().nullable().named('thumbnailUrl')();
  TextColumn get areaName => text().nullable().named('areaName')();
  TextColumn get beginDate => text().nullable().named('beginDate')();
  TextColumn get endDate => text().nullable().named('endDate')();
  TextColumn get tagsJson => text().nullable().named('tagsJson')();
  TextColumn get rawSearchJson => text().nullable().named('rawSearchJson')();
  TextColumn get rawDetailJson => text().nullable().named('rawDetailJson')();
  BoolColumn get noData => boolean().named('noData')();
  BoolColumn get imageFetchCompleted =>
      boolean().named('imageFetchCompleted')();
  IntColumn get updatedAtMillis => integer().named('updatedAtMillis')();

  @override
  List<String> get customConstraints => const ['UNIQUE(queryKey)'];
}

class ArtistImageCaches extends Table {
  @override
  String get tableName => 'artist_image_cache';

  IntColumn get id => integer().autoIncrement().named('id')();
  TextColumn get artistId => text().named('artistId')();
  TextColumn get imagePath => text().named('imagePath')();
  TextColumn get sourceUrl => text().nullable().named('sourceUrl')();
  IntColumn get width => integer().nullable().named('width')();
  IntColumn get height => integer().nullable().named('height')();
  IntColumn get updatedAtMillis => integer().named('updatedAtMillis')();

  @override
  List<String> get customConstraints => const ['UNIQUE(artistId)'];
}

class LyricsTranslationCaches extends Table {
  @override
  String get tableName => 'lyrics_translation_cache';

  IntColumn get id => integer().autoIncrement().named('id')();
  TextColumn get cacheKey => text().named('cacheKey')();
  TextColumn get languageCode => text().named('languageCode')();
  TextColumn get translatedText => text().named('translatedText')();
  TextColumn get translatedLinesJson => text().named('translatedLinesJson')();
  TextColumn get provider => text().nullable().named('provider')();
  IntColumn get updatedAtMillis => integer().named('updatedAtMillis')();

  @override
  List<String> get customConstraints => const [
    'UNIQUE(cacheKey, languageCode)',
  ];
}

class ArtworkCaches extends Table {
  @override
  String get tableName => 'artwork_cache';

  IntColumn get id => integer().autoIncrement().named('id')();
  TextColumn get md5 => text().named('md5')();
  TextColumn get artworkPath => text().nullable().named('artworkPath')();
  TextColumn get thumbnailPath => text().nullable().named('thumbnailPath')();
  IntColumn get artworkWidth => integer().nullable().named('artworkWidth')();
  IntColumn get artworkHeight => integer().nullable().named('artworkHeight')();
  BlobColumn get themeColorsBlob => blob().nullable().named('themeColorsBlob')();
  IntColumn get updatedAtMillis => integer().named('updatedAtMillis')();

  @override
  List<String> get customConstraints => const ['UNIQUE(md5)'];
}

class RemoteSongs extends Table {
  @override
  String get tableName => 'remote_songs';

  IntColumn get id => integer().autoIncrement().named('id')();
  TextColumn get serverId => text().named('serverId')();
  TextColumn get remoteId => text().named('remoteId')();
  TextColumn get virtualUri => text().named('virtualUri')();
  TextColumn get title => text().nullable().named('title')();
  TextColumn get album => text().nullable().named('album')();
  TextColumn get artist => text().nullable().named('artist')();
  TextColumn get albumArtist => text().nullable().named('albumArtist')();
  IntColumn get duration => integer().nullable().named('duration')();
  TextColumn get artworkPath => text().nullable().named('artworkPath')();
  TextColumn get thumbnailPath => text().nullable().named('thumbnailPath')();
  IntColumn get artworkWidth => integer().nullable().named('artworkWidth')();
  IntColumn get artworkHeight => integer().nullable().named('artworkHeight')();
  IntColumn get trackNumber => integer().nullable().named('trackNumber')();
  IntColumn get discNumber => integer().nullable().named('discNumber')();
  IntColumn get discTotal => integer().nullable().named('discTotal')();
  BlobColumn get themeColorsBlob =>
      blob().nullable().named('themeColorsBlob')();
  BlobColumn get waveformBlob => blob().nullable().named('waveformBlob')();
  TextColumn get coverArtId => text().nullable().named('coverArtId')();
  TextColumn get suffix => text().nullable().named('suffix')();
  IntColumn get bitRate => integer().nullable().named('bitRate')();
  TextColumn get cachedFilePath => text().nullable().named('cachedFilePath')();
  IntColumn get createdAt => integer().nullable().named('createdAt')();
  IntColumn get updatedAt => integer().nullable().named('updatedAt')();
  IntColumn get deletedAt => integer().nullable().named('deletedAt')();
  IntColumn get year => integer().nullable().named('year')();

  @override
  List<String> get customConstraints => const ['UNIQUE(virtualUri)'];
}

/// 目录级派生数据索引：一个目录一行。
///
/// 收敛了三类原本分散或在读时才计算的数据：
/// 1. 统计：`songCount` / `totalDurationMs`，含整棵子树。`statsValid` 标记该行
///    是否由一次完整的根加载算出——扫描中断或单根失败时保持 false，读取方据此
///    回落现算，避免把半截数据当权威值显示。
/// 2. 封面：`coverSongPath` 是代表歌曲（封面语义的权威来源），
///    `coverThumbnailPath` / `coverArtworkPath` 是它的冗余快路径。冗余列允许读到后
///    先验存在性，失效或查不到歌曲时回退 `coverSongPath` 再查 songs，不单独作为
///    正确性依据。
/// 3. `rootPath`：所属根目录，用于按根批量清理，避免每次用 LIKE 前缀扫全表。
class FolderEntries extends Table {
  @override
  String get tableName => 'folder_entries';

  TextColumn get folderPath => text().named('folderPath')();
  TextColumn get rootPath =>
      text().withDefault(const Constant('')).named('rootPath')();
  IntColumn get songCount =>
      integer().withDefault(const Constant(0)).named('songCount')();
  IntColumn get totalDurationMs =>
      integer().withDefault(const Constant(0)).named('totalDurationMs')();
  TextColumn get coverSongPath => text().nullable().named('coverSongPath')();
  TextColumn get coverThumbnailPath =>
      text().nullable().named('coverThumbnailPath')();
  TextColumn get coverArtworkPath =>
      text().nullable().named('coverArtworkPath')();
  IntColumn get updatedAtMillis => integer().named('updatedAtMillis')();
  BoolColumn get statsValid =>
      boolean().withDefault(const Constant(false)).named('statsValid')();

  @override
  Set<Column> get primaryKey => {folderPath};
}

class RemoteLibraryCaches extends Table {
  @override
  String get tableName => 'remote_library_caches';

  TextColumn get serverId => text().named('serverId')();
  TextColumn get category => text().named('category')(); // 'songs', 'albums', 'artists', 'playlists', 'starred_songs'
  TextColumn get dataJson => text().named('dataJson')();
  IntColumn get count => integer().nullable().named('count')();
  IntColumn get updatedAtMillis => integer().named('updatedAtMillis')();

  @override
  Set<Column> get primaryKey => {serverId, category};
}

class SongRatings extends Table {
  @override
  String get tableName => 'song_ratings';

  TextColumn get songPath => text().named('songPath')();
  IntColumn get rating => integer().named('rating')();
  IntColumn get updatedAtMillis => integer().named('updatedAtMillis')();

  @override
  Set<Column> get primaryKey => {songPath};
}

class ArtworkPalettes extends Table {
  @override
  String get tableName => 'artwork_palettes';

  TextColumn get artworkHash => text().named('artworkHash')();
  BlobColumn get profileBlob => blob().named('profileBlob')();
  IntColumn get updatedAtMillis => integer().named('updatedAtMillis')();

  @override
  Set<Column> get primaryKey => {artworkHash};
}

/// Last.fm 上报队列。
///
/// 入队即快照上报所需字段：曲目随后可能被删除、改名或重新打标签，
/// 但「当时听的是什么」不该跟着变；同时冲刷时也不必回查 songs 表。
class ScrobbleQueues extends Table {
  @override
  String get tableName => 'scrobble_queue';

  IntColumn get id => integer().autoIncrement().named('id')();
  TextColumn get songPath => text().nullable().named('songPath')();
  TextColumn get artist => text().named('artist')();
  TextColumn get track => text().named('track')();
  TextColumn get album => text().nullable().named('album')();
  TextColumn get albumArtist => text().nullable().named('albumArtist')();
  TextColumn get mbid => text().nullable().named('mbid')();
  IntColumn get durationSeconds => integer().nullable().named('durationSeconds')();
  IntColumn get trackNumber => integer().nullable().named('trackNumber')();

  /// Unix 秒，即 Last.fm 的 `timestamp[i]`。
  IntColumn get playedAt => integer().named('playedAt')();
  IntColumn get attempts => integer().withDefault(const Constant(0)).named('attempts')();
  TextColumn get lastError => text().nullable().named('lastError')();
  IntColumn get createdAt => integer().named('createdAt')();
}

extension MetadataSongRatingsOps on MetadataDriftDatabase {
  Future<Map<String, int>> getAllSongRatings() async {
    final rows = await select(songRatings).get();
    final result = <String, int>{};
    for (final row in rows) {
      if (row.rating >= 0 && row.rating <= 5) {
        result[row.songPath] = row.rating;
      }
    }
    return result;
  }

  Future<Map<String, int>> getAllFileRatings() async {
    final query = selectOnly(songs)
      ..addColumns([songs.path, songs.fileRating])
      ..where(songs.fileRating.isNotNull() & songs.fileRating.isBiggerThanValue(0));
    final rows = await query.get();
    final result = <String, int>{};
    for (final row in rows) {
      final path = row.read(songs.path);
      final fileRating = row.read(songs.fileRating);
      if (path != null && fileRating != null && fileRating > 0 && fileRating <= 5) {
        result[path] = fileRating;
      }
    }
    return result;
  }

  Stream<Map<String, int>> watchAllFileRatings() {
    final query = selectOnly(songs)
      ..addColumns([songs.path, songs.fileRating])
      ..where(songs.fileRating.isNotNull() & songs.fileRating.isBiggerThanValue(0));
    return query.watch().map((rows) {
      final result = <String, int>{};
      for (final row in rows) {
        final path = row.read(songs.path);
        final fileRating = row.read(songs.fileRating);
        if (path != null && fileRating != null && fileRating > 0 && fileRating <= 5) {
          result[path] = fileRating;
        }
      }
      return result;
    });
  }

  Future<void> setSongRating(String songPath, int rating) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await into(songRatings).insertOnConflictUpdate(
      SongRatingsCompanion(
        songPath: Value(songPath),
        rating: Value(rating),
        updatedAtMillis: Value(now),
      ),
    );
  }

  Future<void> deleteSongRating(String songPath) async {
    await (delete(songRatings)..where((t) => t.songPath.equals(songPath))).go();
  }

  Future<void> clearAllSongRatings() async {
    await delete(songRatings).go();
  }
}

extension MetadataArtworkPalettesOps on MetadataDriftDatabase {
  Future<Map<String, Uint8List>> getAllArtworkPalettes() async {
    final rows = await select(artworkPalettes).get();
    final result = <String, Uint8List>{};
    for (final row in rows) {
      result[row.artworkHash] = row.profileBlob;
    }
    return result;
  }

  Future<List<ArtworkPaletteRecord>> getAllArtworkPaletteRecords() async {
    final rows = await select(artworkPalettes).get();
    return rows
        .map(
          (row) => ArtworkPaletteRecord(
            artworkHash: row.artworkHash,
            profileBlob: row.profileBlob,
            updatedAtMillis: row.updatedAtMillis,
          ),
        )
        .toList(growable: false);
  }

  Future<Uint8List?> getArtworkPalette(String artworkHash) async {
    final row = await (select(artworkPalettes)
          ..where((t) => t.artworkHash.equals(artworkHash)))
        .getSingleOrNull();
    return row?.profileBlob;
  }

  Future<void> upsertArtworkPalette(
    String artworkHash,
    Uint8List profileBlob,
  ) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await upsertArtworkPaletteWithTimestamp(artworkHash, profileBlob, now);
  }

  Future<void> upsertArtworkPaletteWithTimestamp(
    String artworkHash,
    Uint8List profileBlob,
    int updatedAtMillis,
  ) async {
    await into(artworkPalettes).insertOnConflictUpdate(
      ArtworkPalettesCompanion(
        artworkHash: Value(artworkHash),
        profileBlob: Value(profileBlob),
        updatedAtMillis: Value(updatedAtMillis),
      ),
    );
  }

  Future<void> upsertArtworkPalettesBatch(
    List<ArtworkPaletteRecord> records,
  ) async {
    if (records.isEmpty) return;
    await batch((b) {
      for (final record in records) {
        b.insert(
          artworkPalettes,
          ArtworkPalettesCompanion(
            artworkHash: Value(record.artworkHash),
            profileBlob: Value(record.profileBlob),
            updatedAtMillis: Value(record.updatedAtMillis),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  Future<void> deleteArtworkPalette(String artworkHash) async {
    await (delete(artworkPalettes)
          ..where((t) => t.artworkHash.equals(artworkHash)))
        .go();
  }

  Future<SongMetadata?> updateSongArtworkFields({
    required String path,
    String? artworkPath,
    String? thumbnailPath,
    int? artworkWidth,
    int? artworkHeight,
    Uint8List? themeColorsBlob,
    bool? hasArtwork,
    required int artworkSource,
    int? artworkUpdatedAt,
    bool updateVideoCoverPath = false,
    String? videoCoverPath,
  }) async {
    final normalizedPath = _normalizePath(path);
    final companion = SongsCompanion(
      artworkPath: Value(artworkPath),
      thumbnailPath: Value(thumbnailPath),
      artworkWidth: Value(artworkWidth),
      artworkHeight: Value(artworkHeight),
      themeColorsBlob: Value(themeColorsBlob),
      hasArtwork: hasArtwork == null ? const Value.absent() : Value(hasArtwork),
      artworkSource: Value(artworkSource),
      artworkUpdatedAt: Value(artworkUpdatedAt),
      videoCoverPath: updateVideoCoverPath
          ? Value(videoCoverPath)
          : const Value.absent(),
    );
    await (update(songs)..where((t) => t.path.equals(normalizedPath))).write(
      companion,
    );
    return getSongMetadata(normalizedPath);
  }

  Future<bool> isArtworkFileReferencedByOtherSong(
    String filePath, {
    String? excludingSongPath,
  }) async {
    if (filePath.isEmpty) return false;
    final targetKey = _pathLookupKey(filePath);
    final excludingKey = excludingSongPath != null && excludingSongPath.isNotEmpty
        ? _pathLookupKey(excludingSongPath)
        : null;
    final query = selectOnly(songs)
      ..addColumns([songs.path, songs.artworkPath, songs.thumbnailPath])
      ..where(
        songs.deletedAt.isNull() &
            (songs.artworkPath.isNotNull() | songs.thumbnailPath.isNotNull()),
      );
    final rows = await query.get();
    for (final row in rows) {
      final rowPath = row.read(songs.path);
      if (rowPath != null &&
          excludingKey != null &&
          _pathLookupKey(rowPath) == excludingKey) {
        continue;
      }
      final art = row.read(songs.artworkPath);
      if (art != null && art.isNotEmpty && _pathLookupKey(art) == targetKey) {
        return true;
      }
      final thumb = row.read(songs.thumbnailPath);
      if (thumb != null &&
          thumb.isNotEmpty &&
          _pathLookupKey(thumb) == targetKey) {
        return true;
      }
    }
    return false;
  }
}

/// Last.fm 上报队列的读写。
///
/// 队列只增不删会无限膨胀，因此用 attempts 计数：临时失败累加，超过上限
/// 由 [purgeDeadScrobbles] 清掉，避免一次持续性的参数错误把库撑大。
extension MetadataScrobbleQueueOps on MetadataDriftDatabase {
  Future<int> enqueueScrobble(ScrobbleQueuesCompanion entry) {
    return into(scrobbleQueues).insert(entry);
  }

  /// 按播放时间升序取一批待上报记录（Last.fm 单次最多 50 条）。
  Future<List<ScrobbleQueue>> takePendingScrobbles({
    int limit = 50,
    int maxAttempts = 5,
  }) {
    return (select(scrobbleQueues)
          ..where((t) => t.attempts.isSmallerThanValue(maxAttempts))
          ..orderBy([
            (t) => OrderingTerm.asc(t.playedAt),
            (t) => OrderingTerm.asc(t.id),
          ])
          ..limit(limit))
        .get();
  }

  Future<void> deleteScrobbles(Iterable<int> ids) async {
    final list = ids.toList(growable: false);
    if (list.isEmpty) return;
    await (delete(scrobbleQueues)..where((t) => t.id.isIn(list))).go();
  }

  Future<void> markScrobblesFailed(Iterable<int> ids, String error) async {
    final list = ids.toList(growable: false);
    if (list.isEmpty) return;
    final placeholders = List.filled(list.length, '?').join(', ');
    await customUpdate(
      'UPDATE scrobble_queue SET attempts = attempts + 1, lastError = ? '
      'WHERE id IN ($placeholders)',
      variables: [
        Variable<String>(error),
        ...list.map((id) => Variable<int>(id)),
      ],
      updates: {scrobbleQueues},
    );
  }

  Future<int> countPendingScrobbles({int maxAttempts = 5}) async {
    final count = scrobbleQueues.id.count();
    final query = selectOnly(scrobbleQueues)
      ..addColumns([count])
      ..where(scrobbleQueues.attempts.isSmallerThanValue(maxAttempts));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  Future<void> purgeDeadScrobbles({int maxAttempts = 5}) async {
    await (delete(scrobbleQueues)
          ..where((t) => t.attempts.isBiggerOrEqualValue(maxAttempts)))
        .go();
  }
}

/// 详情类快照缓存（按实体 id 建 key）的保留时长，超过即视为陈旧。
const Duration _remoteDetailCacheTtl = Duration(days: 7);

/// 详情类快照缓存的 category 前缀。
/// 这类 key 随浏览过的实体数量线性增长，需要回收；列表类快照是固定条数，不在此列。
const List<String> _remoteDetailCategoryPrefixes = <String>[
  'album_detail_',
  'artist_detail_',
  'playlist_detail_',
];

extension MetadataRemoteLibraryCachesOps on MetadataDriftDatabase {
  /// 回收该服务器下超过保留期的详情类快照缓存，返回删除条数。
  Future<int> pruneStaleRemoteDetailCaches(String serverId) async {
    final cleanServerId = serverId.trim();
    if (cleanServerId.isEmpty) return 0;
    final cutoff =
        DateTime.now().subtract(_remoteDetailCacheTtl).millisecondsSinceEpoch;

    return (delete(remoteLibraryCaches)
          ..where((t) =>
              t.serverId.equals(cleanServerId) &
              t.updatedAtMillis.isSmallerThanValue(cutoff) &
              _remoteDetailCategoryPrefixes
                  .map((prefix) => t.category.like('$prefix%'))
                  .reduce((a, b) => a | b)))
        .go();
  }

  Future<void> saveRemoteLibraryCache({
    required String serverId,
    required String category,
    required String dataJson,
    int? count,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final cleanServerId = serverId.trim();
    if (cleanServerId.isEmpty) return;

    await into(remoteLibraryCaches).insertOnConflictUpdate(
      RemoteLibraryCachesCompanion(
        serverId: Value(cleanServerId),
        category: Value(category),
        dataJson: Value(dataJson),
        count: Value(count),
        updatedAtMillis: Value(now),
      ),
    );

    // 写入快照说明用户正在使用该远程库，顺带回收陈旧的详情缓存。
    // 清理属于附属操作，失败不应影响快照写入本身。
    try {
      await pruneStaleRemoteDetailCaches(cleanServerId);
    } catch (_) {}
  }

  Future<({String dataJson, int? count, int updatedAtMillis})?> getRemoteLibraryCache({
    required String serverId,
    required String category,
  }) async {
    final cleanServerId = serverId.trim();
    if (cleanServerId.isEmpty) return null;

    final row = await (select(remoteLibraryCaches)
          ..where((t) =>
              t.serverId.equals(cleanServerId) & t.category.equals(category))
          ..limit(1))
        .getSingleOrNull();

    if (row == null) return null;
    return (
      dataJson: row.dataJson,
      count: row.count,
      updatedAtMillis: row.updatedAtMillis,
    );
  }

  Future<void> clearRemoteLibraryCache({
    required String serverId,
    String? category,
  }) async {
    final cleanServerId = serverId.trim();
    if (cleanServerId.isEmpty) return;

    if (category != null) {
      await (delete(remoteLibraryCaches)
            ..where((t) =>
                t.serverId.equals(cleanServerId) & t.category.equals(category)))
          .go();
    } else {
      await (delete(remoteLibraryCaches)
            ..where((t) => t.serverId.equals(cleanServerId)))
          .go();
    }
  }
}

/// 目录统计快照：`folder_entries` 里只属于「统计」的那组列。
///
/// 与 [FolderCoverSnapshot] 分开定义，是因为两者写入时机不同：统计随建树刷新，
/// 封面随代表歌曲冒泡。拆开后各自只更新自己的列，不会互相覆盖。
class FolderStatsSnapshot {
  const FolderStatsSnapshot({
    required this.folderPath,
    required this.rootPath,
    required this.songCount,
    required this.totalDurationMs,
  });

  final String folderPath;
  final String rootPath;
  final int songCount;
  final int totalDurationMs;
}

/// 目录封面快照：`folder_entries` 里只属于「封面」的那组列。
class FolderCoverSnapshot {
  const FolderCoverSnapshot({
    required this.songPath,
    this.thumbnailPath,
    this.artworkPath,
  });

  /// 代表歌曲路径，封面语义的权威来源。
  ///
  /// 可为 null：远程目录的封面有时来自目录里的 `cover.jpg`，那不是一个
  /// 歌曲路径。这种行只提供 [thumbnailPath]，不参与「代表歌曲」的回填
  /// （`getAllFolderRepresentativeMetadata` 会把它滤掉）。
  final String? songPath;

  /// 冗余快路径，失效时由 [songPath] 回退补齐。
  final String? thumbnailPath;
  final String? artworkPath;
}

/// 用 `folder_entries` 里冗余的封面路径拼一份最小 [SongMetadata]。
///
/// 仅在对应的 songs 行缺失或已软删时使用：此时 title / artist 之类的标签已经不可信，
/// 只要能撑起封面显示即可，其余字段留默认值。
SongMetadata? _folderCoverFallbackMetadata(FolderEntry entry) {
  final songPath = entry.coverSongPath;
  if (songPath == null || songPath.isEmpty) return null;
  return SongMetadata(
    path: songPath,
    title: p.basenameWithoutExtension(songPath),
    album: '',
    artist: '',
    thumbnailPath: entry.coverThumbnailPath,
    artworkPath: entry.coverArtworkPath,
  );
}

extension MetadataFolderEntriesOps on MetadataDriftDatabase {
  /// 批量写入目录统计。已存在的行只更新统计列，封面包保持不变。
  Future<void> batchWriteFolderStats(
    Iterable<FolderStatsSnapshot> stats, {
    bool statsValid = true,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final rows = <MapEntry<String, FolderStatsSnapshot>>[];
    for (final stat in stats) {
      final path = _normalizePath(stat.folderPath);
      if (path.isEmpty) continue;
      rows.add(MapEntry(path, stat));
    }
    if (rows.isEmpty) return;

    // 一个根下可能有上万个目录，分块写入避免单条超大语句。
    const chunkSize = 500;
    for (var start = 0; start < rows.length; start += chunkSize) {
      final end =
          (start + chunkSize < rows.length) ? start + chunkSize : rows.length;
      final chunk = rows.sublist(start, end);
      await batch((b) {
        for (final entry in chunk) {
          final path = entry.key;
          final stat = entry.value;
          final rootPath = _normalizePath(stat.rootPath);
          b.insert(
            folderEntries,
            FolderEntriesCompanion.insert(
              folderPath: path,
              rootPath: Value(rootPath),
              songCount: Value(stat.songCount),
              totalDurationMs: Value(stat.totalDurationMs),
              updatedAtMillis: now,
              statsValid: Value(statsValid),
            ),
            onConflict: DoUpdate(
              (_) => FolderEntriesCompanion(
                rootPath: Value(rootPath),
                songCount: Value(stat.songCount),
                totalDurationMs: Value(stat.totalDurationMs),
                updatedAtMillis: Value(now),
                statsValid: Value(statsValid),
              ),
              target: [folderEntries.folderPath],
            ),
          );
        }
      });
    }
  }

  /// 批量写入目录封面。已存在的行只更新封面列，统计保持不变。
  ///
  /// [thumbnailPath] / [artworkPath] 传 null 表示显式置空（原来有、现在没有了），
  /// 与「不更新」是两回事，调用方需要按实际情况传。
  Future<void> batchWriteFolderCovers(
    Map<String, FolderCoverSnapshot> covers,
  ) async {
    if (covers.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await batch((b) {
      for (final entry in covers.entries) {
        final path = _normalizePath(entry.key);
        if (path.isEmpty) continue;
        final cover = entry.value;
        final rawSongPath = cover.songPath?.trim();
        final songPath = (rawSongPath == null || rawSongPath.isEmpty)
            ? null
            : _normalizePath(rawSongPath);
        final thumbnailPath = cover.thumbnailPath == null
            ? null
            : _normalizePath(cover.thumbnailPath!);
        final artworkPath = cover.artworkPath == null
            ? null
            : _normalizePath(cover.artworkPath!);

        b.insert(
          folderEntries,
          FolderEntriesCompanion.insert(
            folderPath: path,
            coverSongPath: Value(songPath),
            coverThumbnailPath: Value(thumbnailPath),
            coverArtworkPath: Value(artworkPath),
            updatedAtMillis: now,
          ),
          onConflict: DoUpdate(
            (_) => FolderEntriesCompanion(
              coverSongPath: Value(songPath),
              coverThumbnailPath: Value(thumbnailPath),
              coverArtworkPath: Value(artworkPath),
              updatedAtMillis: Value(now),
            ),
            target: [folderEntries.folderPath],
          ),
        );
      }
    });
  }

  /// 清空目录封面列，行与统计保留。
  Future<void> clearFolderEntryCovers(Iterable<String> folderPaths) async {
    final normalized =
        folderPaths.map(_normalizePath).where((p) => p.isNotEmpty).toSet();
    if (normalized.isEmpty) return;
    await (update(folderEntries)
          ..where((tbl) => tbl.folderPath.isIn(normalized)))
        .write(
      FolderEntriesCompanion(
        coverSongPath: const Value(null),
        coverThumbnailPath: const Value(null),
        coverArtworkPath: const Value(null),
        updatedAtMillis: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  /// 整表加载目录索引（冷启动 seed 用）。
  Future<List<FolderEntry>> loadAllFolderEntries() =>
      select(folderEntries).get();

  /// 按目录路径批量取统计，一次 IN 查询（分块 500）。
  ///
  /// 返回值的键是「iOS sandbox 解析 + 归一化」后的路径，与
  /// [loadAllFolderEntries] 消费侧的键规则一致，调用方不必再自己推。
  /// 传入路径可以带/不带 sandbox 前缀，两种归一化形式都会拿去匹配。
  /// `statsValid = false` 的行不返回——调用方应当把它当「表里没有」处理。
  Future<Map<String, FolderStatsSnapshot>> getFolderStatsForPaths(
    Iterable<String> folderPaths,
  ) async {
    final candidates = <String>{};
    for (final raw in folderPaths) {
      if (raw.trim().isEmpty) continue;
      final normalized = _normalizePath(raw);
      if (normalized.isNotEmpty) candidates.add(normalized);
      final resolved =
          _normalizePath(ScannerPathUtils.resolveIosSandboxPath(raw));
      if (resolved.isNotEmpty) candidates.add(resolved);
    }
    if (candidates.isEmpty) return const {};

    final result = <String, FolderStatsSnapshot>{};
    final list = candidates.toList(growable: false);
    const chunkSize = 500;
    for (var start = 0; start < list.length; start += chunkSize) {
      final end =
          (start + chunkSize < list.length) ? start + chunkSize : list.length;
      final chunk = list.sublist(start, end);
      final rows = await (select(folderEntries)
            ..where((tbl) => tbl.folderPath.isIn(chunk)))
          .get();
      for (final row in rows) {
        if (!row.statsValid) continue;
        final key = _normalizePath(
          ScannerPathUtils.resolveIosSandboxPath(row.folderPath),
        );
        if (key.isEmpty) continue;
        result[key] = FolderStatsSnapshot(
          folderPath: key,
          rootPath: row.rootPath,
          songCount: row.songCount,
          totalDurationMs: row.totalDurationMs,
        );
      }
    }
    return result;
  }

  /// 按目录路径批量取「封面快照」，一次 IN 查询（分块 500）。
  ///
  /// 与 [getFolderStatsForPaths] 的两点差别：
  /// * 不看 `statsValid`。封面与统计是两条独立生命周期：远程目录只写封面列时
  ///   统计列本来就是无效的，拿 `statsValid` 过滤会把封面一起滤掉；
  /// * 返回值的键是**调用方传进来的原始路径**，调用方不必自己推归一化规则。
  Future<Map<String, FolderCoverSnapshot>> getFolderCoversForPaths(
    Iterable<String> folderPaths,
  ) async {
    final wanted = <String, String>{}; // 查询用的归一化键 -> 调用方原始路径
    for (final raw in folderPaths) {
      if (raw.trim().isEmpty) continue;
      final normalized = _normalizePath(raw);
      if (normalized.isNotEmpty) wanted[normalized] = raw;
      final resolved =
          _normalizePath(ScannerPathUtils.resolveIosSandboxPath(raw));
      if (resolved.isNotEmpty && !wanted.containsKey(resolved)) {
        wanted[resolved] = raw;
      }
    }
    if (wanted.isEmpty) return const {};

    final result = <String, FolderCoverSnapshot>{};
    final keys = wanted.keys.toList(growable: false);
    const chunkSize = 500;
    for (var start = 0; start < keys.length; start += chunkSize) {
      final end =
          (start + chunkSize < keys.length) ? start + chunkSize : keys.length;
      final chunk = keys.sublist(start, end);
      final rows = await (select(folderEntries)
            ..where((tbl) => tbl.folderPath.isIn(chunk)))
          .get();
      for (final row in rows) {
        final raw = wanted[row.folderPath];
        if (raw == null) continue;
        result[raw] = FolderCoverSnapshot(
          songPath: row.coverSongPath,
          thumbnailPath: row.coverThumbnailPath,
          artworkPath: row.coverArtworkPath,
        );
      }
    }
    return result;
  }

  Future<Map<String, SongMetadata>> getAllFolderRepresentativeMetadata() async {
    // left join：歌曲行被软删或已不存在时，仍用表里冗余的封面路径兜底，
    // 避免目录封面跟着歌曲一起消失。
    final query = select(folderEntries).join([
      leftOuterJoin(songs, songs.path.equalsExp(folderEntries.coverSongPath)),
    ])..where(folderEntries.coverSongPath.isNotNull());

    final rows = await query.get();
    final result = <String, SongMetadata>{};
    for (final row in rows) {
      final entryRow = row.readTable(folderEntries);
      final songRow = row.readTableOrNull(songs);
      final resolvedFolder =
          ScannerPathUtils.resolveIosSandboxPath(entryRow.folderPath);
      final meta = (songRow != null && songRow.deletedAt == null)
          ? _songFromTableRow(songRow)
          : _folderCoverFallbackMetadata(entryRow);
      if (meta != null) {
        result[resolvedFolder] = meta;
      }
    }
    return result;
  }

  Future<SongMetadata?> getFolderRepresentativeMetadata(String folderPath) async {
    final normalized = _normalizePath(folderPath);
    if (normalized.isEmpty) return null;
    final resolvedFolder =
        _normalizePath(ScannerPathUtils.resolveIosSandboxPath(folderPath));

    Expression<bool> whereClause = folderEntries.folderPath.equals(normalized) |
        folderEntries.folderPath.equals(resolvedFolder);
    whereClause = whereClause &
        songs.deletedAt.isNull() &
        folderEntries.coverSongPath.isNotNull();

    final query = select(folderEntries).join([
      innerJoin(songs, songs.path.equalsExp(folderEntries.coverSongPath)),
    ])..where(whereClause);

    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _songFromTableRow(row.readTable(songs));
  }

  Future<void> removeFolderEntriesUnderRoots(Iterable<String> rootPaths) async {
    final normalizedRoots =
        rootPaths.map(_normalizePath).where((p) => p.isNotEmpty).toList();
    if (normalizedRoots.isEmpty) return;

    for (final root in normalizedRoots) {
      final separator = Platform.isWindows ? '\\' : '/';
      final prefixPattern =
          root.endsWith(separator) ? '$root%' : '$root$separator%';
      // 先按 rootPath 精确删（走索引），再兜底处理 rootPath 为空的旧行。
      await (delete(folderEntries)..where((tbl) => tbl.rootPath.equals(root)))
          .go();
      await (delete(folderEntries)
            ..where(
              (tbl) =>
                  tbl.rootPath.equals('') &
                  (tbl.folderPath.equals(root) |
                      tbl.folderPath.like(prefixPattern)),
            ))
          .go();
    }
  }
}

void _setupSqliteInIsolate([Object? db]) {}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    _setupSqliteInIsolate();
    final directory = await getApplicationSupportDirectory();
    final file = File(p.join(directory.path, 'metadata.db'));
    return NativeDatabase.createInBackground(
      file,
      isolateSetup: _setupSqliteInIsolate,
      setup: _setupSqliteInIsolate,
    );
  });
}

String _normalizeArtistCacheKey(String queryKey) {
  return queryKey.trim().toLowerCase();
}
