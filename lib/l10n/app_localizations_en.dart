// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get vinylMount => 'Place on turntable';

  @override
  String get vinylBooklet => 'Lyric booklet';

  @override
  String get vinylOpenBooklet => 'Open booklet';

  @override
  String get vinylLift => 'Lift needle';

  @override
  String get vinylDrop => 'Drop needle';

  @override
  String get vinylAuto => 'Auto flip';

  @override
  String get vinylEject => 'Remove record';

  @override
  String get vinylDeckHint =>
      'Drag the headshell to cue, swipe the record to flip, or tap the title for tracks';

  @override
  String get vinylSideEnd => 'End of side';

  @override
  String get vinylFailed => 'Playback failed. Drop the needle to retry.';

  @override
  String get vinylPower => 'Turntable power';

  @override
  String get vinylInspect => 'Inspect vinyl';

  @override
  String get vinylUnwrap => 'Unwrap';

  @override
  String get vinylExtract => 'Take out record';

  @override
  String get vinylReturn => 'Put record back';

  @override
  String get vinylFlip => 'Flip over';

  @override
  String get vinylSealedHint =>
      'Drag to rotate or pull the strip down to unwrap';

  @override
  String get vinylOpenHint => 'Drag to rotate or slide the record out';

  @override
  String get vinylSpinHint => 'Spin the record or drag outside it to tilt';

  @override
  String get appTitle => 'Vynody';

  @override
  String get alwaysOnTop => 'Always on Top';

  @override
  String get backToRootDirectory => 'Back to root directory';

  @override
  String get systemMediaLibrary => 'System Media Library';

  @override
  String get scanningDirectory => 'Scanning directory...';

  @override
  String filesDiscovered(Object count) {
    return 'Discovered $count';
  }

  @override
  String filesFullyProcessed(Object count) {
    return 'Fully processed $count';
  }

  @override
  String get directoryAddedSuccess => 'Directory added successfully';

  @override
  String get directoryAddedNoMusic =>
      'Directory added, but no playable audio files found';

  @override
  String get selectDirectoryHint =>
      'Selected item is a file. Please select a folder or tap \'Open\' in the top right to select the directory';

  @override
  String get scanDirectory => 'Sources';

  @override
  String get sort => 'Sort';

  @override
  String get addRootDirectory => 'Add Root Directory';

  @override
  String get addMediaSource => 'Add Media Source';

  @override
  String get goBack => 'Go Back';

  @override
  String get noMediaLibraryPermission => 'No media library access permission';

  @override
  String get grantPermission => 'Grant Permission';

  @override
  String get needPermissionToScan => 'Permission required to scan local music';

  @override
  String get rebuildTagDatabase => 'Rebuild Tag Database';

  @override
  String get rebuildDatabase => 'Rebuild Database';

  @override
  String get confirmRebuildDatabase =>
      'Are you sure you want to manually refresh all song tag information? This may take some time to reload covers and metadata.';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'OK';

  @override
  String get rebuildingDatabase => 'Rebuilding song tag database...';

  @override
  String get sortBy => 'Sort By';

  @override
  String get sortOnlyThisFolder => 'This folder only';

  @override
  String get sortOrder => 'Sort Order';

  @override
  String get title => 'Title';

  @override
  String get fileName => 'File Name';

  @override
  String get trackNumber => 'Track Number';

  @override
  String get ascending => 'Ascending';

  @override
  String get descending => 'Descending';

  @override
  String get sortOnlyThisFolderHint => 'This folder uses the settings above';

  @override
  String get sortFollowsGlobalHint =>
      'This folder follows the global sort settings';

  @override
  String get visualizerSettings => 'Playback Page Settings';

  @override
  String get algorithm => 'Spectrum';

  @override
  String get appearance => 'Appearance';

  @override
  String get spectrumAppearanceGroup => 'Spectrum Appearance';

  @override
  String get spectrumAdvancedOptions => 'Spectrum Advanced Options';

  @override
  String get resetAlgorithm => 'Reset Algorithm';

  @override
  String get resetAppearance => 'Reset Appearance';

  @override
  String get smoothing => 'Smoothing';

  @override
  String get gravity => 'Gravity';

  @override
  String get logScale => 'Log Scale';

  @override
  String get contrast => 'Contrast';

  @override
  String get normalization => 'Normalization';

  @override
  String get multiplier => 'Multiplier';

  @override
  String get skipHighFrequency => 'Skip High Frequency';

  @override
  String get frequencyGroups => 'Frequency Groups';

  @override
  String get aggregationMode => 'Aggregation Mode';

  @override
  String get opacity => 'Opacity';

  @override
  String get enableGradient => 'Enable Gradient';

  @override
  String get startColor => 'Start Color';

  @override
  String get endColor => 'End Color';

  @override
  String get gradientRangeStop1 => 'Gradient Range Stop 1';

  @override
  String get gradientRangeStop2 => 'Gradient Range Stop 2';

  @override
  String get gradientRepeatMode => 'Gradient Repeat Mode';

  @override
  String get color => 'Color';

  @override
  String get followCoverColor => 'Follow Cover Color';

  @override
  String get selectColor => 'Select Color';

  @override
  String get volume => 'Volume';

  @override
  String get clearQueue => 'Clear Queue';

  @override
  String get confirmClearQueue =>
      'Are you sure you want to clear the current queue?';

  @override
  String get queueCleared => 'Queue cleared';

  @override
  String get locateCurrentSong => 'Locate Current Song';

  @override
  String get songNotInScannedFolders =>
      'Current song is not in the scanned directories';

  @override
  String get remoteAlbumUnavailable =>
      'Unable to locate the album for this song. It may have been removed or the server is unreachable.';

  @override
  String get queue => 'Queue';

  @override
  String get queueEmpty => 'Queue is empty';

  @override
  String selectedSongs(int count) {
    return '$count songs selected';
  }

  @override
  String get unknownArtist => 'Unknown Artist';

  @override
  String deletedSongs(int count) {
    return '$count songs deleted';
  }

  @override
  String get delete => 'Delete';

  @override
  String get createPlaylist => 'Create Playlist';

  @override
  String get playlistName => 'Playlist Name';

  @override
  String get enterPlaylistName => 'Enter playlist name';

  @override
  String get playlistNameExists => 'Playlist name already exists';

  @override
  String get renamePlaylist => 'Rename Playlist';

  @override
  String get deletePlaylist => 'Delete Playlist';

  @override
  String confirmDeletePlaylist(String name) {
    return 'Are you sure you want to delete the playlist \"$name\"?';
  }

  @override
  String get deletePlaylists => 'Delete Playlists';

  @override
  String confirmDeletePlaylists(int count) {
    return 'Are you sure you want to delete $count selected playlists?';
  }

  @override
  String playlistsDeleted(int count) {
    return 'Deleted $count playlists';
  }

  @override
  String selectedPlaylistsCount(int count) {
    return 'Selected $count playlists';
  }

  @override
  String get batchDelete => 'Batch Delete';

  @override
  String get addToPlaylist => 'Add to Playlist';

  @override
  String get selectAll => 'Select All';

  @override
  String get addToQueue => 'Add to Queue';

  @override
  String get addedToQueue => 'Added to Queue';

  @override
  String songCount(int count) {
    return '$count songs';
  }

  @override
  String addedToPlaylist(int count, String playlist) {
    return 'Added $count songs to $playlist';
  }

  @override
  String get createNewList => 'Create New List';

  @override
  String createdPlaylist(String name, int count) {
    return 'Created playlist \"$name\" and added $count songs';
  }

  @override
  String get rename => 'Rename';

  @override
  String get playlist => 'Playlist';

  @override
  String get mostPlayed => 'Most Played';

  @override
  String get recentlyPlayed => 'Recently Played';

  @override
  String get recentlyAdded => 'Recently Added';

  @override
  String get recentlyReleased => 'Recently Released';

  @override
  String get albums => 'Albums';

  @override
  String get artists => 'Artists';

  @override
  String get mostPlayedDescription => 'Ranked by completed plays';

  @override
  String get recentlyPlayedDescription =>
      'Sorted by play time, including external files';

  @override
  String get recentlyAddedDescription =>
      'Sorted by when songs entered your library';

  @override
  String get allTime => 'All Time';

  @override
  String get pastWeek => 'Past Week';

  @override
  String get pastMonth => 'Past Month';

  @override
  String get past90Days => 'Past 90 Days';

  @override
  String get noPlayHistory => 'No play history yet';

  @override
  String get noPlayHistoryInRange => 'No play history in this time range';

  @override
  String get noRecentlyPlayedSongs => 'No play history yet';

  @override
  String get noRecentlyPlayedInRange => 'No play history in this time range';

  @override
  String get noRecentlyAddedSongs => 'No songs in your library yet';

  @override
  String get noRecentlyAddedInRange => 'No songs were added in this time range';

  @override
  String get addedOn => 'Added On';

  @override
  String get externalSourceTag => 'External';

  @override
  String get lastPlayed => 'Last played';

  @override
  String playCountLabel(int count) {
    return '$count plays';
  }

  @override
  String get playAll => 'Play All';

  @override
  String get shufflePlay => 'Shuffle Play';

  @override
  String get noAlbums => 'No albums found yet';

  @override
  String get noArtists => 'No artists found yet';

  @override
  String get searchAlbums => 'Search albums or artists';

  @override
  String get searchArtists => 'Search artists';

  @override
  String get albumSort => 'Sort';

  @override
  String get sortArtistAsc => 'Artist A-Z';

  @override
  String get sortTitleAsc => 'Album Title A-Z';

  @override
  String get sortTrackCount => 'Song Count';

  @override
  String get sortDuration => 'Total Duration';

  @override
  String get sortRecentAdded => 'Recently Added';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String get playNext => 'Play Next';

  @override
  String get addToFavorites => 'Add to Favorites';

  @override
  String get removeFromFavorites => 'Remove from Favorites';

  @override
  String get addToLocalFavorites => 'Local Favorites';

  @override
  String get addToCloudFavorites => 'Cloud Favorites';

  @override
  String get batchAddedToCloudFavorites => 'Added to cloud favorites';

  @override
  String get batchAddedToLocalFavorites => 'Added to local favorites';

  @override
  String get viewAlbumDetails => 'View Album Details';

  @override
  String get viewArtistDetails => 'View Artist Details';

  @override
  String get openFileLocation => 'Open File Location';

  @override
  String get copyAlbumTitle => 'Copy Album Title';

  @override
  String get copyArtistName => 'Copy Artist Name';

  @override
  String albumCount(int count) {
    return '$count albums';
  }

  @override
  String playlistCount(int count) {
    return '$count playlists';
  }

  @override
  String get emptyList => 'List is empty';

  @override
  String get dragToAddMusic => 'Drag files or folders to add music';

  @override
  String get unknownAlbum => 'Unknown Album';

  @override
  String get managePlaylists => 'Manage Playlists';

  @override
  String get createNewPlaylist => 'Create New Playlist';

  @override
  String get defaultList => 'Default List';

  @override
  String get playbackMode => 'Playback Mode';

  @override
  String get playbackOptions => 'Playback Options';

  @override
  String get setVisualizerDisplay => 'Set Visualizer Display';

  @override
  String get noPlaybackContent => 'No playback content';

  @override
  String get file => 'File';

  @override
  String get play => 'Play';

  @override
  String get list => 'Library';

  @override
  String get queueTab => 'Queue';

  @override
  String get more => 'More';

  @override
  String get settings => 'Settings';

  @override
  String get themeMode => 'Theme';

  @override
  String get themeModeSystem => 'Follow System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get iconStyle => 'Icon Style';

  @override
  String get iconStyleDesktop => 'Desktop';

  @override
  String get iconStyleMobile => 'Mobile';

  @override
  String get themeColor => 'Theme Color';

  @override
  String get customThemeColor => 'Custom Theme Color';

  @override
  String get themeColorMikuTeal => 'Miku Teal';

  @override
  String get themeColorClassicBlue => 'Classic Blue';

  @override
  String get themeColorIrisPurple => 'Iris Purple';

  @override
  String get themeColorViolet => 'Violet';

  @override
  String get themeColorSakuraPink => 'Sakura Pink';

  @override
  String get themeColorCoralOrange => 'Coral Orange';

  @override
  String get themeColorAmberGold => 'Amber Gold';

  @override
  String get themeColorForestGreen => 'Forest Green';

  @override
  String get themeColorAuroraCyan => 'Aurora Cyan';

  @override
  String get themeColorCrimsonRed => 'Crimson Red';

  @override
  String get themeColorSlateGrey => 'Slate Grey';

  @override
  String get immersiveTabBar => 'Immersive Navigation Bar';

  @override
  String get immersiveTabBarDescription =>
      'Hide the bottom navigation bar on the playback page to free up bottom space';

  @override
  String get collapseButtonsInLandscapeLyrics =>
      'Collapse buttons in landscape lyrics mode';

  @override
  String get collapseButtonsInLandscapeLyricsDescription =>
      'Collapse the extended action bar, left-align the title, and show quick actions on the right in landscape lyrics mode';

  @override
  String get expandPortraitLyricsControlsOnScroll =>
      'Expand controls on portrait lyrics scroll';

  @override
  String get expandPortraitLyricsControlsOnScrollDescription =>
      'Expand bottom playback controls and progress bar when scrolling lyrics in portrait mode';

  @override
  String get floatingDockScrollCollapse =>
      'Collapse the floating bar on scroll';

  @override
  String get floatingDockScrollCollapseDescription =>
      'Collapse the floating bar into a single-line mini player when scrolling down, and expand it again when scrolling up or reaching the top or bottom of the list. Turn off to keep the floating bar fully expanded at all times.';

  @override
  String get sampleStride => 'Sample Stride';

  @override
  String get sampleStrideDescription =>
      'Larger values scan faster but with lower waveform precision (default: 4)';

  @override
  String get waveformSegments => 'Waveform Segments';

  @override
  String get waveformSegmentsDescription =>
      'Number of waveform bars to display (default: 80)';

  @override
  String get showDeveloperOptions => 'Show Developer Options';

  @override
  String get playbackBackground => 'Playback Background';

  @override
  String get playbackRadialGradient => 'Center Dark Gradient';

  @override
  String get blurIntensity => 'Blur Intensity';

  @override
  String get blurredArtwork => 'Blurred Artwork (Default)';

  @override
  String get dynamicMesh => 'Dynamic Mesh';

  @override
  String get dynamicMeshV2 => 'Dynamic Mesh v2';

  @override
  String get meshFlowEdgeStyle => 'Mesh Edge Style';

  @override
  String get meshFlowEdgeStyleRandom => 'Random Alternate';

  @override
  String get meshFlowEdgeStyleSoft => 'Soft & Diffuse';

  @override
  String get meshFlowEdgeStyleSharp => 'Sharp & Prismatic';

  @override
  String get solidColor => 'Solid Color';

  @override
  String get customImage => 'Custom Image';

  @override
  String get blendedArtwork => 'Blended Artwork';

  @override
  String get blendedArtworkRequirementHint =>
      'Active in wide landscape windows on desktop, or fullscreen non-split wide displays on mobile. Automatically falls back to blurred artwork otherwise.';

  @override
  String get presetColors => 'Preset Colors';

  @override
  String get customColor => 'Custom Color';

  @override
  String get uploadImage => 'Select Image';

  @override
  String get normalOpacity => 'Normal Dark Layer Opacity';

  @override
  String get autoDarkLayer => 'Auto Dark Layer';

  @override
  String get autoDarkLayerDesc =>
      'Automatically adjust dark layer based on artwork luminance, removing it on dark backgrounds';

  @override
  String get lyricsOpacity => 'Lyrics Dark Layer Opacity';

  @override
  String get chooseImageError => 'Failed to select image';

  @override
  String get noImageSelected => 'No image selected';

  @override
  String get unknown => 'Unknown';

  @override
  String get playlistModeSingle => 'Single';

  @override
  String get playlistModeSingleLoop => 'Single Loop';

  @override
  String get playlistModeQueue => 'Queue';

  @override
  String get playlistModeQueueLoop => 'Queue Loop';

  @override
  String get playlistModeAutoQueueLoop => 'Auto Queue Loop';

  @override
  String get visualizer => 'Visualizer';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get pause => 'Pause';

  @override
  String get autoMode => 'Auto Mode';

  @override
  String get advancedOptions => 'Advanced Options';

  @override
  String get spectrumQuantity => 'Spectrum Quantity';

  @override
  String get speed => 'Speed';

  @override
  String get quantityHigh => 'High';

  @override
  String get quantityMedium => 'Medium';

  @override
  String get quantityLow => 'Low';

  @override
  String get speedFast => 'Fast';

  @override
  String get speedMedium => 'Medium';

  @override
  String get speedSlow => 'Slow';

  @override
  String get portraitFrequencyGroups => 'Portrait Freq Quantity';

  @override
  String get landscapeFrequencyGroups => 'Landscape Freq Quantity';

  @override
  String get portraitGap => 'Portrait Gap';

  @override
  String get landscapeGap => 'Landscape Gap';

  @override
  String get enableWaveformProgressBar => 'Enable Waveform Progress Bar';

  @override
  String get enableWaveformProgressBarDescription =>
      'Use full-song waveform instead of standard slider';

  @override
  String get playbackElementsGroup => 'Interface Elements';

  @override
  String get progressBarStyle => 'Progress Bar Style';

  @override
  String get progressBarStyleDescription =>
      'Select the playback progress bar display style';

  @override
  String get progressBarStyleStandard => 'Standard Slider';

  @override
  String get progressBarStyleFullWaveform => 'Full Waveform';

  @override
  String get progressBarStyleScrollingWaveform => 'Scrolling Waveform';

  @override
  String get showPlaybackAudioInfo => 'Show Audio Spec Info';

  @override
  String get showPlaybackAudioInfoDescription =>
      'Display audio format, sample rate, and bitrate specifications below playback controls';

  @override
  String get showSongRating => 'Show Song Rating';

  @override
  String get showSongRatingDescription =>
      'Display the five-star rating control at the bottom-left of the cover';

  @override
  String get playbackCoverDisplayMode => 'Cover Display Mode';

  @override
  String get playbackCoverDisplayModeDescription =>
      'Choose how non-1:1 covers fit inside the carousel';

  @override
  String get playbackCoverDisplayModeContain => 'Fit Entire Cover';

  @override
  String get playbackCoverDisplayModeCover => 'Center Crop';

  @override
  String get topDragHandleSectionTitle => 'Top Indicator Bar';

  @override
  String get showPlaybackTopDragHandle => 'Show Top Drag Handle';

  @override
  String get showPlaybackTopDragHandleDescription =>
      'Display the pull-down handle bar at the top of the playback page';

  @override
  String get playbackStatusBarMode => 'Playback Status Bar';

  @override
  String get playbackStatusBarModeDescription =>
      'Choose how the mobile top status bar behaves inside the playback page';

  @override
  String get playbackStatusBarLandscapeOnly => 'Hide in landscape only';

  @override
  String get playbackStatusBarAlwaysHide => 'Always hide';

  @override
  String get playbackStatusBarAlwaysShow => 'Always show';

  @override
  String get waveformLongPressSeekSpeed => 'Long-press Waveform Seek Speed';

  @override
  String get waveformLongPressSeekSpeedDescription =>
      'Playback speed when holding the scrolling waveform progress bar (×)';

  @override
  String get enableWaveformLongPressSeek => 'Enable Long-press Waveform Seek';

  @override
  String get enableWaveformLongPressSeekDescription =>
      'Hold the scrolling waveform progress bar to fast-forward playback';

  @override
  String get clearWaveformCache => 'Clear Waveform Cache';

  @override
  String get clearWaveformCacheDescription =>
      'Clear cached waveform data from database and recalculate';

  @override
  String get waveformCacheCleared => 'Waveform cache cleared';

  @override
  String get storageAndCache => 'Storage & Cache';

  @override
  String get remoteAudioCache => 'Remote Audio Cache';

  @override
  String get remoteAudioCacheDescription =>
      'Local song cache for Navidrome and WebDAV streaming & prefetching';

  @override
  String get remoteCacheLimit => 'Remote Cache Limit';

  @override
  String get remotePrefetchCount => 'Remote Track Prefetch Count';

  @override
  String get remotePrefetchCountDescription =>
      'Pre-download upcoming remote tracks in playback queue for seamless switching';

  @override
  String get clearRemoteCache => 'Clear Remote Cache';

  @override
  String get remoteCacheCleared => 'Remote audio cache cleared';

  @override
  String get unlimited => 'Unlimited';

  @override
  String get off => 'Off';

  @override
  String get randomMode => 'Random Mode';

  @override
  String get randomHistory => 'Random History';

  @override
  String get randomRange => 'Random Range';

  @override
  String get randomMethod => 'Random Method';

  @override
  String get currentQueue => 'Current Queue';

  @override
  String get globalRange => 'Global (All Playlists)';

  @override
  String get completeRandom => 'Complete Random';

  @override
  String get shuffleRandom => 'Shuffle Random';

  @override
  String get randomQueue => 'Random Queue';

  @override
  String get notSelected => 'No Music Selected';

  @override
  String get saveTagsToFile => 'Save Tags to File';

  @override
  String get saveCurrentTagsToFile => 'Save current song tags to file';

  @override
  String get saveQueueTagsToFile => 'Save all queue tags to file';

  @override
  String get tagsSaved => 'Tags saved successfully';

  @override
  String tagsSavedCount(Object count) {
    return 'Tags saved ($count songs)';
  }

  @override
  String get tagsSaveFailed => 'Failed to save tags';

  @override
  String tagsSaveFailedCount(Object count) {
    return 'Failed to save $count songs';
  }

  @override
  String unsupportedFormat(Object count) {
    return '$count songs have formats that do not support writing tags';
  }

  @override
  String get unsupportedFormatSingle =>
      'This format does not support writing tags';

  @override
  String get savingTags => 'Saving tags...';

  @override
  String get noModifiedTagsToSave => 'No modified tags to save';

  @override
  String get clearPlaylist => 'Clear List';

  @override
  String confirmClearPlaylist(String name) {
    return 'Are you sure you want to clear all songs from playlist \"$name\"?';
  }

  @override
  String get copyTitle => 'Copy Title';

  @override
  String get transcodeAction => 'Transcode';

  @override
  String get transcodeSectionTitle => 'Audio Transcoding';

  @override
  String get transcodeSectionDescription =>
      'Set default output format and quality preset for audio conversion.';

  @override
  String get transcodeDefaultFormat => 'Default Output Format';

  @override
  String get transcodeDefaultQuality => 'Default Quality Preset';

  @override
  String get transcodeTitle => 'Audio Transcode';

  @override
  String transcodeSongCount(int count) {
    return '$count songs';
  }

  @override
  String transcodeCompletedCount(int count) {
    return 'Transcoded $count files';
  }

  @override
  String transcodeCompletedWithFailures(int success, int total, int failed) {
    return 'Transcoded $success / $total files, $failed failed';
  }

  @override
  String get transcodeFailedGeneric => 'Transcode failed';

  @override
  String get transcodePreparing => 'Preparing transcode...';

  @override
  String transcodeProgress(int current, int total) {
    return 'Transcoding $current / $total';
  }

  @override
  String get transcoding => 'Transcoding...';

  @override
  String get startTranscode => 'Start Transcode';

  @override
  String transcodeEngine(Object engine) {
    return 'Engine: $engine';
  }

  @override
  String get transcodeUsingSystemFfmpeg =>
      'Using ffmpeg from your system PATH.';

  @override
  String transcodeUsingCustomFfmpeg(Object path) {
    return 'Using custom ffmpeg: $path';
  }

  @override
  String get transcodeFormat => 'Output Format';

  @override
  String get transcodeQualityPreset => 'Quality Preset';

  @override
  String get transcodeQualityLow => 'Low';

  @override
  String get transcodeQualityMedium => 'Medium';

  @override
  String get transcodeQualityHigh => 'High';

  @override
  String get transcodeQualityExtreme => 'Highest';

  @override
  String get transcodeLosslessPresetHint =>
      'This lossless format does not use quality tiers or bitrate mode.';

  @override
  String get transcodeAdvancedOptions => 'Advanced Options';

  @override
  String get transcodeAdvancedCustomized =>
      'Advanced parameters were customized';

  @override
  String get transcodeAdvancedFollowingPreset =>
      'Advanced parameters follow the current preset';

  @override
  String get transcodeLosslessAdvancedHint =>
      'Only source-preserving options are available for this lossless format.';

  @override
  String get transcodeBitRateInvalid => 'Please enter a valid bitrate';

  @override
  String get transcodeBitRate => 'Bitrate';

  @override
  String get transcodeBitRateMode => 'Bitrate Mode';

  @override
  String get transcodeEncodingEngine => 'Encoding Engine';

  @override
  String get transcodeSystemEncoder => 'Media3 (System)';

  @override
  String get transcodeFfmpegRustEncoder => 'FFmpeg (Rust)';

  @override
  String get transcodeAacEncoder => 'AAC Encoder';

  @override
  String get transcodeSampleRate => 'Sample Rate';

  @override
  String get transcodeChannels => 'Channels';

  @override
  String get transcodeResetToPreset => 'Reset to Current Preset';

  @override
  String get transcodeResetLosslessOptions => 'Reset Lossless Options';

  @override
  String get transcodeOutputDirectory => 'Output Directory';

  @override
  String get transcodeOutputPreview => 'Preview';

  @override
  String get transcodeChooseDirectory => 'Choose Directory';

  @override
  String get transcodeUseSourceDirectory => 'Use Source Directory';

  @override
  String get transcodeKeepSource => 'Keep source';

  @override
  String get transcodeMono => 'Mono';

  @override
  String get transcodeStereo => 'Stereo';

  @override
  String get openFolderLocation => 'Open Folder Location';

  @override
  String get songTagsSavedToSourceFileAndApp =>
      'Song tags saved to the source file and the app';

  @override
  String get songTagsSavedToApp => 'Song tags saved to the app';

  @override
  String get durationZero => '0:00';

  @override
  String get generateLyrics => 'Generate Lyrics';

  @override
  String get generateTimeline => 'Generate Timeline';

  @override
  String get convertToKaraoke => 'Convert to Word-by-Word Lyrics';

  @override
  String get queueGenerateLyrics => 'Queue Lyrics Generation';

  @override
  String get pauseAutoScroll => 'Pause Auto Scroll';

  @override
  String get resumeAutoScroll => 'Resume Auto Scroll';

  @override
  String get returnToCurrentLine => 'Return to Current Line';

  @override
  String get translateLyrics => 'Translate Lyrics';

  @override
  String get switchTranslationLanguage => 'Switch translation language';

  @override
  String get translateToOtherLanguage => 'Translate to another language…';

  @override
  String get translationFollowGlobalSetting => 'Follow global setting';

  @override
  String get clearLyricsCache => 'Clear Current Lyrics Cache';

  @override
  String get clearTranslationCache => 'Clear Current Translation Cache';

  @override
  String get requery => 'Requery';

  @override
  String get sleepTimerTitle => 'Sleep Timer';

  @override
  String get sleepTimerDescription =>
      'Choose a countdown and playback will pause when time is up.';

  @override
  String get sleepTimerRunningTitle => 'Sleep Timer Running';

  @override
  String get sleepTimerRunningDescription =>
      'Playback will pause automatically when the countdown ends.';

  @override
  String get sleepTimerStopAfterCurrentSong =>
      'Stop after the last song finishes';

  @override
  String get remainingTime => 'Remaining time';

  @override
  String get startCountdown => 'Start Countdown';

  @override
  String get end => 'End';

  @override
  String get equalizer => 'Equalizer';

  @override
  String get equalizerEnabledStatus => 'High-fidelity adjustment enabled';

  @override
  String get equalizerDisabledStatus => 'Disabled';

  @override
  String get eqPresetFlat => 'Flat';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetVocal => 'Vocal';

  @override
  String get eqPresetBassBoost => 'Bass Boost';

  @override
  String get eqPresetElectronic => 'Electronic';

  @override
  String get eqPresetJazz => 'Jazz';

  @override
  String get eqPresetClassical => 'Classical';

  @override
  String get eqPresetAcoustic => 'Acoustic';

  @override
  String get eqPresetDance => 'Dance';

  @override
  String get eqPresetHifi => 'Hi-Fi';

  @override
  String get eqPresets => 'EQ Presets';

  @override
  String get customPresets => 'Custom Presets';

  @override
  String get builtInPresets => 'Built-in Presets';

  @override
  String get saveAsPreset => 'Save as Preset';

  @override
  String get saveCurrentAsPreset => 'Save Current as New Preset';

  @override
  String get enterPresetName => 'Enter preset name';

  @override
  String get presetName => 'Preset Name';

  @override
  String get presetNameAlreadyExists => 'Preset name already exists';

  @override
  String get presetNameCannotBeEmpty => 'Preset name cannot be empty';

  @override
  String get presetSaved => 'Preset saved';

  @override
  String get updatePreset => 'Update Preset';

  @override
  String get presetUpdated => 'Preset updated';

  @override
  String get renamePreset => 'Rename Preset';

  @override
  String get presetRenamed => 'Preset renamed';

  @override
  String get saveAsNewPreset => 'Save as New Preset';

  @override
  String get updateWithCurrentSettings => 'Overwrite with Current Settings';

  @override
  String get modified => 'Modified';

  @override
  String get deletePreset => 'Delete Preset';

  @override
  String get deletePresetConfirm =>
      'Are you sure you want to delete this preset?';

  @override
  String get custom => 'Custom';

  @override
  String get noCustomPresets => 'No custom presets yet';

  @override
  String get savePresetPrompt =>
      'Save current EQ band gains, bass boost, and preamp gain';

  @override
  String get effects => 'Effects';

  @override
  String get playbackSpeed => 'Playback Speed';

  @override
  String get playbackSpeedLimit5x => '5x Speed Limit';

  @override
  String get normal => 'Normal';

  @override
  String get bassBoost => 'Bass Boost';

  @override
  String get preampGain => 'Preamp Gain';

  @override
  String get reset => 'Reset';

  @override
  String get close => 'Close';

  @override
  String get timelineAdjustmentTitle => 'Adjust Timeline';

  @override
  String get timelineAdjustmentDescription =>
      'Drag right to delay the lyrics, drag left to make them play earlier.';

  @override
  String timelineOffsetEarlier(Object seconds) {
    return 'Ahead by ${seconds}s';
  }

  @override
  String timelineOffsetLater(Object seconds) {
    return 'Behind by ${seconds}s';
  }

  @override
  String get timelineOffsetCurrent => 'Current offset: 0.0s';

  @override
  String get timelineMaxRangeLabel => 'Max range (s)';

  @override
  String get timelineApplyToLyrics => 'Save to lyrics';

  @override
  String get timelineAppliedToLyrics =>
      'Offset written to lyrics and reset to 0';

  @override
  String get enterAcoustidApiKeyTitle => 'Enter AcoustID API Key';

  @override
  String get acoustidApiKeyDescription =>
      'Used for audio fingerprinting. Leaving it blank will restore the built-in default key.';

  @override
  String get acoustidApiKeyHint => 'Paste your AcoustID API Key';

  @override
  String get apiKey => 'API Key';

  @override
  String get save => 'Save';

  @override
  String get enterLyricsTitle => 'Enter Lyrics';

  @override
  String get lyricsInputHint =>
      'Paste or type lyrics here. Multiline text is supported.';

  @override
  String get enterGoogleAiStudioApiKeyTitle => 'Enter Google AI Studio API Key';

  @override
  String get googleAiStudioApiKeyDescription =>
      'Used for lyric generation, timeline generation, and translation in Google AI Studio.';

  @override
  String get pasteGoogleAiStudioApiKey => 'Paste Google AI Studio API Key';

  @override
  String get enterOpenRouterApiKeyTitle => 'Enter OpenRouter API Key';

  @override
  String get openRouterApiKeyDescription =>
      'Used for OpenRouter lyric generation, timeline generation, and lyric translation.';

  @override
  String get pasteOpenRouterApiKey => 'Paste OpenRouter API Key';

  @override
  String get enterGeminiApiKeyTitle => 'Enter Gemini API Key';

  @override
  String get geminiApiKeyDescription => 'Used for lyric translation.';

  @override
  String get pasteGeminiApiKey => 'Paste Gemini API Key';

  @override
  String get testConnection => 'Test Connection';

  @override
  String get enterApiKey => 'Please enter an API key.';

  @override
  String get testingConnection => 'Testing connection...';

  @override
  String get getKey => 'Get key';

  @override
  String get editTagsAction => 'Edit Tags';

  @override
  String get editSongTagsTitle => 'Edit Song Tags';

  @override
  String get changeArtwork => 'Change Cover';

  @override
  String get chooseFromPhotos => 'Choose from Photos';

  @override
  String get chooseFromFiles => 'Choose from Files';

  @override
  String get clearArtwork => 'Clear Cover';

  @override
  String get exportArtwork => 'Export Cover';

  @override
  String get exportArtworkSuccess => 'Cover exported successfully';

  @override
  String get exportArtworkFailed => 'Failed to export cover';

  @override
  String get importArtwork => 'Import Cover';

  @override
  String get importArtworkSuccess => 'Cover imported successfully';

  @override
  String get importArtworkFailed => 'Failed to import cover';

  @override
  String get editSongTagsDescription =>
      'Changes are written back to the source file; if the format cannot be written, they are saved in the app only.';

  @override
  String get artistLabel => 'Artist';

  @override
  String get albumArtistLabel => 'Album Artist';

  @override
  String get albumLabel => 'Album';

  @override
  String get trackNumberLabel => 'Track Number';

  @override
  String get trackNumberMustBeInteger => 'Track number must be an integer';

  @override
  String get genreLabel => 'Genre';

  @override
  String get yearLabel => 'Year';

  @override
  String get yearMustBeInteger => 'Year must be an integer';

  @override
  String get genresSeparatorHint => 'Separate multiple genres with commas';

  @override
  String get leaveBlankKeepsCurrentValue => 'Leave blank to clear this field';

  @override
  String get currentFileFormatCannotWriteBack =>
      'This file format does not support writing back to the source file. Changes can only be saved in the app.';

  @override
  String get leaveBlankDoesNotClearOriginalValue =>
      'Tip: leaving a field blank will clear its value.';

  @override
  String get saveToApp => 'Save to App';

  @override
  String get saveToSourceFileAndApp => 'Save to Source File and App';

  @override
  String get saveToSourceFileFailed =>
      'Failed to save to the source file. Please make sure the file format supports writing and the file is not in use.';

  @override
  String get fileOccupiedByOtherApp =>
      'The file is occupied by another app and cannot be written';

  @override
  String get saveFailed => 'Save failed. Please try again later.';

  @override
  String get batchEditSongTagsTitle => 'Batch Edit Song Tags';

  @override
  String get batchEditSongTagsDescription =>
      'Changes are written back to source files; if a format cannot be written, they are saved in the app only. Fields with <keep> retain their original values.';

  @override
  String get keepFieldHint =>
      'Tip: fields with <keep> will retain their original values.';

  @override
  String get multipleArtworkKeep => 'Keep individual covers';

  @override
  String tagSavePartiallyWritten(int written, int appOnly) {
    return 'Wrote $written to source files, saved $appOnly in the app only';
  }

  @override
  String batchSongTagsSavedToApp(int count) {
    return 'Saved tags for $count songs to App';
  }

  @override
  String batchSongTagsSavedToSourceFileAndApp(int count) {
    return 'Saved tags for $count songs to source files and App';
  }

  @override
  String apiKeySaved(Object provider) {
    return '$provider API key saved';
  }

  @override
  String get apiKeySavedAcoustid => 'AcoustID API key saved';

  @override
  String get generalSectionTitle => 'Interface & Behavior';

  @override
  String get generalSectionDescription =>
      'Configure appearance, playback interactions, and window system behaviors.';

  @override
  String get uiAppearanceGroup => 'Appearance & Display';

  @override
  String get playbackBehaviorGroup => 'Playback & Interaction';

  @override
  String get systemWindowBehaviorGroup => 'Window & System Behavior';

  @override
  String get interfaceLanguage => 'Interface Language';

  @override
  String get interfaceLanguageDescription =>
      'Select the display language of the application.';

  @override
  String get scanSectionTitle => 'Scanning';

  @override
  String get scanSectionDescription =>
      'These options control how the library scan treats audio files.';

  @override
  String get skipShortAudioDuringScan => 'Skip short audio during scan';

  @override
  String get skipShortAudioDuringScanDescription =>
      'Audio shorter than the threshold will not be added to the library.';

  @override
  String get shortAudioScanThreshold => 'Short audio threshold';

  @override
  String get shortAudioScanThresholdDescription =>
      'Files shorter than this duration will be skipped.';

  @override
  String shortAudioScanThresholdValue(Object seconds) {
    return '$seconds s';
  }

  @override
  String get shortcutSettingsTitle => 'Custom Shortcuts';

  @override
  String get shortcutSettingsDescription =>
      'Click to re-record and save shortcuts for player actions.';

  @override
  String get shortcutPhysicalKeyboardHint =>
      'Shortcuts are designed for external physical keyboards (e.g., Bluetooth or Magic Keyboard).';

  @override
  String get edit => 'Edit';

  @override
  String get done => 'Done';

  @override
  String get lyricsSectionTitle => 'Lyrics';

  @override
  String get lyricsSectionDescription =>
      'Configure lyrics display, desktop lyrics, storage, backups, and AI lyrics services.';

  @override
  String get lyricsTranslationTargetLanguageLabel =>
      'Translation target language';

  @override
  String get lyricsTranslationTargetLanguageDescription =>
      'Defaults to the system language, or choose one manually.';

  @override
  String get lyricsSaveMethodLabel => 'Lyric Storage Location';

  @override
  String get lyricsSaveMethodDescription =>
      'Select where lyrics are saved when writing to file.';

  @override
  String get lyricsSaveMethodOriginal => 'As Source';

  @override
  String get lyricsSaveMethodEmbedded => 'Embedded';

  @override
  String get lyricsSaveMethodLrcFile => 'LRC File';

  @override
  String get lyricsStyleLabel => 'Lyric Panel Style';

  @override
  String get lyricsStyleDescription =>
      'Choose the display and interaction style for the lyric panel.';

  @override
  String get lyricsStyleTraditional => 'Traditional';

  @override
  String get lyricsStyleApple => 'Line-by-Line Focus';

  @override
  String get lyricsLatinFontLabel => 'Lyrics Latin Font';

  @override
  String get lyricsLatinFontDescription =>
      'Set the font used for Latin, numbers, and symbols in lyrics.';

  @override
  String get lyricsCjkFontLabel => 'Lyrics Chinese Font';

  @override
  String get lyricsCjkFontDescription =>
      'Set the font used for Chinese/CJK characters in lyrics.';

  @override
  String get customFontOption => 'Custom font...';

  @override
  String get customFontDialogTitle => 'Enter Font Family Name';

  @override
  String get customFontDialogHint => 'e.g. LXGW WenKai, Inter, Fira Code';

  @override
  String get selectLyricsFont => 'Select Lyrics Font';

  @override
  String get systemFonts => 'System Fonts';

  @override
  String get recommendedFonts => 'Recommended';

  @override
  String get cjkFonts => 'CJK Fonts';

  @override
  String get latinFonts => 'Latin Fonts';

  @override
  String get allFonts => 'All Fonts';

  @override
  String get searchFontHint => 'Search font name...';

  @override
  String get lyricsFontPreview => 'Font Preview';

  @override
  String get defaultFontOption => 'Default (Follow System)';

  @override
  String get importFontFile => 'Import Font File';

  @override
  String get importedFonts => 'Imported Fonts';

  @override
  String get noImportedFontsHint =>
      'No imported fonts. Tap below to import .ttf / .otf font file.';

  @override
  String deleteFontConfirm(String name) {
    return 'Are you sure you want to delete font \"$name\"?';
  }

  @override
  String get fontImportSuccess => 'Font imported successfully';

  @override
  String get fontImportFailed => 'Failed to import font';

  @override
  String get resumeLyricsSync => 'Resume Sync';

  @override
  String get followSystemLanguage => 'Follow system';

  @override
  String get autoSwitchLyricsProvider => 'Auto-switch lyric provider';

  @override
  String get autoSwitchLyricsProviderEnabledDesc =>
      'Google AI Studio is tried first. If both the primary and fallback models fail with 429 or 5xx errors, the app automatically switches to OpenRouter and keeps trying.';

  @override
  String get autoSwitchLyricsProviderDisabledDesc =>
      'You need API keys for both Google AI Studio and OpenRouter before auto-switching can be enabled.';

  @override
  String get lyricsAiProviderTitle => 'Lyrics AI Provider';

  @override
  String get lyricsAiProviderDescription =>
      'This only affects lyric generation and timeline generation. Translation always uses Google AI Studio.';

  @override
  String get googleAiStudioApiKeySaved => 'Google AI Studio API key saved';

  @override
  String get googleAiStudioApiKeyMissing =>
      'No Google AI Studio API key is saved yet. Lyric generation and timeline generation will prompt you first.';

  @override
  String get openRouterApiKeySaved => 'OpenRouter API key saved';

  @override
  String get openRouterApiKeyMissing =>
      'No OpenRouter API key is saved yet. Lyric generation and timeline generation will prompt you first.';

  @override
  String get apiKeySavedStatus => 'Saved';

  @override
  String get apiKeyMissingStatus => 'Not filled';

  @override
  String get platformApiKeysSectionTitle => 'Platform API Keys';

  @override
  String get fill => 'Fill in';

  @override
  String get modify => 'Modify';

  @override
  String get geminiModelsSectionTitle => 'Select Model';

  @override
  String get geminiModelsSectionDescription =>
      'These models are used for lyric generation, timeline generation, and lyric translation in Google AI Studio.';

  @override
  String get primaryModelLabel => 'Primary model';

  @override
  String get backupModelLabel => 'Fallback model';

  @override
  String get translationModelLabel => 'Translation model';

  @override
  String get fetching => 'Fetching...';

  @override
  String get fetchModelList => 'Fetch model list';

  @override
  String get restoreDefault => 'Restore default';

  @override
  String get acoustidSectionTitle => 'Fingerprinting';

  @override
  String get acoustidApiKeyTitle => 'AcoustID API Key';

  @override
  String get acoustidApiKeyHelp =>
      'AcoustID is used for audio fingerprinting. We recommend using your own API key.';

  @override
  String get acoustidApiKeySaved => 'AcoustID API key saved';

  @override
  String get acoustidApiKeyDefault =>
      'The built-in default key is currently in use. We recommend replacing it with your own key.';

  @override
  String get applyForApiKey =>
      'Apply for API key: https://acoustid.org/new-application';

  @override
  String get queueTabBarFavoriteAdded => 'Added to favorites';

  @override
  String get queueTabBarFavoriteRemoved => 'Removed from favorites';

  @override
  String get tagCompletion => 'Tag completion';

  @override
  String get tagCompletionDescription =>
      'Match tags with AcoustID and MusicBrainz results';

  @override
  String get goToSettings => 'Go to Settings';

  @override
  String get searchReleaseTitles => 'Search release titles';

  @override
  String get closeSearch => 'Close search';

  @override
  String get refreshResults => 'Refresh results';

  @override
  String get filterMusicBrainzReleaseTitle =>
      'Filter MusicBrainz release titles';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get localTitle => 'Local title';

  @override
  String get queryConditions => 'Query conditions';

  @override
  String get musicBrainzLoading => 'MusicBrainz is loading';

  @override
  String get musicBrainzLoadingWithResults =>
      'Existing results will stay in the panel';

  @override
  String get musicBrainzLoadingHint => 'Please wait';

  @override
  String get musicBrainzQueryFailed => 'MusicBrainz query failed';

  @override
  String get musicBrainzNetworkErrorHint =>
      'The request failed, usually because of unstable network, timeout, or server rejection. Try again later.';

  @override
  String get musicBrainzFilteredEmptyHint =>
      'No release titles containing that keyword were found under the current filters.';

  @override
  String get musicBrainzEmptyHint =>
      'MusicBrainz returned no usable results. Try loosening the title, artist, or album filters.';

  @override
  String get musicBrainzEmptyMoreCompleteHint =>
      'Try again later, or confirm the current title or artist info is more complete.';

  @override
  String get retry => 'Retry';

  @override
  String get noMatchingRelease => 'No matching release found';

  @override
  String get noMatchingResults => 'No matching results';

  @override
  String get networkConnectionFailed => 'Network connection failed';

  @override
  String get searchAgain => 'Search again';

  @override
  String get acoustidRecognitionRecords => 'AcoustID recognition records';

  @override
  String get musicBrainzRecordings => 'MusicBrainz recordings';

  @override
  String get noExpandableReleaseGroups =>
      'No expandable release groups available';

  @override
  String get noExpandableReleases => 'No expandable releases available';

  @override
  String get noMatchingResultHint =>
      'Try again later, or confirm the current title or artist info is more complete.';

  @override
  String releaseCountLabel(int count) {
    return '$count release versions';
  }

  @override
  String recordingCountLabel(int count) {
    return '$count recordings';
  }

  @override
  String trackCountShort(int count) {
    return '$count tracks';
  }

  @override
  String scoreLabel(int score) {
    return 'Score $score';
  }

  @override
  String matchScoreLabel(int score) {
    return 'Match $score%';
  }

  @override
  String get editQueryCondition => 'Edit query condition';

  @override
  String get enterNewQueryText => 'Enter new query text';

  @override
  String get durationLabel => 'Duration';

  @override
  String get customShortcuts => 'Custom Shortcuts';

  @override
  String get pressShortcutCombo => 'Press the shortcut combination';

  @override
  String get clickToRecord => 'Click to record';

  @override
  String get searchingLyrics => 'Searching lyrics';

  @override
  String get noLyrics => 'No lyrics yet';

  @override
  String get providerLabel => 'Provider';

  @override
  String get modelLabel => 'Model';

  @override
  String get unspecified => 'Not specified';

  @override
  String targetTimeLabel(String duration) {
    return 'Target time $duration';
  }

  @override
  String get songDeletedSkipped => 'Song deleted, skipped';

  @override
  String get songDeleted => 'Song deleted';

  @override
  String get songCorruptedSkipped => 'Song corrupted, skipped';

  @override
  String get songCorrupted => 'Song corrupted';

  @override
  String get lyricsTaskUploading => 'Uploading';

  @override
  String get lyricsTaskWaiting => 'Waiting';

  @override
  String get lyricsTaskRequesting => 'Requesting';

  @override
  String get lyricsTaskGenerating => 'Generating';

  @override
  String get lyricsTaskRetrying => 'Retrying';

  @override
  String get lyricsTaskProcessing => 'Processing';

  @override
  String get unknownModel => 'Unknown model';

  @override
  String selectedFolders(int count) {
    return '$count folders selected';
  }

  @override
  String foldersDeleted(int count) {
    return '$count folders deleted';
  }

  @override
  String get persistentAccessDenied =>
      'Could not save access to that folder. Please select it again.';

  @override
  String get folderAddFailed => 'Failed to add the folder';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String sleepTimerRemaining(Object duration) {
    return 'Sleep timer $duration';
  }

  @override
  String get unknownArtistOrAlbum => 'Unknown';

  @override
  String get pressAgainToExit => 'Press again to exit';

  @override
  String get tagCompletionSuccessWithCover =>
      'Tags completed and saved, cover downloaded to temporary directory';

  @override
  String get tagCompletionSuccess => 'Tags completed and saved';

  @override
  String get selectOnlineLyrics => 'Select online lyrics';

  @override
  String get increaseLyricsFont => 'Increase lyrics font';

  @override
  String get decreaseLyricsFont => 'Decrease lyrics font';

  @override
  String get restoreDefaultSize => 'Restore default size';

  @override
  String get adjustLyricsFont => 'Adjust Text Size';

  @override
  String get searchingOnlineLyrics => 'Searching online lyrics';

  @override
  String get onlineLyricsResults => 'Online Lyrics Results';

  @override
  String get untitledLyrics => 'Untitled lyrics';

  @override
  String get hasTimeline => 'With timeline';

  @override
  String get viewLyricsDetails => 'View lyrics details';

  @override
  String get lyricsDetails => 'Lyrics details';

  @override
  String get lyricsContent => 'Lyrics content';

  @override
  String get noLyricsContent => 'No lyrics content';

  @override
  String get queryContentLabel => 'Content';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get remoteCollectionDropFailed =>
      'Couldn\'t load tracks from the remote server. Check your network or the server status.';

  @override
  String dropAddedSongs(int addedCount) {
    return 'Added $addedCount songs';
  }

  @override
  String dropAddedSongsWithExisting(int addedCount, int existingCount) {
    return 'Added $addedCount songs, $existingCount already existed';
  }

  @override
  String get copyCover => 'Copy Cover to Clipboard';

  @override
  String get copyCoverSuccess => 'Cover copied to clipboard';

  @override
  String get searchLyricsPlaceholder =>
      'Enter song title, artist, or lyrics to search';

  @override
  String get share => 'Share';

  @override
  String get windowsSettingsTitle => 'Windows Settings';

  @override
  String get fileAssociationTitle => 'File Association';

  @override
  String get fileAssociationDescription =>
      'Associate common music formats (mp3, flac, wav, etc.) with this app to open them by double-clicking.';

  @override
  String get associateButton => 'Associate';

  @override
  String get disassociateButton => 'Remove';

  @override
  String get associationSuccess =>
      'Association successful! If double-clicking doesn\'t work, please select Vynody in Windows Default Apps settings.';

  @override
  String get disassociationSuccess => 'File association removed successfully.';

  @override
  String associationFailed(Object error) {
    return 'Failed to associate: $error';
  }

  @override
  String get onboardingTitle => 'Welcome to Vynody';

  @override
  String get onboardingSubtitle =>
      'Just a few simple steps to start your music journey.';

  @override
  String onboardingProTrialBadge(int days) {
    return '$days-Day Full-Featured Free Trial Activated';
  }

  @override
  String get onboardingProPurchasedBadge => 'Vynody Pro Activated';

  @override
  String get onboardingProExpiredBadge =>
      'Pro Trial Expired · Core Playback Forever Free';

  @override
  String get onboardingStepFileAssociation => 'Associate File Types';

  @override
  String get onboardingFileAssociationDesc =>
      'Associate common music formats (mp3, flac, wav, etc.) with Vynody to play music by double-clicking them in file explorer.';

  @override
  String get onboardingFileAssociationTip =>
      'After associating, the system may pop up an \'Open with\' selection menu. Please make sure to choose \'Vynody\' from the list and select \'Always use this app\'.';

  @override
  String get onboardingStepRootDirectory => 'Add Music Root Directory';

  @override
  String get onboardingRootDirectoryDesc =>
      'Select the folder where your music files are stored. Vynody will scan and build your personal music library automatically.';

  @override
  String get onboardingAndroidPermissionTip =>
      'Note: On Android, importing and scanning local music requires granting media library access permission. Tapping [Select Folder] will prompt for permission, please allow it.';

  @override
  String get onboardingSelectDirectory => 'Select Folder';

  @override
  String get onboardingStepProgressBarStyle => 'Progress Bar Style';

  @override
  String get onboardingProgressBarStyleDesc =>
      'Choose your preferred progress bar display style for desktop playback.';

  @override
  String get onboardingProgressBarStyleFullWaveformDesc =>
      'Best for widescreen. View full track dynamics at a glance with hover seeking.';

  @override
  String get onboardingProgressBarStyleScrollingWaveformDesc =>
      'Dynamic immersion. Waveforms scroll smoothly along with audio playback.';

  @override
  String get onboardingProgressBarStyleStandardDesc =>
      'Classic minimal slider bar, simple and lightweight.';

  @override
  String get onboardingRecommendedTag => 'Recommended';

  @override
  String get onboardingSuccessTitle => 'All Set!';

  @override
  String get onboardingSuccessDesc =>
      'Successfully added your media library. Let\'s start enjoying music!';

  @override
  String get onboardingStartButton => 'Get Started';

  @override
  String get onboardingSkip => 'Set Up Later';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingBack => 'Back';

  @override
  String get resetOnboarding => 'Reset Onboarding';

  @override
  String get resetOnboardingDesc =>
      'Clear onboarding status and return to the home screen immediately to show the welcome guide again.';

  @override
  String get songProperties => 'Song Properties';

  @override
  String get failedToLoadDetails => 'Failed to load details';

  @override
  String get remoteAudioNotCachedHint =>
      'This track is in the cloud and not cached locally. Stream or download it to view full audio properties.';

  @override
  String get noPropertiesAvailable => 'No properties available';

  @override
  String get detailFilePath => 'File Path';

  @override
  String get detailFormat => 'Format';

  @override
  String get detailCodec => 'Codec';

  @override
  String get detailDuration => 'Duration';

  @override
  String get detailFileSize => 'File Size';

  @override
  String get detailBitrate => 'Bitrate';

  @override
  String get detailSampleRate => 'Sample Rate';

  @override
  String get detailChannels => 'Channels';

  @override
  String get detailBitDepth => 'Bit Depth';

  @override
  String get detailMono => 'Mono';

  @override
  String get detailStereo => 'Stereo';

  @override
  String detailChannelsCount(int count) {
    return '$count Channels';
  }

  @override
  String get localNetworkPermissionDeniedTitle =>
      'Local Network Access Restricted';

  @override
  String get localNetworkPermissionDeniedMessage =>
      'No available local network IP address detected, or local network permission was denied.\n\nPlease check the following:\n1. Make sure your device is connected to a Wi-Fi or local network.\n2. Ensure the app has permission to access the local network in system settings:\n   - iOS/macOS: Go to system Settings > Privacy & Security > Local Network, and turn on the switch for Vynody.\n   - Windows: Make sure you are connected, and verify that Windows Firewall allows Vynody to access the network.';

  @override
  String get localNetworkPermissionWindowsMessage =>
      'No available local network IP address detected.\n\nPlease check the following:\n1. Make sure your device is connected to a local network (Wi-Fi or Ethernet).\n2. If connected but the error persists, check Windows Firewall settings to ensure Vynody is allowed through the firewall.';

  @override
  String get openSettingsButton => 'Open Settings';

  @override
  String get closeButton => 'Close';

  @override
  String get copyTranslationResults => 'Copy translation results';

  @override
  String get copyTranslation => 'Copy translation';

  @override
  String get copyTranslationWithTimestamps =>
      'Copy translation with timestamps';

  @override
  String get writeLyricsToFile => 'Write lyrics to file';

  @override
  String get selectLyricSource => 'Select lyric source';

  @override
  String get regenerateLyrics => 'Regenerate Lyrics';

  @override
  String get regenerateLyricsConfirmation =>
      'This will clear the current lyrics and regenerate. Continue?';

  @override
  String get regenerateTimeline => 'Regenerate Timeline';

  @override
  String get regenerateTimelineConfirmation =>
      'This will clear the current timeline and regenerate. Continue?';

  @override
  String get convertToKaraokeConfirmation =>
      'This will convert current lyrics to word-by-word lyrics and regenerate timeline. Continue?';

  @override
  String get retranslateLyrics => 'Re-translate Lyrics';

  @override
  String get retranslateLyricsConfirmation =>
      'This re-translates the current language. The existing translation stays until the new lines arrive. Continue?';

  @override
  String get translationCopiedToClipboard =>
      'Translation results copied to clipboard';

  @override
  String get writingLyrics => 'Writing lyrics...';

  @override
  String get lyricsWrittenToFile => 'Lyrics written to file successfully';

  @override
  String get writeLyricsFailed => 'Failed to write lyrics';

  @override
  String get externalLrcFile => 'External LRC file';

  @override
  String get embeddedLyrics => 'Embedded lyrics';

  @override
  String get manuallyAdjustedLyrics => 'Manually adjusted lyrics';

  @override
  String get lrclibOnlineLyrics => 'LrcLib online lyrics';

  @override
  String get aiGeneratedLyrics => 'AI generated lyrics';

  @override
  String get matchScore => 'Match';

  @override
  String get untitledRelease => 'Untitled Release';

  @override
  String get localSongFileNotFoundForGeneration =>
      'The local song file does not exist, so lyrics cannot be generated.';

  @override
  String get localSongFileNotFoundForTimeline =>
      'The local song file does not exist, so a timeline cannot be generated.';

  @override
  String get noLyricsForTimelineGeneration =>
      'No lyrics available for timeline generation.';

  @override
  String get karaokeRequiresSyncedLyrics =>
      'Only synchronized lyrics with timestamps can be converted to word-by-word lyrics. Plain text lyrics are not supported.';

  @override
  String get noLyricsAvailableForTranslation =>
      'No lyrics are available for translation.';

  @override
  String get noCurrentSongAvailable => 'No current song available.';

  @override
  String get invalidTargetLanguage => 'Invalid target language.';

  @override
  String get songAlreadyQueuedForTranslation =>
      'The current song is already queued for translation.';

  @override
  String get songAlreadyQueuedForGeneration =>
      'The current song is already queued for lyrics generation.';

  @override
  String get songNoLongerExistsForTranslation =>
      'The current song no longer exists, so lyrics cannot be translated.';

  @override
  String get generationFailed => 'Generation failed.';

  @override
  String get generatingLyrics => 'Generating lyrics';

  @override
  String get generatingTimeline => 'Generating timeline';

  @override
  String get convertingToKaraoke => 'Converting to word-by-word lyrics';

  @override
  String get regeneratingLyrics => 'Regenerating lyrics';

  @override
  String get translatingLyrics => 'Translating lyrics';

  @override
  String get transcodingSongFile => 'Transcoding song file';

  @override
  String get uploadingSongFile => 'Uploading song file';

  @override
  String get fileUploadedWaitingForReadiness =>
      'File uploaded, waiting for readiness';

  @override
  String get waitingForFileReadiness => 'Waiting for file readiness';

  @override
  String get requestingModelResponse => 'Requesting model response';

  @override
  String retryingTaskKindGeneration(Object taskKind) {
    return 'Retrying $taskKind generation';
  }

  @override
  String get retrying => 'Retrying';

  @override
  String get processing => 'Processing';

  @override
  String get timeline => 'timeline';

  @override
  String get lyrics => 'lyrics';

  @override
  String lyricGenerationError(Object error) {
    return 'An error occurred while generating lyrics: $error';
  }

  @override
  String timelineGenerationError(Object error) {
    return 'An error occurred while generating the timeline: $error';
  }

  @override
  String get unknownGenerationError =>
      'An unknown error occurred while generating lyrics.';

  @override
  String get unknownTimelineGenerationError =>
      'An unknown error occurred while generating the timeline.';

  @override
  String get unknownTranslationError =>
      'An unknown error occurred while translating lyrics.';

  @override
  String get unknownError => 'Unknown error';

  @override
  String get modelRefusedToGenerateLyrics =>
      'The model refused to generate lyrics.';

  @override
  String get modelRefusedToGenerateTimeline =>
      'The model refused to generate the timeline.';

  @override
  String get doubaoPreUploadTranscodingFailed =>
      'Audio transcoding failed before Doubao upload.';

  @override
  String get doubaoTempTranscodeNotInTempDir =>
      'The temporary transcoded file was not created in the temp directory.';

  @override
  String get doubaoEmptyStreamingResponse =>
      'Doubao returned an empty streaming response.';

  @override
  String get doubaoEmptyResponse => 'Doubao returned an empty response.';

  @override
  String get geminiEmptyStreamingResponse =>
      'Gemini returned an empty streaming response.';

  @override
  String get geminiEmptyResponse => 'Gemini returned an empty response.';

  @override
  String get openRouterEmptyStreamingResponse =>
      'OpenRouter returned an empty streaming response.';

  @override
  String get openRouterEmptyResponse =>
      'OpenRouter returned an empty response.';

  @override
  String get deepseekEmptyStreamingResponse =>
      'DeepSeek returned an empty streaming response.';

  @override
  String get deepseekEmptyResponse => 'DeepSeek returned an empty response.';

  @override
  String get customProviderEmptyStreamingResponse =>
      'Custom provider returned an empty streaming response.';

  @override
  String get customProviderEmptyResponse =>
      'Custom provider returned an empty response.';

  @override
  String get fileUploadFailed => 'File upload failed. Please try again.';

  @override
  String get uploadedFileNotReady =>
      'The uploaded file did not become ready. Please try again later.';

  @override
  String get audioTranscodingFailed => 'Audio transcoding failed.';

  @override
  String get tempTranscodeNotInTempDir =>
      'The temporary transcoded file was not created in the temp directory.';

  @override
  String get networkRequestFailedCheckProxy =>
      'Network request failed. Please check your network and proxy settings.';

  @override
  String get quotaExhaustedToday =>
      'Today\'s quota has been exhausted. Please try again after it resets tomorrow.';

  @override
  String get googleAiHeavyLoad =>
      'Google AI is under heavy load and is temporarily unavailable.';

  @override
  String lyricsGenerationFailedWithError(Object error) {
    return 'Lyrics generation failed: $error';
  }

  @override
  String missingApiKeyForAction(Object action, Object providerName) {
    return 'API key for $providerName was not found, so $action is unavailable.';
  }

  @override
  String locationNotSupportedForModel(String modelName) {
    return 'Location is not supported for $modelName';
  }

  @override
  String get apiKeyInvalidCheckKey =>
      'Invalid API key. Please check the validity of the key.';

  @override
  String get aiBadRequestError =>
      'Invalid request parameters or unsupported model feature (400).';

  @override
  String get aiAccessForbiddenError =>
      'Access denied or this model is not available in your region (403).';

  @override
  String get aiNotFoundError =>
      'Model or endpoint not found. Please check the model ID and Base URL (404).';

  @override
  String get aiRateLimitError =>
      'Rate limit reached or quota exhausted. Please try again later or switch providers (429).';

  @override
  String aiServerError(int statusCode) {
    return 'The service is temporarily unavailable or busy. Please try again later or switch models ($statusCode).';
  }

  @override
  String get googleServerFlaky =>
      'Google is having a rough moment. Please try again and it may succeed.';

  @override
  String get translateLyricsAction => 'translate lyrics';

  @override
  String get generateLyricsAction => 'generate lyrics';

  @override
  String get generateTimelineAction => 'generate timeline';

  @override
  String get convertToKaraokeAction => 'convert to word-by-word lyrics';

  @override
  String get deepseekOnlyTranslation =>
      'DeepSeek is only available for lyric translation.';

  @override
  String get customProviderOnlyTranslation =>
      'Custom provider is only available for lyric translation.';

  @override
  String get customProviderNoBaseUrl =>
      'Custom provider base URL is not configured.';

  @override
  String get pleaseEnterApiKey => 'Please enter an API key.';

  @override
  String get connectionSuccessVerificationPassed =>
      'Connection successful, verification passed.';

  @override
  String connectionSuccessDetectedModels(Object count) {
    return 'Connection successful, detected $count models.';
  }

  @override
  String testFailedWithStatus(Object message, Object statusCode) {
    return 'Test failed ($statusCode): $message';
  }

  @override
  String get testFailedCheckNetworkOrApiKey =>
      'Test failed. Please check your network or API key.';

  @override
  String testFailedStatusCheckApiKey(Object statusCode) {
    return 'Test failed ($statusCode). Please check whether the API key is valid.';
  }

  @override
  String get enterGoogleAiStudioApiKeyFirst =>
      'Please enter a Google AI Studio API key first.';

  @override
  String get enterDoubaoApiKeyFirst => 'Please enter a Doubao API key first.';

  @override
  String get enterDeepseekApiKeyFirst =>
      'Please enter a DeepSeek API key first.';

  @override
  String get enterCustomApiKeyAndBaseUrl =>
      'Please enter the custom API key and base URL first.';

  @override
  String fetchedCountModels(Object count) {
    return 'Fetched $count models.';
  }

  @override
  String requestFailedWithStatus(Object message, Object statusCode) {
    return 'Request failed ($statusCode): $message';
  }

  @override
  String get requestFailedCheckNetwork => 'Request failed. Check your network.';

  @override
  String requestFailedStatus(Object statusCode) {
    return 'Request failed ($statusCode).';
  }

  @override
  String get doubao => 'Doubao';

  @override
  String get noModelSelected => 'No model selected';

  @override
  String get acoustidRequestFailed => 'AcoustID request failed';

  @override
  String acoustidRequestReturnedStatus(Object statusCode) {
    return 'AcoustID request returned $statusCode. Please apply for your own AcoustID API key and fill it in settings.';
  }

  @override
  String get writeTagDatabaseFailed => 'Failed to write tag database';

  @override
  String get playPause => 'Play / Pause';

  @override
  String get nextTrack => 'Next';

  @override
  String get previousTrack => 'Previous';

  @override
  String get volumeUp => 'Volume Up';

  @override
  String get volumeDown => 'Volume Down';

  @override
  String get toggleMute => 'Toggle Mute';

  @override
  String get seekForward5s => 'Seek Forward 5s';

  @override
  String get seekBackward5s => 'Seek Backward 5s';

  @override
  String get toggleFullScreen => 'Toggle Full Screen';

  @override
  String get playPauseDescription => 'Control the current playback state.';

  @override
  String get nextDescription => 'Skip to the next song.';

  @override
  String get previousDescription => 'Go back to the previous song.';

  @override
  String get volumeUpDescription => 'Increase volume by 5% each time.';

  @override
  String get volumeDownDescription => 'Decrease volume by 5% each time.';

  @override
  String get toggleMuteDescription => 'Toggle mute.';

  @override
  String get seekForward5sDescription => 'Seek forward 5 seconds.';

  @override
  String get seekBackward5sDescription => 'Seek backward 5 seconds.';

  @override
  String get toggleFullScreenDescription =>
      'Switch between windowed mode and full screen.';

  @override
  String get unknownKey => 'Unknown key';

  @override
  String get removeFromQueue => 'Remove from Queue';

  @override
  String get removeFromPlaylist => 'Remove from Playlist';

  @override
  String get alreadyLatestVersion => 'You are already on the latest version.';

  @override
  String get updateAvailable => 'Update Available';

  @override
  String newVersionAvailable(Object version) {
    return 'A new version v$version is available. Download from the GitHub Release page.';
  }

  @override
  String get openRelease => 'Open Release';

  @override
  String get checkUpdateFailedNetwork =>
      'Failed to check for updates. It may be a network issue or GitHub rate limit.';

  @override
  String get tags => 'Tags';

  @override
  String get about => 'About';

  @override
  String get rebuildIndex => 'Rebuild Index';

  @override
  String get rebuildIndexDescription =>
      'Clear all song records (except external sources) and rescan all root directories.';

  @override
  String get rebuildIndexConfirmation =>
      'Are you sure you want to clear all song records (except external sources) and re-scan all root directories? This process may take some time.';

  @override
  String get rebuildIndexStarted => 'Rebuild index started';

  @override
  String get rebuild => 'Rebuild';

  @override
  String get advanced => 'Advanced';

  @override
  String get advancedOptionsDescription =>
      'Options for debugging and behavior tuning.';

  @override
  String get showDeveloperOptionsDescription =>
      'Show more advanced options intended for debugging.';

  @override
  String get onboardingReset =>
      'Onboarding has been reset. It will take effect on next startup.';

  @override
  String get tagsSectionDescription =>
      'Configure audio file metadata and auto-completion.';

  @override
  String get autoSaveToSourceFile => 'Auto-save to Source File';

  @override
  String get autoSaveToSourceFileDescription =>
      'Automatically write tags back to the physical audio file when completed.';

  @override
  String get aboutSectionDescription =>
      'Version info, project links, and related info.';

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get storeUpdateNotice =>
      'Updates for this app are managed by Microsoft Store. You can check for or get the latest version in Microsoft Store.';

  @override
  String get openMicrosoftStore => 'Go to Microsoft Store';

  @override
  String get appStoreUpdateNotice =>
      'Updates for this app are managed by App Store. You can visit App Store to check for or get the latest version.';

  @override
  String get openAppStore => 'Go to App Store';

  @override
  String get lyricsGenerationModel => 'Lyrics Generation Model';

  @override
  String get lyricsGenerationModelDescription =>
      'Used for AI-generated lyrics and timeline generation/correction.';

  @override
  String get lyricsKaraokeModel => 'Karaoke Lyrics Model';

  @override
  String get lyricsKaraokeModelDescription =>
      'High-precision audio alignment model used for converting lyrics to word-by-word karaoke timeline.';

  @override
  String get lyricsTranslationModel => 'Lyrics Translation Model';

  @override
  String get lyricsTranslationModelDescription =>
      'Used for translating lyrics to the target language.';

  @override
  String get onlyForLyricTranslation => 'Only for lyric translation';

  @override
  String get fillApiKeyFirstEnablesModels =>
      'Please fill in at least one API key to enable model selection.';

  @override
  String get customApiProvider => 'Custom API Provider';

  @override
  String get customLyricsProcessingApi => 'Custom Lyrics Processing API';

  @override
  String get clearedGoogleAiStudioApiKey => 'Cleared Google AI Studio API Key';

  @override
  String get clearedOpenRouterApiKey => 'Cleared OpenRouter API Key';

  @override
  String get clearedDoubaoApiKey => 'Cleared Doubao API Key';

  @override
  String get clearedDeepseekApiKey => 'Cleared DeepSeek API Key';

  @override
  String get clearedCustomProviderConfig =>
      'Cleared custom provider configuration';

  @override
  String get savedDoubaoApiKey => 'Saved Doubao API Key';

  @override
  String get savedDeepseekApiKey => 'Saved DeepSeek API Key';

  @override
  String get savedCustomProviderConfig => 'Saved custom provider configuration';

  @override
  String get addCustomProvider => 'Add Provider';

  @override
  String get deleteCustomProviderTitle => 'Delete Custom Provider';

  @override
  String deleteCustomProviderConfirm(String name) {
    return 'Are you sure you want to delete the custom provider \"$name\"?';
  }

  @override
  String get deletedCustomProviderConfig => 'Custom provider deleted';

  @override
  String get customProviderNameOptionalHint =>
      'Optional; defaults to domain name';

  @override
  String get noCustomProvidersYet =>
      'No custom providers yet. Tap Add in the top right.';

  @override
  String get enterBaseUrlAndApiKey => 'Please enter both Base URL and API Key.';

  @override
  String get advancedSettings => 'Advanced Settings';

  @override
  String get apiProtocol => 'API Protocol';

  @override
  String get protocolAutoDetect => 'Auto Detect';

  @override
  String get protocolOpenAiCompatible => 'OpenAI Compatible';

  @override
  String get protocolGeminiNative => 'Gemini Native';

  @override
  String get openAiAudioFormat => 'OpenAI Audio Upload Format';

  @override
  String get openAiAudioFormatFile => 'file field (Recommended)';

  @override
  String get openAiAudioFormatInputAudio => 'input_audio field (Standard)';

  @override
  String get geminiAudioUploadMode => 'Gemini Audio Upload Mode';

  @override
  String get geminiAudioUploadInline => 'Inline Base64 (Proxy Compatible)';

  @override
  String get geminiAudioUploadFilesApi =>
      'Files API (Recommended for Official)';

  @override
  String get noMatchingFoldersOrSongs => 'No matching folders or songs found';

  @override
  String get searching => 'Searching...';

  @override
  String get listView => 'List View';

  @override
  String get gridView => 'Grid View';

  @override
  String get zoomTierMinimal => 'Minimal';

  @override
  String get zoomTierCompact => 'Compact';

  @override
  String get zoomTierStandard => 'Standard';

  @override
  String get zoomTierLargeList => 'Large';

  @override
  String get zoomTierSmallGrid => 'Small';

  @override
  String get zoomTierMediumGrid => 'Medium';

  @override
  String get zoomTierLargeGrid => 'Large';

  @override
  String zoomTierShortcutHint(String modifier) {
    return '$modifier + scroll or pinch to adjust tiers';
  }

  @override
  String get hybridView => 'Hybrid View';

  @override
  String get masterDetailView => 'Master-Detail View';

  @override
  String get hybridViewSettings => 'Hybrid View Settings';

  @override
  String get hybridViewFolderItemLabel => 'Folder Items';

  @override
  String get hybridViewSongItemLabel => 'Song Items';

  @override
  String songsCountFormat(Object count) {
    return '$count songs';
  }

  @override
  String get searchInFolderAndSubfolders =>
      'Search in folder and subfolders...';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get search => 'Search';

  @override
  String get selectFolders => 'Select Folders';

  @override
  String get removeDirectory => 'Remove Directory';

  @override
  String removeRootDirectoryConfirmation(Object name) {
    return 'Are you sure you want to remove the root directory \"$name\"? This will not delete physical files on disk.';
  }

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get favorites => 'Favorites';

  @override
  String get aggregationPeak => 'Peak';

  @override
  String get aggregationMean => 'Mean';

  @override
  String get aggregationRms => 'RMS';

  @override
  String get filesToTranscode => 'Files to Transcode';

  @override
  String get chooseAndroidOutputDirectoryFirst =>
      'Please choose an Android output directory first.';

  @override
  String currentSongProgressPercent(Object percent) {
    return 'Current song $percent%';
  }

  @override
  String overallProgressPercent(Object percent) {
    return 'Overall $percent%';
  }

  @override
  String get pleaseChooseOutputDirectory =>
      'Please choose an output directory.';

  @override
  String selectedArtistsCount(Object count) {
    return 'Selected $count artists';
  }

  @override
  String selectedAlbumsCount(Object count) {
    return 'Selected $count albums';
  }

  @override
  String get simplifiedChinese => 'Simplified Chinese';

  @override
  String get traditionalChinese => 'Traditional Chinese';

  @override
  String get chineseLanguage => 'Chinese';

  @override
  String get englishLanguage => 'English';

  @override
  String get japaneseLanguage => 'Japanese';

  @override
  String get koreanLanguage => 'Korean';

  @override
  String get frenchLanguage => 'French';

  @override
  String get germanLanguage => 'German';

  @override
  String get spanishLanguage => 'Spanish';

  @override
  String get nativeLanguageZh => '简体中文';

  @override
  String get nativeLanguageZhHant => '繁體中文';

  @override
  String get nativeLanguageEn => 'English';

  @override
  String get nativeLanguageJa => '日本語';

  @override
  String get nativeLanguageKo => '한국어';

  @override
  String get nativeLanguageFr => 'Français';

  @override
  String get nativeLanguageDe => 'Deutsch';

  @override
  String get nativeLanguageEs => 'Español';

  @override
  String get portugueseLanguage => 'Portuguese';

  @override
  String get russianLanguage => 'Russian';

  @override
  String get systemLanguage => 'System language';

  @override
  String get targetLanguage => 'Target language';

  @override
  String get whatAreAiLyrics => 'What are AI lyrics?';

  @override
  String get whatIsAiLyricTranslation => 'What is AI lyric translation?';

  @override
  String get aiLyricsIntroGeneration =>
      'AI can generate lyrics from the song and align them to a timeline.';

  @override
  String get aiLyricsIntroTranslation =>
      'AI can translate lyrics into your preferred language so the song is easier to understand.';

  @override
  String get whyNeedApiKey => 'Why do I need an API key?';

  @override
  String get apiKeyExplanation =>
      'An API key is your access credential for an AI provider. The app uses it to send requests directly for lyric generation, timeline adjustment, or translation.';

  @override
  String get apiKeyLocalOnly =>
      'Your API key is stored only on this device and is never uploaded to Vynody developer servers.';

  @override
  String get chooseAnAiProvider => 'Choose an AI provider:';

  @override
  String get googleProviderPros =>
      'Official Google channel with strong Gemini models and generous free quotas.';

  @override
  String get googleProviderCons =>
      'High traffic can occasionally cause 429 errors. If that happens, switch to another provider.';

  @override
  String get openRouterProviderPros =>
      'A model aggregator with access to many providers and some free models.';

  @override
  String get openRouterProviderCons =>
      'Top-ups may include processing fees, and the website is English-only.';

  @override
  String get doubaoProviderPros =>
      'Built by ByteDance, strong for Chinese text. New users get 500k free tokens per model.';

  @override
  String get doubaoProviderCons =>
      'Registration is relatively involved and requires real-name verification.';

  @override
  String get deepseekProviderPros =>
      'Good Chinese understanding, low pricing, and well suited for lyric translation.';

  @override
  String get deepseekProviderCons =>
      'Text input only. Lyric generation and timeline adjustment require an API key from another provider.';

  @override
  String get highlights => 'Highlights';

  @override
  String get notes => 'Notes';

  @override
  String enterProviderApiKey(Object provider) {
    return 'Enter your $provider API key:';
  }

  @override
  String get pasteYourApiKey => 'Paste your API key here';

  @override
  String get getApiKey => 'Get API key';

  @override
  String get testConnectionButton => 'Test connection';

  @override
  String get enableAiLyricGeneration => 'Enable AI Lyric Generation';

  @override
  String get enableAiLyricTranslation => 'Enable AI Lyric Translation';

  @override
  String get notNow => 'Not now';

  @override
  String get startSetup => 'Start setup';

  @override
  String get chooseAiProvider => 'Choose AI Provider';

  @override
  String get backStep => 'Back';

  @override
  String get continueAction => 'Continue';

  @override
  String get nextStep => 'Next';

  @override
  String get configureApiKey => 'Configure API Key';

  @override
  String get saveAndFinish => 'Save and finish';

  @override
  String get testing => 'Testing...';

  @override
  String get noteTitle => 'Note';

  @override
  String get deepseekTextInputOnlyNote =>
      'DeepSeek supports text input only. Lyric generation and timeline adjustment require an API key from another provider.';

  @override
  String retryAttemptOfMax(Object attempt, Object maxRetry) {
    return 'Retry $attempt / $maxRetry';
  }

  @override
  String generatingTaskKind(Object taskKind) {
    return 'Generating $taskKind';
  }

  @override
  String connectionTestException(Object error) {
    return 'Connection test error: $error';
  }

  @override
  String get testingConnectionProgress => 'Testing connection...';

  @override
  String get clear => 'Clear';

  @override
  String get enterDoubaoApiKey => 'Enter Doubao API Key';

  @override
  String get doubaoApiKeyDescription =>
      'Please enter your Volcano/Doubao API key for lyric generation and translation.';

  @override
  String get enterDeepseekApiKey => 'Enter DeepSeek API Key';

  @override
  String get deepseekApiKeyDescription =>
      'Please enter your DeepSeek API key for lyric translation only.';

  @override
  String get pleaseEnterApiKeyHint => 'Please enter API key';

  @override
  String get platform => 'Platform';

  @override
  String get showRecommendedOnly => 'Show recommended only';

  @override
  String get noAvailableChannels => 'No available channels';

  @override
  String get noMatchingModels => 'No matching models found';

  @override
  String get leaveEmpty => 'Leave empty';

  @override
  String get leaveEmptyFallbackDescription =>
      'Select this to not set a backup model.';

  @override
  String get modelSearchHint => 'Enter model name, ID';

  @override
  String sendFilesFailed(Object error) {
    return 'Failed to send files: $error';
  }

  @override
  String get scanningFolderMusic => 'Scanning folder for music files...';

  @override
  String scanFolderFailed(Object error) {
    return 'Failed to scan folder: $error';
  }

  @override
  String get noMusicFilesFound =>
      'No supported music files found in this folder';

  @override
  String sendFolderFailed(Object error) {
    return 'Failed to send folder: $error';
  }

  @override
  String get lanSharingStartFailed =>
      'LAN sharing failed to start. Please check local network permissions.';

  @override
  String syncingLyricsToDevice(Object deviceName) {
    return 'Syncing lyrics to $deviceName...';
  }

  @override
  String syncLyricsSuccess(Object matched, Object overwritten, Object skipped) {
    return 'Sync complete: $matched matched, $overwritten updated, $skipped skipped';
  }

  @override
  String syncLyricsFailed(Object error) {
    return 'Failed to sync lyrics: $error';
  }

  @override
  String syncingLyricsFromDevice(Object deviceName) {
    return 'Syncing lyrics from $deviceName...';
  }

  @override
  String get transferInProgressDoNotLeave =>
      'Transfer in progress, please do not leave the sharing page';

  @override
  String get lanSharingTitle => 'LAN Connect';

  @override
  String get lanSharingEnabledStatus => 'LAN sharing is enabled';

  @override
  String get lanSharingDisabledStatus => 'LAN sharing is disabled';

  @override
  String lanSharingRunningStatus(Object ip, Object port) {
    return 'Local IP: $ip (Port: $port)';
  }

  @override
  String get lanSharingDefaultOffHint =>
      'Disabled by default. Enabling will request local network permission.';

  @override
  String get receiveDirectoryNotSetWarning =>
      'Android requires selecting a receive directory first. Please tap to set.';

  @override
  String get receiveDirectoryNoWritePermission =>
      'The current save directory has no write permission. Please change it.';

  @override
  String get restoreDefaultDirectory => 'Restore Default Directory';

  @override
  String get chooseOtherDirectory => 'Choose Another Directory';

  @override
  String get receiveDirectoryRestoredDefault =>
      'Restored to default receive directory';

  @override
  String receiveDirectoryUpdated(Object path) {
    return 'Receive directory updated to: $path';
  }

  @override
  String get receiveDirectoryTitle => 'Receive Directory';

  @override
  String get linkCopiedToClipboard => 'Link copied to clipboard';

  @override
  String get nearbyDevices => 'Nearby Devices';

  @override
  String get searchingDevices => 'Searching for other devices on the LAN...';

  @override
  String get startSharingToFindDevices => 'Enable sharing to discover devices';

  @override
  String get deviceOnline => 'Online';

  @override
  String get deviceOffline => 'Offline';

  @override
  String get sendMusicFiles => 'Send Music Files';

  @override
  String get sendFolder => 'Send Folder';

  @override
  String get syncLyricsToDeviceAction => 'Sync Lyrics to Device';

  @override
  String loadDevicesError(Object error) {
    return 'Failed to load devices: $error';
  }

  @override
  String incomingFilesFormat(Object name1, Object name2, Object count) {
    return '$name1, $name2 and $count other files';
  }

  @override
  String get incomingTransferRequestTitle => 'Incoming File Transfer Request';

  @override
  String incomingTransferFrom(Object senderName) {
    return 'Request from \"$senderName\":';
  }

  @override
  String fileSizeMb(Object sizeMb) {
    return 'File size: $sizeMb MB';
  }

  @override
  String get receiveFileHint =>
      'Received files will be saved to the music folder and added to the library.';

  @override
  String get reject => 'Reject';

  @override
  String get accept => 'Accept';

  @override
  String get incomingLyricsImportTitle => 'Lyrics Import Request';

  @override
  String incomingLyricsImportFrom(Object senderName, Object count) {
    return 'Device \"$senderName\" requested to import lyrics for $count songs into your device.';
  }

  @override
  String get lyricsRequestRejected =>
      'The remote device rejected the lyrics sync request.';

  @override
  String sendCompleted(Object fileName) {
    return '\"$fileName\" sent';
  }

  @override
  String receiveCompleted(int count) {
    return 'Successfully received $count songs';
  }

  @override
  String transferCancelledWithReason(Object direction, Object reason) {
    return '$direction cancelled ($reason)';
  }

  @override
  String transferFailedFormat(Object direction, Object fileName) {
    return '$direction \"$fileName\" failed';
  }

  @override
  String sendingToDevice(Object deviceName) {
    return 'Sending to $deviceName';
  }

  @override
  String receivingFromDevice(Object deviceName) {
    return 'Receiving from $deviceName';
  }

  @override
  String progressFormat(Object percent) {
    return 'Progress: $percent%';
  }

  @override
  String get currentlyTransferring => 'Currently Transferring';

  @override
  String get fileConflictTitle => 'File Conflict';

  @override
  String get fileConflictMessage =>
      'A file with the same name already exists on the target device:';

  @override
  String get fileConflictChooseAction => 'Please choose an action:';

  @override
  String get skipAction => 'Skip';

  @override
  String get overwriteAction => 'Overwrite';

  @override
  String get skipAllAction => 'Skip All';

  @override
  String get overwriteAllAction => 'Overwrite All';

  @override
  String get sendDirection => 'Send';

  @override
  String get receiveDirection => 'Receive';

  @override
  String get fileAssociationEnabled => 'Associated';

  @override
  String get fileAssociationDisabled => 'Not Associated';

  @override
  String get windowsAutoRepairShortcut => 'Auto-repair Start Menu Shortcut';

  @override
  String get windowsAutoRepairShortcutDescription =>
      'Automatically check and create the Start Menu shortcut on each startup to display the correct media control name and icon';

  @override
  String get confirmDisableShortcutRepair => 'Disable this feature?';

  @override
  String get confirmDisableShortcutRepairContent =>
      'Without the Start Menu shortcut, Windows media controls may display the app as \"Unknown\" and show no icon. Are you sure you want to disable this?';

  @override
  String get confirmDisable => 'Disable';

  @override
  String get enableSystemTray => 'Enable System Tray';

  @override
  String get enableSystemTrayDescription =>
      'Show icon in the system tray for quick playback control';

  @override
  String get closeToTray => 'Minimize to Tray on Close';

  @override
  String get closeToTrayDescription =>
      'Keep the app running in the background when closing the main window';

  @override
  String get closeWindowActionTitle => 'When closing window';

  @override
  String get closeWindowActionDescription =>
      'Choose what happens when clicking the close button';

  @override
  String get closeWindowActionAsk => 'Always ask';

  @override
  String get closeWindowActionMinimize => 'Minimize to system tray';

  @override
  String get closeWindowActionExit => 'Exit application';

  @override
  String get closeWindowActionRemember =>
      'Remember my choice and don\'t ask again';

  @override
  String get closeWindowActionTrayDisabledTip =>
      '(System tray must be enabled)';

  @override
  String get closeWindowDialogTitle => 'Close Window';

  @override
  String get closeWindowDialogContent =>
      'Please select what should happen when clicking the close button:';

  @override
  String get googleAiStudioApiKey => 'Google AI Studio API Key';

  @override
  String get openRouterApiKey => 'OpenRouter API Key';

  @override
  String get doubaoApiKey => 'Doubao API Key';

  @override
  String get deepseekApiKey => 'DeepSeek API Key';

  @override
  String get unexpectedResponseFormat => 'Unexpected response format.';

  @override
  String get baseUrl => 'Base URL';

  @override
  String get openaiCompatibleEndpoint => 'OpenAI-compatible API endpoint';

  @override
  String onboardingAddedDirectoriesCount(Object count) {
    return 'Added directories ($count):';
  }

  @override
  String get gnomeDisksOpenFailed =>
      'Failed to open Disk Utility automatically. Please open \"Disks\" manually from your application menu.';

  @override
  String get gnomeDisksNotInstalled =>
      'gnome-disks is not installed. Please open your system\'s disk utility to configure.';

  @override
  String get linuxMountGuideTitle => 'Configure Disk Auto-Mount';

  @override
  String get linuxMountGuideDescription =>
      'By default, Linux does not auto-mount external partitions. If you don\'t configure mount-on-boot, the mount path of external partitions may change after each reboot, preventing the player from accessing the music directory. To avoid this, please set the partition containing your music to auto-mount on boot.';

  @override
  String get linuxMountGuideWarning =>
      'Warning: If your music is located on an external or internal drive partition that requires mounting, you MUST configure it to \"auto-mount at system startup\". Otherwise, the music directory may not be found after a restart, or you may be required to enter a password to access it.';

  @override
  String get linuxMountGuideStep1 => '1. Open the system \"Disks\" utility';

  @override
  String get linuxMountGuideStep2 =>
      '2. Select your music partition, click the ⚙️ gear icon (Additional partition options)';

  @override
  String get linuxMountGuideStep3 =>
      '3. Select \"Edit Mount Options\", turn off \"User Session Defaults\" and check \"Mount at system startup\"';

  @override
  String get linuxMountGuideOpenButton => 'Open Disk Manager (Disks)';

  @override
  String get unmute => 'Unmute';

  @override
  String get mute => 'Mute';

  @override
  String get disableSystemTray => 'Disable System Tray';

  @override
  String get restoreWindow => 'Restore Window';

  @override
  String get hideWindow => 'Hide Window';

  @override
  String get onboardingAndroidBatteryTitle => 'Background Playback Protection';

  @override
  String get onboardingAndroidBatteryDescription =>
      'Due to Android\'s strict battery optimization policies, to prevent music playback from being killed in the background, we recommend setting Vynody\'s battery restriction to \"Unrestricted\".';

  @override
  String get onboardingAndroidBatteryStep1 =>
      '1. Tap the \"Go to Settings\" button below.';

  @override
  String get onboardingAndroidBatteryStep2 =>
      '2. Allow ignoring battery optimizations in the system prompt, or navigate to the battery settings.';

  @override
  String get onboardingAndroidBatteryStep3 =>
      '3. If navigated to settings, select \"Unrestricted\" or \"No restriction\".';

  @override
  String get onboardingAndroidBatteryButton => 'Go to Settings';

  @override
  String get onboardingAndroidBatteryStatusOptimized =>
      'Status: Restricted (playback may stop in background)';

  @override
  String get onboardingAndroidBatteryStatusUnrestricted =>
      'Status: Unrestricted (recommended, playback protected)';

  @override
  String get onboardingAndroidMediaTitle => 'Access Your Music Library';

  @override
  String get onboardingAndroidMediaDescription =>
      'Once granted, Vynody can directly read all music from your system media library — no need to pick folders manually. You can still import music from specific folders without granting permission.';

  @override
  String get onboardingAndroidMediaStep1 =>
      '1. Ready to go: Instantly shows all music already on your phone';

  @override
  String get onboardingAndroidMediaStep2 =>
      '2. Auto-discover: Newly downloaded or transferred music appears automatically';

  @override
  String get onboardingAndroidMediaStep3 =>
      '3. Privacy safe: Only reads local audio files and won\'t auto-upload your library (except when using cloud services like AI lyrics)';

  @override
  String get onboardingAndroidMediaButton => 'Grant Music Library Access';

  @override
  String get onboardingAndroidMediaStatusGranted =>
      'Status: Granted (Recommended)';

  @override
  String get onboardingAndroidMediaStatusNotGranted =>
      'Status: Not granted (you can import folders manually later)';

  @override
  String get exitApp => 'Exit';

  @override
  String get openPlaybackOnDirectorySongTap =>
      'Open playback page when tapping a song';

  @override
  String get openPlaybackOnDirectorySongTapDescription =>
      'Automatically open the playback page when tapping a song in directory view.';

  @override
  String get defaultToLyricsModeOnPlaybackOpen =>
      'Default to lyrics mode on playback page';

  @override
  String get defaultToLyricsModeOnPlaybackOpenDescription =>
      'Automatically show lyrics mode when opening the playback page.';

  @override
  String get rewindToStartOnPrevious => 'Rewind to start on previous';

  @override
  String get rewindToStartOnPreviousDescription =>
      'If playback duration exceeds 3 seconds, clicking previous rewinds to the beginning instead of skipping to the previous track';

  @override
  String get tapCoverToEnterLyricsMode => 'Tap cover to enter lyrics mode';

  @override
  String get longPressLyricsPanelToOpenMenu =>
      'Long press lyrics panel to open menu';

  @override
  String get gotIt => 'Got it';

  @override
  String get doubleSpeedPlayingSwipeUpToLock =>
      'Fast forwarding... Swipe up to lock';

  @override
  String get doubleSpeedLockedSwipeDownToUnlock =>
      'Fast forward locked. Long press and swipe down to unlock';

  @override
  String get doubleSpeedUnlocked => 'Fast forward unlocked';

  @override
  String get lyricsImportExportHeader => 'Import & Export';

  @override
  String get exportAction => 'Export';

  @override
  String get importAction => 'Import';

  @override
  String get exportLyricsLabel => 'Export Lyrics Backup';

  @override
  String get exportLyricsDescription =>
      'Export all cached and adjusted lyrics to a JSON file';

  @override
  String get importLyricsLabel => 'Import Lyrics Backup';

  @override
  String get importLyricsDescription =>
      'Import lyrics cache from an exported JSON file';

  @override
  String get importLyrics => 'Import Lyrics';

  @override
  String get importLyricsSuccess => 'Lyrics imported successfully';

  @override
  String get importLyricsFailed => 'Failed to import lyrics';

  @override
  String get emptyLyricsFile => 'Lyrics file is empty';

  @override
  String exportSuccess(int count) {
    return 'Successfully exported $count lyrics.';
  }

  @override
  String exportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String importSuccess(int count) {
    return 'Import complete! Successfully imported $count lyrics.';
  }

  @override
  String importFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get importConflictsTitle => 'Import Conflicts';

  @override
  String importConflictsMessage(int conflictCount) {
    return 'Found $conflictCount conflicting lyrics in the backup (exists locally but different). Please select how to proceed:';
  }

  @override
  String get overwriteAll => 'Overwrite All';

  @override
  String get skipAllConflicts => 'Skip Conflicts';

  @override
  String get decideOneByOne => 'Decide One by One';

  @override
  String conflictResolutionTitle(int current, int total) {
    return 'Resolve Conflict ($current/$total)';
  }

  @override
  String get conflictExistingLabel => 'Existing Lyrics';

  @override
  String get conflictImportedLabel => 'Imported Lyrics';

  @override
  String conflictSourceLabel(String source) {
    return 'Source: $source';
  }

  @override
  String conflictTimeLabel(String time) {
    return 'Time: $time';
  }

  @override
  String get overwriteThis => 'Overwrite';

  @override
  String get skipThis => 'Skip';

  @override
  String get overwriteRemaining => 'Overwrite All Remaining';

  @override
  String get skipRemaining => 'Skip All Remaining';

  @override
  String get invalidBackupFile => 'Invalid backup file';

  @override
  String get exportLogs => 'Export Logs';

  @override
  String get supportOnAfdian => 'Support us on Afdian';

  @override
  String get exportLogsSuccess => 'Logs exported successfully';

  @override
  String get exportLogsFailed => 'Failed to export logs';

  @override
  String get noLogFileFound => 'No log file found';

  @override
  String get uiDisplayScale => 'UI Display Scale';

  @override
  String get uiDisplayScaleDescription =>
      'Globally adjust size of all UI components and text for car displays';

  @override
  String get uiDisplayScaleDialogTitle => 'UI Display Scale / Car Mode';

  @override
  String uiDisplayScaleCurrent(int percent) {
    return 'Current scale: $percent%';
  }

  @override
  String get audioSettings => 'Audio Settings';

  @override
  String get audioSettingsDescription =>
      'Manage audio output, equalizer, fade effects, and loudness normalization.';

  @override
  String get equalizerBandCount => 'Equalizer Band Count';

  @override
  String get equalizerBandCountDescription =>
      'Configure number of bands in equalizer panel. High band modes will automatically enable smooth horizontal scrolling.';

  @override
  String bandsCountOption(int count) {
    return '$count Bands';
  }

  @override
  String get enableFadeEffect => 'Audio Fade Effect';

  @override
  String get enableFadeEffectDescription =>
      'Enable smooth fade transitions during song switching, play, and pause';

  @override
  String get buttonLayoutSettings => 'Button Layout';

  @override
  String get playbackButtonLayoutTitle => 'Playback Page Controls Layout';

  @override
  String get playbackButtonLayoutDescription =>
      'Customize button visibility and order on the playback page';

  @override
  String get topButtonsRowTitle => '7-Button Row Order';

  @override
  String get mainButtonsRowTitle => '5-Button Row Left & Right Buttons';

  @override
  String get mainControlsLeftButton => 'Left Button';

  @override
  String get mainControlsRightButton => 'Right Button';

  @override
  String get lyricsHeaderRightButtonTitle =>
      'Lyrics Title Bar Collapsed Button';

  @override
  String get resetButtonOrder => 'Reset to Default';

  @override
  String get btnMore => 'More Menu';

  @override
  String get btnFavorite => 'Favorite';

  @override
  String get btnPlaylistMode => 'Playback Mode';

  @override
  String get btnShuffle => 'Shuffle';

  @override
  String get btnTagCompletion => 'Tag Completion';

  @override
  String get btnSleepTimer => 'Sleep Timer';

  @override
  String get btnEqualizer => 'Equalizer';

  @override
  String get btnVisualizer => 'Visualizer';

  @override
  String get btnVolume => 'Volume';

  @override
  String get remoteControlAction => 'Remote Control';

  @override
  String get remoteControlRequestTitle => 'Remote Control Request';

  @override
  String remoteControlRequestFrom(String name) {
    return 'Device \"$name\" requests to control playback';
  }

  @override
  String get remotePinPairHint =>
      'Please enter the pairing PIN code on your controlling device:';

  @override
  String get remotePinExpiresIn => 'PIN expires in:';

  @override
  String get allowDirectly => 'Allow Directly';

  @override
  String get enterRemotePinTitle => 'Device Pairing';

  @override
  String enterRemotePinPrompt(String name) {
    return 'Enter the 4-digit PIN displayed on \"$name\":';
  }

  @override
  String get remotePinInvalid => 'Invalid or expired PIN. Please try again.';

  @override
  String remotePinCooldown(int seconds) {
    return 'Incorrect PIN, please retry in ${seconds}s';
  }

  @override
  String remotePinAttemptsRemaining(int count) {
    return '($count attempts remaining)';
  }

  @override
  String get remotePinTooManyAttempts =>
      'Too many failed attempts. Pairing session expired, please reconnect.';

  @override
  String get remoteConnected => 'Connected';

  @override
  String get remoteConnecting => 'Connecting...';

  @override
  String get remoteDisconnect => 'Disconnect';

  @override
  String get remoteConnectFailed => 'Remote connection failed';

  @override
  String controlledByRemoteDevices(String devices) {
    return 'Controlled by remote device(s): $devices';
  }

  @override
  String get trustedDevicesTitle => 'Trusted Remote Devices';

  @override
  String get manageTrustedDevicesTitle => 'Manage Trusted Remote Devices';

  @override
  String get removeTrustedDevice => 'Remove Trust';

  @override
  String get noMusicPlaying => 'No music playing';

  @override
  String get previousSong => 'Previous';

  @override
  String get nextSong => 'Next';

  @override
  String get shufflePlayback => 'Shuffle';

  @override
  String get allowRemoteControlTitle => 'Allow Remote Control';

  @override
  String get allowRemoteControlSubtitle =>
      'Allow other devices on the local network to control music playback after pairing';

  @override
  String get onlyAllowTrustedRemoteControlTitle => 'Only Allow Trusted Devices';

  @override
  String get onlyAllowTrustedRemoteControlSubtitle =>
      'Only allow trusted devices to connect, silently rejecting new device pairing requests';

  @override
  String get onlyTrustedDevicesNoDevicesHint =>
      'No trusted devices yet. Please pair a device first.';

  @override
  String get onlyTrustedRemoteDevicesAllowed =>
      'The host only allows trusted devices to connect';

  @override
  String get remoteControlDisabledOnHost =>
      'Remote control is disabled on the target device';

  @override
  String get trustThisDevice =>
      'Trust this device and allow automatically in the future';

  @override
  String get remoteRequestRejected =>
      'The connection request was rejected by the target device.';

  @override
  String get turkishLanguage => 'Turkish';

  @override
  String get nativeLanguageTr => 'Türkçe';

  @override
  String trustedDevicesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trusted devices',
      one: '1 trusted device',
    );
    return '$_temp0';
  }

  @override
  String get noTrustedDevices => 'No trusted devices';

  @override
  String get noTrustedDevicesHint =>
      'Devices will appear here after selecting \"Trust this device\" when pairing';

  @override
  String pairedAtFormat(String time) {
    return 'Paired at: $time';
  }

  @override
  String transferCancelled(String direction) {
    return '$direction cancelled';
  }

  @override
  String get audioFiles => 'Audio Files';

  @override
  String get remotePairCancelledByClient =>
      'The pairing request was cancelled by the remote device.';

  @override
  String get proFeatureAiLyricsTitle => 'AI Word-by-Word Lyrics & Translation';

  @override
  String get proFeatureAiLyricsDesc =>
      'AI word-by-word karaoke lyrics generation, timeline alignment, and translation';

  @override
  String get proFeatureTagCompletionTitle => 'Song Metadata Auto-Completion';

  @override
  String get proFeatureTagCompletionDesc =>
      'Auto-complete tags and album metadata via MusicBrainz';

  @override
  String get proFeatureEqualizerTitle =>
      'Multi-Band Equalizer & Speed Control (EQ)';

  @override
  String get proFeatureEqualizerDesc =>
      'Professional multi-band frequency tuning, 0.5x–5.0x playback speed, preamp gain, and custom sound styles';

  @override
  String get proFeatureCustomThemeColorTitle =>
      'Full-Spectrum Themes & Custom Colors';

  @override
  String get proFeatureCustomThemeColorDesc =>
      'Unlock the free color picker palette and exclusive premium preset theme colors';

  @override
  String get proFeatureFftVisualizerTitle => 'Real-time FFT Audio Spectrum';

  @override
  String get proFeatureFftVisualizerDesc =>
      'Immersive audio visualization with 6 spectrum styles (Classic Bars, Smooth Wave, Floating Caps, Radial Halo, Neon Matrix, Mirrored Wave) & full-screen ambient mode';

  @override
  String get proFeatureWaveformBarTitle => 'Dynamic Waveform Progress Bar';

  @override
  String get proFeatureWaveformBarDesc =>
      'Real-time audio waveform extraction with high-frame-rate interactive seeking';

  @override
  String get proFeatureLanSharingTitle => 'Cross-Device Playlist & Lyrics Sync';

  @override
  String get proFeatureLanSharingDesc =>
      'Fast local network sync for playlists, lyrics, and music files across devices';

  @override
  String get proFeatureRemoteControlTitle => 'Multi-Device Remote Control';

  @override
  String get proFeatureRemoteControlDesc =>
      'Seamless multi-device connection and wireless playback control';

  @override
  String get proFeatureTranscoderTitle => 'Batch Audio Transcoder';

  @override
  String get proFeatureTranscoderDesc =>
      'Fast lossless format conversion and batch export for portable devices';

  @override
  String get proFeatureCloudLibraryTitle => 'Cloud Media Library';

  @override
  String get proFeatureCloudLibraryDesc =>
      'Stream and browse remote media servers via WebDAV, Navidrome, Jellyfin, and SMB';

  @override
  String get proFeatureDynamicMeshBackgroundTitle => 'Dynamic Mesh Background';

  @override
  String get proFeatureDynamicMeshBackgroundDesc =>
      'Fluid animated gradient mesh generated from artwork colors with customizable speed';

  @override
  String get proFeatureCustomImageBackgroundTitle =>
      'Custom Playback Wallpaper';

  @override
  String get proFeatureCustomImageBackgroundDesc =>
      'Import your favorite local photos and wallpapers for an immersive playback background';

  @override
  String get proFeatureBlendedArtworkBackgroundTitle =>
      'Immersive Blended Artwork';

  @override
  String get proFeatureBlendedArtworkBackgroundDesc =>
      'Edge-to-edge artwork with soft-focus feathering and dual-tone ambient gradients for wide displays';

  @override
  String get proFeatureWasapiExclusiveTitle =>
      'WASAPI Exclusive Mode & Bit-Perfect';

  @override
  String get proFeatureWasapiExclusiveDesc =>
      'Bypass Windows system audio mixer for bit-perfect, pure audiophile hardware output';

  @override
  String get proCommunityUnlocked =>
      'Community edition: all Pro features permanently unlocked';

  @override
  String proTrialActive(int days) {
    return 'Free trial active ($days days remaining)';
  }

  @override
  String get proTrialExpired =>
      'Free trial has expired. Upgrade to unlock Pro features';

  @override
  String get proPermanentlyActivated =>
      'All Pro features permanently activated';

  @override
  String proStatusTrialTitle(int days) {
    return 'Status: $days-day Free Trial Active';
  }

  @override
  String get proStatusTrialExpiredTitle =>
      'Status: Trial Expired (Limited Features)';

  @override
  String get proStatusActivatedTitle => 'Status: Vynody Pro Activated';

  @override
  String proSettingsTrialRemaining(int days) {
    return '$days days trial remaining';
  }

  @override
  String get proSettingsUpgradePrompt =>
      'Upgrade to unlock AI synced lyrics, cross-device sync, FFT visualizer, and Pro features';

  @override
  String get proSettingsLifetimeNotice =>
      'Enjoy all Pro features and future updates';

  @override
  String proSettingsCardTrialSubtitle(int days) {
    return '$days days left · Enjoy AI synced lyrics, cross-device sync & more';
  }

  @override
  String get proSettingsCardExpiredSubtitle =>
      'Upgrade to unlock AI synced lyrics, cross-device sync, FFT visualizer, and Pro features';

  @override
  String get proSettingsCardActivatedSubtitle =>
      'Full access to AI synced lyrics, cross-device sync & all features unlocked';

  @override
  String get proSettingsUpgrade => 'Upgrade';

  @override
  String get proSettingsView => 'View';

  @override
  String get connectingToStore => 'Connecting to store...';

  @override
  String get buyFullVersionWindowsTrial =>
      'Buy Full Version in Microsoft Store';

  @override
  String get buyFullVersionWindows => 'Buy Full Version in Microsoft Store';

  @override
  String unlockProLifetimeWithPrice(String price) {
    return '$price Lifetime Unlock Pro';
  }

  @override
  String get buyProTrialEarly => 'Buy Lifetime Pro License';

  @override
  String get upgradeToProNow => 'Upgrade to Pro Now';

  @override
  String get iUnderstand => 'Got it';

  @override
  String get restorePurchases => 'Restore Purchases';

  @override
  String get redeemCode => 'Redeem Code';

  @override
  String get restoringPurchases => 'Restoring purchases...';

  @override
  String get sharingProDescription =>
      'LAN interconnect is an exclusive Vynody Pro feature. Unlock to enjoy lightning-fast song transfer, library sync, and wireless remote control on your local network.';

  @override
  String get sharingHighlightSpeedTitle => 'Fast LAN Transfer';

  @override
  String get sharingHighlightSpeedDesc =>
      'Peer-to-peer lossless audio and playlist transfer over Wi-Fi without data usage or compression.';

  @override
  String get sharingHighlightSyncTitle => 'Library & Lyrics Sync';

  @override
  String get sharingHighlightSyncDesc =>
      'One-click push of downloaded lyrics and songs across devices to keep your libraries synchronized.';

  @override
  String get sharingHighlightRemoteTitle => 'Wireless Remote Control';

  @override
  String get sharingHighlightRemoteDesc =>
      'Seamless connection across phones, tablets, and PCs for remote playback, track switching, and volume control.';

  @override
  String get sharingHighlightSecurityTitle => 'End-to-End TLS Encryption';

  @override
  String get sharingHighlightSecurityDesc =>
      'Full-chain TLS certificate encryption and device trust pairing to ensure private and secure transfers.';

  @override
  String get upgradeToProToUnlock => 'Upgrade to Vynody Pro';

  @override
  String get proOneTimePurchaseNotice =>
      'One-time purchase, permanently unlock all Pro features on this platform';

  @override
  String get proOneTimePurchaseNoticeApple =>
      'One-time purchase, permanently unlock all Pro features on Apple platforms (iPhone / iPad / Mac)';

  @override
  String get proUniversalPurchaseNoticeApple =>
      'One purchase unlocks on iPhone, iPad, and Mac';

  @override
  String get iapPurchaseSuccess =>
      'Vynody Pro purchased successfully! Thank you for your support!';

  @override
  String get iapRestoreSuccess => 'Successfully restored Vynody Pro purchases!';

  @override
  String iapPurchaseCancelledOrFailed(String message) {
    return 'Purchase not completed or cancelled: $message';
  }

  @override
  String get tabLanSharing => 'LAN & Remote';

  @override
  String get tabCloudServers => 'Cloud Servers';

  @override
  String get addRemoteServer => 'Add Media Server';

  @override
  String get editRemoteServer => 'Edit Media Server';

  @override
  String get serverName => 'Server Name';

  @override
  String get serverNameAlreadyExists =>
      'Server name already exists. Please choose another name.';

  @override
  String get serverType => 'Server Type';

  @override
  String get serverUrl => 'Server URL';

  @override
  String get serverUsername => 'Username';

  @override
  String get serverPassword => 'Password / Token';

  @override
  String get customPath => 'Custom Path (Optional)';

  @override
  String get maxBitRate => 'Max Transcode Bitrate (kbps)';

  @override
  String get ignoreSsl => 'Ignore SSL Certificate Errors';

  @override
  String get connectionSuccess => 'Connected successfully';

  @override
  String get connectionFailed => 'Connection failed';

  @override
  String get noRemoteServers => 'No remote servers added';

  @override
  String get noRemoteServersDesc =>
      'Add Navidrome (Subsonic), WebDAV or SMB servers to stream your self-hosted music library';

  @override
  String get browseServer => 'Browse';

  @override
  String get manageServer => 'Manage';

  @override
  String get deleteServerConfirm =>
      'Are you sure you want to remove this media server?';

  @override
  String get remoteSongCannotEditTags =>
      'Remote songs cannot have tags modified';

  @override
  String get addToServerPlaylist => 'Add to Server Playlist';

  @override
  String get addToLocalPlaylist => 'Add to Local Playlist';

  @override
  String get serverPlaylists => 'Server Playlists';

  @override
  String get localPlaylists => 'Local Playlists';

  @override
  String get createNewServerPlaylist => 'Create Server Playlist';

  @override
  String get downloadSong => 'Download Song';

  @override
  String get downloadAlbum => 'Download Album';

  @override
  String get downloadArtist => 'Download Artist Tracks';

  @override
  String downloadStarted(Object title) {
    return 'Downloading: $title';
  }

  @override
  String downloadCompleted(Object title) {
    return 'Saved to local library: $title';
  }

  @override
  String downloadFailed(Object error) {
    return 'Download failed: $error';
  }

  @override
  String get alreadyDownloaded => 'Already exists in local library';

  @override
  String get starItem => 'Star / Favorite';

  @override
  String get unstarItem => 'Unstar / Remove Favorite';

  @override
  String get starredSuccess => 'Added to favorites on server';

  @override
  String get unstarredSuccess => 'Removed from favorites on server';

  @override
  String batchDownloadStarted(Object count) {
    return 'Downloading $count tracks in background...';
  }

  @override
  String batchDownloadCompleted(Object count) {
    return 'Downloaded $count tracks to local library';
  }

  @override
  String get viewAlbum => 'View Album';

  @override
  String get viewArtist => 'View Artist';

  @override
  String get downloadManager => 'Download Manager';

  @override
  String get downloadingTab => 'Downloading';

  @override
  String get completedTab => 'Completed';

  @override
  String get pauseAll => 'Pause All';

  @override
  String get resumeAll => 'Resume All';

  @override
  String get cancelAll => 'Cancel All';

  @override
  String get clearCompleted => 'Clear History';

  @override
  String get noActiveDownloads => 'No active downloads';

  @override
  String get noCompletedDownloads => 'No completed downloads';

  @override
  String get viewDownloadProgress => 'View';

  @override
  String get addedToDownloadQueue => 'Added to download queue';

  @override
  String batchAddedToDownloadQueue(Object count) {
    return 'Added $count tracks to download queue';
  }

  @override
  String get downloadFolder => 'Download Location';

  @override
  String get downloadAllAudio => 'Download All Audio in Folder';

  @override
  String get starredSongs => 'Favorite Songs';

  @override
  String get starredSongsDesc => 'Navidrome server starred tracks';

  @override
  String get starredArtists => 'Starred Artists';

  @override
  String get starredAlbums => 'Starred Albums';

  @override
  String get shuffleAlbumOrder => 'Shuffle Album Order';

  @override
  String get threeDView => '3D View';

  @override
  String receiveFailed(Object fileName) {
    return 'Failed to receive \"$fileName\"';
  }

  @override
  String get quickPresets => 'Quick Presets';

  @override
  String get presetStandard => '100% Standard';

  @override
  String get presetModerate => '125% Moderate';

  @override
  String get presetCarRecommended => '135% In-Car Recommended';

  @override
  String get presetLarge => '150% Large';

  @override
  String get safFallbackScanningNotice =>
      '(Media permission not granted, SAF fallback scanner enabled, scanning might be slower)';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(Object minutes) {
    return '${minutes}m ago';
  }

  @override
  String todayTime(Object time) {
    return 'Today $time';
  }

  @override
  String yesterdayTime(Object time) {
    return 'Yesterday $time';
  }

  @override
  String get playlists => 'Playlists';

  @override
  String get songs => 'Songs';

  @override
  String createdPlaylistSuccess(String name) {
    return 'Created playlist: $name';
  }

  @override
  String get loadingAlbumTracks => 'Loading album tracks...';

  @override
  String get loadingArtistTracks => 'Loading artist tracks...';

  @override
  String get downloadPrepLoadingTracks => 'Loading tracks';

  @override
  String get downloadPrepQueueingTracks => 'Adding to download queue';

  @override
  String trackLoadLoadedKnown(int loaded, int total) {
    return '$loaded of $total loaded';
  }

  @override
  String trackLoadLoadedUnknown(int loaded) {
    return '$loaded loaded';
  }

  @override
  String trackLoadQueuedKnown(int loaded, int total) {
    return '$loaded of $total queued';
  }

  @override
  String trackLoadQueuedUnknown(int loaded) {
    return '$loaded queued';
  }

  @override
  String get loadingFolderAudio => 'Loading folder audio...';

  @override
  String get noAudioFilesInFolder => 'No audio files in this folder';

  @override
  String failedToLoadFolder(String error) {
    return 'Failed to load folder: $error';
  }

  @override
  String get starFailed => 'Star failed';

  @override
  String playAlbumFailed(String error) {
    return 'Failed to play album: $error';
  }

  @override
  String get sortAllAZ => 'All (A-Z)';

  @override
  String get sortRecentlyPlayed => 'Recently Played';

  @override
  String get sortMostPlayed => 'Most Played';

  @override
  String get sortStarred => 'Starred';

  @override
  String get sortRandom => 'Random';

  @override
  String get filterAlbums => 'Filter albums...';

  @override
  String get filterSongs => 'Filter songs...';

  @override
  String get noSongsOnServer => 'No songs found on server';

  @override
  String get noMatchingSongs => 'No matching songs';

  @override
  String get searchInGenre => 'Search albums or songs in this genre';

  @override
  String get noMatchingInGenre => 'No matching albums or songs';

  @override
  String get searchInArtist => 'Search albums or songs by this artist';

  @override
  String get noMatchingInArtist => 'No matching albums or songs';

  @override
  String get searchInYear => 'Search albums or songs in this year';

  @override
  String get noMatchingInYear => 'No matching albums or songs';

  @override
  String errorLoadingSongs(String error) {
    return 'Error loading songs: $error';
  }

  @override
  String get starredSongsOnly => 'Starred';

  @override
  String get loadMore => 'Load more';

  @override
  String get filterArtists => 'Filter artists...';

  @override
  String get searchPlaylists => 'Search playlists...';

  @override
  String get searchRemoteHint => 'Search songs, albums, artists...';

  @override
  String get searchLibraryHint => 'Search songs, albums, artists, playlists...';

  @override
  String errorLoadingAlbums(String error) {
    return 'Error loading albums: $error';
  }

  @override
  String get noAlbumsOnServer => 'No albums found on server';

  @override
  String get noMatchingAlbums => 'No matching albums';

  @override
  String get playAlbum => 'Play Album';

  @override
  String get shuffleAlbum => 'Shuffle Album';

  @override
  String errorLoadingArtists(String error) {
    return 'Error loading artists: $error';
  }

  @override
  String get noArtistsFound => 'No artists found';

  @override
  String get noMatchingArtists => 'No matching artists';

  @override
  String get noArtistSelected => 'No artist selected';

  @override
  String errorLoadingPlaylists(String error) {
    return 'Error loading playlists: $error';
  }

  @override
  String get noPlaylistsFound => 'No playlists found';

  @override
  String get noMatchingPlaylists => 'No matching playlists';

  @override
  String get noPlaylistSelected => 'No playlist selected';

  @override
  String get typeToSearch => 'Type something to search';

  @override
  String get albumNotFound => 'Album details not found';

  @override
  String playingTracksCount(int count) {
    return 'Playing $count tracks';
  }

  @override
  String get artistNotFound => 'Artist details not found on server';

  @override
  String get noTracksForArtist => 'No tracks found for this artist';

  @override
  String get noAlbumsForArtist => 'No albums found for this artist';

  @override
  String get playlistNotFound => 'Playlist details not found on server';

  @override
  String removedFromPlaylistSuccess(String title) {
    return 'Removed \"$title\" from playlist';
  }

  @override
  String get removeTrackFailed => 'Failed to remove track';

  @override
  String get playlistDeleted => 'Playlist deleted';

  @override
  String get deletePlaylistFailed => 'Failed to delete playlist';

  @override
  String byAuthor(String author) {
    return 'by $author';
  }

  @override
  String get downloadAllTracks => 'Download All';

  @override
  String get downloadFailedGeneric => 'Download failed';

  @override
  String downloadPaused(String progress) {
    return 'Paused ($progress%)';
  }

  @override
  String get waitingInQueue => 'Waiting in queue...';

  @override
  String get downloadCancelled => 'Cancelled';

  @override
  String get remoteServerDownloadsDisabled =>
      'Downloads are disabled on this server';

  @override
  String get remoteDownloadNotAudioResponse =>
      'The server returned an error page instead of audio. Check your reverse proxy settings';

  @override
  String get remoteDownloadUnauthorized =>
      'The server refused the download: authentication failed or downloading is not allowed';

  @override
  String get remoteDownloadTrackMissing =>
      'This track is no longer available on the server. It may have been deleted or is not accessible';

  @override
  String fileNotFoundAtPath(String path) {
    return 'File not found at $path';
  }

  @override
  String addedTracksToPlaylistSuccess(int count, String name) {
    return 'Added $count track(s) to \"$name\"';
  }

  @override
  String get addToPlaylistFailed => 'Failed to add to playlist';

  @override
  String errorAddingToPlaylist(String error) {
    return 'Error adding to playlist: $error';
  }

  @override
  String createdPlaylistWithTracksSuccess(String name, int count) {
    return 'Created playlist \"$name\" with $count track(s)';
  }

  @override
  String get createServerPlaylistFailed => 'Failed to create server playlist';

  @override
  String errorCreatingPlaylist(String error) {
    return 'Error creating playlist: $error';
  }

  @override
  String get noServerPlaylistsFound => 'No server playlists found';

  @override
  String get download => 'Download';

  @override
  String get resume => 'Resume';

  @override
  String get remove => 'Remove';

  @override
  String get refresh => 'Refresh';

  @override
  String get copyFilePath => 'Copy File Path';

  @override
  String get openFolder => 'Open Folder';

  @override
  String get copyFolderName => 'Copy Folder Name';

  @override
  String get copyFolderPath => 'Copy Folder Path';

  @override
  String errorWithMessage(String error) {
    return 'Error: $error';
  }

  @override
  String get importPlaylist => 'Import Playlist';

  @override
  String get exportPlaylist => 'Export Playlist';

  @override
  String get exportPlaylistAsM3u => 'Export as M3U';

  @override
  String importPlaylistSuccess(String name, int count) {
    return 'Successfully imported playlist \"$name\" ($count songs)';
  }

  @override
  String get exportPlaylistSuccess => 'Playlist exported successfully';

  @override
  String importPlaylistFailed(String error) {
    return 'Failed to import playlist: $error';
  }

  @override
  String exportPlaylistFailed(String error) {
    return 'Failed to export playlist: $error';
  }

  @override
  String get noSongsInPlaylist => 'No songs in playlist';

  @override
  String get sendPlaylistsToDeviceAction => 'Send Playlists to Device';

  @override
  String get selectPlaylistsToSend => 'Select Playlists to Send';

  @override
  String sendPlaylistsSuccess(int count) {
    return 'Successfully sent $count playlist(s)';
  }

  @override
  String receivePlaylistsSuccess(int count) {
    return 'Successfully received $count playlist(s)';
  }

  @override
  String sendPlaylistsFailed(String error) {
    return 'Failed to send playlists: $error';
  }

  @override
  String syncingPlaylistsToDevice(String device) {
    return 'Sending playlists to \"$device\"...';
  }

  @override
  String get incomingPlaylistImportTitle => 'Playlist Share Request';

  @override
  String incomingPlaylistImportFrom(
    String senderName,
    int count,
    int songsCount,
  ) {
    return 'Device \"$senderName\" wants to send you $count playlists ($songsCount songs).';
  }

  @override
  String get noPlaylistsAvailable => 'No playlists available';

  @override
  String get playlistRequestRejected => 'Playlist request was rejected by peer';

  @override
  String get windowsAudioOutputTitle => 'Audio Output Mode (Windows)';

  @override
  String get windowsAudioOutputDescription =>
      'Select Shared mode or WASAPI Exclusive mode (Exclusive mode bypasses Windows Audio Engine for Bit-Perfect high fidelity output).';

  @override
  String get audioOutputModeShared => 'Standard Shared Mode';

  @override
  String get audioOutputModeExclusive => 'WASAPI Exclusive Mode (Bit-Perfect)';

  @override
  String get audioOutputDeviceTitle => 'Audio Output Device';

  @override
  String get audioOutputDeviceDefault => 'System Default Audio Device';

  @override
  String get wasapiBitPerfectTitle => 'Auto Match Sample Rate (Bit-Perfect)';

  @override
  String get wasapiBitPerfectDescription =>
      'Automatically configure DAC hardware sample rate to match audio tracks without resampling.';

  @override
  String get wasapiReleaseOnPauseTitle => 'Release Device on Pause';

  @override
  String get wasapiReleaseOnPauseDescription =>
      'Temporarily release the audio endpoint on pause so other applications can play audio.';

  @override
  String get activeHardwareFormatTitle => 'Active Hardware Format';

  @override
  String get activeHardwareFormatDescription =>
      'DAC active sample rate and bit depth';

  @override
  String get activeHardwareBitPerfectBadge => 'Bit-Perfect Direct';

  @override
  String get exclusiveModeTitle => 'Exclusive Mode';

  @override
  String get exclusiveModeTooltip =>
      'WASAPI Exclusive Mode is active (audio device is exclusively held)';

  @override
  String get toggleWasapiExclusive => 'Toggle WASAPI Exclusive Mode';

  @override
  String get toggleWasapiExclusiveDescription =>
      'Quickly toggle between WASAPI Exclusive and Shared audio output (Windows)';

  @override
  String get wasapiExclusiveShortcutTitle => 'Quick Toggle Shortcut';

  @override
  String get wasapiExclusiveShortcutDescription =>
      'Use shortcut to quickly toggle between Exclusive and Shared mode';

  @override
  String get wasapiExclusiveEnabledNotice => 'WASAPI Exclusive Mode enabled';

  @override
  String get audioSharedModeEnabledNotice => 'Switched to Shared Audio Mode';

  @override
  String get editShortcutTitle => 'Edit Shortcut';

  @override
  String get nonRecommendedModelWarningTitle => 'Non-Recommended Model Notice';

  @override
  String nonRecommendedModelWarningMessage(
    String currentModel,
    String recommendedModel,
  ) {
    return 'The current lyrics generation model is \"$currentModel\", which is not recommended (recommended: \"$recommendedModel\"). Non-recommended models may produce inaccurate lyrics or misaligned timestamps. Would you like to switch to the recommended model?';
  }

  @override
  String get switchAndGenerate => 'Switch to Recommended';

  @override
  String get continueGeneration => 'Continue';

  @override
  String get abortGeneration => 'Abort';

  @override
  String get doNotShowAgain => 'Don\'t show again';

  @override
  String get proxySettingsTitle => 'Network Proxy';

  @override
  String get proxySettingsDescription =>
      'Configure proxy server for network requests, artworks, and audio streaming';

  @override
  String get proxyMode => 'Proxy Mode';

  @override
  String get proxyModeSystem => 'Follow System';

  @override
  String get proxyModeSystemDesc =>
      'Automatically detect operating system proxy settings';

  @override
  String get proxyModeDirect => 'Direct (No Proxy)';

  @override
  String get proxyModeDirectDesc =>
      'Connect directly without routing through any proxy';

  @override
  String get proxyModeCustom => 'Custom Proxy';

  @override
  String get proxyModeCustomDesc =>
      'Manually specify HTTP proxy server address and port';

  @override
  String get proxyHost => 'Proxy Host';

  @override
  String get proxyHostHint => 'e.g. 127.0.0.1 or proxy.example.com';

  @override
  String get proxyPort => 'Proxy Port';

  @override
  String get proxyPortHint => 'e.g. 7890';

  @override
  String get proxyBypass => 'Bypass Proxy For';

  @override
  String get proxyBypassHint =>
      'Separated by comma or semicolon, e.g. localhost, 127.0.0.1, <local>';

  @override
  String get proxyTestConnection => 'Test Connection';

  @override
  String get proxyTestSuccess => 'Proxy connection test succeeded';

  @override
  String get proxyTestFailed => 'Proxy connection test failed';

  @override
  String get proxyHostPortInvalid => 'Please enter a valid proxy host and port';

  @override
  String get sortPlaylists => 'Sort Playlists';

  @override
  String get sortServerOrder => 'Server order';

  @override
  String get sortRecentlyUpdated => 'Recently Updated';

  @override
  String get sortRecentlyCreated => 'Recently Created';

  @override
  String get sortCustom => 'Custom Order';

  @override
  String get addToMediaLibrary => 'Add to Media Library';

  @override
  String get removeFromMediaLibrary => 'Remove from Media Library';

  @override
  String get addedToMediaLibrary =>
      'Added to media library, scanning in background...';

  @override
  String get removedFromMediaLibrary => 'Removed from media library';

  @override
  String get indexingRemoteFolders => 'Indexing remote folders...';

  @override
  String get remoteMediaFolders => 'Remote Network Folders';

  @override
  String get remoteFolderAlreadyIndexed =>
      'Folder is already indexed in media library';

  @override
  String get remoteLibraryDisconnectConfirm =>
      'Disconnect from this library? You\'ll need to reconnect to open it again. Playback is not affected.';

  @override
  String get remoteLibrary => 'Remote Library';

  @override
  String get remoteLibraryOverview => 'Overview';

  @override
  String get remoteLibraryBadge => 'Cloud';

  @override
  String get remoteLibraryTooltip => 'From remote media library';

  @override
  String get remoteSourceTitle => 'Remote Media Source';

  @override
  String get remoteServer => 'Server';

  @override
  String get remoteChannel => 'Channel Type';

  @override
  String get remoteFolder => 'Remote Folder';

  @override
  String get remoteFilePath => 'Remote Path';

  @override
  String get copyPath => 'Copy Path';

  @override
  String get pathCopied => 'Path copied to clipboard';

  @override
  String get viewInRemoteFolder => 'View in Remote Folder';

  @override
  String get remoteServerNotFound => 'Associated remote server not found';

  @override
  String get visualizerCapDropSpeed => 'Cap Fall Speed';

  @override
  String get desktopLyrics => 'Desktop Lyrics';

  @override
  String get enableDesktopLyrics => 'Enable Desktop Lyrics';

  @override
  String get enableDesktopLyricsDescription =>
      'Display floating translucent lyrics always on top on desktop';

  @override
  String get desktopLyricsWaylandPinHint =>
      'Due to Wayland restrictions, the app cannot automatically keep the window on top. Press Alt+Space to open the window menu, or use the context menu or system settings to enable Always on Top.';

  @override
  String get lockDesktopLyrics => 'Lock Lyrics Position';

  @override
  String get lockDesktopLyricsDescription =>
      'Lock window position and disable dragging; hover to show controls and unlock';

  @override
  String get desktopLyricsShowTranslation =>
      'Show Translation / Dual-Line Lyrics';

  @override
  String get desktopLyricsShowTranslationDescription =>
      'If current song has translation, display both lines simultaneously in desktop lyrics';

  @override
  String get desktopLyricsShowBackground => 'Persistent Dark Background';

  @override
  String get desktopLyricsShowBackgroundDescription =>
      'Show a translucent pill background under desktop lyrics to improve readability on bright wallpapers';

  @override
  String desktopLyricsFontSize(int size) {
    return 'Lyrics Font Size ($size px)';
  }

  @override
  String get noTranslationAiPrompt =>
      'Current song has no translation. Generate translation using AI?';

  @override
  String get noKaraokeAiPrompt =>
      'Current song has no word-by-word lyrics. Convert to word-by-word/karaoke lyrics using AI?';

  @override
  String get wordByWordLyricsEnabled => 'Word-by-word lyrics enabled';

  @override
  String get wordByWordLyricsDisabled => 'Word-by-word lyrics disabled';

  @override
  String get ignoreSslDescription => 'For self-signed or internal SSL certs';

  @override
  String get copyCoverFailed => 'Failed to copy cover';

  @override
  String get folderIsEmpty => 'Folder is empty';

  @override
  String get openDesktopLyrics => 'Open Desktop Lyrics';

  @override
  String get closeDesktopLyrics => 'Close Desktop Lyrics';

  @override
  String get unlockDesktopLyrics => 'Unlock Desktop Lyrics (Enable Dragging)';

  @override
  String get lockDesktopLyricsTray => 'Lock Desktop Lyrics (Fixed Position)';

  @override
  String get msStoreLaunchFailed =>
      'Failed to launch Microsoft Store. Please search and purchase in the store.';

  @override
  String get storeConnectFailed =>
      'Unable to connect to app store for product details. Please check network and retry.';

  @override
  String get msStoreSyncSuccess =>
      'Synchronized Microsoft Store purchase and license status';

  @override
  String get allProFeaturesUnlocked =>
      'No redemption needed for current version. All Pro features are fully unlocked.';

  @override
  String get cannotConnectToMediaServer =>
      'Cannot connect to media library server. Please check if the service is running.';

  @override
  String get playQueue => 'Play Queue';

  @override
  String get clearPlaybackQueue => 'Clear Play Queue';

  @override
  String get confirmClearPlaybackQueue =>
      'Are you sure you want to clear all upcoming songs in the queue?';

  @override
  String get exitMultiSelect => 'Exit Multi-select';

  @override
  String selectedItemsCount(Object count) {
    return '$count selected';
  }

  @override
  String removeFromQueueWithCount(Object count) {
    return 'Remove from queue ($count songs)';
  }

  @override
  String get cancelSelection => 'Deselect';

  @override
  String get multiSelect => 'Multi-select';

  @override
  String get create => 'Create';

  @override
  String get moreOptions => 'More Options';

  @override
  String get detachToStandaloneWindow => 'Detach to Standalone Window';

  @override
  String get closeDrawer => 'Close Drawer';

  @override
  String get queueEmptyDragHint =>
      'Drag songs here from library, folders, or playlists';

  @override
  String get appendToQueueEnd => 'Append to End of Queue';

  @override
  String addedSongsToQueueEnd(Object count) {
    return 'Appended $count songs to end of queue';
  }

  @override
  String playlistSongsCleared(Object name) {
    return 'Cleared \"$name\"';
  }

  @override
  String playlistDeletedWithName(Object name) {
    return 'Deleted playlist \"$name\"';
  }

  @override
  String get clearSongs => 'Clear Songs';

  @override
  String get playlistEmptyDragHint =>
      'Drag songs from library\nor drag local audio files here directly';

  @override
  String get standaloneQueueWindowTitle => 'Play Queue & Playlists - Vynody';

  @override
  String get standaloneQueueManagerTitle => 'Play Queue - Vynody';

  @override
  String get dockBackToMainWindow => 'Dock Back to Main Window';

  @override
  String get unpin => 'Unpin';

  @override
  String get playNow => 'Play Now';

  @override
  String get standalonePlaylistDragHint =>
      'Drag local audio files here directly to add';

  @override
  String get standaloneQueueDragHint =>
      'Drag songs here from library, folders, or external files';

  @override
  String get closeStandaloneQueue => 'Close Standalone Queue';

  @override
  String get collapsePlayQueue => 'Collapse Play Queue';

  @override
  String get expandPlayQueue => 'Expand Play Queue';

  @override
  String get enableLyricsTranslation => 'Turn on Lyrics Translation';

  @override
  String get disableLyricsTranslation => 'Turn off Lyrics Translation';

  @override
  String get generateLyricsTranslation => 'Generate Lyrics Translation';

  @override
  String get enableWordByWordLyrics => 'Turn on Word-by-Word Lyrics';

  @override
  String get disableWordByWordLyrics => 'Turn off Word-by-Word Lyrics';

  @override
  String get generateWordByWordLyrics => 'Generate Word-by-Word Lyrics';

  @override
  String get lyricsTranslationEnabled => 'Lyrics translation enabled';

  @override
  String get lyricsTranslationDisabled => 'Lyrics translation disabled';

  @override
  String get enableDescending => 'Enable descending order';

  @override
  String get currentlyDescending => 'Currently sorted in descending order';

  @override
  String get currentlyAscending => 'Currently sorted in ascending order';

  @override
  String get librarySourceFilterTitle => 'Library Source Filter';

  @override
  String get librarySourceAll => 'All Music';

  @override
  String get librarySourceAllDescription =>
      'Includes local and all indexed remote music';

  @override
  String get librarySourceLocalOnly => 'Local Device Only';

  @override
  String get librarySourceLocalOnlyDescription =>
      'Only shows music stored on this device';

  @override
  String get librarySourceIndexedRemote => 'Indexed Remote Servers';

  @override
  String get visualizerStyle => 'Spectrum Style';

  @override
  String get visualizerStyleBars => 'Classic Bars';

  @override
  String get visualizerStyleSmoothWave => 'Smooth Wave';

  @override
  String get visualizerStyleFloatingBars => 'Floating Caps';

  @override
  String get visualizerStyleRadial => 'Radial Halo';

  @override
  String get visualizerStyleMatrix => 'Neon Matrix';

  @override
  String get visualizerStyleMirroredWave => 'Mirrored Wave';

  @override
  String get replaceButton => 'Replace Button';

  @override
  String selectedArtistsWithTotalSongs(Object artistCount, Object songCount) {
    return 'Selected $artistCount artists ($songCount songs)';
  }

  @override
  String get jellyfinAlbum => 'Jellyfin Album';

  @override
  String get navidromeAlbum => 'Navidrome Album';

  @override
  String get jellyfinArtist => 'Jellyfin Artist';

  @override
  String get navidromeArtist => 'Navidrome Artist';

  @override
  String get jellyfinPlaylist => 'Jellyfin Playlist';

  @override
  String get navidromePlaylist => 'Navidrome Playlist';

  @override
  String get unknownPlaylist => 'Unknown Playlist';

  @override
  String get loadingServerPlaylists => 'Loading server playlists...';

  @override
  String get jellyfinMediaDeletionPermissionHint =>
      ' (Please check if Jellyfin user has \"Allow media deletion\" permission)';

  @override
  String get trialResetDialogTitle => 'Trial Period Reset';

  @override
  String trialResetDialogSubtitle(Object days) {
    return 'Full $days-day Pro trial restored';
  }

  @override
  String trialResetDialogMessage(Object days) {
    return 'Due to known issues in previous versions affecting user experience, we have reset your full $days-day Pro trial. All premium features are now active. Thank you for your support and patience!';
  }

  @override
  String get trialResetDialogButton => 'Get Started';

  @override
  String get eqClippingWarning =>
      'Volume is too high. Reduce preamp gain to avoid clipping.';

  @override
  String get eqAutoPreamp => 'Auto Preamp';

  @override
  String get eqAutoPreampTooltip =>
      'Automatically reduce preamp gain to prevent clipping';

  @override
  String get lyricsTimelineTitle => 'Lyrics Timeline';

  @override
  String lyricsTimelineSubtitle(int count) {
    return 'Keeps up to $count latest modification snapshots for quick rollback';
  }

  @override
  String get lyricsTimelineMaxHistoryLabel => 'Lyrics Timeline History Limit';

  @override
  String get lyricsTimelineMaxHistoryDescription =>
      'Maximum number of historical modification versions kept per song (up to 50)';

  @override
  String lyricsTimelineMaxHistoryCountOption(int count) {
    return '$count records';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionDefault(int count) {
    return '$count records (Default)';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionMax(int count) {
    return '$count records (Max)';
  }

  @override
  String get restoreThisVersion => 'Restore this version';

  @override
  String get noTimelineHistory => 'No modification history';

  @override
  String get noTimelineHistoryHint =>
      'Snapshots will be automatically recorded here when you edit, adjust timeline, or import lyrics';

  @override
  String get currentVersion => 'Current';

  @override
  String get timelineActionManualEdit => 'Manual Edit';

  @override
  String get timelineActionTimelineAdjust => 'Timeline Adjusted';

  @override
  String get timelineActionOnlineMatch => 'Online Match';

  @override
  String get timelineActionImportFile => 'File Imported';

  @override
  String get timelineActionAiGenerate => 'AI Generated';

  @override
  String get timelineActionInitial => 'Initial';

  @override
  String get timelineActionRestore => 'Rollback';

  @override
  String get lyricsRestoredSuccess => 'Lyrics restored successfully';

  @override
  String get genres => 'Genres';

  @override
  String get viewGenreDetails => 'View Genre Details';

  @override
  String get copyGenreName => 'Copy Genre Name';

  @override
  String selectedGenresWithTotalSongs(Object genreCount, Object songCount) {
    return 'Selected $genreCount genres ($songCount songs)';
  }

  @override
  String get viewYearDetails => 'View Year Details';

  @override
  String get copyYearName => 'Copy Year';

  @override
  String get years => 'Years';

  @override
  String get unknownYear => 'Unknown Year';

  @override
  String selectedYearsWithTotalSongs(Object yearCount, Object songCount) {
    return 'Selected $yearCount years ($songCount songs)';
  }

  @override
  String get ratedSongs => 'Rated';

  @override
  String get thisWeekTop => 'Top This Week';

  @override
  String get thisWeekTopSubtitle => 'Most played tracks in past 7 days';

  @override
  String get thisWeekTopAlbumsSubtitle => 'Most played albums in past 7 days';

  @override
  String get timeMachine => 'Time Machine';

  @override
  String get timeMachineSubtitle => 'Rediscover your past favorites';

  @override
  String get timeMachineSongsSubtitle => 'Rediscover your past favorite songs';

  @override
  String get emptyTimeMachineSongs =>
      'No past favorite songs to rediscover yet';

  @override
  String get topRated => 'Top Rated';

  @override
  String get topRatedSubtitle => 'Your 4-5 star collection';

  @override
  String get emptyTimeMachine => 'No past favorites to rediscover yet';

  @override
  String get emptyTopRated => 'No 4-5 star songs yet';

  @override
  String get emptyThisWeekTop => 'No play history this week';

  @override
  String get quickEntries => 'Quick Access';

  @override
  String get viewAll => 'View All';

  @override
  String get ratedSongsSubtitle => 'All rated songs in your library';

  @override
  String get emptyRatedSongs => 'No rated songs yet';

  @override
  String get sortRating => 'Rating';

  @override
  String get sortSongTitle => 'Song Title';

  @override
  String get sortArtist => 'Artist';

  @override
  String get sortByName => 'Name';

  @override
  String get sortAlbumCount => 'Album count';

  @override
  String get allStars => 'All Stars';

  @override
  String get homeTab => 'Library';

  @override
  String get allPlaylists => 'All Playlists';

  @override
  String get viewPlaylistDetails => 'View Playlist Details';

  @override
  String get lastFmSectionTitle => 'Last.fm';

  @override
  String get lastFmSectionDescription =>
      'Record what you are playing to your Last.fm account.';

  @override
  String get lastFmScrobblingEnabledTitle => 'Enable scrobbling';

  @override
  String get lastFmScrobblingEnabledDescription =>
      'Tracks are logged to Last.fm once they pass the listening threshold.';

  @override
  String get lastFmScrobbleRemoteTitle => 'Include remote libraries';

  @override
  String get lastFmScrobbleRemoteDescription =>
      'Scrobble tracks from Subsonic, Jellyfin, WebDAV and SMB. If your server already scrobbles to Last.fm, enabling this will create duplicate entries.';

  @override
  String get lastFmAccountTitle => 'Account';

  @override
  String get lastFmNotConnected => 'Not connected';

  @override
  String lastFmConnectedAs(Object username) {
    return 'Connected as $username';
  }

  @override
  String get lastFmConnect => 'Connect Last.fm';

  @override
  String get lastFmCompleteAuthorization => 'I have authorized';

  @override
  String get lastFmDisconnect => 'Disconnect';

  @override
  String get lastFmAuthorizationPending =>
      'The authorization page has been opened in your browser.';

  @override
  String get lastFmAuthorizationHint =>
      'Sign in to Last.fm in your browser and allow Vynody, then come back and tap \"I have authorized\".';

  @override
  String get lastFmAuthorizationSuccess => 'Connected to Last.fm.';

  @override
  String lastFmAuthorizationFailed(Object message) {
    return 'Connection failed: $message';
  }

  @override
  String get lastFmOpenAuthorizationPage => 'Reopen authorization page';

  @override
  String lastFmLastScrobble(Object time) {
    return 'Last successful scrobble: $time';
  }

  @override
  String get lastFmNeverScrobbled => 'No scrobbles sent yet';

  @override
  String lastFmPendingCount(Object count) {
    return '$count waiting to be sent';
  }

  @override
  String get lastFmCredentialsMissing =>
      'This build does not include Last.fm credentials, so scrobbling is unavailable.';

  @override
  String lanSyncLyricsReceived(int added, int updated, int skipped) {
    return 'Lyrics synced: $added added, $updated updated, $skipped skipped';
  }

  @override
  String lanSyncLyricsSent(int count) {
    return 'Lyrics sent: $count song(s)';
  }

  @override
  String lanSyncLyricsSyncResult(
    int matched,
    int added,
    int updated,
    int skipped,
  ) {
    return 'Sync complete: $matched matched, $added added, $updated updated, $skipped skipped';
  }

  @override
  String lanSyncPlaylistsReceived(int playlists, int songs) {
    return 'Received $playlists playlist(s), $songs song(s)';
  }

  @override
  String lanSyncPlaylistsReceivedPartial(
    int playlists,
    int songs,
    int missing,
  ) {
    return 'Received $playlists playlist(s), $songs song(s), $missing unmatched';
  }

  @override
  String lanSyncPlaylistsSent(int playlists, int songs) {
    return 'Sent $playlists playlist(s), $songs song(s)';
  }

  @override
  String lanSyncErrorStatus(int status) {
    return 'The other device returned an error (HTTP $status)';
  }

  @override
  String get lanSyncErrorTimeout =>
      'Connection timed out. Make sure both devices are on the same network.';

  @override
  String get lanSyncErrorNetwork => 'Could not connect to the device';

  @override
  String lanSyncPlaylistsAmbiguous(int count) {
    return '$count song(s) had multiple candidates; the most likely one was used';
  }

  @override
  String get lanSyncErrorBusy => 'A sync with this device is still running';

  @override
  String get lanSyncErrorSessionExpired =>
      'The transfer session expired. Please try again.';

  @override
  String get lanSyncProgressPreparing => 'Preparing what to sync…';

  @override
  String get lanSyncProgressTransferring => 'Transferring';

  @override
  String get lanSyncProgressImporting => 'Importing';

  @override
  String get lanSyncProgressIngesting => 'Adding to library…';

  @override
  String lanSyncProgressCount(int processed, int total) {
    return '$processed/$total';
  }

  @override
  String get lanSyncCancel => 'Cancel';

  @override
  String get lanSyncCancelling => 'Cancelling…';

  @override
  String get lanSyncCancelled => 'Sync cancelled';

  @override
  String lanSyncSendingTo(String device) {
    return 'Sending to $device';
  }

  @override
  String lanSyncReceivingFrom(String device) {
    return 'Receiving from $device';
  }

  @override
  String get lanSyncResultTitle => 'Sync complete';

  @override
  String get lanSyncResultPlaylists => 'Playlists';

  @override
  String get lanSyncResultAdded => 'Added';

  @override
  String get lanSyncResultUpdated => 'Updated';

  @override
  String get lanSyncResultSkipped => 'Skipped';

  @override
  String get lanSyncResultMissing => 'Not matched';

  @override
  String get lanSyncResultAmbiguous => 'Multiple matches';

  @override
  String lanSyncResultMoreSamples(int count) {
    return '$count more…';
  }

  @override
  String get lanSyncViewDetails => 'View details';

  @override
  String get lanSyncLastSync => 'Last sync';

  @override
  String get lanSyncLastSyncNever => 'This device has not synced yet';

  @override
  String get animationsAndEffectsGroup => 'Animations & effects';

  @override
  String get playingIndicatorAnimation => 'Playing indicator animation';

  @override
  String get playingIndicatorAnimationDescription =>
      'When off, the current song shows a static pause or play icon instead of an animated equalizer.';

  @override
  String get miniPlayerSpectrum => 'Mini player spectrum';

  @override
  String get miniPlayerSpectrumDescription =>
      'When off, the FFT spectrum behind the floating dock mini player is hidden.';

  @override
  String get blurEffect => 'Frosted glass & blur effects';

  @override
  String get blurEffectDescription =>
      'Use frosted glass blur on the dock, dialogs, and floating sheets. Disabling reduces GPU render overhead and improves scrolling smoothness.';

  @override
  String get lyricsBlurEffect => 'Lyrics blur effect';

  @override
  String get lyricsBlurEffectDescription =>
      'Apply Gaussian blur to unfocused lines in lyrics mode. Disabling this improves expansion and scroll frame rate.';

  @override
  String get searchResultsCurrentFolder => 'Current Folder & Subfolders';

  @override
  String get searchResultsGlobal => 'Global Results';

  @override
  String get searchResultsFolders => 'Matching Folders';

  @override
  String get searchResultsSongs => 'Matching Songs';

  @override
  String get remoteSearchCachedTitle => 'Cached Items';

  @override
  String get remoteSearchDeepAction => 'Deep search on remote server';

  @override
  String get remoteSearchDeepSearching => 'Deep searching remote directory...';

  @override
  String get remoteSearchDeepStop => 'Stop search';

  @override
  String get remoteSearchDeepCompleted => 'Deep search completed';

  @override
  String get searchFolderHint => 'Search songs or folders...';

  @override
  String get spatialAudio => 'Spatial Audio';

  @override
  String get spatialAudioOff => 'Off';

  @override
  String get spatialAudioConcertHall => 'Concert Hall';

  @override
  String get spatialAudioNaturalEcho => 'Gentle Echo';

  @override
  String get spatialAudioOffDescription =>
      'Original sound without spatial reverb';

  @override
  String get spatialAudioConcertHallDescription =>
      'Expansive, immersive concert hall soundstage';

  @override
  String get spatialAudioNaturalEchoDescription =>
      'Subtle, natural echo that preserves original detail';

  @override
  String get proFeatureUsbAudioExclusiveTitle => 'USB DAC Exclusive Mode';

  @override
  String get proFeatureUsbAudioExclusiveDesc =>
      'Bypass Android system audio resampling and output PCM directly to external USB DACs';

  @override
  String get androidUsbAudioTitle => 'USB Audio Output';

  @override
  String get androidUsbAudioDescription =>
      'Bypass Android system audio mixer and stream PCM directly to an external USB DAC. Other apps will be muted while exclusive mode is active.';

  @override
  String get androidUsbExclusiveModeTitle => 'USB Exclusive Mode';

  @override
  String get androidUsbExclusiveModeDescription =>
      'Directly claim the connected USB DAC for bit-perfect hardware output';

  @override
  String get androidUsbDeviceTitle => 'USB Audio Device';

  @override
  String get androidUsbNoDeviceDetected =>
      'No USB audio device detected. Connect a USB DAC and refresh.';

  @override
  String get androidUsbRefreshDevices => 'Refresh devices';

  @override
  String get androidUsbExclusiveDetachedNotice =>
      'USB audio device disconnected. System audio output restored.';

  @override
  String get androidUsbExclusiveBadgeTooltip =>
      'USB Exclusive Mode is active (tap to open audio settings)';

  @override
  String get androidUsbExclusiveEffectsDisabledBanner =>
      'USB DAC exclusive mode (bit-perfect) is active. Sound effects and playback speed are disabled.';

  @override
  String get androidUsbExclusiveEffectsDisabledStatus =>
      'Unavailable in USB DAC exclusive mode';

  @override
  String get androidUsbExclusiveFadeDisabledHint =>
      'Audio fade effects are automatically disabled in USB DAC exclusive mode';

  @override
  String get applyCoverToDirectorySongs =>
      'Apply cover to all songs in the same folder';

  @override
  String applyCoverToDirectoryEligibleHint(Object album, Object count) {
    return '$count tracks in this folder share \"$album\"; only the cover will be updated';
  }

  @override
  String get applyCoverToDirectoryExternalHint =>
      'Not available for externally opened or non-library tracks';

  @override
  String get applyCoverToDirectorySingleTrackHint =>
      'No other tracks in the same folder';

  @override
  String get applyCoverToDirectoryAlbumMismatchHint =>
      'Disabled because tracks in this folder have differing or empty album names';

  @override
  String tagCompletionSuccessWithDirectoryCover(Object count) {
    return 'Tags completed and saved; cover applied to $count tracks in folder';
  }

  @override
  String get smbShareLabel => 'Shared Folder / Share (Optional)';

  @override
  String get smbShareHint => 'e.g. music (leave blank to browse shares)';

  @override
  String get smbDomainLabel => 'Workgroup / Domain (Optional)';

  @override
  String get detectedSharesHint => 'Detected shared folders (tap to fill):';

  @override
  String get noDirectoriesAddedTitle => 'No Folders Added Yet';

  @override
  String get noDirectoriesAddedDesc =>
      'You haven\'t added any music root folders yet. Enter the app now and add them later?';

  @override
  String get exploreAppFirst => 'Explore First';

  @override
  String get selectFoldersToScan => 'Select folders to scan';

  @override
  String get noRootFoldersSelected => 'No Root Folders Selected';

  @override
  String get tapAddFolderTip =>
      'Tap the button below to add your local music folders';

  @override
  String get addFolder => 'Local Folder';

  @override
  String get saveAndScan => 'Save & Scan';

  @override
  String get filterBySource => 'Filter by Source';

  @override
  String get collapsePlaybackTip => 'Drag down or tap to collapse';

  @override
  String get collapsePlayback => 'Collapse Playback';

  @override
  String get loadingPlaylistTracks => 'Loading playlist tracks...';

  @override
  String get loadingRemoteLibrary => 'Loading Remote Library...';

  @override
  String get noIndexedRemoteFolders => 'No indexed remote folders';

  @override
  String get noIndexedRemoteFoldersDesc =>
      'Right-click or multi-select folders in SMB / WebDAV browser to add them to the media library.';

  @override
  String get miniMode => 'Mini Mode';

  @override
  String errorLoadingServers(String error) {
    return 'Error loading servers: $error';
  }

  @override
  String userLabel(String username) {
    return 'User: $username';
  }

  @override
  String get anonymousUser => 'Anonymous';

  @override
  String get transcodeBitrateRaw => 'Raw (No Transcoding)';

  @override
  String get transcodeBitrate320 => '320 kbps (High Quality)';

  @override
  String get transcodeBitrate192 => '192 kbps (Standard)';

  @override
  String get transcodeBitrate128 => '128 kbps (Low Bandwidth)';

  @override
  String songsFoundCount(int count) {
    return 'Songs found: $count';
  }

  @override
  String autoDetectedPath(String path) {
    return 'Auto-detected path: $path';
  }

  @override
  String get directoryNotSelected => 'Not selected';

  @override
  String errorWithDetails(String error) {
    return 'Error: $error';
  }

  @override
  String get renamePlaylistFailed => 'Failed to rename playlist';

  @override
  String get emptyParen => '(Empty)';

  @override
  String lyricsLinesCount(int count) {
    return '$count lines';
  }

  @override
  String timelineOffsetMs(String offset) {
    return 'Offset: ${offset}ms';
  }

  @override
  String get smbConnectedNoShares =>
      'Connected successfully, but no shared folders were found.';

  @override
  String smbConnectedFoundShares(int count) {
    return 'Successfully connected! Found $count shared folder(s).';
  }

  @override
  String get loudnessNormalizationGroup => 'Loudness Normalization';

  @override
  String get loudnessNormalizationTitle => 'Normalize Track Volume';

  @override
  String get loudnessNormalizationDescription =>
      'Automatically balance playback loudness across tracks using ITU-R BS.1770 / ReplayGain standards.';

  @override
  String get loudnessNormalizationModeLabel => 'Normalization Mode';

  @override
  String get loudnessModeTrack => 'Track';

  @override
  String get loudnessModeAlbum => 'Album';

  @override
  String get loudnessTargetLufsLabel => 'Target Loudness';

  @override
  String get loudnessClippingProtectionTitle => 'True Peak Clipping Protection';

  @override
  String get loudnessClippingProtectionDescription =>
      'Cap positive gain at -1.0 dBTP based on measured true peak to prevent distortion.';

  @override
  String get loudnessMultithreadedAnalysisTitle => 'Multithreaded Analysis';

  @override
  String get loudnessMultithreadedAnalysisDescription =>
      'Automatically use multiple worker threads based on CPU cores to accelerate loudness analysis. May increase CPU usage and disk I/O.';

  @override
  String get loudnessBackfillButton => 'Analyze Missing Loudness Data';

  @override
  String get loudnessBackfillStopButton => 'Stop Analysis';

  @override
  String get loudnessBackfillStopping => 'Stopping...';

  @override
  String loudnessBackfillProgress(int analyzed, int total) {
    return 'Loudness data ready: $analyzed / $total local tracks';
  }

  @override
  String loudnessBackfillRunningDetail(String name, int completed) {
    return 'Analyzing: $name ($completed completed)';
  }

  @override
  String loudnessBackfillFailedSummary(int failed) {
    return '$failed local tracks were skipped due to missing files or decode errors';
  }

  @override
  String loudnessBackfillLastError(String error) {
    return 'Last error: $error';
  }

  @override
  String loudnessBackfillRetryFailedButton(int count) {
    return 'Retry Failed ($count)';
  }

  @override
  String get serverTypeMediaLibrary => 'Media Library';

  @override
  String get serverTypeRemoteDirectory => 'Remote Directory';

  @override
  String serverTypeMismatchWarning(String detectedType, String selectedType) {
    return 'Detected server is $detectedType, but $selectedType is currently selected.';
  }

  @override
  String switchToServerType(String type) {
    return 'Switch to $type';
  }

  @override
  String cueFilesSectionTitle(int count) {
    return 'CUE Sheets ($count)';
  }

  @override
  String get cueParseAction => 'Parse';

  @override
  String get cueDialogTitle => 'CUE Parse & Split';

  @override
  String get cueTextEncoding => 'Text Encoding';

  @override
  String get cueEncodingAuto => 'Auto Detect';

  @override
  String cueDetectedEncodingHint(String encoding) {
    return 'Detected: $encoding';
  }

  @override
  String get cueSourceAudio => 'Source Audio';

  @override
  String get cueSourceAudioMissing => 'Matching audio file not found';

  @override
  String cueSourceAudioFallbackHint(String fileName) {
    return 'Matched by stem fallback: $fileName';
  }

  @override
  String get cueSelectSourceAudio => 'Select Audio File';

  @override
  String cueTracksSelected(int selected, int total) {
    return '$selected / $total tracks selected';
  }

  @override
  String get cueSelectAllTracks => 'Select All';

  @override
  String get cueDeselectAllTracks => 'Deselect All';

  @override
  String get cueEditTrackTooltip => 'Edit track info';

  @override
  String get cueCreateAlbumSubfolder => 'Create album subfolder';

  @override
  String get cueCopyCoverArt => 'Inherit album artwork';

  @override
  String get cueKeepOriginalHint =>
      'Original CUE sheet and source audio files will be preserved untouched.';

  @override
  String get cueStartSplit => 'Start Split';

  @override
  String cueSplittingProgress(int current, int total) {
    return 'Splitting $current/$total';
  }

  @override
  String cueSplitCompleted(int count) {
    return 'Split completed: $count tracks exported';
  }

  @override
  String cueSplitCompletedWithFailures(int success, int failed) {
    return 'Exported $success tracks, $failed failed';
  }

  @override
  String cueSplitCancelled(int count) {
    return 'Split cancelled ($count exported)';
  }

  @override
  String get cueNoTracksFound =>
      'No valid audio tracks found in this CUE sheet';

  @override
  String get cueLoadFailed => 'Failed to read or parse CUE file';

  @override
  String get cueUnknownAlbum => 'Unknown Album';

  @override
  String get cueUnknownArtist => 'Unknown Artist';

  @override
  String get autoCheckUpdatesTitle => 'Check for updates on startup';

  @override
  String get autoCheckUpdatesDescription =>
      'Silently check for new releases without interrupting playback';

  @override
  String get ignoreThisVersion => 'Ignore this version';

  @override
  String get viewUpdate => 'View';

  @override
  String updateAvailableToast(String version) {
    return 'New version v$version available';
  }

  @override
  String updateAvailableBannerSubtitle(String currentVersion) {
    return 'Current version v$currentVersion. Visit the release page to download.';
  }

  @override
  String get includePrereleaseUpdatesTitle => 'Receive beta updates';

  @override
  String get includePrereleaseUpdatesDescription =>
      'Get early access to upcoming features; pre-release builds may be less stable';

  @override
  String get enablePrereleaseDialogTitle => 'Enable Beta Update Channel';

  @override
  String get enablePrereleaseDialogContent =>
      'Beta builds contain features and changes still under verification and may introduce unexpected issues. If a beta build updates local database schemas, downgrading directly to an older stable release is not supported. Continue enabling beta updates?';

  @override
  String get enablePrereleaseConfirm => 'Enable';

  @override
  String get disablePrereleaseReturnToStableHint =>
      'Beta updates disabled. You will return to the stable channel when a newer stable release is published.';

  @override
  String get betaReleaseBadge => 'Beta';

  @override
  String betaUpdateAvailableToast(String version) {
    return 'New beta version v$version available';
  }

  @override
  String discNumberLabel(int number) {
    return 'Disc $number';
  }

  @override
  String discNumberLabelWithTotal(int number, int total) {
    return 'Disc $number/$total';
  }

  @override
  String get cloudBackupSectionTitle => 'Cloud Backup';

  @override
  String get cloudBackupDescription =>
      'Back up settings, lyrics, and playlists to your own cloud folder.';

  @override
  String get cloudBackupStatusTitle => 'Backup status';

  @override
  String get cloudBackupNoTargetTitle => 'No backup target configured';

  @override
  String get cloudBackupNoTargetSubtitle =>
      'Add a WebDAV or SMB target to start backing up.';

  @override
  String cloudBackupLastBackup(String time, String target) {
    return 'Last backup: $time · $target';
  }

  @override
  String cloudBackupLastSummary(int settings, int lyrics, int playlists) {
    return '$settings settings · $lyrics lyrics · $playlists playlists';
  }

  @override
  String get cloudBackupNeverBackedUp => 'No backup on the current target yet';

  @override
  String get cloudBackupBackupNow => 'Back up now';

  @override
  String get cloudBackupAddTarget => 'Add backup target';

  @override
  String get cloudBackupScopeTitle => 'Backup scope';

  @override
  String get cloudBackupScopeSettings => 'Settings';

  @override
  String get cloudBackupScopeSettingsDesc =>
      'UI, playback, audio, and lyrics AI preferences; excludes API keys and credentials';

  @override
  String get cloudBackupScopeLyrics => 'Lyrics';

  @override
  String get cloudBackupScopeLyricsDesc => 'Lyrics cache and translation cache';

  @override
  String get cloudBackupScopePlaylists => 'Playlists';

  @override
  String get cloudBackupScopePlaylistsDesc =>
      'All playlists and favorites; songs are matched by metadata on restore';

  @override
  String cloudBackupSettingsCount(int count) {
    return '$count items';
  }

  @override
  String cloudBackupLyricsCount(int lyrics, int translations) {
    return '$lyrics lyrics · $translations translations';
  }

  @override
  String cloudBackupPlaylistsCount(int count) {
    return '$count playlists';
  }

  @override
  String get cloudBackupTargetsTitle => 'Backup targets';

  @override
  String get cloudBackupNoTargets => 'No backup targets yet';

  @override
  String get cloudBackupActiveTag => 'Current';

  @override
  String get cloudBackupTestConnection => 'Test connection';

  @override
  String get cloudBackupEditTarget => 'Edit';

  @override
  String get cloudBackupDeleteTarget => 'Delete';

  @override
  String get cloudBackupDeleteTargetConfirm =>
      'Delete this backup target? Existing backup files in the cloud will not be removed.';

  @override
  String get cloudBackupConnectionSuccess => 'Connection successful';

  @override
  String cloudBackupConnectionFailed(String error) {
    return 'Connection failed: $error';
  }

  @override
  String get cloudBackupTargetTypeWebdav => 'WebDAV';

  @override
  String get cloudBackupTargetTypeSmb => 'SMB';

  @override
  String get cloudBackupTargetTypeGdrive => 'Google Drive';

  @override
  String get cloudBackupTargetTypeBaidu => 'Baidu Netdisk';

  @override
  String get cloudBackupComingSoon => 'Coming soon';

  @override
  String get cloudBackupChooseType => 'Choose a backup target type';

  @override
  String get cloudBackupRestoreTitle => 'Restore from cloud';

  @override
  String get cloudBackupRestoreDesc =>
      'Pick a backup, preview changes, and resolve conflicts';

  @override
  String get cloudBackupHistoryTitle => 'Backup records';

  @override
  String get cloudBackupHistoryDesc => 'View the latest backup result and size';

  @override
  String get cloudBackupChooseBackup => 'Choose a backup to restore';

  @override
  String get cloudBackupRestoreEmpty =>
      'No backup files in the remote folder yet';

  @override
  String get cloudBackupPreviewTitle => 'Restore preview';

  @override
  String cloudBackupPreviewSource(
    String device,
    String appVersion,
    String time,
  ) {
    return 'Source: $device · $appVersion · $time';
  }

  @override
  String cloudBackupPreviewSettings(int count) {
    return 'Settings: $count items will be written';
  }

  @override
  String cloudBackupPreviewLyrics(int added, int modified, int unchanged) {
    return 'Lyrics: $added new, $modified changed, $unchanged unchanged';
  }

  @override
  String cloudBackupPreviewPlaylists(
    int count,
    int matched,
    int missing,
    int ambiguous,
  ) {
    return 'Playlists: $count; $matched songs matched, $missing missing, $ambiguous ambiguous';
  }

  @override
  String get cloudBackupPreviewNoScope =>
      'This backup contains no restorable data';

  @override
  String get cloudBackupRestoreLyricsPolicy => 'Lyrics conflict handling';

  @override
  String get cloudBackupLyricsKeepLocal => 'Keep existing local lyrics';

  @override
  String get cloudBackupLyricsPreferCloud =>
      'Overwrite local lyrics with backup';

  @override
  String get cloudBackupRestorePlaylistPolicy => 'Same-name playlist handling';

  @override
  String get cloudBackupPlaylistMerge => 'Merge songs';

  @override
  String get cloudBackupPlaylistOverwrite => 'Replace local playlist';

  @override
  String get cloudBackupPlaylistCopy => 'Save as a copy';

  @override
  String get cloudBackupRestoreConfirm => 'Start restore';

  @override
  String get cloudBackupCancel => 'Cancel';

  @override
  String get cloudBackupDone => 'Done';

  @override
  String get cloudBackupProgressBackup => 'Backing up…';

  @override
  String get cloudBackupProgressRestore => 'Restoring…';

  @override
  String get cloudBackupProgressList => 'Reading cloud backups…';

  @override
  String get cloudBackupProgressDownload => 'Downloading and parsing backup…';

  @override
  String cloudBackupBackupSuccess(int settings, int lyrics, int playlists) {
    return 'Backup complete: $settings settings, $lyrics lyrics, $playlists playlists';
  }

  @override
  String cloudBackupBackupFailed(String error) {
    return 'Backup failed: $error';
  }

  @override
  String cloudBackupRestoreFailed(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get cloudBackupRestoreDoneTitle => 'Restore complete';

  @override
  String cloudBackupRestoreSettingsSummary(int count) {
    return 'Settings written: $count';
  }

  @override
  String cloudBackupRestoreLyricsSummary(
    int added,
    int updated,
    int unchanged,
    int translations,
  ) {
    return 'Lyrics: $added added, $updated updated, $unchanged unchanged, $translations translations written';
  }

  @override
  String cloudBackupRestorePlaylistsSummary(
    int created,
    int updated,
    int songsAdded,
    int missing,
    int ambiguous,
  ) {
    return 'Playlists: $created created, $updated updated, $songsAdded songs added, $missing missing, $ambiguous ambiguous';
  }

  @override
  String get cloudBackupRestartNeeded =>
      'Some settings take effect after restarting the app.';

  @override
  String get cloudBackupMissingSamples => 'Unmatched songs (sample)';

  @override
  String get cloudBackupAmbiguousSamples => 'Ambiguous songs (sample)';

  @override
  String get cloudBackupNoScopeSelected => 'Select at least one backup scope';

  @override
  String get cloudBackupNoTargetSelected =>
      'Add and select a backup target first';

  @override
  String get cloudBackupTargetName => 'Name';

  @override
  String get cloudBackupTargetUrl => 'Server address';

  @override
  String get cloudBackupTargetUsername => 'Username';

  @override
  String get cloudBackupTargetPassword => 'Password';

  @override
  String get cloudBackupTargetShare => 'SMB share name';

  @override
  String get cloudBackupTargetRemoteDir => 'Remote directory';

  @override
  String get cloudBackupTargetIgnoreSsl => 'Ignore SSL certificate errors';

  @override
  String get cloudBackupTargetTest => 'Test connection';

  @override
  String get cloudBackupTargetSave => 'Save';

  @override
  String get cloudBackupTargetRequired => 'Please fill in the required fields';

  @override
  String get cloudBackupTargetSaved => 'Backup target saved';

  @override
  String get cloudBackupTargetDeleted => 'Backup target deleted';

  @override
  String cloudBackupTargetTestFailed(String error) {
    return 'Test failed: $error';
  }

  @override
  String cloudBackupRemoteFileSize(String size, String time) {
    return '$size · $time';
  }

  @override
  String get updateNow => 'Update now';

  @override
  String get updateOnExit => 'Update on exit';

  @override
  String get updateRestartNow => 'Restart and update now';

  @override
  String get updateScheduled =>
      'The update will install when you quit Vynody. Minimizing to the tray keeps the app running.';

  @override
  String get updateUnavailable =>
      'In-app update unavailable. Download this version from GitHub Releases.';

  @override
  String get updateReady => 'Update downloaded and verified.';

  @override
  String get updateNotes => 'Release notes';

  @override
  String get updateAttemptFailed =>
      'Update failed. Try again or download from GitHub Releases.';

  @override
  String get cloudBackupRestoreSourceFallback => 'Unknown device';

  @override
  String get cloudBackupAppVersionUnknown => 'Unknown version';

  @override
  String get cloudBackupTargetEditTitle => 'Edit backup target';

  @override
  String get cloudBackupTargetAddTitle => 'Add backup target';

  @override
  String get cloudBackupNamePlaceholder => 'e.g. Home NAS';

  @override
  String get cloudBackupUrlWebdavPlaceholder =>
      'e.g. http://192.168.1.10:5244/dav';

  @override
  String get cloudBackupUrlSmbPlaceholder =>
      'e.g. 192.168.1.10 or smb://192.168.1.10';

  @override
  String get cloudBackupRemoteDirPlaceholder => 'e.g. /VynodyBackups';

  @override
  String get cloudBackupRestoreSettings => 'Restore settings';

  @override
  String get cloudBackupRestoreLyrics => 'Restore lyrics';

  @override
  String get cloudBackupRestorePlaylists => 'Restore playlists';

  @override
  String get cloudBackupDesktopOnly => 'Desktop only for now';

  @override
  String get cloudBackupNotConfigured => 'App credentials not configured';

  @override
  String get cloudBackupOAuthHint =>
      'Tap Test connection to open your browser and authorize your account. The token is stored encrypted on this device. You can also save now and authorize on the first backup or restore.';

  @override
  String get aiPaletteSettingsGroup => 'AI Palette Suggestions';

  @override
  String get aiPaletteModelTitle => 'Vision Model';

  @override
  String get aiPaletteNotConfiguredStatus => 'Not configured';

  @override
  String get aiPaletteVisionModelHint =>
      'Select a multimodal model with image understanding. Existing AI lyrics provider credentials can be reused.';

  @override
  String get aiPaletteConfigure => 'Configure';

  @override
  String get aiPaletteMenuAction => 'AI Palette Suggestions';

  @override
  String get aiPaletteSuggestionTitle => 'AI Palette Suggestions';

  @override
  String get aiPaletteNoCover =>
      'No artwork is available for this track to generate palette suggestions.';

  @override
  String get aiPaletteGenerating =>
      'Analyzing the artwork and composing dark and bright palette options…';

  @override
  String get aiPaletteGenerateFailed =>
      'Failed to generate palette suggestions';

  @override
  String get aiPalettePreviewHint =>
      'Select an option to preview it live behind this dialog, then choose Apply to save.';

  @override
  String get aiPaletteMeshLabel => 'Mesh Gradient (4 colors)';

  @override
  String get aiPaletteBlendedLandscapeLabel => 'Blended · Landscape';

  @override
  String get aiPaletteBlendedPortraitLabel => 'Blended · Portrait';

  @override
  String get aiPaletteApplyToSameAlbum =>
      'Also apply to tracks in the same album';

  @override
  String get aiPaletteApplyScopeLabel => 'Apply to';

  @override
  String get aiPaletteScopeMesh => 'Dynamic Mesh';

  @override
  String get aiPaletteScopeBlended => 'Blended Artwork';

  @override
  String get aiPaletteSchemePanelAction => 'Palette Schemes';

  @override
  String get aiPaletteSchemePanelTitle => 'Palette Schemes';

  @override
  String get aiPaletteSchemePanelHint =>
      'Choose independently among algorithmic extraction, your custom palette, and saved AI palettes for each background mode.';

  @override
  String get paletteSchemePanelHintNoAi =>
      'Choose independently between algorithmic extraction and your custom palette for each background mode.';

  @override
  String get aiPaletteAlgorithmSchemeTitle => 'Algorithmic Palette';

  @override
  String get aiPaletteAlgorithmSchemeDesc =>
      'Automatically extracted from artwork tones and edges';

  @override
  String get aiPaletteAiSchemeTitle => 'AI Palette';

  @override
  String get aiPaletteNotGeneratedForMode =>
      'No AI palette generated for this mode yet';

  @override
  String get aiPaletteGenerateNow => 'Generate Now';

  @override
  String get aiPaletteSchemeSwitchedSuccess => 'Updated palette scheme';

  @override
  String get aiPaletteToneDark => 'Dark';

  @override
  String get aiPaletteToneBright => 'Bright';

  @override
  String get aiPaletteToneDarkGroup => 'Dark Schemes';

  @override
  String get aiPaletteToneBrightGroup => 'Bright Schemes';

  @override
  String get aiPalettePrimaryBadge => 'Primary';

  @override
  String get aiPaletteAlternativeBadge => 'Alternative';

  @override
  String aiPaletteSchemeSwitchedAlbum(int count) {
    return 'Updated palette scheme for $count tracks in this album';
  }

  @override
  String get aiPaletteRegenerate => 'Regenerate';

  @override
  String get aiPaletteApply => 'Apply Palette';

  @override
  String get aiPaletteOverwriteConfirmTitle => 'Existing AI Palette';

  @override
  String get aiPaletteOverwriteConfirmMessage =>
      'This artwork already has saved AI palette schemes. Regenerating and applying a new palette will overwrite the existing ones; canceling after preview will keep the current schemes intact.';

  @override
  String get aiPaletteViewExistingAction => 'View Saved Schemes';

  @override
  String get aiPaletteContinueGenerateAction => 'Continue Generating';

  @override
  String get aiPaletteAppliedSuccess => 'Applied the selected AI palette';

  @override
  String aiPaletteAppliedToAlbum(int count) {
    return 'Applied the selected AI palette to $count tracks in this album';
  }

  @override
  String get aiPaletteResetToDefault => 'Restore Default Palette';

  @override
  String get aiPaletteResetSuccess => 'Restored the default extracted palette';

  @override
  String get aiPaletteResetFailed =>
      'Unable to restore the default palette. Please verify artwork access.';

  @override
  String get enableAiPaletteTitle => 'Enable AI Palette Suggestions';

  @override
  String get aiPaletteEnabledDescription =>
      'Experimental. When enabled, shows AI palette generation in playback menus and the palette scheme panel. Aesthetic quality varies by vision model and image token costs may be higher.';

  @override
  String get whatIsAiPaletteTitle => 'What are AI Palette Suggestions?';

  @override
  String get aiPaletteIntroDescription =>
      'When automatic color extraction falls short, AI Palette Suggestions sends the album artwork and sampled edge colors to a vision model to propose two contrasted schemes—one dark/immersive and one bright/airy—for both the mesh background and landscape/portrait blended artwork modes.';

  @override
  String get paletteCustomSchemeTitle => 'Custom Palette';

  @override
  String get paletteCustomSchemeDesc =>
      'Pick colors from the artwork or enter hex codes';

  @override
  String get paletteCustomNotConfigured =>
      'No custom palette configured for this mode yet';

  @override
  String get paletteCustomPickAction => 'Pick Colors';

  @override
  String get paletteCustomEditAction => 'Edit';

  @override
  String get paletteCustomEditorTitle => 'Manual Color Picker';

  @override
  String get paletteCustomCoverHint =>
      'Click or drag anywhere on the artwork to sample a color';

  @override
  String get paletteCustomNoCoverHint =>
      'No artwork available for this track. Enter a hex code or use the color wheel instead.';

  @override
  String get paletteCustomHexLabel => 'Hex Color';

  @override
  String get paletteCustomHexInvalid =>
      'Enter a 6-digit hex code, e.g. #1E293B';

  @override
  String get paletteCustomColorWheel => 'Color Wheel';

  @override
  String paletteCustomMeshSlot(int index) {
    return 'Color $index';
  }

  @override
  String get paletteCustomNearColor => 'Near Base';

  @override
  String get paletteCustomFarColor => 'Far Accent';

  @override
  String get paletteCustomConfirm => 'Use Palette';

  @override
  String get syncMetadataToDeviceAction => 'Sync Metadata to Device';

  @override
  String metadataSyncDialogTitle(String deviceName) {
    return 'Sync Metadata to $deviceName';
  }

  @override
  String get metadataSyncScopeLyrics => 'Lyrics & Translations';

  @override
  String get metadataSyncScopePalettes => 'Artwork Palettes';

  @override
  String get metadataSyncScopeArtwork => 'Custom Artwork';

  @override
  String get metadataSyncScopeVideoCover => 'Video Covers';

  @override
  String metadataSyncScopeSummary(int count, String size) {
    return '$count items · est. $size';
  }

  @override
  String metadataSyncScopeSummaryWithBlobs(int count, int blobs, String size) {
    return '$count items · $blobs files · est. $size';
  }

  @override
  String get metadataSyncEmbeddedArtworkHint =>
      'includes embedded originals to extract';

  @override
  String get metadataSyncEstimatedTotal => 'Estimated Transfer Size';

  @override
  String get metadataSyncEstimateFootnote =>
      'Estimates represent the local upper bound. Actual transfer size will be smaller after matching, conflict resolution, and deduplication.';

  @override
  String get metadataSyncLegacyPeerHint =>
      'This device runs an older sync protocol and cannot receive palettes, artwork, or video covers. Downgraded to lyrics only.';

  @override
  String get metadataSyncStartAction => 'Start Sync';

  @override
  String get incomingMetadataSyncTitle => 'Incoming Metadata Sync';

  @override
  String incomingMetadataSyncFrom(String senderName, int count, String size) {
    return '$senderName wants to sync metadata ($count items, est. up to $size)';
  }

  @override
  String metadataSyncConflictTitle(String deviceName, int count) {
    return '$count conflicts with $deviceName';
  }

  @override
  String get metadataSyncConflictHint =>
      'Choose a strategy per category, or expand to select individual items (checked items overwrite the target device). Categories are independent.';

  @override
  String metadataSyncConflictSelectedCount(int selected, int total) {
    return 'Overwrite $selected/$total';
  }

  @override
  String get metadataSyncStrategySmart => 'Smart merge';

  @override
  String get metadataSyncStrategyOverwriteAll => 'Overwrite all';

  @override
  String get metadataSyncStrategySkipAll => 'Skip all';

  @override
  String get metadataSyncConflictSenderTime => 'Local';

  @override
  String get metadataSyncConflictLocalTime => 'Target';

  @override
  String get metadataSyncConflictAbort => 'Abort sync';

  @override
  String get metadataSyncConflictContinue => 'Continue sync';

  @override
  String lanSyncMetadataReceived(int added, int updated, int skipped) {
    return 'Metadata received: $added added, $updated updated, $skipped skipped';
  }

  @override
  String lanSyncMetadataSent(int added, int updated, int skipped) {
    return 'Metadata synced: $added added, $updated updated, $skipped skipped';
  }

  @override
  String get lanSyncResultFailed => 'Failed';

  @override
  String lanSyncResultFailedCount(int count) {
    return '$count items failed verification or transfer';
  }

  @override
  String lanSyncScopeBreakdown(
    int added,
    int updated,
    int skipped,
    int missing,
    int ambiguous,
    int failed,
  ) {
    return 'Added $added · Updated $updated · Skipped $skipped · Missing $missing · Ambiguous $ambiguous · Failed $failed';
  }

  @override
  String get searchSettingsHint => 'Search settings';

  @override
  String get audioTransitionGroup => 'Playback Transitions';

  @override
  String get windowsSectionDescription =>
      'Configure Windows system integrations such as file associations and Start Menu shortcuts.';

  @override
  String get windowsSystemIntegrationGroup => 'System Integration';

  @override
  String get resetOnboardingConfirmTitle => 'Reset Onboarding';

  @override
  String get resetOnboardingConfirmContent =>
      'Clear onboarding status and return to the home screen immediately to show the welcome guide again?';

  @override
  String get onboardingAndGuideGroup => 'Guide & Help';

  @override
  String get storageSectionDescription =>
      'Manage remote audio stream cache and local waveform cache.';

  @override
  String get preloadLyricsAction => 'Preload Lyrics';

  @override
  String get preloadLyricsShort => 'Lyrics';

  @override
  String get preloadLyricsDialogTitle => 'Preload Lyrics';

  @override
  String get preloadingLyrics => 'Preloading lyrics';

  @override
  String get lyricsPreheatLookupPhase => 'Searching';

  @override
  String get lyricsPreheatLookupSource => 'Local & online sources';

  @override
  String get preloadLyricsUseAiFallback => 'Generate missing lyrics with AI';

  @override
  String get preloadLyricsGenerateTranslation => 'Also generate translations';

  @override
  String preloadLyricsSummaryTotal(int count) {
    return '$count tracks';
  }

  @override
  String preloadLyricsSummaryCached(int count) {
    return '$count cached';
  }

  @override
  String preloadLyricsSummaryMissing(int count) {
    return '$count pending';
  }

  @override
  String get preloadLyricsSkipHint =>
      'Tracks with cached lyrics or translations will be skipped automatically. Tasks run in the background and can be cancelled anytime.';

  @override
  String get preloadLyricsAppendQueueHint =>
      'A preloading task is already running. New tracks will be appended to the queue.';

  @override
  String get preloadLyricsApiKeyMissingHint =>
      'Configure the model\'s API key in Lyrics Settings first';

  @override
  String get preloadLyricsProRequiredHint =>
      'Upgrade to Pro to enable AI features';

  @override
  String get startPreloadLyrics => 'Start Preloading';

  @override
  String preloadLyricsCompletedSummary(
    int fetched,
    int generated,
    int translated,
    int skipped,
    int failed,
  ) {
    return 'Lyrics preloading complete: $fetched fetched, $generated AI-generated, $translated translated, $skipped skipped, $failed failed.';
  }

  @override
  String preloadLyricsCancelledSummary(int processed, int total) {
    return 'Lyrics preloading cancelled ($processed / $total processed).';
  }
}
