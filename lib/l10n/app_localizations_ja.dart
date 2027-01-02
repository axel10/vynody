// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get vinylMount => 'ターンテーブルに載せる';

  @override
  String get vinylBooklet => '歌詞カード';

  @override
  String get vinylOpenBooklet => '歌詞カードを開く';

  @override
  String get vinylLift => '針を上げる';

  @override
  String get vinylDrop => '針を落とす';

  @override
  String get vinylAuto => '自動で裏返す';

  @override
  String get vinylEject => 'レコードを外す';

  @override
  String get vinylDeckHint => '針をドラッグして選曲、盤をスワイプして裏返し、曲名をタップして曲一覧を表示';

  @override
  String get vinylSideEnd => 'この面の再生が終わりました';

  @override
  String get vinylFailed => '再生できません。もう一度針を落としてください';

  @override
  String get vinylPower => 'ターンテーブルの電源';

  @override
  String get vinylInspect => 'レコードを見る';

  @override
  String get vinylUnwrap => '開封する';

  @override
  String get vinylExtract => '取り出す';

  @override
  String get vinylReturn => '戻す';

  @override
  String get vinylFlip => '裏返す';

  @override
  String get vinylSealedHint => 'ドラッグで回転、右のテープを下に引いて開封';

  @override
  String get vinylOpenHint => 'ドラッグで回転、レコードを外側に引いて取り出す';

  @override
  String get vinylSpinHint => '盤を回すか、余白をドラッグして角度を調整';

  @override
  String get appTitle => 'Vynody';

  @override
  String get alwaysOnTop => '常に最前面';

  @override
  String get backToRootDirectory => 'ルートディレクトリに戻る';

  @override
  String get systemMediaLibrary => 'システムメディアライブラリ';

  @override
  String get scanningDirectory => 'ディレクトリをスキャン中...';

  @override
  String filesDiscovered(Object count) {
    return '発見 $count';
  }

  @override
  String filesFullyProcessed(Object count) {
    return '完全処理 $count';
  }

  @override
  String get directoryAddedSuccess => 'ディレクトリを追加しました';

  @override
  String get directoryAddedNoMusic =>
      'ディレクトリを追加しましたが、再生可能なオーディオファイルが見つかりませんでした';

  @override
  String get selectDirectoryHint =>
      '選択された項目はファイルです。フォルダを選択するか、右上の「開く」をタップしてください';

  @override
  String get scanDirectory => 'ソース';

  @override
  String get sort => '並び替え';

  @override
  String get addRootDirectory => 'ルートディレクトリを追加';

  @override
  String get addMediaSource => 'メディアソースを追加';

  @override
  String get goBack => '戻る';

  @override
  String get noMediaLibraryPermission => 'メディアライブラリへのアクセス権限がありません';

  @override
  String get grantPermission => '権限を付与';

  @override
  String get needPermissionToScan => 'ローカル音楽をスキャンするには権限が必要です';

  @override
  String get rebuildTagDatabase => 'タグデータベースを再構築';

  @override
  String get rebuildDatabase => 'データベースを再構築';

  @override
  String get confirmRebuildDatabase =>
      'すべての楽曲タグ情報を手動で更新してもよろしいですか？カバーとメタデータの再読み込みに時間がかかる場合があります。';

  @override
  String get cancel => 'キャンセル';

  @override
  String get confirm => '確認';

  @override
  String get rebuildingDatabase => '楽曲タグデータベースを再構築中...';

  @override
  String get sortBy => '並び替え基準';

  @override
  String get sortOnlyThisFolder => 'このフォルダのみ';

  @override
  String get sortOrder => '並び順';

  @override
  String get title => 'タイトル';

  @override
  String get fileName => 'ファイル名';

  @override
  String get trackNumber => 'トラック番号';

  @override
  String get ascending => '昇順';

  @override
  String get descending => '降順';

  @override
  String get sortOnlyThisFolderHint => 'このフォルダだけ上の設定を使います';

  @override
  String get sortFollowsGlobalHint => 'このフォルダは全体の並び順に従います';

  @override
  String get visualizerSettings => '再生ページ設定';

  @override
  String get algorithm => 'スペクトラム';

  @override
  String get appearance => '外観';

  @override
  String get spectrumAppearanceGroup => 'スペクトラムの外観';

  @override
  String get spectrumAdvancedOptions => 'スペクトラムの詳細オプション';

  @override
  String get resetAlgorithm => 'アルゴリズムをリセット';

  @override
  String get resetAppearance => '外観をリセット';

  @override
  String get smoothing => 'スムージング';

  @override
  String get gravity => 'グラビティ';

  @override
  String get logScale => 'ログスケール';

  @override
  String get contrast => 'コントラスト';

  @override
  String get normalization => '正規化';

  @override
  String get multiplier => 'マルチプライヤ';

  @override
  String get skipHighFrequency => '高周波をスキップ';

  @override
  String get frequencyGroups => '周波数グループ';

  @override
  String get aggregationMode => '集約モード';

  @override
  String get opacity => '不透明度';

  @override
  String get enableGradient => 'グラデーションを有効化';

  @override
  String get startColor => '開始色';

  @override
  String get endColor => '終了色';

  @override
  String get gradientRangeStop1 => 'グラデーション範囲ストップ1';

  @override
  String get gradientRangeStop2 => 'グラデーション範囲ストップ2';

  @override
  String get gradientRepeatMode => 'グラデーションの繰り返しモード';

  @override
  String get color => '色';

  @override
  String get followCoverColor => 'カバー色に合わせる';

  @override
  String get selectColor => '色を選択';

  @override
  String get volume => '音量';

  @override
  String get clearQueue => 'キューをクリア';

  @override
  String get confirmClearQueue => '現在のキューをクリアしてもよろしいですか？';

  @override
  String get queueCleared => 'キューをクリアしました';

  @override
  String get locateCurrentSong => '現在の曲を探す';

  @override
  String get songNotInScannedFolders => '現在の曲はスキャンされたディレクトリにありません';

  @override
  String get remoteAlbumUnavailable =>
      'この曲のアルバムが見つかりませんでした。削除されたか、サーバーに接続できない可能性があります。';

  @override
  String get queue => 'キュー';

  @override
  String get queueEmpty => 'キューは空です';

  @override
  String selectedSongs(int count) {
    return '$count曲選択中';
  }

  @override
  String get unknownArtist => '不明なアーティスト';

  @override
  String deletedSongs(int count) {
    return '$count曲を削除しました';
  }

  @override
  String get delete => '削除';

  @override
  String get createPlaylist => 'プレイリストを作成';

  @override
  String get playlistName => 'プレイリスト名';

  @override
  String get enterPlaylistName => 'プレイリスト名を入力';

  @override
  String get playlistNameExists => 'プレイリスト名は既に存在します';

  @override
  String get renamePlaylist => 'プレイリスト名を変更';

  @override
  String get deletePlaylist => 'プレイリストを削除';

  @override
  String confirmDeletePlaylist(String name) {
    return 'プレイリスト\"$name\"を削除してもよろしいですか？';
  }

  @override
  String get deletePlaylists => 'プレイリストを削除';

  @override
  String confirmDeletePlaylists(int count) {
    return '選択した $count 個のプレイリストを削除してもよろしいですか？';
  }

  @override
  String playlistsDeleted(int count) {
    return '$count 個のプレイリストを削除しました';
  }

  @override
  String selectedPlaylistsCount(int count) {
    return '$count 個のプレイリストを選択中';
  }

  @override
  String get batchDelete => '一括削除';

  @override
  String get addToPlaylist => 'プレイリストに追加';

  @override
  String get selectAll => 'すべて選択';

  @override
  String get addToQueue => 'キューに追加';

  @override
  String get addedToQueue => 'キューに追加しました';

  @override
  String songCount(int count) {
    return '$count曲';
  }

  @override
  String addedToPlaylist(int count, String playlist) {
    return '$count曲を$playlistに追加しました';
  }

  @override
  String get createNewList => '新規リストを作成';

  @override
  String createdPlaylist(String name, int count) {
    return 'プレイリスト\"$name\"を作成し、$count曲を追加しました';
  }

  @override
  String get rename => '名前を変更';

  @override
  String get playlist => 'プレイリスト';

  @override
  String get mostPlayed => '最も再生された';

  @override
  String get recentlyPlayed => '最近再生した曲';

  @override
  String get recentlyAdded => '最近追加';

  @override
  String get recentlyReleased => '最近リリース';

  @override
  String get albums => 'アルバム';

  @override
  String get artists => 'アーティスト';

  @override
  String get mostPlayedDescription => '再生完了回数でランク付け';

  @override
  String get recentlyPlayedDescription => '最近の再生時間で並べ替え（ライブラリ外のファイルを含む）';

  @override
  String get recentlyAddedDescription => 'ライブラリに追加された日時順';

  @override
  String get allTime => '全期間';

  @override
  String get pastWeek => '過去1週間';

  @override
  String get pastMonth => '過去1ヶ月';

  @override
  String get past90Days => '過去90日間';

  @override
  String get noPlayHistory => '再生履歴はまだありません';

  @override
  String get noPlayHistoryInRange => 'この期間の再生履歴はありません';

  @override
  String get noRecentlyPlayedSongs => '再生履歴はありません';

  @override
  String get noRecentlyPlayedInRange => '指定された期間内に再生履歴はありません';

  @override
  String get noRecentlyAddedSongs => 'ライブラリに曲がまだありません';

  @override
  String get noRecentlyAddedInRange => 'この期間に追加された曲はありません';

  @override
  String get addedOn => '追加日';

  @override
  String get externalSourceTag => '外部';

  @override
  String get lastPlayed => '最終再生';

  @override
  String playCountLabel(int count) {
    return '$count回';
  }

  @override
  String get playAll => 'すべて再生';

  @override
  String get shufflePlay => 'シャッフル再生';

  @override
  String get noAlbums => 'アルバムが見つかりません';

  @override
  String get noArtists => 'アーティストが見つかりません';

  @override
  String get searchAlbums => 'アルバムまたはアーティストを検索';

  @override
  String get searchArtists => 'アーティストを検索';

  @override
  String get albumSort => '並び替え';

  @override
  String get sortArtistAsc => 'アーティスト名 昇順';

  @override
  String get sortTitleAsc => 'アルバムタイトル 昇順';

  @override
  String get sortTrackCount => '曲数';

  @override
  String get sortDuration => '合計時間';

  @override
  String get sortRecentAdded => '最近追加';

  @override
  String get sortAscending => '昇順';

  @override
  String get sortDescending => '降順';

  @override
  String get playNext => '次に再生';

  @override
  String get addToFavorites => 'お気に入りに追加';

  @override
  String get removeFromFavorites => 'お気に入りから削除';

  @override
  String get addToLocalFavorites => 'ローカルのお気に入り';

  @override
  String get addToCloudFavorites => 'クラウドのお気に入り';

  @override
  String get batchAddedToCloudFavorites => 'クラウドのお気に入りに追加しました';

  @override
  String get batchAddedToLocalFavorites => 'ローカルのお気に入りに追加しました';

  @override
  String get viewAlbumDetails => 'アルバムの詳細を表示';

  @override
  String get viewArtistDetails => 'アーティストの詳細を表示';

  @override
  String get openFileLocation => 'ファイルの場所を開く';

  @override
  String get copyAlbumTitle => 'アルバムタイトルをコピー';

  @override
  String get copyArtistName => 'アーティスト名をコピー';

  @override
  String albumCount(int count) {
    return '$count枚のアルバム';
  }

  @override
  String playlistCount(int count) {
    return '$count個のプレイリスト';
  }

  @override
  String get emptyList => 'リストは空です';

  @override
  String get dragToAddMusic => 'ファイルまたはフォルダをドラッグして音楽を追加';

  @override
  String get unknownAlbum => '不明なアルバム';

  @override
  String get managePlaylists => 'プレイリストを管理';

  @override
  String get createNewPlaylist => '新しいプレイリストを作成';

  @override
  String get defaultList => 'デフォルトリスト';

  @override
  String get playbackMode => '再生モード';

  @override
  String get playbackOptions => '再生オプション';

  @override
  String get setVisualizerDisplay => 'ビジュアライザ表示を設定';

  @override
  String get noPlaybackContent => '再生コンテンツがありません';

  @override
  String get file => 'ファイル';

  @override
  String get play => '再生';

  @override
  String get list => 'ライブラリ';

  @override
  String get queueTab => 'キュー';

  @override
  String get more => 'その他';

  @override
  String get settings => '設定';

  @override
  String get themeMode => 'テーマ';

  @override
  String get themeModeSystem => 'システムに従う';

  @override
  String get themeModeLight => 'ライト';

  @override
  String get themeModeDark => 'ダーク';

  @override
  String get iconStyle => 'アイコンスタイル';

  @override
  String get iconStyleDesktop => 'デスクトップ';

  @override
  String get iconStyleMobile => 'モバイル';

  @override
  String get themeColor => 'テーマカラー';

  @override
  String get customThemeColor => 'カスタムテーマカラー';

  @override
  String get themeColorMikuTeal => '初音ミクグリーン';

  @override
  String get themeColorClassicBlue => 'クラシックブルー';

  @override
  String get themeColorIrisPurple => 'アイリスパープル';

  @override
  String get themeColorViolet => 'バイオレット';

  @override
  String get themeColorSakuraPink => 'サクラピンク';

  @override
  String get themeColorCoralOrange => 'コーラルオレンジ';

  @override
  String get themeColorAmberGold => 'アンバーゴールド';

  @override
  String get themeColorForestGreen => 'フォレストグリーン';

  @override
  String get themeColorAuroraCyan => 'オーロラシアン';

  @override
  String get themeColorCrimsonRed => 'クリムゾンレッド';

  @override
  String get themeColorSlateGrey => 'スレートグレー';

  @override
  String get immersiveTabBar => '没入型ナビゲーションバー';

  @override
  String get immersiveTabBarDescription =>
      '再生画面で下部ナビゲーションバーを非表示にし、下部スペースを広く使います';

  @override
  String get collapseButtonsInLandscapeLyrics => '横画面歌詞モードでボタンを折りたたむ';

  @override
  String get collapseButtonsInLandscapeLyricsDescription =>
      '横画面歌詞モードで7つのボタン行を折りたたみ、タイトルを左揃えにして右側にアクションボタンを追加します';

  @override
  String get expandPortraitLyricsControlsOnScroll => '縦画面歌詞スクロール時に操作パネルを展開';

  @override
  String get expandPortraitLyricsControlsOnScrollDescription =>
      '縦画面の歌詞モードでスクロール時に下部の再生コントロールと進行バーを展開します';

  @override
  String get floatingDockScrollCollapse => 'スクロールでドックを折りたたむ';

  @override
  String get floatingDockScrollCollapseDescription =>
      '下にスクロールするとドックを折りたたみ、1 行のミニプレーヤーのみを表示します。上にスクロールするか、リストの先頭・末尾に到達すると自動的に展開します。オフにするとドックは常に展開されたままになります。';

  @override
  String get sampleStride => 'サンプルストライド';

  @override
  String get sampleStrideDescription => '値が大きいとスキャンは速いが波形精度が低下（デフォルト: 4）';

  @override
  String get waveformSegments => '波形セグメント数';

  @override
  String get waveformSegmentsDescription => '表示する波形バーの数（デフォルト: 80）';

  @override
  String get showDeveloperOptions => '開発者オプションを表示';

  @override
  String get playbackBackground => '再生背景';

  @override
  String get playbackRadialGradient => '中央ダークグラデーション';

  @override
  String get blurIntensity => 'ブラー強度';

  @override
  String get blurredArtwork => 'ブラーアートワーク（デフォルト）';

  @override
  String get dynamicMesh => 'ダイナミックメッシュ';

  @override
  String get dynamicMeshV2 => 'ダイナミックメッシュ v2';

  @override
  String get meshFlowEdgeStyle => 'エッジスタイル';

  @override
  String get meshFlowEdgeStyleRandom => 'ランダム交互';

  @override
  String get meshFlowEdgeStyleSoft => 'ソフト＆拡散';

  @override
  String get meshFlowEdgeStyleSharp => 'シャープ＆プリズム';

  @override
  String get solidColor => '単色';

  @override
  String get customImage => 'カスタム画像';

  @override
  String get blendedArtwork => 'ブレンドアートワーク';

  @override
  String get blendedArtworkRequirementHint =>
      'デスクトップでは横長のワイドウィンドウ、モバイルでは分割表示以外のワイド画面フルスクリーン時に有効になります。それ以外の場合はぼかしアートワークに自動的に戻ります。';

  @override
  String get presetColors => 'プリセット色';

  @override
  String get customColor => 'カスタム色';

  @override
  String get uploadImage => '画像を選択';

  @override
  String get normalOpacity => '通常時暗色レイヤーの不透明度';

  @override
  String get autoDarkLayer => '自動ダークレイヤー';

  @override
  String get autoDarkLayerDesc => '背景色の明度に応じて暗色レイヤーを自動調整します';

  @override
  String get lyricsOpacity => '歌詞表示時暗色レイヤーの不透明度';

  @override
  String get chooseImageError => '画像の選択に失敗しました';

  @override
  String get noImageSelected => '画像が選択されていません';

  @override
  String get unknown => '不明';

  @override
  String get playlistModeSingle => '単曲';

  @override
  String get playlistModeSingleLoop => '単曲ループ';

  @override
  String get playlistModeQueue => 'キュー';

  @override
  String get playlistModeQueueLoop => 'キュー繰り返し';

  @override
  String get playlistModeAutoQueueLoop => '自動キュー繰り返し';

  @override
  String get visualizer => 'ビジュアライザ';

  @override
  String get previous => '前へ';

  @override
  String get next => '次へ';

  @override
  String get pause => '一時停止';

  @override
  String get autoMode => 'オートモード';

  @override
  String get advancedOptions => '詳細オプション';

  @override
  String get spectrumQuantity => 'スペクトラム数';

  @override
  String get speed => '速度';

  @override
  String get quantityHigh => '高';

  @override
  String get quantityMedium => '中';

  @override
  String get quantityLow => '低';

  @override
  String get speedFast => '速い';

  @override
  String get speedMedium => '中';

  @override
  String get speedSlow => '遅い';

  @override
  String get portraitFrequencyGroups => '縦画面の周波数グループ数';

  @override
  String get landscapeFrequencyGroups => '横画面の周波数グループ数';

  @override
  String get portraitGap => '縦画面のギャップ';

  @override
  String get landscapeGap => '横画面のギャップ';

  @override
  String get enableWaveformProgressBar => '波形プログレスバーを有効化';

  @override
  String get enableWaveformProgressBarDescription => '標準スライダーの代わりに全曲波形を使用';

  @override
  String get playbackElementsGroup => 'インターフェース要素';

  @override
  String get progressBarStyle => 'プログレスバーのスタイル';

  @override
  String get progressBarStyleDescription => '再生プログレスバーの表示スタイルを選択';

  @override
  String get progressBarStyleStandard => '標準スライダー';

  @override
  String get progressBarStyleFullWaveform => 'フル波形（静止）';

  @override
  String get progressBarStyleScrollingWaveform => 'スクロール波形';

  @override
  String get showPlaybackAudioInfo => 'オーディオスペック情報を表示';

  @override
  String get showPlaybackAudioInfoDescription =>
      '再生コントロールの下にオーディオ形式、サンプリングレート、ビットレートなどを表示します';

  @override
  String get showSongRating => '曲の評価を表示';

  @override
  String get showSongRatingDescription => '再生ページのジャケット左下に 5 段階の評価スターを表示します';

  @override
  String get playbackCoverDisplayMode => 'ジャケット表示モード';

  @override
  String get playbackCoverDisplayModeDescription =>
      '1:1 以外のジャケット画像をカルーセル内に合わせる方法を選択します';

  @override
  String get playbackCoverDisplayModeContain => '全体を表示';

  @override
  String get playbackCoverDisplayModeCover => '中央で切り抜き';

  @override
  String get topDragHandleSectionTitle => '上部インジケーターバー';

  @override
  String get showPlaybackTopDragHandle => '上部ドラッグバーを表示';

  @override
  String get showPlaybackTopDragHandleDescription =>
      '再生画面の上部にプルダウン折りたたみバーを表示します';

  @override
  String get playbackStatusBarMode => '再生画面のステータスバー';

  @override
  String get playbackStatusBarModeDescription =>
      '再生画面を開いたときのモバイル上部ステータスバーの表示方法を設定します';

  @override
  String get playbackStatusBarLandscapeOnly => '横向きのみ非表示';

  @override
  String get playbackStatusBarAlwaysHide => '常に非表示';

  @override
  String get playbackStatusBarAlwaysShow => '常に表示';

  @override
  String get waveformLongPressSeekSpeed => '波形長押し早送り速度';

  @override
  String get waveformLongPressSeekSpeedDescription =>
      'スクロール波形プログレスバーを長押しした時の早送り再生速度（×）';

  @override
  String get enableWaveformLongPressSeek => '波形長押し早送りを有効化';

  @override
  String get enableWaveformLongPressSeekDescription =>
      'スクロール波形プログレスバーを長押しして早送り再生を有効にします';

  @override
  String get clearWaveformCache => '全曲波形キャッシュをクリア';

  @override
  String get clearWaveformCacheDescription => 'データベース内の波形キャッシュを削除して再計算します';

  @override
  String get waveformCacheCleared => '波形キャッシュをクリアしました';

  @override
  String get storageAndCache => 'ストレージとキャッシュ';

  @override
  String get remoteAudioCache => 'リモート音声キャッシュ';

  @override
  String get remoteAudioCacheDescription =>
      'Navidrome および WebDAV の再生とプリフェッチ用のローカルキャッシュ';

  @override
  String get remoteCacheLimit => 'リモートキャッシュ上限';

  @override
  String get remotePrefetchCount => 'リモート曲の事前読み込み数';

  @override
  String get remotePrefetchCountDescription =>
      'スムーズな再生のために再生キューの後続曲を事前にダウンロードします';

  @override
  String get clearRemoteCache => 'リモートキャッシュをクリア';

  @override
  String get remoteCacheCleared => 'リモートキャッシュをクリアしました';

  @override
  String get unlimited => '無制限';

  @override
  String get off => 'オフ';

  @override
  String get randomMode => 'ランダムモード';

  @override
  String get randomHistory => 'ランダム履歴';

  @override
  String get randomRange => 'ランダム範囲';

  @override
  String get randomMethod => 'ランダム方式';

  @override
  String get currentQueue => '現在のキュー';

  @override
  String get globalRange => '全体（全プレイリスト）';

  @override
  String get completeRandom => '完全ランダム';

  @override
  String get shuffleRandom => 'シャッフルランダム';

  @override
  String get randomQueue => 'ランダムキュー';

  @override
  String get notSelected => '音楽が選択されていません';

  @override
  String get saveTagsToFile => 'タグをファイルに保存';

  @override
  String get saveCurrentTagsToFile => '現在の曲のタグをファイルに保存';

  @override
  String get saveQueueTagsToFile => 'キューの全タグをファイルに保存';

  @override
  String get tagsSaved => 'タグを保存しました';

  @override
  String tagsSavedCount(Object count) {
    return 'タグを保存しました（$count曲）';
  }

  @override
  String get tagsSaveFailed => 'タグの保存に失敗しました';

  @override
  String tagsSaveFailedCount(Object count) {
    return '$count曲の保存に失敗しました';
  }

  @override
  String unsupportedFormat(Object count) {
    return '$count 曲はタグを書き込めない形式です';
  }

  @override
  String get unsupportedFormatSingle => 'このフォーマットはタグの書き込みに対応していません';

  @override
  String get savingTags => 'タグを保存中...';

  @override
  String get noModifiedTagsToSave => '保存する変更済みタグはありません';

  @override
  String get clearPlaylist => 'リストをクリア';

  @override
  String confirmClearPlaylist(String name) {
    return 'プレイリスト「$name」のすべての曲を消去してもよろしいですか？';
  }

  @override
  String get copyTitle => 'タイトルをコピー';

  @override
  String get transcodeAction => 'トランスコード';

  @override
  String get transcodeSectionTitle => 'オーディオトランスコード';

  @override
  String get transcodeSectionDescription => 'オーディオ変換のデフォルト出力形式と品質プリセットを設定します。';

  @override
  String get transcodeDefaultFormat => 'デフォルト出力形式';

  @override
  String get transcodeDefaultQuality => 'デフォルト品質プリセット';

  @override
  String get transcodeTitle => 'オーディオトランスコード';

  @override
  String transcodeSongCount(int count) {
    return '$count曲';
  }

  @override
  String transcodeCompletedCount(int count) {
    return '$countファイルをトランスコードしました';
  }

  @override
  String transcodeCompletedWithFailures(int success, int total, int failed) {
    return '$success/$totalファイルをトランスコード完了、$failed失敗';
  }

  @override
  String get transcodeFailedGeneric => 'トランスコードに失敗しました';

  @override
  String get transcodePreparing => 'トランスコードを準備中...';

  @override
  String transcodeProgress(int current, int total) {
    return 'トランスコード中 $current/$total';
  }

  @override
  String get transcoding => 'トランスコード中...';

  @override
  String get startTranscode => 'トランスコード開始';

  @override
  String transcodeEngine(Object engine) {
    return 'エンジン: $engine';
  }

  @override
  String get transcodeUsingSystemFfmpeg => 'システムのPATHからffmpegを使用しています。';

  @override
  String transcodeUsingCustomFfmpeg(Object path) {
    return 'カスタムffmpegを使用: $path';
  }

  @override
  String get transcodeFormat => '出力形式';

  @override
  String get transcodeQualityPreset => '品質プリセット';

  @override
  String get transcodeQualityLow => '低';

  @override
  String get transcodeQualityMedium => '中';

  @override
  String get transcodeQualityHigh => '高';

  @override
  String get transcodeQualityExtreme => '最高';

  @override
  String get transcodeLosslessPresetHint => 'このロスレス形式では品質段階やビットレートモードは使用しません。';

  @override
  String get transcodeAdvancedOptions => '詳細オプション';

  @override
  String get transcodeAdvancedCustomized => '詳細パラメータがカスタマイズされました';

  @override
  String get transcodeAdvancedFollowingPreset => '詳細パラメータは現在のプリセットに従います';

  @override
  String get transcodeLosslessAdvancedHint => 'このロスレス形式ではソース保持オプションのみ利用可能です。';

  @override
  String get transcodeBitRateInvalid => '有効なビットレートを入力してください';

  @override
  String get transcodeBitRate => 'ビットレート';

  @override
  String get transcodeBitRateMode => 'ビットレートモード';

  @override
  String get transcodeEncodingEngine => 'エンコーディングエンジン';

  @override
  String get transcodeSystemEncoder => 'Media3（システム）';

  @override
  String get transcodeFfmpegRustEncoder => 'FFmpeg（Rust）';

  @override
  String get transcodeAacEncoder => 'AACエンコーダ';

  @override
  String get transcodeSampleRate => 'サンプルレート';

  @override
  String get transcodeChannels => 'チャンネル';

  @override
  String get transcodeResetToPreset => '現在のプリセットにリセット';

  @override
  String get transcodeResetLosslessOptions => 'ロスレスオプションをリセット';

  @override
  String get transcodeOutputDirectory => '出力ディレクトリ';

  @override
  String get transcodeOutputPreview => 'プレビュー';

  @override
  String get transcodeChooseDirectory => 'ディレクトリを選択';

  @override
  String get transcodeUseSourceDirectory => 'ソースディレクトリを使用';

  @override
  String get transcodeKeepSource => 'ソースを保持';

  @override
  String get transcodeMono => 'モノラル';

  @override
  String get transcodeStereo => 'ステレオ';

  @override
  String get openFolderLocation => 'フォルダの場所を開く';

  @override
  String get songTagsSavedToSourceFileAndApp => '楽曲タグをソースファイルとアプリに保存しました';

  @override
  String get songTagsSavedToApp => '楽曲タグをアプリに保存しました';

  @override
  String get durationZero => '0:00';

  @override
  String get generateLyrics => '歌詞を生成';

  @override
  String get generateTimeline => 'タイムラインを生成';

  @override
  String get convertToKaraoke => '単語ごとの歌詞に変換';

  @override
  String get queueGenerateLyrics => '歌詞生成をキューに入れる';

  @override
  String get pauseAutoScroll => '自動スクロールを一時停止';

  @override
  String get resumeAutoScroll => '自動スクロールを再開';

  @override
  String get returnToCurrentLine => '現在の行に戻る';

  @override
  String get translateLyrics => '歌詞を翻訳';

  @override
  String get switchTranslationLanguage => '翻訳言語を切り替え';

  @override
  String get translateToOtherLanguage => '他の言語に翻訳…';

  @override
  String get translationFollowGlobalSetting => '全体設定に従う';

  @override
  String get clearLyricsCache => '現在の歌詞キャッシュをクリア';

  @override
  String get clearTranslationCache => '現在の翻訳キャッシュをクリア';

  @override
  String get requery => '再クエリ';

  @override
  String get sleepTimerTitle => 'スリープタイマー';

  @override
  String get sleepTimerDescription => 'カウントダウンを選択すると、時間経過後に再生が一時停止します。';

  @override
  String get sleepTimerRunningTitle => 'スリープタイマー動作中';

  @override
  String get sleepTimerRunningDescription => 'カウントダウン終了時に自動的に再生を一時停止します。';

  @override
  String get sleepTimerStopAfterCurrentSong => '最後の曲の終了後に停止';

  @override
  String get remainingTime => '残り時間';

  @override
  String get startCountdown => 'カウントダウン開始';

  @override
  String get end => '終了';

  @override
  String get equalizer => 'イコライザ';

  @override
  String get equalizerEnabledStatus => '高忠実度調整が有効です';

  @override
  String get equalizerDisabledStatus => '無効';

  @override
  String get eqPresetFlat => 'フラット';

  @override
  String get eqPresetPop => 'ポップ';

  @override
  String get eqPresetRock => 'ロック';

  @override
  String get eqPresetVocal => 'ボーカル';

  @override
  String get eqPresetBassBoost => '低音強調';

  @override
  String get eqPresetElectronic => 'エレクトロニック';

  @override
  String get eqPresetJazz => 'ジャズ';

  @override
  String get eqPresetClassical => 'クラシック';

  @override
  String get eqPresetAcoustic => 'アコースティック';

  @override
  String get eqPresetDance => 'ダンス';

  @override
  String get eqPresetHifi => 'Hi-Fi';

  @override
  String get eqPresets => 'イコライザープリセット';

  @override
  String get customPresets => 'カスタムプリセット';

  @override
  String get builtInPresets => '内蔵プリセット';

  @override
  String get saveAsPreset => 'プリセットとして保存';

  @override
  String get saveCurrentAsPreset => '現在の設定を新規プリセットとして保存';

  @override
  String get enterPresetName => 'プリセット名を入力';

  @override
  String get presetName => 'プリセット名';

  @override
  String get presetNameAlreadyExists => 'このプリセット名は既に存在します';

  @override
  String get presetNameCannotBeEmpty => 'プリセット名を入力してください';

  @override
  String get presetSaved => 'プリセットを保存しました';

  @override
  String get updatePreset => 'プリセットを更新';

  @override
  String get presetUpdated => 'プリセットを更新しました';

  @override
  String get renamePreset => 'プリセット名を変更';

  @override
  String get presetRenamed => 'プリセット名を変更しました';

  @override
  String get saveAsNewPreset => '新規プリセットとして保存';

  @override
  String get updateWithCurrentSettings => '現在の設定で上書き';

  @override
  String get modified => '変更あり';

  @override
  String get deletePreset => 'プリセットを削除';

  @override
  String get deletePresetConfirm => 'このプリセットを削除してもよろしいですか？';

  @override
  String get custom => 'カスタム';

  @override
  String get noCustomPresets => 'カスタムプリセットはありません';

  @override
  String get savePresetPrompt => '現在のEQゲイン、バスブースト、プリアンプゲインを保存します';

  @override
  String get effects => 'エフェクト';

  @override
  String get playbackSpeed => '再生速度';

  @override
  String get playbackSpeedLimit5x => '5倍速上限';

  @override
  String get normal => '通常';

  @override
  String get bassBoost => 'バスブースト';

  @override
  String get preampGain => 'プリアンプゲイン';

  @override
  String get reset => 'リセット';

  @override
  String get close => '閉じる';

  @override
  String get timelineAdjustmentTitle => 'タイムライン調整';

  @override
  String get timelineAdjustmentDescription => '右にドラッグすると歌詞が遅れ、左にドラッグすると早くなります。';

  @override
  String timelineOffsetEarlier(Object seconds) {
    return '$seconds秒早い';
  }

  @override
  String timelineOffsetLater(Object seconds) {
    return '$seconds秒遅い';
  }

  @override
  String get timelineOffsetCurrent => '現在のオフセット: 0.0秒';

  @override
  String get timelineMaxRangeLabel => '最大範囲（秒）';

  @override
  String get timelineApplyToLyrics => '歌詞に保存';

  @override
  String get timelineAppliedToLyrics => 'オフセットを歌詞に書き込み、0 にリセットしました';

  @override
  String get enterAcoustidApiKeyTitle => 'AcoustID APIキーを入力';

  @override
  String get acoustidApiKeyDescription =>
      '音声フィンガープリントに使用されます。空白のままにすると内蔵のデフォルトキーが復元されます。';

  @override
  String get acoustidApiKeyHint => 'AcoustID APIキーを貼り付け';

  @override
  String get apiKey => 'APIキー';

  @override
  String get save => '保存';

  @override
  String get enterLyricsTitle => '歌詞を入力';

  @override
  String get lyricsInputHint => 'ここに歌詞を貼り付けるか入力してください。複数行テキストに対応しています。';

  @override
  String get enterGoogleAiStudioApiKeyTitle => 'Google AI Studio APIキーを入力';

  @override
  String get googleAiStudioApiKeyDescription =>
      'Google AI Studioでの歌詞生成、タイムライン生成、翻訳に使用されます。';

  @override
  String get pasteGoogleAiStudioApiKey => 'Google AI Studio APIキーを貼り付け';

  @override
  String get enterOpenRouterApiKeyTitle => 'OpenRouter APIキーを入力';

  @override
  String get openRouterApiKeyDescription =>
      'OpenRouterでの歌詞生成、タイムライン生成、歌詞翻訳に使用されます。';

  @override
  String get pasteOpenRouterApiKey => 'OpenRouter APIキーを貼り付け';

  @override
  String get enterGeminiApiKeyTitle => 'Gemini APIキーを入力';

  @override
  String get geminiApiKeyDescription => '歌詞の翻訳に使用されます。';

  @override
  String get pasteGeminiApiKey => 'Gemini APIキーを貼り付け';

  @override
  String get testConnection => '接続テスト';

  @override
  String get enterApiKey => 'APIキーを入力してください。';

  @override
  String get testingConnection => '接続をテスト中...';

  @override
  String get getKey => 'キーを取得';

  @override
  String get editTagsAction => 'タグを編集';

  @override
  String get editSongTagsTitle => '楽曲タグを編集';

  @override
  String get changeArtwork => 'カバーを変更';

  @override
  String get chooseFromPhotos => '写真から選択';

  @override
  String get chooseFromFiles => 'ファイルから選択';

  @override
  String get clearArtwork => 'カバーをクリア';

  @override
  String get exportArtwork => 'カバーをエクスポート';

  @override
  String get exportArtworkSuccess => 'カバーをエクスポートしました';

  @override
  String get exportArtworkFailed => 'カバーのエクスポートに失敗しました';

  @override
  String get importArtwork => 'アートワークをインポート';

  @override
  String get importArtworkSuccess => 'アートワークをインポートしました';

  @override
  String get importArtworkFailed => 'アートワークのインポートに失敗しました';

  @override
  String get editSongTagsDescription =>
      '変更内容はソースファイルに書き戻されます。書き込めない形式の場合はアプリ内にのみ保存されます。';

  @override
  String get artistLabel => 'アーティスト';

  @override
  String get albumArtistLabel => 'アルバムアーティスト';

  @override
  String get albumLabel => 'アルバム';

  @override
  String get trackNumberLabel => 'トラック番号';

  @override
  String get trackNumberMustBeInteger => 'トラック番号は整数である必要があります';

  @override
  String get genreLabel => 'ジャンル';

  @override
  String get yearLabel => '年';

  @override
  String get yearMustBeInteger => '年は整数である必要があります';

  @override
  String get genresSeparatorHint => '複数のジャンルはカンマで区切ります';

  @override
  String get leaveBlankKeepsCurrentValue => '空白にするとこのフィールドをクリアします';

  @override
  String get currentFileFormatCannotWriteBack =>
      'このファイル形式はソースファイルへの書き戻しをサポートしていません。変更はアプリ内のみ保存できます。';

  @override
  String get leaveBlankDoesNotClearOriginalValue =>
      'ヒント: フィールドを空白にするとその値がクリアされます。';

  @override
  String get saveToApp => 'アプリに保存';

  @override
  String get saveToSourceFileAndApp => 'ソースファイルとアプリに保存';

  @override
  String get saveToSourceFileFailed =>
      'ソースファイルへの保存に失敗しました。ファイル形式が書き込みに対応していること、ファイルが使用中でないことを確認してください。';

  @override
  String get fileOccupiedByOtherApp => 'ファイルが別のアプリに使用されているため書き込めません';

  @override
  String get saveFailed => '保存に失敗しました。後でもう一度お試しください。';

  @override
  String get batchEditSongTagsTitle => '楽曲タグの一括編集';

  @override
  String get batchEditSongTagsDescription =>
      '変更内容はソースファイルに書き戻されます。書き込めない形式の場合はアプリ内にのみ保存されます。<keep> のフィールドは元の値を保持します。';

  @override
  String get keepFieldHint => 'ヒント: <keep> の属性は各曲の元の値を保持します';

  @override
  String get multipleArtworkKeep => '各曲の元のカバーを保持';

  @override
  String tagSavePartiallyWritten(int written, int appOnly) {
    return '$written 曲をソースファイルに書き戻し、$appOnly 曲はアプリ内にのみ保存しました';
  }

  @override
  String batchSongTagsSavedToApp(int count) {
    return '$count 曲のタグをアプリに保存しました';
  }

  @override
  String batchSongTagsSavedToSourceFileAndApp(int count) {
    return '$count 曲のタグを元ファイルとアプリに保存しました';
  }

  @override
  String apiKeySaved(Object provider) {
    return '$provider APIキーを保存しました';
  }

  @override
  String get apiKeySavedAcoustid => 'AcoustID APIキーを保存しました';

  @override
  String get generalSectionTitle => '画面と動作';

  @override
  String get generalSectionDescription =>
      '外観、再生インタラクション、およびウィンドウとシステムの動作を設定します。';

  @override
  String get uiAppearanceGroup => '外観と表示';

  @override
  String get playbackBehaviorGroup => '再生とインタラクション';

  @override
  String get systemWindowBehaviorGroup => 'ウィンドウとシステム動作';

  @override
  String get interfaceLanguage => 'インターフェース言語';

  @override
  String get interfaceLanguageDescription => 'アプリケーションの表示言語を選択します。';

  @override
  String get scanSectionTitle => 'スキャン';

  @override
  String get scanSectionDescription =>
      'これらのオプションはライブラリスキャンがオーディオファイルを処理する方法を制御します。';

  @override
  String get skipShortAudioDuringScan => 'スキャン中に短い音声をスキップ';

  @override
  String get skipShortAudioDuringScanDescription => 'しきい値より短い音声はライブラリに追加されません。';

  @override
  String get shortAudioScanThreshold => '短い音声のしきい値';

  @override
  String get shortAudioScanThresholdDescription => 'この時間より短いファイルはスキップされます。';

  @override
  String shortAudioScanThresholdValue(Object seconds) {
    return '$seconds秒';
  }

  @override
  String get shortcutSettingsTitle => 'カスタムショートカット';

  @override
  String get shortcutSettingsDescription =>
      'クリックしてプレイヤー操作のショートカットキーを再設定して保存します。';

  @override
  String get shortcutPhysicalKeyboardHint =>
      'ショートカットは外付け物理キーボード（BluetoothやMagic Keyboardなど）向けです。';

  @override
  String get edit => '編集';

  @override
  String get done => '完了';

  @override
  String get lyricsSectionTitle => '歌詞';

  @override
  String get lyricsSectionDescription =>
      '歌詞表示、デスクトップ歌詞、保存方法、バックアップ、AI 歌詞サービスを設定します。';

  @override
  String get lyricsTranslationTargetLanguageLabel => '翻訳対象言語';

  @override
  String get lyricsTranslationTargetLanguageDescription =>
      'デフォルトではシステム言語に従います。手動で選択も可能です。';

  @override
  String get lyricsSaveMethodLabel => '歌詞の保存場所';

  @override
  String get lyricsSaveMethodDescription => 'ファイル書き込み時の歌詞の保存場所を選択します。';

  @override
  String get lyricsSaveMethodOriginal => '元の場所';

  @override
  String get lyricsSaveMethodEmbedded => '埋め込み';

  @override
  String get lyricsSaveMethodLrcFile => 'LRCファイル';

  @override
  String get lyricsStyleLabel => '歌詞スタイル';

  @override
  String get lyricsStyleDescription => '歌詞パネルの表示スタイルを選択します。';

  @override
  String get lyricsStyleTraditional => 'デフォルト';

  @override
  String get lyricsStyleApple => '行ごとフォーカス';

  @override
  String get lyricsLatinFontLabel => '歌詞英数字フォント';

  @override
  String get lyricsLatinFontDescription => '歌詞内の英数字および記号に使用する表示フォントを設定します。';

  @override
  String get lyricsCjkFontLabel => '歌詞日本語/CJKフォント';

  @override
  String get lyricsCjkFontDescription => '歌詞内の日本語・漢字等のCJK文字に使用する表示フォントを設定します。';

  @override
  String get customFontOption => 'カスタムフォント...';

  @override
  String get customFontDialogTitle => 'フォント名を入力';

  @override
  String get customFontDialogHint => '例: 游ゴシック / Inter / Fira Code';

  @override
  String get selectLyricsFont => '歌詞フォントを選択';

  @override
  String get systemFonts => 'システムフォント';

  @override
  String get recommendedFonts => 'おすすめプリセット';

  @override
  String get cjkFonts => 'CJK/日本語フォント';

  @override
  String get latinFonts => '欧文フォント';

  @override
  String get allFonts => 'すべてのフォント';

  @override
  String get searchFontHint => 'フォント名またはエイリアスを検索...';

  @override
  String get lyricsFontPreview => 'フォントプレビュー';

  @override
  String get defaultFontOption => 'デフォルト（システムに従う）';

  @override
  String get importFontFile => 'フォントファイルをインポート';

  @override
  String get importedFonts => 'インポート済みフォント';

  @override
  String get noImportedFontsHint =>
      'インポートされたフォントはありません。下のボタンからローカルの .ttf / .otf フォントをインポートしてください';

  @override
  String deleteFontConfirm(String name) {
    return 'フォント \"$name\" を削除してもよろしいですか？';
  }

  @override
  String get fontImportSuccess => 'フォントをインポートしました';

  @override
  String get fontImportFailed => 'フォントのインポートに失敗しました';

  @override
  String get resumeLyricsSync => '歌詞の同期を再開';

  @override
  String get followSystemLanguage => 'システムに従う';

  @override
  String get autoSwitchLyricsProvider => '歌詞プロバイダを自動切替';

  @override
  String get autoSwitchLyricsProviderEnabledDesc =>
      '最初にGoogle AI Studioを試します。プライマリとフォールバックの両モデルが429または5xxエラーで失敗した場合、自動的にOpenRouterに切り替えて試行を継続します。';

  @override
  String get autoSwitchLyricsProviderDisabledDesc =>
      '自動切替を有効にするには、Google AI StudioとOpenRouterの両方のAPIキーが必要です。';

  @override
  String get lyricsAiProviderTitle => '歌詞AIプロバイダ';

  @override
  String get lyricsAiProviderDescription =>
      '歌詞生成とタイムライン生成にのみ影響します。翻訳は常にGoogle AI Studioを使用します。';

  @override
  String get googleAiStudioApiKeySaved => 'Google AI Studio APIキーを保存しました';

  @override
  String get googleAiStudioApiKeyMissing =>
      'Google AI Studio APIキーがまだ保存されていません。歌詞生成とタイムライン生成時に最初にプロンプトが表示されます。';

  @override
  String get openRouterApiKeySaved => 'OpenRouter APIキーを保存しました';

  @override
  String get openRouterApiKeyMissing =>
      'OpenRouter APIキーがまだ保存されていません。歌詞生成とタイムライン生成時に最初にプロンプトが表示されます。';

  @override
  String get apiKeySavedStatus => '保存済み';

  @override
  String get apiKeyMissingStatus => '未入力';

  @override
  String get platformApiKeysSectionTitle => 'プラットフォームAPIキー';

  @override
  String get fill => '入力';

  @override
  String get modify => '変更';

  @override
  String get geminiModelsSectionTitle => 'モデルを選択';

  @override
  String get geminiModelsSectionDescription =>
      'これらのモデルはGoogle AI Studioでの歌詞生成、タイムライン生成、歌詞翻訳に使用されます。';

  @override
  String get primaryModelLabel => 'プライマリモデル';

  @override
  String get backupModelLabel => 'フォールバックモデル';

  @override
  String get translationModelLabel => '翻訳モデル';

  @override
  String get fetching => '取得中...';

  @override
  String get fetchModelList => 'モデル一覧を取得';

  @override
  String get restoreDefault => 'デフォルトに戻す';

  @override
  String get acoustidSectionTitle => 'フィンガープリンティング';

  @override
  String get acoustidApiKeyTitle => 'AcoustID APIキー';

  @override
  String get acoustidApiKeyHelp =>
      'AcoustIDは音声フィンガープリントに使用されます。ご自身のAPIキーの使用をお勧めします。';

  @override
  String get acoustidApiKeySaved => 'AcoustID APIキーを保存しました';

  @override
  String get acoustidApiKeyDefault =>
      '現在内蔵のデフォルトキーを使用中です。ご自身のキーに置き換えることをお勧めします。';

  @override
  String get applyForApiKey => 'APIキーを申請: https://acoustid.org/new-application';

  @override
  String get queueTabBarFavoriteAdded => 'お気に入りに追加しました';

  @override
  String get queueTabBarFavoriteRemoved => 'お気に入りから削除しました';

  @override
  String get tagCompletion => 'タグ補完';

  @override
  String get tagCompletionDescription => 'AcoustIDとMusicBrainzの結果でタグを一致させます';

  @override
  String get goToSettings => '設定へ';

  @override
  String get searchReleaseTitles => 'リリースタイトルを検索';

  @override
  String get closeSearch => '検索を閉じる';

  @override
  String get refreshResults => '結果を更新';

  @override
  String get filterMusicBrainzReleaseTitle => 'MusicBrainzリリースタイトルをフィルタ';

  @override
  String get clearSearch => '検索をクリア';

  @override
  String get localTitle => 'ローカルタイトル';

  @override
  String get queryConditions => 'クエリ条件';

  @override
  String get musicBrainzLoading => 'MusicBrainzを読み込み中';

  @override
  String get musicBrainzLoadingWithResults => '既存の結果はパネルに残ります';

  @override
  String get musicBrainzLoadingHint => 'お待ちください';

  @override
  String get musicBrainzQueryFailed => 'MusicBrainzクエリが失敗しました';

  @override
  String get musicBrainzNetworkErrorHint =>
      'リクエストに失敗しました。通常はネットワークの不安定さ、タイムアウト、またはサーバー拒否が原因です。後で再試行してください。';

  @override
  String get musicBrainzFilteredEmptyHint =>
      '現在のフィルタ条件では、そのキーワードを含むリリースタイトルは見つかりませんでした。';

  @override
  String get musicBrainzEmptyHint =>
      'MusicBrainzは利用可能な結果を返しませんでした。タイトル、アーティスト、またはアルバムのフィルタを緩めてみてください。';

  @override
  String get musicBrainzEmptyMoreCompleteHint =>
      '後で再試行するか、現在のタイトルまたはアーティスト情報がより完全であることを確認してください。';

  @override
  String get retry => '再試行';

  @override
  String get noMatchingRelease => '一致するリリースが見つかりません';

  @override
  String get noMatchingResults => '一致する結果がありません';

  @override
  String get networkConnectionFailed => 'ネットワーク接続に失敗しました';

  @override
  String get searchAgain => 'もう一度検索';

  @override
  String get acoustidRecognitionRecords => 'AcoustID認識レコード';

  @override
  String get musicBrainzRecordings => 'MusicBrainzレコーディング';

  @override
  String get noExpandableReleaseGroups => '展開可能なリリースグループがありません';

  @override
  String get noExpandableReleases => '展開可能なリリースがありません';

  @override
  String get noMatchingResultHint =>
      '後で再試行するか、現在のタイトルまたはアーティスト情報がより完全であることを確認してください。';

  @override
  String releaseCountLabel(int count) {
    return '$count件のリリース';
  }

  @override
  String recordingCountLabel(int count) {
    return '$count件のレコーディング';
  }

  @override
  String trackCountShort(int count) {
    return '$countトラック';
  }

  @override
  String scoreLabel(int score) {
    return 'スコア $score';
  }

  @override
  String matchScoreLabel(int score) {
    return '一致 $score%';
  }

  @override
  String get editQueryCondition => 'クエリ条件を編集';

  @override
  String get enterNewQueryText => '新しいクエリテキストを入力';

  @override
  String get durationLabel => '再生時間';

  @override
  String get customShortcuts => 'カスタムショートカット';

  @override
  String get pressShortcutCombo => 'ショートカットキーを押してください';

  @override
  String get clickToRecord => 'クリックして設定';

  @override
  String get searchingLyrics => '歌詞を検索中';

  @override
  String get noLyrics => '歌詞はまだありません';

  @override
  String get providerLabel => 'プロバイダ';

  @override
  String get modelLabel => 'モデル';

  @override
  String get unspecified => '未指定';

  @override
  String targetTimeLabel(String duration) {
    return 'ターゲット時間 $duration';
  }

  @override
  String get songDeletedSkipped => '曲が削除されたためスキップしました';

  @override
  String get songDeleted => '曲が削除されました';

  @override
  String get songCorruptedSkipped => '曲が破損しているためスキップしました';

  @override
  String get songCorrupted => '曲が破損しています';

  @override
  String get lyricsTaskUploading => 'アップロード中';

  @override
  String get lyricsTaskWaiting => '待機中';

  @override
  String get lyricsTaskRequesting => 'リクエスト中';

  @override
  String get lyricsTaskGenerating => '生成中';

  @override
  String get lyricsTaskRetrying => '再試行中';

  @override
  String get lyricsTaskProcessing => '処理中';

  @override
  String get unknownModel => '不明なモデル';

  @override
  String selectedFolders(int count) {
    return '$countフォルダ選択中';
  }

  @override
  String foldersDeleted(int count) {
    return '$countフォルダを削除しました';
  }

  @override
  String get persistentAccessDenied => 'そのフォルダへのアクセスを保存できませんでした。もう一度選択してください。';

  @override
  String get folderAddFailed => 'フォルダの追加に失敗しました';

  @override
  String get sleepTimer => 'スリープタイマー';

  @override
  String sleepTimerRemaining(Object duration) {
    return 'スリープタイマー $duration';
  }

  @override
  String get unknownArtistOrAlbum => '不明';

  @override
  String get pressAgainToExit => 'もう一度押すと終了します';

  @override
  String get tagCompletionSuccessWithCover =>
      'タグを補完して保存しました。カバーは一時ディレクトリにダウンロードされました';

  @override
  String get tagCompletionSuccess => 'タグを補完して保存しました';

  @override
  String get selectOnlineLyrics => 'オンライン歌詞を選択';

  @override
  String get increaseLyricsFont => '歌詞フォントを拡大';

  @override
  String get decreaseLyricsFont => '歌詞フォントを縮小';

  @override
  String get restoreDefaultSize => 'デフォルトサイズに戻す';

  @override
  String get adjustLyricsFont => '文字サイズを調整';

  @override
  String get searchingOnlineLyrics => 'オンライン歌詞を検索中';

  @override
  String get onlineLyricsResults => 'オンライン歌詞の結果';

  @override
  String get untitledLyrics => '無題の歌詞';

  @override
  String get hasTimeline => 'タイムラインあり';

  @override
  String get viewLyricsDetails => '歌詞の詳細を表示';

  @override
  String get lyricsDetails => '歌詞の詳細';

  @override
  String get lyricsContent => '歌詞の内容';

  @override
  String get noLyricsContent => '歌詞の内容がありません';

  @override
  String get queryContentLabel => '内容';

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  @override
  String get remoteCollectionDropFailed =>
      'リモートサーバーから曲を読み込めませんでした。ネットワークまたはサーバーの状態を確認してください。';

  @override
  String dropAddedSongs(int addedCount) {
    return '$addedCount曲追加しました';
  }

  @override
  String dropAddedSongsWithExisting(int addedCount, int existingCount) {
    return '$addedCount曲追加、$existingCount曲は既に存在しました';
  }

  @override
  String get copyCover => 'カバーをクリップボードにコピー';

  @override
  String get copyCoverSuccess => 'カバーをクリップボードにコピーしました';

  @override
  String get searchLyricsPlaceholder => '曲名、アーティスト、または歌詞を入力して検索';

  @override
  String get share => '共有';

  @override
  String get windowsSettingsTitle => 'Windows設定';

  @override
  String get fileAssociationTitle => 'ファイル関連付け';

  @override
  String get fileAssociationDescription =>
      '一般的な音楽形式（mp3, flac, wavなど）をこのアプリに関連付けて、ダブルクリックで開けるようにします。';

  @override
  String get associateButton => '関連付ける';

  @override
  String get disassociateButton => '解除';

  @override
  String get associationSuccess =>
      '関連付けに成功しました！ダブルクリックが機能しない場合は、Windowsのデフォルトアプリ設定でVynodyを選択してください。';

  @override
  String get disassociationSuccess => 'ファイル関連付けを正常に解除しました。';

  @override
  String associationFailed(Object error) {
    return '関連付けに失敗しました: $error';
  }

  @override
  String get onboardingTitle => 'Vynodyへようこそ';

  @override
  String get onboardingSubtitle => 'いくつかの簡単なステップで音楽の旅を始めましょう。';

  @override
  String onboardingProTrialBadge(int days) {
    return '$days日間の全機能無料体験を開始しました';
  }

  @override
  String get onboardingProPurchasedBadge => 'Vynody Pro 有効化済み';

  @override
  String get onboardingProExpiredBadge => 'Pro試用期間終了 · 基本再生機能は永続無料';

  @override
  String get onboardingStepFileAssociation => 'ファイルタイプを関連付ける';

  @override
  String get onboardingFileAssociationDesc =>
      '一般的な音楽形式（mp3, flac, wavなど）をVynodyに関連付けて、ファイルエクスプローラーでダブルクリックするだけで音楽を再生できます。';

  @override
  String get onboardingFileAssociationTip =>
      '関連付け後、システムが「開くアプリの選択」メニューを表示する場合があります。リストから「Vynody」を選択し、「常にこのアプリを使う」にチェックを入れてください。';

  @override
  String get onboardingStepRootDirectory => '音楽ルートディレクトリを追加';

  @override
  String get onboardingRootDirectoryDesc =>
      '音楽ファイルが保存されているフォルダを選択してください。Vynodyが自動的にスキャンしてあなたの音楽ライブラリを構築します。';

  @override
  String get onboardingAndroidPermissionTip =>
      '注意：Androidでローカル曲のインポートとスキャンを行うには、メディアライブラリのアクセス権限が必要です。【フォルダを選択】をタップすると権限が要求されますので、許可してください。';

  @override
  String get onboardingSelectDirectory => 'フォルダを選択';

  @override
  String get onboardingStepProgressBarStyle => 'プログレスバーのスタイル';

  @override
  String get onboardingProgressBarStyleDesc =>
      'デスクトップ再生時の好みのプログレスバースタイルを選択してください。';

  @override
  String get onboardingProgressBarStyleFullWaveformDesc =>
      'ワイド画面に最適。楽曲全体の構成を一目で把握し、ホバーシークに対応。';

  @override
  String get onboardingProgressBarStyleScrollingWaveformDesc =>
      '臨場感あふれるダイナミック波形。音楽に合わせてリアルタイムにスクロール。';

  @override
  String get onboardingProgressBarStyleStandardDesc => 'クラシックでミニマルなスライダーバー。';

  @override
  String get onboardingRecommendedTag => 'おすすめ';

  @override
  String get onboardingSuccessTitle => '準備完了！';

  @override
  String get onboardingSuccessDesc => 'メディアライブラリを追加しました。音楽をお楽しみください！';

  @override
  String get onboardingStartButton => '始める';

  @override
  String get onboardingSkip => '後で設定';

  @override
  String get onboardingNext => '次へ';

  @override
  String get onboardingBack => '戻る';

  @override
  String get resetOnboarding => 'オンボーディングをリセット';

  @override
  String get resetOnboardingDesc =>
      'オンボーディング状態をクリアし、すぐにホーム画面へ戻ってウェルカムガイドを再表示します。';

  @override
  String get songProperties => '楽曲のプロパティ';

  @override
  String get failedToLoadDetails => '詳細の読み込みに失敗しました';

  @override
  String get remoteAudioNotCachedHint =>
      'この曲はクラウド上にあり、ローカルにキャッシュされていません。再生またはダウンロードすると完全な音声パラメータを表示できます。';

  @override
  String get noPropertiesAvailable => '楽曲の詳細プロパティがありません';

  @override
  String get detailFilePath => 'ファイルパス';

  @override
  String get detailFormat => '形式';

  @override
  String get detailCodec => 'コーデック';

  @override
  String get detailDuration => '再生時間';

  @override
  String get detailFileSize => 'ファイルサイズ';

  @override
  String get detailBitrate => 'ビットレート';

  @override
  String get detailSampleRate => 'サンプルレート';

  @override
  String get detailChannels => 'チャンネル';

  @override
  String get detailBitDepth => 'ビット深度';

  @override
  String get detailMono => 'モノラル';

  @override
  String get detailStereo => 'ステレオ';

  @override
  String detailChannelsCount(int count) {
    return '$countチャンネル';
  }

  @override
  String get localNetworkPermissionDeniedTitle => 'ローカルネットワークアクセスが制限されています';

  @override
  String get localNetworkPermissionDeniedMessage =>
      '利用可能なローカルネットワークIPアドレスが検出されなかったか、ローカルネットワーク権限が拒否されました。\n\n以下をご確認ください:\n1. デバイスがWi-Fiまたはローカルネットワークに接続されていることを確認してください。\n2. システム設定でアプリのローカルネットワークアクセスが許可されていることを確認してください:\n   - iOS/macOS: システム設定 > プライバシーとセキュリティ > ローカルネットワーク でVynodyのスイッチをオンにしてください。\n   - Windows: ネットワークに接続していることを確認し、WindowsファイアウォールがVynodyのネットワークアクセスを許可していることを確認してください。';

  @override
  String get localNetworkPermissionWindowsMessage =>
      '利用可能なローカルネットワークIPアドレスが検出されませんでした。\n\n以下をご確認ください:\n1. デバイスがローカルネットワーク（Wi-Fiまたはイーサネット）に接続されていることを確認してください。\n2. 接続済みでもエラーが続く場合は、Windowsファイアウォール設定でVynodyがファイアウォールを通過できるようにしてください。';

  @override
  String get openSettingsButton => '設定を開く';

  @override
  String get closeButton => '閉じる';

  @override
  String get copyTranslationResults => '翻訳結果をコピー';

  @override
  String get copyTranslation => '翻訳をコピー';

  @override
  String get copyTranslationWithTimestamps => 'タイムスタンプ付きで翻訳をコピー';

  @override
  String get writeLyricsToFile => '歌詞をファイルに書き込む';

  @override
  String get selectLyricSource => '歌詞ソースを選択';

  @override
  String get regenerateLyrics => '歌詞を再生成';

  @override
  String get regenerateLyricsConfirmation => '現在の歌詞をクリアして再生成します。続行しますか？';

  @override
  String get regenerateTimeline => 'タイムラインを再生成';

  @override
  String get regenerateTimelineConfirmation => '現在のタイムラインをクリアして再生成します。続行しますか？';

  @override
  String get convertToKaraokeConfirmation =>
      '現在の歌詞を単語ごとの歌詞に変換してタイムラインを再生成します。続行しますか？';

  @override
  String get retranslateLyrics => '歌詞を再翻訳';

  @override
  String get retranslateLyricsConfirmation =>
      '現在の言語で翻訳し直します。新しい結果が出るまで既存の訳文は保持されます。続行しますか？';

  @override
  String get translationCopiedToClipboard => '翻訳結果をクリップボードにコピーしました';

  @override
  String get writingLyrics => '歌詞を書き込み中...';

  @override
  String get lyricsWrittenToFile => '歌詞をファイルに書き込みました';

  @override
  String get writeLyricsFailed => '歌詞の書き込みに失敗しました';

  @override
  String get externalLrcFile => '外部LRCファイル';

  @override
  String get embeddedLyrics => '埋め込み歌詞';

  @override
  String get manuallyAdjustedLyrics => '手動調整済み歌詞';

  @override
  String get lrclibOnlineLyrics => 'LrcLibオンライン歌詞';

  @override
  String get aiGeneratedLyrics => 'AI生成歌詞';

  @override
  String get matchScore => '一致';

  @override
  String get untitledRelease => '無題のリリース';

  @override
  String get localSongFileNotFoundForGeneration =>
      'ローカル曲ファイルが存在しないため、歌詞を生成できません。';

  @override
  String get localSongFileNotFoundForTimeline =>
      'ローカル曲ファイルが存在しないため、タイムラインを生成できません。';

  @override
  String get noLyricsForTimelineGeneration => 'タイムライン生成に利用可能な歌詞がありません。';

  @override
  String get karaokeRequiresSyncedLyrics =>
      'タイムライン付きの同期歌詞のみを単語ごとの歌詞に変換できます。プレーンテキストの歌詞は変換できません。';

  @override
  String get noLyricsAvailableForTranslation => '翻訳に利用可能な歌詞がありません。';

  @override
  String get noCurrentSongAvailable => '現在の曲がありません。';

  @override
  String get invalidTargetLanguage => '対象言語が無効です。';

  @override
  String get songAlreadyQueuedForTranslation => '現在の曲は既に翻訳キューに入っています。';

  @override
  String get songAlreadyQueuedForGeneration => '現在の曲は既に歌詞生成キューに入っています。';

  @override
  String get songNoLongerExistsForTranslation => '現在の曲はもう存在しないため、歌詞を翻訳できません。';

  @override
  String get generationFailed => '生成に失敗しました。';

  @override
  String get generatingLyrics => '歌詞を生成中';

  @override
  String get generatingTimeline => 'タイムラインを生成中';

  @override
  String get convertingToKaraoke => '単語ごとの歌詞に変換中';

  @override
  String get regeneratingLyrics => '歌詞を再生成中';

  @override
  String get translatingLyrics => '歌詞を翻訳中';

  @override
  String get transcodingSongFile => '曲ファイルをトランスコード中';

  @override
  String get uploadingSongFile => '曲ファイルをアップロード中';

  @override
  String get fileUploadedWaitingForReadiness => 'ファイルをアップロードしました。準備が整うのを待っています';

  @override
  String get waitingForFileReadiness => 'ファイルの準備が整うのを待っています';

  @override
  String get requestingModelResponse => 'モデルの応答をリクエスト中';

  @override
  String retryingTaskKindGeneration(Object taskKind) {
    return '$taskKindの生成を再試行中';
  }

  @override
  String get retrying => '再試行中';

  @override
  String get processing => '処理中';

  @override
  String get timeline => 'タイムライン';

  @override
  String get lyrics => '歌詞';

  @override
  String lyricGenerationError(Object error) {
    return '歌詞生成中にエラーが発生しました: $error';
  }

  @override
  String timelineGenerationError(Object error) {
    return 'タイムライン生成中にエラーが発生しました: $error';
  }

  @override
  String get unknownGenerationError => '歌詞生成中に不明なエラーが発生しました。';

  @override
  String get unknownTimelineGenerationError => 'タイムライン生成中に不明なエラーが発生しました。';

  @override
  String get unknownTranslationError => '歌詞翻訳中に不明なエラーが発生しました。';

  @override
  String get unknownError => '不明なエラー';

  @override
  String get modelRefusedToGenerateLyrics => 'モデルが歌詞の生成を拒否しました。';

  @override
  String get modelRefusedToGenerateTimeline => 'モデルがタイムラインの生成を拒否しました。';

  @override
  String get doubaoPreUploadTranscodingFailed =>
      'Doubaoアップロード前の音声トランスコードに失敗しました。';

  @override
  String get doubaoTempTranscodeNotInTempDir =>
      '一時トランスコードファイルがテンポラリディレクトリに作成されませんでした。';

  @override
  String get doubaoEmptyStreamingResponse => 'Doubaoが空のストリーミングレスポンスを返しました。';

  @override
  String get doubaoEmptyResponse => 'Doubaoが空のレスポンスを返しました。';

  @override
  String get geminiEmptyStreamingResponse => 'Geminiが空のストリーミングレスポンスを返しました。';

  @override
  String get geminiEmptyResponse => 'Geminiが空のレスポンスを返しました。';

  @override
  String get openRouterEmptyStreamingResponse =>
      'OpenRouterが空のストリーミングレスポンスを返しました。';

  @override
  String get openRouterEmptyResponse => 'OpenRouterが空のレスポンスを返しました。';

  @override
  String get deepseekEmptyStreamingResponse => 'DeepSeekが空のストリーミングレスポンスを返しました。';

  @override
  String get deepseekEmptyResponse => 'DeepSeekが空のレスポンスを返しました。';

  @override
  String get customProviderEmptyStreamingResponse =>
      'カスタムプロバイダが空のストリーミングレスポンスを返しました。';

  @override
  String get customProviderEmptyResponse => 'カスタムプロバイダが空のレスポンスを返しました。';

  @override
  String get fileUploadFailed => 'ファイルのアップロードに失敗しました。もう一度お試しください。';

  @override
  String get uploadedFileNotReady => 'アップロードしたファイルが準備できませんでした。後でもう一度お試しください。';

  @override
  String get audioTranscodingFailed => 'オーディオのトランスコードに失敗しました。';

  @override
  String get tempTranscodeNotInTempDir =>
      '一時トランスコードファイルがテンポラリディレクトリに作成されませんでした。';

  @override
  String get networkRequestFailedCheckProxy =>
      'ネットワークリクエストに失敗しました。ネットワークとプロキシ設定を確認してください。';

  @override
  String get quotaExhaustedToday => '本日の割り当てを使い切りました。明日リセットされてから再試行してください。';

  @override
  String get googleAiHeavyLoad => 'Google AIは高負荷のため一時的に利用できません。';

  @override
  String lyricsGenerationFailedWithError(Object error) {
    return '歌詞生成に失敗しました: $error';
  }

  @override
  String missingApiKeyForAction(Object action, Object providerName) {
    return '$providerNameのAPIキーが見つからないため、$actionは利用できません。';
  }

  @override
  String locationNotSupportedForModel(String modelName) {
    return '現在の地域では $modelName はサポートされていません';
  }

  @override
  String get apiKeyInvalidCheckKey => 'APIキーが無効です。キーの有効性を確認してください。';

  @override
  String get aiBadRequestError => 'リクエストパラメータが無効か、モデルがこの機能に対応していません (400)。';

  @override
  String get aiAccessForbiddenError => 'アクセス権限がないか、お住まいの地域では利用できないモデルです (403)。';

  @override
  String get aiNotFoundError =>
      'モデルまたはエンドポイントが見つかりません。モデルIDとBase URLを確認してください (404)。';

  @override
  String get aiRateLimitError =>
      'リクエスト頻度が上限に達したか、利用枠を超過しました。しばらくしてから再試行するか、別のプロバイダーへ切り替えてください (429)。';

  @override
  String aiServerError(int statusCode) {
    return 'サーバーが一時的に混雑しているかエラーが発生しています。しばらくしてから再試行してください ($statusCode)。';
  }

  @override
  String get googleServerFlaky => 'Googleの調子が良くないようです。再試行すると成功する場合があります。';

  @override
  String get translateLyricsAction => '歌詞を翻訳';

  @override
  String get generateLyricsAction => '歌詞を生成';

  @override
  String get generateTimelineAction => 'タイムラインを生成';

  @override
  String get convertToKaraokeAction => '単語ごとの歌詞に変換';

  @override
  String get deepseekOnlyTranslation => 'DeepSeekは歌詞の翻訳にのみ利用可能です。';

  @override
  String get customProviderOnlyTranslation => 'カスタムプロバイダは歌詞の翻訳にのみ利用可能です。';

  @override
  String get customProviderNoBaseUrl => 'カスタムプロバイダのベースURLが設定されていません。';

  @override
  String get pleaseEnterApiKey => 'APIキーを入力してください。';

  @override
  String get connectionSuccessVerificationPassed => '接続成功、検証に合格しました。';

  @override
  String connectionSuccessDetectedModels(Object count) {
    return '接続成功、$count個のモデルを検出しました。';
  }

  @override
  String testFailedWithStatus(Object message, Object statusCode) {
    return 'テスト失敗（$statusCode）: $message';
  }

  @override
  String get testFailedCheckNetworkOrApiKey =>
      'テストに失敗しました。ネットワークまたはAPIキーを確認してください。';

  @override
  String testFailedStatusCheckApiKey(Object statusCode) {
    return 'テスト失敗（$statusCode）。APIキーが有効かどうか確認してください。';
  }

  @override
  String get enterGoogleAiStudioApiKeyFirst =>
      '最初にGoogle AI Studio APIキーを入力してください。';

  @override
  String get enterDoubaoApiKeyFirst => '最初にDoubao APIキーを入力してください。';

  @override
  String get enterDeepseekApiKeyFirst => '最初にDeepSeek APIキーを入力してください。';

  @override
  String get enterCustomApiKeyAndBaseUrl => '最初にカスタムAPIキーとベースURLを入力してください。';

  @override
  String fetchedCountModels(Object count) {
    return '$count個のモデルを取得しました。';
  }

  @override
  String requestFailedWithStatus(Object message, Object statusCode) {
    return 'リクエスト失敗（$statusCode）: $message';
  }

  @override
  String get requestFailedCheckNetwork => 'リクエストに失敗しました。ネットワークを確認してください。';

  @override
  String requestFailedStatus(Object statusCode) {
    return 'リクエストに失敗しました（$statusCode）。';
  }

  @override
  String get doubao => 'Doubao';

  @override
  String get noModelSelected => 'モデルが選択されていません';

  @override
  String get acoustidRequestFailed => 'AcoustIDリクエストに失敗しました';

  @override
  String acoustidRequestReturnedStatus(Object statusCode) {
    return 'AcoustIDリクエストが$statusCodeを返しました。ご自身のAcoustID APIキーを申請して設定で入力してください。';
  }

  @override
  String get writeTagDatabaseFailed => 'タグデータベースの書き込みに失敗しました';

  @override
  String get playPause => '再生/一時停止';

  @override
  String get nextTrack => '次の曲';

  @override
  String get previousTrack => '前の曲';

  @override
  String get volumeUp => '音量上げる';

  @override
  String get volumeDown => '音量下げる';

  @override
  String get toggleMute => 'ミュート切替';

  @override
  String get seekForward5s => '5秒進む';

  @override
  String get seekBackward5s => '5秒戻る';

  @override
  String get toggleFullScreen => '全画面切替';

  @override
  String get playPauseDescription => '現在の再生状態を制御します。';

  @override
  String get nextDescription => '次の曲にスキップします。';

  @override
  String get previousDescription => '前の曲に戻ります。';

  @override
  String get volumeUpDescription => '音量を5%ずつ上げます。';

  @override
  String get volumeDownDescription => '音量を5%ずつ下げます。';

  @override
  String get toggleMuteDescription => 'ミュートを切り替えます。';

  @override
  String get seekForward5sDescription => '5秒早送りします。';

  @override
  String get seekBackward5sDescription => '5秒巻き戻しします。';

  @override
  String get toggleFullScreenDescription => 'ウィンドウモードと全画面を切り替えます。';

  @override
  String get unknownKey => '不明なキー';

  @override
  String get removeFromQueue => 'キューから削除';

  @override
  String get removeFromPlaylist => 'プレイリストから削除';

  @override
  String get alreadyLatestVersion => '既に最新バージョンです。';

  @override
  String get updateAvailable => 'アップデートがあります';

  @override
  String newVersionAvailable(Object version) {
    return '新しいバージョンv$versionが利用可能です。GitHubのリリースページからダウンロードしてください。';
  }

  @override
  String get openRelease => 'リリースを開く';

  @override
  String get checkUpdateFailedNetwork =>
      'アップデートの確認に失敗しました。ネットワークの問題かGitHubのレート制限の可能性があります。';

  @override
  String get tags => 'タグ';

  @override
  String get about => '詳細情報';

  @override
  String get rebuildIndex => 'インデックスを再構築';

  @override
  String get rebuildIndexDescription =>
      'すべての曲レコード（外部ソースを除く）をクリアし、すべてのルートディレクトリを再スキャンします。';

  @override
  String get rebuildIndexConfirmation =>
      'すべての曲レコード（外部ソースを除く）をクリアし、すべてのルートディレクトリを再スキャンしてもよろしいですか？この処理には時間がかかる場合があります。';

  @override
  String get rebuildIndexStarted => 'インデックスの再構築を開始しました';

  @override
  String get rebuild => '再構築';

  @override
  String get advanced => '詳細';

  @override
  String get advancedOptionsDescription => 'デバッグと動作調整のためのオプション。';

  @override
  String get showDeveloperOptionsDescription => 'デバッグ用のより詳細なオプションを表示します。';

  @override
  String get onboardingReset => 'オンボーディングがリセットされました。次回起動時に反映されます。';

  @override
  String get tagsSectionDescription => 'オーディオファイルのメタデータと自動補完を設定します。';

  @override
  String get autoSaveToSourceFile => 'ソースファイルに自動保存';

  @override
  String get autoSaveToSourceFileDescription => 'タグ補完時に自動的に物理オーディオファイルに書き戻します。';

  @override
  String get aboutSectionDescription => 'バージョン情報、プロジェクトリンク、関連情報。';

  @override
  String get checkForUpdates => 'アップデートを確認';

  @override
  String get storeUpdateNotice =>
      'このアプリの更新は Microsoft Store で管理されています。最新バージョンの確認は Microsoft Store で行えます。';

  @override
  String get openMicrosoftStore => 'Microsoft Store を開く';

  @override
  String get appStoreUpdateNotice =>
      'このアプリの更新は App Store によって管理されています。App Store で最新バージョンを確認してください。';

  @override
  String get openAppStore => 'App Store へ';

  @override
  String get lyricsGenerationModel => '歌詞生成モデル';

  @override
  String get lyricsGenerationModelDescription =>
      'AIによる歌詞生成とタイムライン生成/修正に使用されます。';

  @override
  String get lyricsKaraokeModel => 'カラオケ歌詞モデル';

  @override
  String get lyricsKaraokeModelDescription =>
      '歌詞を単語ごとのカラオケタイムラインに変換するための高精度音声アライメントモデル。';

  @override
  String get lyricsTranslationModel => '歌詞翻訳モデル';

  @override
  String get lyricsTranslationModelDescription => '歌詞を対象言語に翻訳するために使用されます。';

  @override
  String get onlyForLyricTranslation => '歌詞翻訳のみ';

  @override
  String get fillApiKeyFirstEnablesModels =>
      '少なくとも1つのAPIキーを入力してモデル選択を有効にしてください。';

  @override
  String get customApiProvider => 'カスタムAPIプロバイダ';

  @override
  String get customLyricsProcessingApi => 'カスタム歌詞処理 API';

  @override
  String get clearedGoogleAiStudioApiKey => 'Google AI Studio APIキーをクリアしました';

  @override
  String get clearedOpenRouterApiKey => 'OpenRouter APIキーをクリアしました';

  @override
  String get clearedDoubaoApiKey => 'Doubao APIキーをクリアしました';

  @override
  String get clearedDeepseekApiKey => 'DeepSeek APIキーをクリアしました';

  @override
  String get clearedCustomProviderConfig => 'カスタムプロバイダ設定をクリアしました';

  @override
  String get savedDoubaoApiKey => 'Doubao APIキーを保存しました';

  @override
  String get savedDeepseekApiKey => 'DeepSeek APIキーを保存しました';

  @override
  String get savedCustomProviderConfig => 'カスタムプロバイダ設定を保存しました';

  @override
  String get addCustomProvider => 'プロバイダを追加';

  @override
  String get deleteCustomProviderTitle => 'カスタムプロバイダを削除';

  @override
  String deleteCustomProviderConfirm(String name) {
    return 'カスタムプロバイダ「$name」を削除しますか？';
  }

  @override
  String get deletedCustomProviderConfig => 'カスタムプロバイダを削除しました';

  @override
  String get customProviderNameOptionalHint => '任意（未入力の場合はドメイン名を使用）';

  @override
  String get noCustomProvidersYet => 'カスタムプロバイダはまだありません。右上の追加から登録できます。';

  @override
  String get enterBaseUrlAndApiKey => 'ベース URL と API キーの両方を入力してください。';

  @override
  String get advancedSettings => '詳細設定';

  @override
  String get apiProtocol => 'API プロトコル';

  @override
  String get protocolAutoDetect => '自動検出';

  @override
  String get protocolOpenAiCompatible => 'OpenAI 互換';

  @override
  String get protocolGeminiNative => 'Gemini ネイティブ';

  @override
  String get openAiAudioFormat => 'OpenAI 音声アップロード形式';

  @override
  String get openAiAudioFormatFile => 'file フィールド（推奨・互換性高）';

  @override
  String get openAiAudioFormatInputAudio => 'input_audio フィールド（標準）';

  @override
  String get geminiAudioUploadMode => 'Gemini 音声アップロード方式';

  @override
  String get geminiAudioUploadInline => 'インライン Base64（プロキシ互換）';

  @override
  String get geminiAudioUploadFilesApi => 'Files API（公式推奨）';

  @override
  String get noMatchingFoldersOrSongs => '一致するフォルダまたは曲が見つかりません';

  @override
  String get searching => '検索中...';

  @override
  String get listView => 'リスト表示';

  @override
  String get gridView => 'グリッド表示';

  @override
  String get zoomTierMinimal => '最小';

  @override
  String get zoomTierCompact => 'コンパクト';

  @override
  String get zoomTierStandard => '標準';

  @override
  String get zoomTierLargeList => '大';

  @override
  String get zoomTierSmallGrid => '小';

  @override
  String get zoomTierMediumGrid => '中';

  @override
  String get zoomTierLargeGrid => '大';

  @override
  String zoomTierShortcutHint(String modifier) {
    return '$modifier + スクロール、またはピンチで段階調整';
  }

  @override
  String get hybridView => 'ハイブリッド表示';

  @override
  String get masterDetailView => 'マスター詳細ビュー';

  @override
  String get hybridViewSettings => 'ハイブリッド表示設定';

  @override
  String get hybridViewFolderItemLabel => 'フォルダ項目';

  @override
  String get hybridViewSongItemLabel => '曲項目';

  @override
  String songsCountFormat(Object count) {
    return '$count曲';
  }

  @override
  String get searchInFolderAndSubfolders => 'フォルダとサブフォルダを検索...';

  @override
  String get shuffle => 'シャッフル';

  @override
  String get search => '検索';

  @override
  String get selectFolders => 'フォルダを選択';

  @override
  String get removeDirectory => 'ディレクトリを削除';

  @override
  String removeRootDirectoryConfirmation(Object name) {
    return 'ルートディレクトリ\"$name\"を削除してもよろしいですか？ディスク上の物理ファイルは削除されません。';
  }

  @override
  String get deselectAll => 'すべて選択解除';

  @override
  String get favorites => 'お気に入り';

  @override
  String get aggregationPeak => 'ピーク';

  @override
  String get aggregationMean => '平均';

  @override
  String get aggregationRms => 'RMS';

  @override
  String get filesToTranscode => 'トランスコードするファイル';

  @override
  String get chooseAndroidOutputDirectoryFirst =>
      '最初にAndroidの出力ディレクトリを選択してください。';

  @override
  String currentSongProgressPercent(Object percent) {
    return '現在の曲 $percent%';
  }

  @override
  String overallProgressPercent(Object percent) {
    return '全体 $percent%';
  }

  @override
  String get pleaseChooseOutputDirectory => '出力ディレクトリを選択してください。';

  @override
  String selectedArtistsCount(Object count) {
    return '$count人のアーティストを選択中';
  }

  @override
  String selectedAlbumsCount(Object count) {
    return '$count枚のアルバムを選択中';
  }

  @override
  String get simplifiedChinese => '簡体字中国語';

  @override
  String get traditionalChinese => '繁体字中国語';

  @override
  String get chineseLanguage => '中国語';

  @override
  String get englishLanguage => '英語';

  @override
  String get japaneseLanguage => '日本語';

  @override
  String get koreanLanguage => '韓国語';

  @override
  String get frenchLanguage => 'フランス語';

  @override
  String get germanLanguage => 'ドイツ語';

  @override
  String get spanishLanguage => 'スペイン語';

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
  String get portugueseLanguage => 'ポルトガル語';

  @override
  String get russianLanguage => 'ロシア語';

  @override
  String get systemLanguage => 'システム言語';

  @override
  String get targetLanguage => '対象言語';

  @override
  String get whatAreAiLyrics => 'AI歌詞とは？';

  @override
  String get whatIsAiLyricTranslation => 'AI歌詞翻訳とは？';

  @override
  String get aiLyricsIntroGeneration => 'AIは曲から歌詞を生成し、タイムラインに合わせることができます。';

  @override
  String get aiLyricsIntroTranslation => 'AIは歌詞を好きな言語に翻訳して、曲をより理解しやすくします。';

  @override
  String get whyNeedApiKey => 'なぜAPIキーが必要ですか？';

  @override
  String get apiKeyExplanation =>
      'APIキーはAIプロバイダへのアクセス資格情報です。アプリはこれを使用して歌詞生成、タイムライン調整、翻訳のリクエストを直接送信します。';

  @override
  String get apiKeyLocalOnly =>
      'あなたのAPIキーはこのデバイスにのみ保存され、Vynody開発者サーバーにアップロードされることはありません。';

  @override
  String get chooseAnAiProvider => 'AIプロバイダを選択:';

  @override
  String get googleProviderPros => 'Google公式チャンネルで、強力なGeminiモデルと豊富な無料枠があります。';

  @override
  String get googleProviderCons =>
      '高トラフィック時に429エラーが発生することがあります。その場合は別のプロバイダに切り替えてください。';

  @override
  String get openRouterProviderPros =>
      '多くのプロバイダといくつかの無料モデルにアクセスできるモデルアグリゲータです。';

  @override
  String get openRouterProviderCons => 'チャージに手数料が含まれる場合があり、ウェブサイトは英語のみです。';

  @override
  String get doubaoProviderPros =>
      'ByteDance製、中国語テキストに強い。新規ユーザーはモデルあたり50万トークンの無料枠を取得できます。';

  @override
  String get doubaoProviderCons => '登録が比較的面倒で、本人確認が必要です。';

  @override
  String get deepseekProviderPros => '中国語の理解度が高く、低価格で歌詞翻訳に適しています。';

  @override
  String get deepseekProviderCons =>
      'テキスト入力のみ。歌詞生成とタイムライン調整には別のプロバイダのAPIキーが必要です。';

  @override
  String get highlights => 'ハイライト';

  @override
  String get notes => 'メモ';

  @override
  String enterProviderApiKey(Object provider) {
    return '$provider APIキーを入力:';
  }

  @override
  String get pasteYourApiKey => 'APIキーをここに貼り付け';

  @override
  String get getApiKey => 'APIキーを取得';

  @override
  String get testConnectionButton => '接続テスト';

  @override
  String get enableAiLyricGeneration => 'AI歌詞生成を有効化';

  @override
  String get enableAiLyricTranslation => 'AI歌詞翻訳を有効化';

  @override
  String get notNow => '今はしない';

  @override
  String get startSetup => 'セットアップを開始';

  @override
  String get chooseAiProvider => 'AIプロバイダを選択';

  @override
  String get backStep => '戻る';

  @override
  String get continueAction => '続ける';

  @override
  String get nextStep => '次へ';

  @override
  String get configureApiKey => 'APIキーを設定';

  @override
  String get saveAndFinish => '保存して完了';

  @override
  String get testing => 'テスト中...';

  @override
  String get noteTitle => '注意';

  @override
  String get deepseekTextInputOnlyNote =>
      'DeepSeekはテキスト入力のみをサポートしています。歌詞生成とタイムライン調整には別のプロバイダのAPIキーが必要です。';

  @override
  String retryAttemptOfMax(Object attempt, Object maxRetry) {
    return '再試行 $attempt/$maxRetry';
  }

  @override
  String generatingTaskKind(Object taskKind) {
    return '$taskKindを生成中';
  }

  @override
  String connectionTestException(Object error) {
    return '接続テストエラー: $error';
  }

  @override
  String get testingConnectionProgress => '接続をテスト中...';

  @override
  String get clear => 'クリア';

  @override
  String get enterDoubaoApiKey => 'Doubao APIキーを入力';

  @override
  String get doubaoApiKeyDescription =>
      '歌詞生成と翻訳のためのVolcano/Doubao APIキーを入力してください。';

  @override
  String get enterDeepseekApiKey => 'DeepSeek APIキーを入力';

  @override
  String get deepseekApiKeyDescription => '歌詞翻訳のみのためのDeepSeek APIキーを入力してください。';

  @override
  String get pleaseEnterApiKeyHint => 'APIキーを入力してください';

  @override
  String get platform => 'プラットフォーム';

  @override
  String get showRecommendedOnly => '推奨のみ表示';

  @override
  String get noAvailableChannels => '利用可能なチャンネルがありません';

  @override
  String get noMatchingModels => '一致するモデルが見つかりません';

  @override
  String get leaveEmpty => '空のままにする';

  @override
  String get leaveEmptyFallbackDescription => 'バックアップモデルを設定しない場合はこれを選択します。';

  @override
  String get modelSearchHint => 'モデル名、IDを入力';

  @override
  String sendFilesFailed(Object error) {
    return 'ファイルの送信に失敗しました: $error';
  }

  @override
  String get scanningFolderMusic => 'フォルダ内の音楽ファイルをスキャン中...';

  @override
  String scanFolderFailed(Object error) {
    return 'フォルダのスキャンに失敗しました: $error';
  }

  @override
  String get noMusicFilesFound => 'このフォルダにサポートされている音楽ファイルが見つかりません';

  @override
  String sendFolderFailed(Object error) {
    return 'フォルダの送信に失敗しました: $error';
  }

  @override
  String get lanSharingStartFailed => 'LAN共有の開始に失敗しました。ローカルネットワーク権限を確認してください。';

  @override
  String syncingLyricsToDevice(Object deviceName) {
    return '$deviceName に歌詞を同期中...';
  }

  @override
  String syncLyricsSuccess(Object matched, Object overwritten, Object skipped) {
    return '同期完了: 一致 $matched、更新 $overwritten、スキップ $skipped';
  }

  @override
  String syncLyricsFailed(Object error) {
    return '歌詞の同期に失敗しました: $error';
  }

  @override
  String syncingLyricsFromDevice(Object deviceName) {
    return '$deviceName から歌詞を同期中...';
  }

  @override
  String get transferInProgressDoNotLeave => '転送中です。共有ページから移動しないでください';

  @override
  String get lanSharingTitle => 'LAN接続';

  @override
  String get lanSharingEnabledStatus => 'LAN共有が有効です';

  @override
  String get lanSharingDisabledStatus => 'LAN共有が無効です';

  @override
  String lanSharingRunningStatus(Object ip, Object port) {
    return 'ローカルIP: $ip（ポート: $port）';
  }

  @override
  String get lanSharingDefaultOffHint =>
      'デフォルトでは無効です。有効にするとローカルネットワーク権限を要求します。';

  @override
  String get receiveDirectoryNotSetWarning =>
      'Androidでファイルを受信するには、まず受信ディレクトリを選択する必要があります。タップして設定してください。';

  @override
  String get receiveDirectoryNoWritePermission =>
      '現在の保存先ディレクトリへの書き込み権限がありません。再設定してください。';

  @override
  String get restoreDefaultDirectory => 'デフォルトディレクトリに戻す';

  @override
  String get chooseOtherDirectory => '他のディレクトリを選択';

  @override
  String get receiveDirectoryRestoredDefault => 'デフォルトの受信ディレクトリに復元しました';

  @override
  String receiveDirectoryUpdated(Object path) {
    return '受信ディレクトリが更新されました: $path';
  }

  @override
  String get receiveDirectoryTitle => '受信ディレクトリ';

  @override
  String get linkCopiedToClipboard => 'リンクをクリップボードにコピーしました';

  @override
  String get nearbyDevices => '近くのデバイス';

  @override
  String get searchingDevices => 'LAN上の他のデバイスを検索中...';

  @override
  String get startSharingToFindDevices => '共有を有効にしてデバイスを検出';

  @override
  String get deviceOnline => 'オンライン';

  @override
  String get deviceOffline => 'オフライン';

  @override
  String get sendMusicFiles => '音楽ファイルを送信';

  @override
  String get sendFolder => 'フォルダを送信';

  @override
  String get syncLyricsToDeviceAction => 'デバイスに歌詞を同期';

  @override
  String loadDevicesError(Object error) {
    return 'デバイスの読み込みに失敗しました: $error';
  }

  @override
  String incomingFilesFormat(Object name1, Object name2, Object count) {
    return '$name1、$name2 など全 $count ファイル';
  }

  @override
  String get incomingTransferRequestTitle => 'ファイル転送リクエストを受信';

  @override
  String incomingTransferFrom(Object senderName) {
    return '\"$senderName\" からの送信リクエスト：';
  }

  @override
  String fileSizeMb(Object sizeMb) {
    return 'ファイルサイズ: $sizeMb MB';
  }

  @override
  String get receiveFileHint => '受信したファイルは音楽フォルダに保存され、ライブラリに追加されます。';

  @override
  String get reject => '拒否';

  @override
  String get accept => '受け入れる';

  @override
  String get incomingLyricsImportTitle => '歌詞インポート要求';

  @override
  String incomingLyricsImportFrom(Object senderName, Object count) {
    return 'デバイス \"$senderName\" が $count 曲の歌詞のインポートを要求しています。';
  }

  @override
  String get lyricsRequestRejected => 'リモートデバイスが歌詞の同期要求を拒否しました。';

  @override
  String sendCompleted(Object fileName) {
    return '\"$fileName\" を送信しました';
  }

  @override
  String receiveCompleted(int count) {
    return '$count曲を受信しました';
  }

  @override
  String transferCancelledWithReason(Object direction, Object reason) {
    return '$directionキャンセル（$reason）';
  }

  @override
  String transferFailedFormat(Object direction, Object fileName) {
    return '$direction \"$fileName\" 失敗';
  }

  @override
  String sendingToDevice(Object deviceName) {
    return '$deviceName に送信中';
  }

  @override
  String receivingFromDevice(Object deviceName) {
    return '$deviceName から受信中';
  }

  @override
  String progressFormat(Object percent) {
    return '進捗: $percent%';
  }

  @override
  String get currentlyTransferring => '現在転送中';

  @override
  String get fileConflictTitle => 'ファイル競合';

  @override
  String get fileConflictMessage => '対象デバイスに同じ名前のファイルが既に存在します：';

  @override
  String get fileConflictChooseAction => '実行する操作を選択してください：';

  @override
  String get skipAction => 'スキップ';

  @override
  String get overwriteAction => '上書き';

  @override
  String get skipAllAction => 'すべてスキップ';

  @override
  String get overwriteAllAction => 'すべて上書き';

  @override
  String get sendDirection => '送信';

  @override
  String get receiveDirection => '受信';

  @override
  String get fileAssociationEnabled => '関連付け済み';

  @override
  String get fileAssociationDisabled => '未関連付け';

  @override
  String get windowsAutoRepairShortcut => 'スタートメニューのショートカットを自動修復';

  @override
  String get windowsAutoRepairShortcutDescription =>
      '起動時にスタートメニューのショートカットを自動的に確認・作成し、メディアコントロールの名前とアイコンを正しく表示します';

  @override
  String get confirmDisableShortcutRepair => 'この機能を無効にしますか？';

  @override
  String get confirmDisableShortcutRepairContent =>
      'スタートメニューのショートカットがない場合、Windowsのメディアコントロールにアプリが「不明」と表示され、アイコンが表示されなくなる可能性があります。本当に無効にしますか？';

  @override
  String get confirmDisable => '無効にする';

  @override
  String get enableSystemTray => 'システムトレイを有効にする';

  @override
  String get enableSystemTrayDescription => 'システムトレイにアイコンを表示し、再生をすばやく操作できます';

  @override
  String get closeToTray => '閉じるときにバックグラウンドに最小化';

  @override
  String get closeToTrayDescription => 'メインウィンドウを閉じてもアプリを終了せずバックグラウンド再生を継続';

  @override
  String get closeWindowActionTitle => 'ウィンドウを閉じるとき';

  @override
  String get closeWindowActionDescription => 'メインウィンドウの閉じるボタンを押したときの動作を選択';

  @override
  String get closeWindowActionAsk => '毎回確認';

  @override
  String get closeWindowActionMinimize => 'システムトレイに最小化';

  @override
  String get closeWindowActionExit => 'アプリを完全に終了';

  @override
  String get closeWindowActionRemember => '選択を記憶し、次回から表示しない';

  @override
  String get closeWindowActionTrayDisabledTip => '（先にシステムトレイを有効にする必要があります）';

  @override
  String get closeWindowDialogTitle => 'アプリ終了の確認';

  @override
  String get closeWindowDialogContent => '閉じるボタンを押したときの動作を選択してください：';

  @override
  String get googleAiStudioApiKey => 'Google AI Studio API Key';

  @override
  String get openRouterApiKey => 'OpenRouter API Key';

  @override
  String get doubaoApiKey => 'Doubao API Key';

  @override
  String get deepseekApiKey => 'DeepSeek API Key';

  @override
  String get unexpectedResponseFormat => '予期しない応答形式です。';

  @override
  String get baseUrl => 'Base URL';

  @override
  String get openaiCompatibleEndpoint => 'OpenAI互換のAPIエンドポイント';

  @override
  String onboardingAddedDirectoriesCount(Object count) {
    return '追加されたディレクトリ（$count）：';
  }

  @override
  String get gnomeDisksOpenFailed =>
      'ディスクユーティリティを自動的に開けませんでした。アプリケーションメニューから手動で「Disks」を開いてください。';

  @override
  String get gnomeDisksNotInstalled =>
      'gnome-disksがインストールされていません。システムのディスクユーティリティを開いて設定してください。';

  @override
  String get linuxMountGuideTitle => 'ディスクの自動マウントを設定';

  @override
  String get linuxMountGuideDescription =>
      'Linuxではデフォルトで外部パーティションがマウントされません。起動時にマウントする設定を行わないと、再起動のたびに外部パーティションのパスが変わり、プレーヤーが音楽ディレクトリにアクセスできなくなる可能性があります。これを防ぐため、音楽を保存しているパーティションを起動時に自動マウントするよう設定してください。';

  @override
  String get linuxMountGuideWarning =>
      '注意：音楽がマウントの必要な外付けまたは内蔵パーティションにある場合は、必ず「起動時に自動マウント」するように設定してください。そうしないと、再起動後に音楽ディレクトリが見つからなくなったり、アクセスするためにパスワードの入力が必要になったりする可能性があります。';

  @override
  String get linuxMountGuideStep1 => '1. システムの「Disks」ユーティリティを開く';

  @override
  String get linuxMountGuideStep2 =>
      '2. 音楽パーティションを選択し、⚙️ 歯車アイコンをクリック（追加のパーティションオプション）';

  @override
  String get linuxMountGuideStep3 =>
      '3. 「マウントオプションの編集」を選択し、「ユーザーセッションのデフォルト」をオフにして「システム起動時にマウント」にチェックを入れる';

  @override
  String get linuxMountGuideOpenButton => 'ディスクマネージャー（Disks）を開く';

  @override
  String get unmute => 'ミュート解除';

  @override
  String get mute => 'ミュート';

  @override
  String get disableSystemTray => 'システムトレイを无効にする';

  @override
  String get restoreWindow => 'ウィンドウを元に戻す';

  @override
  String get hideWindow => 'ウィンドウを非表示';

  @override
  String get onboardingAndroidBatteryTitle => 'バックグラウンド再生の保護';

  @override
  String get onboardingAndroidBatteryDescription =>
      'Androidの厳格なバッテリー最適化ポリシーにより、バックグラウンドでの音楽再生が強制終了されるのを防ぐため、Vynodyのバッテリー制限を「制限なし」（Unrestricted）に設定することをお勧めします。';

  @override
  String get onboardingAndroidBatteryStep1 => '1. 下の「設定へ」ボタンをタップします。';

  @override
  String get onboardingAndroidBatteryStep2 =>
      '2. システムダイアログでバッテリー最適化の無視を許可するか、バッテリー設定に移動します。';

  @override
  String get onboardingAndroidBatteryStep3 =>
      '3. 設定画面に移動した場合は、「制限なし」を選択してください。';

  @override
  String get onboardingAndroidBatteryButton => '設定へ';

  @override
  String get onboardingAndroidBatteryStatusOptimized =>
      '現在の状態：制限あり（バックグラウンド再生が停止する可能性があります）';

  @override
  String get onboardingAndroidBatteryStatusUnrestricted =>
      '現在の状態：制限なし（推奨、バックグラウンド再生保護済み）';

  @override
  String get onboardingAndroidMediaTitle => '音楽ライブラリへのアクセス';

  @override
  String get onboardingAndroidMediaDescription =>
      '許可すると、Vynodyはフォルダーを手動で選択することなく、端末のメディアライブラリからすべての音楽を直接読み込みます。許可しなくてもフォルダーから手動で音楽をインポートできます。';

  @override
  String get onboardingAndroidMediaStep1 => '1. すぐに使える：スマートフォン内にある全楽曲を即座に表示';

  @override
  String get onboardingAndroidMediaStep2 => '2. 自動検出：新しく追加された楽曲がライブラリに自動で反映';

  @override
  String get onboardingAndroidMediaStep3 =>
      '3. プライバシー安全：ローカル音声ファイルのみを読み込み、ライブラリを自動送信しません（AI歌詞などのクラウド機能を除く）';

  @override
  String get onboardingAndroidMediaButton => '音楽ライブラリへのアクセスを許可';

  @override
  String get onboardingAndroidMediaStatusGranted => '現在のステータス：許可済み（推奨）';

  @override
  String get onboardingAndroidMediaStatusNotGranted =>
      '現在のステータス：未許可（後から手動でフォルダーをインポート可能）';

  @override
  String get exitApp => '終了';

  @override
  String get openPlaybackOnDirectorySongTap => '曲をタップした時に再生ページに移動';

  @override
  String get openPlaybackOnDirectorySongTapDescription =>
      'フォルダビューで曲をタップして再生した時、自動的に再生ページに移動します。';

  @override
  String get defaultToLyricsModeOnPlaybackOpen => '再生ページで歌詞モードをデフォルトにする';

  @override
  String get defaultToLyricsModeOnPlaybackOpenDescription =>
      '再生ページを開いた時、自動的に歌詞表示モードにします。';

  @override
  String get rewindToStartOnPrevious => '「前の曲」で曲の先頭に戻る';

  @override
  String get rewindToStartOnPreviousDescription =>
      '再生時間が3秒を超えている場合、「前の曲」を押すと前の曲に移動せず曲の先頭に戻ります';

  @override
  String get tapCoverToEnterLyricsMode => 'カバーをタップして歌詞モードに入る';

  @override
  String get longPressLyricsPanelToOpenMenu => '歌詞パネルを長押ししてメニューを表示';

  @override
  String get gotIt => '了解';

  @override
  String get doubleSpeedPlayingSwipeUpToLock => '早送り中... 上にスワイプしてロック';

  @override
  String get doubleSpeedLockedSwipeDownToUnlock => '早送りロック済み。長押しして下にスワイプで解除';

  @override
  String get doubleSpeedUnlocked => '早送りロックを解除しました';

  @override
  String get lyricsImportExportHeader => 'インポートとエクスポート';

  @override
  String get exportAction => 'エクスポート';

  @override
  String get importAction => 'インポート';

  @override
  String get exportLyricsLabel => '歌詞バックアップをエクスポート';

  @override
  String get exportLyricsDescription => 'すべてのキャッシュおよび調整済みの歌詞をJSONファイルにエクスポート';

  @override
  String get importLyricsLabel => '歌詞バックアップをインポート';

  @override
  String get importLyricsDescription => 'エクスポートされたJSONファイルから歌詞キャッシュをインポート';

  @override
  String get importLyrics => '歌詞をインポート';

  @override
  String get importLyricsSuccess => '歌詞をインポートしました';

  @override
  String get importLyricsFailed => '歌詞のインポートに失敗しました';

  @override
  String get emptyLyricsFile => '歌詞ファイルが空です';

  @override
  String exportSuccess(int count) {
    return '$count件の歌詞をエクスポートしました。';
  }

  @override
  String exportFailed(String error) {
    return 'エクスポートに失敗しました: $error';
  }

  @override
  String importSuccess(int count) {
    return 'インポート完了！$count件の歌詞をインポートしました。';
  }

  @override
  String importFailed(String error) {
    return 'インポートに失敗しました: $error';
  }

  @override
  String get importConflictsTitle => 'インポートの競合';

  @override
  String importConflictsMessage(int conflictCount) {
    return 'バックアップに $conflictCount 件の競合する歌詞が見つかりました（ローカルに存在しますが内容が異なります）。処理方法を選択してください:';
  }

  @override
  String get overwriteAll => 'すべて上書き';

  @override
  String get skipAllConflicts => '競合をスキップ';

  @override
  String get decideOneByOne => '1つずつ決定';

  @override
  String conflictResolutionTitle(int current, int total) {
    return '競合を解決（$current/$total）';
  }

  @override
  String get conflictExistingLabel => '既存の歌詞';

  @override
  String get conflictImportedLabel => 'インポートされた歌詞';

  @override
  String conflictSourceLabel(String source) {
    return 'ソース: $source';
  }

  @override
  String conflictTimeLabel(String time) {
    return '時間: $time';
  }

  @override
  String get overwriteThis => '上書き';

  @override
  String get skipThis => 'スキップ';

  @override
  String get overwriteRemaining => '残りをすべて上書き';

  @override
  String get skipRemaining => '残りをすべてスキップ';

  @override
  String get invalidBackupFile => '無効なバックアップファイル';

  @override
  String get exportLogs => 'ログをエクスポート';

  @override
  String get supportOnAfdian => 'Afdian（愛発電）でサポート';

  @override
  String get exportLogsSuccess => 'ログのエクスポートに成功しました';

  @override
  String get exportLogsFailed => 'ログのエクスポートに失敗しました';

  @override
  String get noLogFileFound => 'ログファイルが見つかりません';

  @override
  String get uiDisplayScale => 'UI表示スケール';

  @override
  String get uiDisplayScaleDescription =>
      '車載ディスプレイなどに合わせて、UIコンポーネントと文字のサイズを全域調整';

  @override
  String get uiDisplayScaleDialogTitle => 'UI表示スケール / 車載モード';

  @override
  String uiDisplayScaleCurrent(int percent) {
    return '現在のスケール: $percent%';
  }

  @override
  String get audioSettings => 'オーディオ設定';

  @override
  String get audioSettingsDescription => '音声出力、イコライザー、フェード効果、ラウドネス正規化の設定を管理。';

  @override
  String get equalizerBandCount => 'イコライザーバンド数';

  @override
  String get equalizerBandCountDescription =>
      'イコライザーパネルに表示するバンド数を設定。高バンドモードではスムーズな横スクロールが自動有効化されます。';

  @override
  String bandsCountOption(int count) {
    return '$count バンド';
  }

  @override
  String get enableFadeEffect => 'オーディオフェード効果';

  @override
  String get enableFadeEffectDescription =>
      '曲の切り替え、再生/一時停止時にスムーズなフェードイン/アウトとクロスフェード有効化';

  @override
  String get buttonLayoutSettings => 'ボタンレイアウト';

  @override
  String get playbackButtonLayoutTitle => '再生ページのボタンレイアウト';

  @override
  String get playbackButtonLayoutDescription =>
      '再生ページの 7 ボタン行と 5 ボタン行の表示および並び順をカスタマイズ';

  @override
  String get topButtonsRowTitle => '7ボタン行の並び順';

  @override
  String get mainButtonsRowTitle => '5ボタン行の左右ボタン';

  @override
  String get mainControlsLeftButton => '左側ボタン';

  @override
  String get mainControlsRightButton => '右側ボタン';

  @override
  String get lyricsHeaderRightButtonTitle => '歌詞タイトルバー折りたたみ時の右側ボタン';

  @override
  String get resetButtonOrder => 'デフォルトレイアウトに戻す';

  @override
  String get btnMore => '詳細メニュー';

  @override
  String get btnFavorite => 'お気に入り';

  @override
  String get btnPlaylistMode => '再生モード';

  @override
  String get btnShuffle => 'シャッフル';

  @override
  String get btnTagCompletion => 'タグ自動補完';

  @override
  String get btnSleepTimer => 'スリープタイマー';

  @override
  String get btnEqualizer => 'イコライザー';

  @override
  String get btnVisualizer => 'ビジュアライザー';

  @override
  String get btnVolume => '音量';

  @override
  String get remoteControlAction => 'リモート操作';

  @override
  String get remoteControlRequestTitle => 'リモート操作リクエスト';

  @override
  String remoteControlRequestFrom(String name) {
    return 'デバイス「$name」が本機の再生制御を要求しています';
  }

  @override
  String get remotePinPairHint => '操作側のデバイスで以下のペアリングPINコードを入力してください：';

  @override
  String get remotePinExpiresIn => 'PINコード有効期限：';

  @override
  String get allowDirectly => '直接許可';

  @override
  String get enterRemotePinTitle => 'デバイスのペアリング';

  @override
  String enterRemotePinPrompt(String name) {
    return 'デバイス「$name」の画面に表示されている4桁のPINコードを入力してください：';
  }

  @override
  String get remotePinInvalid => 'PINコードが無効または期限切れです。もう一度お試しください';

  @override
  String remotePinCooldown(int seconds) {
    return 'PINコードが違います。$seconds秒後にお試しください';
  }

  @override
  String remotePinAttemptsRemaining(int count) {
    return '(残り$count回試行可能)';
  }

  @override
  String get remotePinTooManyAttempts => '試行回数が上限を超えました。ペアリングが無効になりました';

  @override
  String get remoteConnected => '接続済み';

  @override
  String get remoteConnecting => '接続中...';

  @override
  String get remoteDisconnect => '切断';

  @override
  String get remoteConnectFailed => 'リモート接続に失敗しました';

  @override
  String controlledByRemoteDevices(String devices) {
    return '次のデバイスからリモート操作されています: $devices';
  }

  @override
  String get trustedDevicesTitle => '信頼済みのリモートデバイス';

  @override
  String get manageTrustedDevicesTitle => '信頼済みリモートデバイスの管理';

  @override
  String get removeTrustedDevice => '信頼を解除';

  @override
  String get noMusicPlaying => '現在再生していません';

  @override
  String get previousSong => '前の曲';

  @override
  String get nextSong => '次の曲';

  @override
  String get shufflePlayback => 'シャッフル再生';

  @override
  String get allowRemoteControlTitle => 'リモート操作を許可';

  @override
  String get allowRemoteControlSubtitle =>
      'ペアリング後、LAN内の他のデバイスによる本機の音楽再生操作を許可します';

  @override
  String get onlyAllowTrustedRemoteControlTitle => '信頼済みデバイスのみ許可';

  @override
  String get onlyAllowTrustedRemoteControlSubtitle =>
      '信頼済みデバイスの直接接続のみを許可し、新しいペアリング要求は拒否します';

  @override
  String get onlyTrustedDevicesNoDevicesHint =>
      '現在、信頼済みのデバイスはありません。先にデバイスをペアリングしてください。';

  @override
  String get onlyTrustedRemoteDevicesAllowed => 'このホストは信頼済みデバイスからの操作のみを許可しています';

  @override
  String get remoteControlDisabledOnHost => '相手のデバイスでリモート操作が無効になっています';

  @override
  String get trustThisDevice => 'このデバイスを信頼し、次回から自動的に接続を許可する';

  @override
  String get remoteRequestRejected => '相手のデバイスに接続要求が拒否されました';

  @override
  String get turkishLanguage => 'トルコ語';

  @override
  String get nativeLanguageTr => 'Türkçe';

  @override
  String trustedDevicesCount(int count) {
    return '$count台のデバイスを信頼済み';
  }

  @override
  String get noTrustedDevices => '信頼済みのデバイスはありません';

  @override
  String get noTrustedDevicesHint => 'ペアリング時に「このデバイスを信頼する」をチェックするとここに表示されます';

  @override
  String pairedAtFormat(String time) {
    return 'ペアリング日時: $time';
  }

  @override
  String transferCancelled(String direction) {
    return '$directionキャンセル';
  }

  @override
  String get audioFiles => '音声ファイル';

  @override
  String get remotePairCancelledByClient => '相手のデバイスによってペアリング要求がキャンセルされました';

  @override
  String get proFeatureAiLyricsTitle => 'AI逐語歌詞と翻訳';

  @override
  String get proFeatureAiLyricsDesc => 'AIによる逐語・カラオケ歌詞生成、タイムライン打軸および多言語翻訳';

  @override
  String get proFeatureTagCompletionTitle => '楽曲メタデータ自動補完';

  @override
  String get proFeatureTagCompletionDesc =>
      'MusicBrainzを利用した楽曲タグおよびアルバム情報の自動補完';

  @override
  String get proFeatureEqualizerTitle => 'マルチバンドEQ＆再生速度 (EQ)';

  @override
  String get proFeatureEqualizerDesc =>
      'プロ仕様の周波数調整、0.5x〜5.0x再生速度、プリアンプゲインとカスタムサウンド';

  @override
  String get proFeatureCustomThemeColorTitle => 'フルスペクトルテーマと高度な配色';

  @override
  String get proFeatureCustomThemeColorDesc =>
      '自由なカラーピッカーパレットと限定プレミアムプリセットテーマカラーを解放';

  @override
  String get proFeatureFftVisualizerTitle => 'リアルタイム音声FFTスペクトラム';

  @override
  String get proFeatureFftVisualizerDesc =>
      'クラシックバー、スムーズウェーブ、フローティングキャップ、ラジアルハロー、ネオンマトリックス、ミラーウェーブなど6種類のスペクトラムと全画面アンビエントモード';

  @override
  String get proFeatureWaveformBarTitle => '動的オーディオ波形プログレスバー';

  @override
  String get proFeatureWaveformBarDesc => '音声波形をリアルタイム抽出し、滑らかな操作が可能なプログレスバー';

  @override
  String get proFeatureLanSharingTitle => '端末間プレイリスト・歌詞同期とLAN共有';

  @override
  String get proFeatureLanSharingDesc =>
      '同一ローカルネットワークでのプレイリスト、歌詞、楽曲ファイルの高速同期と転送';

  @override
  String get proFeatureRemoteControlTitle => 'マルチデバイスリモート操作';

  @override
  String get proFeatureRemoteControlDesc =>
      'スマホ、タブレット、PC間でシームレスに連携するワイヤレスリモート操作';

  @override
  String get proFeatureTranscoderTitle => '音声一括変換ツール';

  @override
  String get proFeatureTranscoderDesc => 'ロスレス形式の高速変換・圧縮とポータブルデバイス向け一括エクスポート';

  @override
  String get proFeatureCloudLibraryTitle => 'クラウドメディアライブラリ';

  @override
  String get proFeatureCloudLibraryDesc =>
      'WebDAV、Navidrome、Jellyfin、SMB経由でリモートメディアサーバーをストリーミングおよび閲覧';

  @override
  String get proFeatureDynamicMeshBackgroundTitle => '流体メッシュ動的背景';

  @override
  String get proFeatureDynamicMeshBackgroundDesc =>
      'アートワークの色から生成される流体グラデーションアニメーションと速度調整';

  @override
  String get proFeatureCustomImageBackgroundTitle => 'カスタム再生背景壁紙';

  @override
  String get proFeatureCustomImageBackgroundDesc =>
      'お好みの画像や写真をインポートして再生画面の背景に設定';

  @override
  String get proFeatureBlendedArtworkBackgroundTitle => 'ブレンドアートワーク背景';

  @override
  String get proFeatureBlendedArtworkBackgroundDesc =>
      '端まで広がるアートワークにソフトフォーカスと2色のアンビエントグラデーションを融合させた大画面演出';

  @override
  String get proFeatureWasapiExclusiveTitle => 'WASAPI 排他モード & Bit-Perfect';

  @override
  String get proFeatureWasapiExclusiveDesc =>
      'Windows ミキサーをバイパスし、ビットパーフェクトな高音質ダイレクト出力を実現';

  @override
  String get proCommunityUnlocked => 'コミュニティ版：すべてのPro機能が無制限で永久解放されています';

  @override
  String proTrialActive(int days) {
    return '無料トライアル適用中（残り $days 日）';
  }

  @override
  String get proTrialExpired => '無料トライアル期間が終了しました。Proにアップグレードしてください';

  @override
  String get proPermanentlyActivated => 'すべてのPro機能が永久アクティベート済みです';

  @override
  String proStatusTrialTitle(int days) {
    return 'ライセンス状態：$days日間の無料トライアル中';
  }

  @override
  String get proStatusTrialExpiredTitle => 'ライセンス状態：トライアル終了（一部機能制限）';

  @override
  String get proStatusActivatedTitle => 'ライセンス状態：Vynody Pro有効化済み';

  @override
  String proSettingsTrialRemaining(int days) {
    return '残り $days 日間のトライアル';
  }

  @override
  String get proSettingsUpgradePrompt => 'アップグレードしてAI歌詞、FFTスペクトラム、Pro機能を解放';

  @override
  String get proSettingsLifetimeNotice => 'すべてのPro機能と今後のアップデートを利用可能';

  @override
  String proSettingsCardTrialSubtitle(int days) {
    return '残り $days 日 · AI歌詞生成やデバイス間同期など全機能をご利用いただけます';
  }

  @override
  String get proSettingsCardExpiredSubtitle =>
      'Proにアップグレードして、AI歌詞生成やデバイス間同期などの高度な機能を解放';

  @override
  String get proSettingsCardActivatedSubtitle =>
      'AI歌詞生成やデバイス間同期など、すべての機能が解放されています';

  @override
  String get proSettingsUpgrade => 'アップグレード';

  @override
  String get proSettingsView => '確認';

  @override
  String get connectingToStore => 'ストアに接続中...';

  @override
  String get buyFullVersionWindowsTrial => 'Microsoft Storeで完全版を購入';

  @override
  String get buyFullVersionWindows => 'Microsoft Storeで完全版を購入';

  @override
  String unlockProLifetimeWithPrice(String price) {
    return '$price でPro全機能を永久解放';
  }

  @override
  String get buyProTrialEarly => 'Pro永久ライセンスを購入';

  @override
  String get upgradeToProNow => '今すぐProにアップグレード';

  @override
  String get iUnderstand => '了解';

  @override
  String get restorePurchases => '購入履歴を復元';

  @override
  String get redeemCode => 'コードを引き換える';

  @override
  String get restoringPurchases => '購入履歴を復元中...';

  @override
  String get sharingProDescription =>
      'LAN相互接続はVynody Pro限定の高度な機能です。同じローカルネットワーク内で高速な楽曲転送、ライブラリ同期、ワイヤレスリモート操作が可能になります。';

  @override
  String get sharingHighlightSpeedTitle => '高速LAN転送';

  @override
  String get sharingHighlightSpeedDesc =>
      'Wi-Fi LAN内のP2P高速転送。データ通信量ゼロ、無圧縮でロスレス音源とプレイリストを転送。';

  @override
  String get sharingHighlightSyncTitle => 'ライブラリと歌詞の同期';

  @override
  String get sharingHighlightSyncDesc =>
      'ダウンロード済み歌詞や楽曲をワンクリックで転送し、複数端末の音楽ライブラリを同期。';

  @override
  String get sharingHighlightRemoteTitle => 'クロスプラットフォーム遠隔操作';

  @override
  String get sharingHighlightRemoteDesc =>
      'スマホ、タブレット、PCがシームレスに連携。いつでもワイヤレスで再生・選曲・音量調整。';

  @override
  String get sharingHighlightSecurityTitle => 'エンドツーエンドTLS暗号化';

  @override
  String get sharingHighlightSecurityDesc =>
      'LAN通信全体をTLS証明書で暗号化し、デバイス認証を行うことで安全なプライベート転送を確保。';

  @override
  String get upgradeToProToUnlock => 'Vynody Proにアップグレードして解放';

  @override
  String get proOneTimePurchaseNotice => '1回の購入で、このプラットフォーム上のすべてのPro機能を永久解放';

  @override
  String get proOneTimePurchaseNoticeApple =>
      '1回の購入で、Appleプラットフォーム（iPhone / iPad / Mac）の全Pro機能を永久解放';

  @override
  String get proUniversalPurchaseNoticeApple =>
      '一度の購入で、iPhone・iPad・Macすべてで利用可能';

  @override
  String get iapPurchaseSuccess => 'Vynody Proの購入が完了しました！ご支援ありがとうございます！';

  @override
  String get iapRestoreSuccess => 'Vynody Proの購入履歴を正常に復元しました！';

  @override
  String iapPurchaseCancelledOrFailed(String message) {
    return '購入が完了しなかったかキャンセルされました: $message';
  }

  @override
  String get tabLanSharing => 'LAN共有 & リモコン';

  @override
  String get tabCloudServers => 'クラウドメディア';

  @override
  String get addRemoteServer => 'メディアサーバーを追加';

  @override
  String get editRemoteServer => 'メディアサーバーを編集';

  @override
  String get serverName => 'サーバー名';

  @override
  String get serverNameAlreadyExists => 'サーバー名が既に存在します。別の名前を使用してください。';

  @override
  String get serverType => 'サーバータイプ';

  @override
  String get serverUrl => 'サーバーURL';

  @override
  String get serverUsername => 'ユーザー名';

  @override
  String get serverPassword => 'パスワード / トークン';

  @override
  String get customPath => 'カスタムパス (オプション)';

  @override
  String get maxBitRate => 'トランスコードビットレート制限 (kbps)';

  @override
  String get ignoreSsl => 'SSL証明書エラーを無視';

  @override
  String get connectionSuccess => '接続に成功しました';

  @override
  String get connectionFailed => '接続に失敗しました';

  @override
  String get noRemoteServers => '追加されたメディアサーバーはありません';

  @override
  String get noRemoteServersDesc =>
      'Navidrome (Subsonic) や WebDAV サーバーを追加して、プライベートクラウド音楽を楽しめます';

  @override
  String get browseServer => '参照';

  @override
  String get manageServer => '管理';

  @override
  String get deleteServerConfirm => 'このメディアサーバー接続を削除してもよろしいですか？';

  @override
  String get remoteSongCannotEditTags => 'リモート曲のタグは変更できません';

  @override
  String get addToServerPlaylist => 'サーバープレイリストに追加';

  @override
  String get addToLocalPlaylist => 'ローカルプレイリストに追加';

  @override
  String get serverPlaylists => 'サーバープレイリスト';

  @override
  String get localPlaylists => 'ローカルプレイリスト';

  @override
  String get createNewServerPlaylist => 'サーバープレイリストを作成';

  @override
  String get downloadSong => '曲をダウンロード';

  @override
  String get downloadAlbum => 'アルバム全体をダウンロード';

  @override
  String get downloadArtist => 'アーティストの全曲をダウンロード';

  @override
  String downloadStarted(Object title) {
    return 'ダウンロード中: $title';
  }

  @override
  String downloadCompleted(Object title) {
    return 'ローカルライブラリに保存しました: $title';
  }

  @override
  String downloadFailed(Object error) {
    return 'ダウンロードに失敗しました: $error';
  }

  @override
  String get alreadyDownloaded => 'この曲は既にローカルライブラリに存在します';

  @override
  String get starItem => 'サーバーのお気に入りに追加';

  @override
  String get unstarItem => 'サーバーのお気に入りから削除';

  @override
  String get starredSuccess => 'サーバーのお気に入りに追加しました';

  @override
  String get unstarredSuccess => 'サーバーのお気に入りから削除しました';

  @override
  String batchDownloadStarted(Object count) {
    return 'バックグラウンドで $count 曲をダウンロード中...';
  }

  @override
  String batchDownloadCompleted(Object count) {
    return '$count 曲をローカルライブラリにダウンロードしました';
  }

  @override
  String get viewAlbum => 'アルバムを表示';

  @override
  String get viewArtist => 'アーティストを表示';

  @override
  String get downloadManager => 'ダウンロード管理';

  @override
  String get downloadingTab => 'ダウンロード中';

  @override
  String get completedTab => '完了';

  @override
  String get pauseAll => 'すべて一時停止';

  @override
  String get resumeAll => 'すべて再開';

  @override
  String get cancelAll => 'すべてキャンセル';

  @override
  String get clearCompleted => '履歴をクリア';

  @override
  String get noActiveDownloads => '進行中のダウンロードはありません';

  @override
  String get noCompletedDownloads => '完了したダウンロードはありません';

  @override
  String get viewDownloadProgress => '進捗を確認';

  @override
  String get addedToDownloadQueue => 'ダウンロードキューに追加しました';

  @override
  String batchAddedToDownloadQueue(Object count) {
    return '$count 曲をダウンロードキューに追加しました';
  }

  @override
  String get downloadFolder => 'ダウンロード保存先';

  @override
  String get downloadAllAudio => 'フォルダ内の全音声をダウンロード';

  @override
  String get starredSongs => 'お気に入りの曲';

  @override
  String get starredSongsDesc => 'Navidrome サーバーでスター付きの曲';

  @override
  String get starredArtists => 'お気に入りアーティスト';

  @override
  String get starredAlbums => 'お気に入りアルバム';

  @override
  String get shuffleAlbumOrder => 'アルバム順序をシャッフル';

  @override
  String get threeDView => '3D ビュー';

  @override
  String receiveFailed(Object fileName) {
    return '「$fileName」の受信に失敗しました';
  }

  @override
  String get quickPresets => 'クイックプリセット';

  @override
  String get presetStandard => '100% 標準';

  @override
  String get presetModerate => '125% 中間';

  @override
  String get presetCarRecommended => '135% 車載推奨';

  @override
  String get presetLarge => '150% 大';

  @override
  String get safFallbackScanningNotice =>
      '（メディア権限が付与されていないため、SAF互換スキャンを使用しています。処理が遅くなる場合があります）';

  @override
  String get justNow => 'たった今';

  @override
  String minutesAgo(Object minutes) {
    return '$minutes分前';
  }

  @override
  String todayTime(Object time) {
    return '今日 $time';
  }

  @override
  String yesterdayTime(Object time) {
    return '昨日 $time';
  }

  @override
  String get playlists => 'プレイリスト';

  @override
  String get songs => '曲';

  @override
  String createdPlaylistSuccess(String name) {
    return 'プレイリストを作成しました: $name';
  }

  @override
  String get loadingAlbumTracks => 'アルバムの曲を読み込み中...';

  @override
  String get loadingArtistTracks => 'アーティストの曲を読み込み中...';

  @override
  String get downloadPrepLoadingTracks => '曲を読み込み中';

  @override
  String get downloadPrepQueueingTracks => 'ダウンロードキューに追加中';

  @override
  String trackLoadLoadedKnown(int loaded, int total) {
    return '$total 曲中 $loaded 曲を読み込み済み';
  }

  @override
  String trackLoadLoadedUnknown(int loaded) {
    return '$loaded 曲を読み込み済み';
  }

  @override
  String trackLoadQueuedKnown(int loaded, int total) {
    return '$total 曲中 $loaded 曲を追加済み';
  }

  @override
  String trackLoadQueuedUnknown(int loaded) {
    return '$loaded 曲を追加済み';
  }

  @override
  String get loadingFolderAudio => 'フォルダの音声を読み込み中...';

  @override
  String get noAudioFilesInFolder => 'このフォルダ内に音声ファイルがありません';

  @override
  String failedToLoadFolder(String error) {
    return 'フォルダの読み込みに失敗しました: $error';
  }

  @override
  String get starFailed => 'お気に入り登録に失敗しました';

  @override
  String playAlbumFailed(String error) {
    return 'アルバムの再生に失敗しました: $error';
  }

  @override
  String get sortAllAZ => 'すべて (A-Z)';

  @override
  String get sortRecentlyPlayed => '最近再生した曲';

  @override
  String get sortMostPlayed => '最も再生された曲';

  @override
  String get sortStarred => 'お気に入り';

  @override
  String get sortRandom => 'シャッフル';

  @override
  String get filterAlbums => 'アルバムを絞り込み...';

  @override
  String get filterSongs => '曲を絞り込み...';

  @override
  String get noSongsOnServer => 'サーバーに曲が見つかりません';

  @override
  String get noMatchingSongs => '一致する曲がありません';

  @override
  String get searchInGenre => 'このジャンル内のアルバム・曲を検索';

  @override
  String get noMatchingInGenre => '一致するアルバムや曲がありません';

  @override
  String get searchInArtist => 'このアーティストのアルバム・曲を検索';

  @override
  String get noMatchingInArtist => '一致するアルバムや曲がありません';

  @override
  String get searchInYear => 'この年のアルバム・曲を検索';

  @override
  String get noMatchingInYear => '一致するアルバムや曲がありません';

  @override
  String errorLoadingSongs(String error) {
    return '曲の読み込みに失敗しました: $error';
  }

  @override
  String get starredSongsOnly => 'お気に入り';

  @override
  String get loadMore => 'もっと読み込む';

  @override
  String get filterArtists => 'アーティストを絞り込み...';

  @override
  String get searchPlaylists => 'プレイリストを検索...';

  @override
  String get searchRemoteHint => '曲、アルバム、アーティストを検索...';

  @override
  String get searchLibraryHint => '曲、アルバム、アーティスト、プレイリストを検索...';

  @override
  String errorLoadingAlbums(String error) {
    return 'アルバムの読み込みに失敗しました: $error';
  }

  @override
  String get noAlbumsOnServer => 'サーバーにアルバムが見つかりません';

  @override
  String get noMatchingAlbums => '一致するアルバムがありません';

  @override
  String get playAlbum => 'アルバムを再生';

  @override
  String get shuffleAlbum => 'アルバムをシャッフル再生';

  @override
  String errorLoadingArtists(String error) {
    return 'アーティストの読み込みに失敗しました: $error';
  }

  @override
  String get noArtistsFound => 'アーティストが見つかりません';

  @override
  String get noMatchingArtists => '一致するアーティストがありません';

  @override
  String get noArtistSelected => 'アーティストが選択されていません';

  @override
  String errorLoadingPlaylists(String error) {
    return 'プレイリストの読み込みに失敗しました: $error';
  }

  @override
  String get noPlaylistsFound => 'プレイリストが見つかりません';

  @override
  String get noMatchingPlaylists => '一致するプレイリストがありません';

  @override
  String get noPlaylistSelected => 'プレイリストが選択されていません';

  @override
  String get typeToSearch => '入力して検索を開始';

  @override
  String get albumNotFound => 'アルバムの詳細が見つかりません';

  @override
  String playingTracksCount(int count) {
    return '$count 曲を再生中';
  }

  @override
  String get artistNotFound => 'サーバーにアーティストの詳細が見つかりません';

  @override
  String get noTracksForArtist => 'このアーティストの曲が見つかりません';

  @override
  String get noAlbumsForArtist => 'このアーティストのアルバムが見つかりません';

  @override
  String get playlistNotFound => 'サーバーにプレイリストの詳細が見つかりません';

  @override
  String removedFromPlaylistSuccess(String title) {
    return 'プレイリストから「$title」を削除しました';
  }

  @override
  String get removeTrackFailed => '曲の削除に失敗しました';

  @override
  String get playlistDeleted => 'プレイリストを削除しました';

  @override
  String get deletePlaylistFailed => 'プレイリストの削除に失敗しました';

  @override
  String byAuthor(String author) {
    return '作成者: $author';
  }

  @override
  String get downloadAllTracks => 'すべてダウンロード';

  @override
  String get downloadFailedGeneric => 'ダウンロード失敗';

  @override
  String downloadPaused(String progress) {
    return '一時停止中 ($progress%)';
  }

  @override
  String get waitingInQueue => '待機中...';

  @override
  String get downloadCancelled => 'キャンセル済み';

  @override
  String get remoteServerDownloadsDisabled => 'サーバー側でダウンロードが無効になっています';

  @override
  String get remoteDownloadNotAudioResponse =>
      'サーバーが音声ではなくエラーページを返しました。リバースプロキシの設定を確認してください';

  @override
  String get remoteDownloadUnauthorized =>
      'サーバーがダウンロードを拒否しました（認証失敗、またはダウンロード権限がありません）';

  @override
  String get remoteDownloadTrackMissing =>
      'サーバー上にこの曲が見つかりません。削除されたか、アクセス権がない可能性があります';

  @override
  String fileNotFoundAtPath(String path) {
    return 'ファイルが見つかりません: $path';
  }

  @override
  String addedTracksToPlaylistSuccess(int count, String name) {
    return '「$name」に $count 曲を追加しました';
  }

  @override
  String get addToPlaylistFailed => 'プレイリストへの追加に失敗しました';

  @override
  String errorAddingToPlaylist(String error) {
    return 'プレイリスト追加エラー: $error';
  }

  @override
  String createdPlaylistWithTracksSuccess(String name, int count) {
    return 'プレイリスト「$name」を作成し、$count 曲を追加しました';
  }

  @override
  String get createServerPlaylistFailed => 'サーバープレイリストの作成に失敗しました';

  @override
  String errorCreatingPlaylist(String error) {
    return 'プレイリスト作成エラー: $error';
  }

  @override
  String get noServerPlaylistsFound => 'サーバープレイリストが見つかりません';

  @override
  String get download => 'ダウンロード';

  @override
  String get resume => '再開';

  @override
  String get remove => '削除';

  @override
  String get refresh => '更新';

  @override
  String get copyFilePath => 'ファイルパスをコピー';

  @override
  String get openFolder => 'フォルダーを開く';

  @override
  String get copyFolderName => 'フォルダー名をコピー';

  @override
  String get copyFolderPath => 'フォルダーパスをコピー';

  @override
  String errorWithMessage(String error) {
    return 'エラー: $error';
  }

  @override
  String get importPlaylist => 'プレイリストをインポート';

  @override
  String get exportPlaylist => 'プレイリストをエクスポート';

  @override
  String get exportPlaylistAsM3u => 'M3Uとしてエクスポート';

  @override
  String importPlaylistSuccess(String name, int count) {
    return 'プレイリスト「$name」をインポートしました（$count曲）';
  }

  @override
  String get exportPlaylistSuccess => 'プレイリストをエクスポートしました';

  @override
  String importPlaylistFailed(String error) {
    return 'プレイリストのインポートに失敗しました: $error';
  }

  @override
  String exportPlaylistFailed(String error) {
    return 'プレイリストのエクスポートに失敗しました: $error';
  }

  @override
  String get noSongsInPlaylist => 'プレイリストに曲がありません';

  @override
  String get sendPlaylistsToDeviceAction => 'デバイスにプレイリストを送信';

  @override
  String get selectPlaylistsToSend => '送信するプレイリストを選択';

  @override
  String sendPlaylistsSuccess(int count) {
    return '$count 個のプレイリストを送信しました';
  }

  @override
  String receivePlaylistsSuccess(int count) {
    return '$count 個のプレイリストを受信しました';
  }

  @override
  String sendPlaylistsFailed(String error) {
    return 'プレイリストの送信に失敗しました: $error';
  }

  @override
  String syncingPlaylistsToDevice(String device) {
    return '「$device」へプレイリストを送信中...';
  }

  @override
  String get incomingPlaylistImportTitle => 'プレイリスト共有リクエストを受信';

  @override
  String incomingPlaylistImportFrom(
    String senderName,
    int count,
    int songsCount,
  ) {
    return 'デバイス「$senderName」から $count 個のプレイリスト（計 $songsCount 曲）が送信されようとしています。';
  }

  @override
  String get noPlaylistsAvailable => '利用可能なプレイリストがありません';

  @override
  String get playlistRequestRejected => 'プレイリストリクエストは相手に拒否されました';

  @override
  String get windowsAudioOutputTitle => 'オーディオ出力モード (Windows)';

  @override
  String get windowsAudioOutputDescription =>
      '共有モードまたはWASAPI排他モードを選択します（排他モードはWindowsオーディオエンジンをバイパスし、ビットパーフェクトな高音質出力を実現します）。';

  @override
  String get audioOutputModeShared => '標準共有モード (Shared)';

  @override
  String get audioOutputModeExclusive => 'WASAPI 排他モード (Bit-Perfect)';

  @override
  String get audioOutputDeviceTitle => 'オーディオ出力デバイス';

  @override
  String get audioOutputDeviceDefault => 'システムデフォルトオーディオデバイス';

  @override
  String get wasapiBitPerfectTitle => 'サンプリングレート自動同期 (Bit-Perfect)';

  @override
  String get wasapiBitPerfectDescription =>
      'リサンプリングを行わず、音源ファイルのネイティブサンプリングレートとチャンネル数に合わせてDACハードウェア出力を自動設定します。';

  @override
  String get wasapiReleaseOnPauseTitle => '一時停止時に排他デバイスを解放';

  @override
  String get wasapiReleaseOnPauseDescription =>
      '一時停止中にオーディオデバイスを一時的に解放し、他のアプリケーションが音声を再生できるようにします。';

  @override
  String get activeHardwareFormatTitle => '現在のハードウェア出力フォーマット';

  @override
  String get activeHardwareFormatDescription => 'DACの動作中サンプリングレートとビット深度';

  @override
  String get activeHardwareBitPerfectBadge => 'Bit-Perfect ダイレクト';

  @override
  String get exclusiveModeTitle => '排他モード';

  @override
  String get exclusiveModeTooltip => 'WASAPI 排他モードが有効です（オーディオデバイスを排他占有中）';

  @override
  String get toggleWasapiExclusive => 'WASAPI 排他モードの切り替え';

  @override
  String get toggleWasapiExclusiveDescription =>
      'WASAPI 排他出力とシステム共有出力を素早く切り替えます (Windows)';

  @override
  String get wasapiExclusiveShortcutTitle => 'ショートカットで素早く切り替え';

  @override
  String get wasapiExclusiveShortcutDescription =>
      'ショートカットキーで排他モードと共有出力を素早く切り替えます';

  @override
  String get wasapiExclusiveEnabledNotice => 'WASAPI 排他モードを有効にしました';

  @override
  String get audioSharedModeEnabledNotice => '共有オーディオモードに切り替えました';

  @override
  String get editShortcutTitle => 'ショートカットを編集';

  @override
  String get nonRecommendedModelWarningTitle => '非推奨モデルの警告';

  @override
  String nonRecommendedModelWarningMessage(
    String currentModel,
    String recommendedModel,
  ) {
    return '現在の歌詞生成モデルは「$currentModel」ですが、推奨モデルは「$recommendedModel」です。非推奨モデルでは歌詞の精度低下やタイムスタンプのずれが発生する可能性があります。推奨モデルに切り替えますか？';
  }

  @override
  String get switchAndGenerate => '推奨モデルに切り替えて生成';

  @override
  String get continueGeneration => '現在のモデルで続行';

  @override
  String get abortGeneration => '中止';

  @override
  String get doNotShowAgain => '次回から表示しない';

  @override
  String get proxySettingsTitle => 'ネットワークプロキシ';

  @override
  String get proxySettingsDescription =>
      'ネットワークリクエスト、カバー画像、音声ストリーミングに使用するプロキシサーバーを設定します';

  @override
  String get proxyMode => 'プロキシモード';

  @override
  String get proxyModeSystem => 'システムに従う';

  @override
  String get proxyModeSystemDesc => 'OSのネットワークプロキシ設定を自動的に取得します';

  @override
  String get proxyModeDirect => '直接接続 (プロキシ無効)';

  @override
  String get proxyModeDirectDesc => 'プロキシを経由せず直接ネットワークに接続します';

  @override
  String get proxyModeCustom => 'カスタムプロキシ';

  @override
  String get proxyModeCustomDesc => 'HTTPプロキシサーバーのアドレスとポートを手動で指定します';

  @override
  String get proxyHost => 'プロキシサーバーのアドレス';

  @override
  String get proxyHostHint => '例: 127.0.0.1 または proxy.example.com';

  @override
  String get proxyPort => 'プロキシポート';

  @override
  String get proxyPortHint => '例: 7890';

  @override
  String get proxyBypass => 'プロキシバイパス (ホワイトリスト)';

  @override
  String get proxyBypassHint =>
      'カンマまたはセミコロンで区切る (例: localhost, 127.0.0.1, <local>)';

  @override
  String get proxyTestConnection => '接続テスト';

  @override
  String get proxyTestSuccess => 'プロキシ接続テストに成功しました';

  @override
  String get proxyTestFailed => 'プロキシ接続テストに失敗しました';

  @override
  String get proxyHostPortInvalid => '有効なプロキシアドレスとポートを入力してください';

  @override
  String get sortPlaylists => 'プレイリストの並び替え';

  @override
  String get sortServerOrder => 'サーバーの順序';

  @override
  String get sortRecentlyUpdated => '最近更新';

  @override
  String get sortRecentlyCreated => '最近作成';

  @override
  String get sortCustom => 'カスタム順';

  @override
  String get addToMediaLibrary => 'メディアライブラリに追加';

  @override
  String get removeFromMediaLibrary => 'メディアライブラリから削除';

  @override
  String get addedToMediaLibrary => 'メディアライブラリに追加しました。バックグラウンドでスキャン中...';

  @override
  String get removedFromMediaLibrary => 'メディアライブラリから削除しました';

  @override
  String get indexingRemoteFolders => 'リモートフォルダーをインデックス中...';

  @override
  String get remoteMediaFolders => 'リモートネットワークフォルダー';

  @override
  String get remoteFolderAlreadyIndexed => 'このフォルダーは既にメディアライブラリに登録されています';

  @override
  String get remoteLibraryDisconnectConfirm =>
      'このライブラリから切断しますか？再度開くには再接続が必要です。再生中の曲には影響しません。';

  @override
  String get remoteLibrary => 'リモートライブラリ';

  @override
  String get remoteLibraryOverview => '概要';

  @override
  String get remoteLibraryBadge => 'クラウド';

  @override
  String get remoteLibraryTooltip => 'リモートメディアライブラリより';

  @override
  String get remoteSourceTitle => 'リモートメディアソース';

  @override
  String get remoteServer => 'サーバー';

  @override
  String get remoteChannel => 'チャンネルタイプ';

  @override
  String get remoteFolder => '所属フォルダー';

  @override
  String get remoteFilePath => 'リモートパス';

  @override
  String get copyPath => 'パスをコピー';

  @override
  String get pathCopied => 'パスをクリップボードにコピーしました';

  @override
  String get viewInRemoteFolder => 'ネットワークフォルダーで表示';

  @override
  String get remoteServerNotFound => '関連するメディアサーバーが見つかりません';

  @override
  String get visualizerCapDropSpeed => 'キャップ落下速度';

  @override
  String get desktopLyrics => 'デスクトップ歌詞';

  @override
  String get enableDesktopLyrics => 'デスクトップ歌詞を有効化';

  @override
  String get enableDesktopLyricsDescription => 'デスクトップ上に最前面の半透明フローティング歌詞を表示';

  @override
  String get desktopLyricsWaylandPinHint =>
      'Wayland の制限により、ウィンドウを自動的に最前面へ固定できません。Alt+Space でウィンドウメニューを開くか、右クリックメニューまたはシステム設定から「常に最前面に表示」を手動で有効にしてください。';

  @override
  String get lockDesktopLyrics => '歌詞の位置を固定';

  @override
  String get lockDesktopLyricsDescription =>
      '歌詞ウィンドウの位置を固定してドラッグを無効化。ホバーで操作バーを表示してロック解除可能';

  @override
  String get desktopLyricsShowTranslation => '翻訳 / 2行歌詞を表示';

  @override
  String get desktopLyricsShowTranslationDescription =>
      '現在の楽曲に翻訳がある場合、デスクトップ歌詞に2行で同時に表示します';

  @override
  String get desktopLyricsShowBackground => '常にダーク背景を表示';

  @override
  String get desktopLyricsShowBackgroundDescription =>
      'デスクトップ歌詞の背面に半透明のカプセル背景を常時表示し、明るい壁紙での視認性を向上させます';

  @override
  String desktopLyricsFontSize(int size) {
    return '歌詞フォントサイズ ($size px)';
  }

  @override
  String get noTranslationAiPrompt => '現在の曲に翻訳がありません。AIで翻訳を生成しますか？';

  @override
  String get noKaraokeAiPrompt =>
      '現在の曲に同期歌詞（単語単位）がありません。AIで単語単位/カラオケ歌詞に変換しますか？';

  @override
  String get wordByWordLyricsEnabled => '単語単位の歌詞を有効にしました';

  @override
  String get wordByWordLyricsDisabled => '単語単位の歌詞を無効にしました';

  @override
  String get ignoreSslDescription => '自己署名または内部SSL証明書用';

  @override
  String get copyCoverFailed => 'カバーのコピーに失敗しました';

  @override
  String get folderIsEmpty => 'フォルダーは空です';

  @override
  String get openDesktopLyrics => 'デスクトップ歌詞を開く';

  @override
  String get closeDesktopLyrics => 'デスクトップ歌詞を閉じる';

  @override
  String get unlockDesktopLyrics => 'デスクトップ歌詞のロック解除 (ドラッグ可能)';

  @override
  String get lockDesktopLyricsTray => 'デスクトップ歌詞を固定 (位置固定)';

  @override
  String get msStoreLaunchFailed =>
      'Microsoft Storeの起動に失敗しました。ストアで検索して購入してください。';

  @override
  String get storeConnectFailed =>
      'アプリストアに接続して商品情報を取得できませんでした。ネットワークを確認して再試行してください。';

  @override
  String get msStoreSyncSuccess => 'Microsoft Storeの購入およびライセンス状態を同期しました';

  @override
  String get allProFeaturesUnlocked =>
      '現在のバージョンでは引き換えは不要です。すべてのPro機能が解放されています。';

  @override
  String get cannotConnectToMediaServer =>
      'メディアライブラリサーバーに接続できません。サービスが起動しているか確認してください。';

  @override
  String get playQueue => '再生キュー';

  @override
  String get clearPlaybackQueue => '再生キューを消去';

  @override
  String get confirmClearPlaybackQueue => 'キュー内のすべての保留中の曲を消去してもよろしいですか？';

  @override
  String get exitMultiSelect => '複数選択を終了';

  @override
  String selectedItemsCount(Object count) {
    return '$count件選択中';
  }

  @override
  String removeFromQueueWithCount(Object count) {
    return 'キューから削除 ($count曲)';
  }

  @override
  String get cancelSelection => '選択を解除';

  @override
  String get multiSelect => '複数選択';

  @override
  String get create => '作成';

  @override
  String get moreOptions => 'その他のオプション';

  @override
  String get detachToStandaloneWindow => '独立ウィンドウに分離';

  @override
  String get closeDrawer => 'ドロワーを閉じる';

  @override
  String get queueEmptyDragHint => 'ライブラリ、フォルダ、プレイリストから\n曲をここにドラッグできます';

  @override
  String get appendToQueueEnd => 'キューの末尾に追加';

  @override
  String addedSongsToQueueEnd(Object count) {
    return '$count曲をキューの末尾に追加しました';
  }

  @override
  String playlistSongsCleared(Object name) {
    return '「$name」を消去しました';
  }

  @override
  String playlistDeletedWithName(Object name) {
    return 'プレイリスト「$name」を削除しました';
  }

  @override
  String get clearSongs => '曲をすべてクリア';

  @override
  String get playlistEmptyDragHint =>
      'ライブラリからドラッグするか\nローカル音楽ファイルを直接ここにドラッグできます';

  @override
  String get standaloneQueueWindowTitle => '再生キューとプレイリスト - Vynody';

  @override
  String get standaloneQueueManagerTitle => '再生キュー - Vynody';

  @override
  String get dockBackToMainWindow => 'メインウィンドウに戻す';

  @override
  String get unpin => '最前面表示を解除';

  @override
  String get playNow => '今すぐ再生';

  @override
  String get standalonePlaylistDragHint => 'ローカル音楽ファイルを直接ここにドラッグして追加できます';

  @override
  String get standaloneQueueDragHint => 'ライブラリ、フォルダ、外部から曲をここにドラッグ';

  @override
  String get closeStandaloneQueue => '独立再生キューを閉じる';

  @override
  String get collapsePlayQueue => '再生キューを折りたたむ';

  @override
  String get expandPlayQueue => '再生キューを展開';

  @override
  String get enableLyricsTranslation => '歌詞翻訳を有効にする';

  @override
  String get disableLyricsTranslation => '歌詞翻訳を無効にする';

  @override
  String get generateLyricsTranslation => '歌詞翻訳を生成';

  @override
  String get enableWordByWordLyrics => '音節同期歌詞を有効にする';

  @override
  String get disableWordByWordLyrics => '音節同期歌詞を無効にする';

  @override
  String get generateWordByWordLyrics => '音節同期歌詞を生成';

  @override
  String get lyricsTranslationEnabled => '歌詞翻訳を有効にしました';

  @override
  String get lyricsTranslationDisabled => '歌詞翻訳を無効にしました';

  @override
  String get enableDescending => '降順を有効にする';

  @override
  String get currentlyDescending => '現在降順でソート中';

  @override
  String get currentlyAscending => '現在昇順でソート中';

  @override
  String get librarySourceFilterTitle => 'ライブラリソースの絞り込み';

  @override
  String get librarySourceAll => 'すべての音楽';

  @override
  String get librarySourceAllDescription => 'ローカルおよびインデックス済みのすべてのリモート音楽を含みます';

  @override
  String get librarySourceLocalOnly => 'ローカルデバイスのみ';

  @override
  String get librarySourceLocalOnlyDescription => 'このデバイスに保存されている音楽のみを表示します';

  @override
  String get librarySourceIndexedRemote => 'インデックス済みリモートサーバー';

  @override
  String get visualizerStyle => 'スペクトラムスタイル';

  @override
  String get visualizerStyleBars => 'クラシックバー';

  @override
  String get visualizerStyleSmoothWave => 'スムーズウェーブ';

  @override
  String get visualizerStyleFloatingBars => 'フローティングキャップ';

  @override
  String get visualizerStyleRadial => 'ラジアルヘイロー';

  @override
  String get visualizerStyleMatrix => 'ネオンマトリックス';

  @override
  String get visualizerStyleMirroredWave => 'ミラーウェーブ';

  @override
  String get replaceButton => 'ボタンを変更';

  @override
  String selectedArtistsWithTotalSongs(Object artistCount, Object songCount) {
    return '$artistCount名のアーティストを選択中 ($songCount曲)';
  }

  @override
  String get jellyfinAlbum => 'Jellyfin アルバム';

  @override
  String get navidromeAlbum => 'Navidrome アルバム';

  @override
  String get jellyfinArtist => 'Jellyfin アーティスト';

  @override
  String get navidromeArtist => 'Navidrome アーティスト';

  @override
  String get jellyfinPlaylist => 'Jellyfin プレイリスト';

  @override
  String get navidromePlaylist => 'Navidrome プレイリスト';

  @override
  String get unknownPlaylist => '不明なプレイリスト';

  @override
  String get loadingServerPlaylists => 'サーバーのプレイリストを読み込み中...';

  @override
  String get jellyfinMediaDeletionPermissionHint =>
      '（Jellyfin ユーザーに「メディアの削除を許可」権限があるか確認してください）';

  @override
  String get trialResetDialogTitle => '試用期間がリセットされました';

  @override
  String trialResetDialogSubtitle(Object days) {
    return '$days日間のPro無料試用が再開されました';
  }

  @override
  String trialResetDialogMessage(Object days) {
    return '以前のバージョンにおける不具合により、Pro機能の $days 日間無料試用期間をリセットいたしました。すべてのプレミアム機能がご利用いただけます。ご理解とご支援に感謝いたします！';
  }

  @override
  String get trialResetDialogButton => '始める';

  @override
  String get eqClippingWarning => '音量が大きすぎます。音割れを防ぐためプリアンプゲインを下げてください。';

  @override
  String get eqAutoPreamp => '自動減衰';

  @override
  String get eqAutoPreampTooltip => '音割れを防ぐためにプリアンプゲインを自動で下げます';

  @override
  String get lyricsTimelineTitle => '歌詞タイムライン';

  @override
  String lyricsTimelineSubtitle(int count) {
    return '最新 $count 件の変更スナップショットを保持し、いつでも比較・復元できます';
  }

  @override
  String get lyricsTimelineMaxHistoryLabel => '歌詞タイムライン履歴の上限';

  @override
  String get lyricsTimelineMaxHistoryDescription =>
      '1曲あたりに保持する変更履歴の最大件数（最大 50 件）';

  @override
  String lyricsTimelineMaxHistoryCountOption(int count) {
    return '$count 件';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionDefault(int count) {
    return '$count 件（デフォルト）';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionMax(int count) {
    return '$count 件（最大）';
  }

  @override
  String get restoreThisVersion => 'このバージョンを復元';

  @override
  String get noTimelineHistory => '変更履歴はありません';

  @override
  String get noTimelineHistoryHint =>
      '編集、タイムライン調整、歌詞インポートを行うと、ここにスナップショットが自動記録されます';

  @override
  String get currentVersion => '現在のバージョン';

  @override
  String get timelineActionManualEdit => '手動編集';

  @override
  String get timelineActionTimelineAdjust => 'タイムライン調整';

  @override
  String get timelineActionOnlineMatch => 'オンラインマッチ';

  @override
  String get timelineActionImportFile => 'ファイル読み込み';

  @override
  String get timelineActionAiGenerate => 'AI 生成';

  @override
  String get timelineActionInitial => '初期歌詞';

  @override
  String get timelineActionRestore => 'ロールバック';

  @override
  String get lyricsRestoredSuccess => '歌詞をこのバージョンに復元しました';

  @override
  String get genres => 'ジャンル';

  @override
  String get viewGenreDetails => 'ジャンルの詳細を表示';

  @override
  String get copyGenreName => 'ジャンル名をコピー';

  @override
  String selectedGenresWithTotalSongs(Object genreCount, Object songCount) {
    return '$genreCount件のジャンルを選択中 ($songCount曲)';
  }

  @override
  String get viewYearDetails => '年代の詳細を表示';

  @override
  String get copyYearName => '年代をコピー';

  @override
  String get years => '年代';

  @override
  String get unknownYear => '年不明';

  @override
  String selectedYearsWithTotalSongs(Object yearCount, Object songCount) {
    return '$yearCount件の年代を選択中 ($songCount曲)';
  }

  @override
  String get ratedSongs => '評価済み';

  @override
  String get thisWeekTop => '今週のよく聴く曲';

  @override
  String get thisWeekTopSubtitle => '過去7日間で最も再生された曲';

  @override
  String get thisWeekTopAlbumsSubtitle => '過去7日間で最も再生されたアルバム';

  @override
  String get timeMachine => 'タイムマシン';

  @override
  String get timeMachineSubtitle => 'しばらく聴いていないお気に入りのアルバムを再発見';

  @override
  String get timeMachineSongsSubtitle => 'しばらく聴いていないお気に入りの曲を再発見';

  @override
  String get emptyTimeMachineSongs => '再発見するお気に入りの曲はまだありません';

  @override
  String get topRated => '高評価';

  @override
  String get topRatedSubtitle => '4〜5つ星のお気に入りコレクション';

  @override
  String get emptyTimeMachine => '再発見するお気に入りのアルバムはまだありません';

  @override
  String get emptyTopRated => '4〜5つ星の楽曲はまだありません';

  @override
  String get emptyThisWeekTop => '今週の再生履歴はありません';

  @override
  String get quickEntries => 'クイックアクセス';

  @override
  String get viewAll => 'すべて表示';

  @override
  String get ratedSongsSubtitle => 'ライブラリ内のすべての評価済み楽曲';

  @override
  String get emptyRatedSongs => '評価された楽曲はまだありません';

  @override
  String get sortRating => '評価';

  @override
  String get sortSongTitle => '曲名';

  @override
  String get sortArtist => 'アーティスト';

  @override
  String get sortByName => '名前';

  @override
  String get sortAlbumCount => 'アルバム数';

  @override
  String get allStars => 'すべての星';

  @override
  String get homeTab => 'ライブラリ';

  @override
  String get allPlaylists => 'すべてのプレイリスト';

  @override
  String get viewPlaylistDetails => 'プレイリストの詳細を表示';

  @override
  String get lastFmSectionTitle => 'Last.fm';

  @override
  String get lastFmSectionDescription => '再生中の曲を Last.fm アカウントに記録します。';

  @override
  String get lastFmScrobblingEnabledTitle => 'スクロブルを有効化';

  @override
  String get lastFmScrobblingEnabledDescription =>
      '再生時間が基準を超えた曲を自動的に Last.fm に記録します。';

  @override
  String get lastFmScrobbleRemoteTitle => 'リモートライブラリを含める';

  @override
  String get lastFmScrobbleRemoteDescription =>
      'Subsonic、Jellyfin、WebDAV、SMB の曲もスクロブルします。サーバー側で既に Last.fm と連携している場合は重複記録になります。';

  @override
  String get lastFmAccountTitle => 'アカウント';

  @override
  String get lastFmNotConnected => '未接続';

  @override
  String lastFmConnectedAs(Object username) {
    return '接続中：$username';
  }

  @override
  String get lastFmConnect => 'Last.fm に接続';

  @override
  String get lastFmCompleteAuthorization => '認証を完了しました';

  @override
  String get lastFmDisconnect => '接続を解除';

  @override
  String get lastFmAuthorizationPending => 'ブラウザで認証ページを開きました。';

  @override
  String get lastFmAuthorizationHint =>
      'ブラウザで Last.fm にログインし Vynody を許可してから、ここに戻って「認証を完了しました」を押してください。';

  @override
  String get lastFmAuthorizationSuccess => 'Last.fm に接続しました。';

  @override
  String lastFmAuthorizationFailed(Object message) {
    return '接続に失敗しました：$message';
  }

  @override
  String get lastFmOpenAuthorizationPage => '認証ページを開き直す';

  @override
  String lastFmLastScrobble(Object time) {
    return '最後に送信できた日時：$time';
  }

  @override
  String get lastFmNeverScrobbled => 'まだ送信された記録はありません';

  @override
  String lastFmPendingCount(Object count) {
    return '$count 件送信待ち';
  }

  @override
  String get lastFmCredentialsMissing =>
      'このビルドには Last.fm の認証情報が含まれていないため、スクロブルは利用できません。';

  @override
  String lanSyncLyricsReceived(int added, int updated, int skipped) {
    return '歌詞を同期しました：追加 $added、更新 $updated、スキップ $skipped';
  }

  @override
  String lanSyncLyricsSent(int count) {
    return '歌詞を送信しました：$count 曲';
  }

  @override
  String lanSyncLyricsSyncResult(
    int matched,
    int added,
    int updated,
    int skipped,
  ) {
    return '同期完了：一致 $matched、追加 $added、更新 $updated、スキップ $skipped';
  }

  @override
  String lanSyncPlaylistsReceived(int playlists, int songs) {
    return 'プレイリスト $playlists 件、$songs 曲を受信しました';
  }

  @override
  String lanSyncPlaylistsReceivedPartial(
    int playlists,
    int songs,
    int missing,
  ) {
    return 'プレイリスト $playlists 件、$songs 曲を受信しました（$missing 曲は未一致）';
  }

  @override
  String lanSyncPlaylistsSent(int playlists, int songs) {
    return 'プレイリスト $playlists 件、$songs 曲を送信しました';
  }

  @override
  String lanSyncErrorStatus(int status) {
    return '相手の端末がエラーを返しました（HTTP $status）';
  }

  @override
  String get lanSyncErrorTimeout =>
      '接続がタイムアウトしました。2 台の端末が同じネットワークにあるか確認してください。';

  @override
  String get lanSyncErrorNetwork => '端末に接続できませんでした';

  @override
  String lanSyncPlaylistsAmbiguous(int count) {
    return '$count 曲は候補が複数あったため、最も可能性の高いものを使用しました';
  }

  @override
  String get lanSyncErrorBusy => 'この端末との同期はまだ実行中です';

  @override
  String get lanSyncErrorSessionExpired => '転送セッションの有効期限が切れました。もう一度お試しください。';

  @override
  String get lanSyncProgressPreparing => '同期する内容を準備しています…';

  @override
  String get lanSyncProgressTransferring => '転送中';

  @override
  String get lanSyncProgressImporting => 'インポート中';

  @override
  String get lanSyncProgressIngesting => 'ライブラリに追加中…';

  @override
  String lanSyncProgressCount(int processed, int total) {
    return '$processed/$total';
  }

  @override
  String get lanSyncCancel => 'キャンセル';

  @override
  String get lanSyncCancelling => 'キャンセル中…';

  @override
  String get lanSyncCancelled => '同期をキャンセルしました';

  @override
  String lanSyncSendingTo(String device) {
    return '$device に送信中';
  }

  @override
  String lanSyncReceivingFrom(String device) {
    return '$device から受信中';
  }

  @override
  String get lanSyncResultTitle => '同期が完了しました';

  @override
  String get lanSyncResultPlaylists => 'プレイリスト';

  @override
  String get lanSyncResultAdded => '追加';

  @override
  String get lanSyncResultUpdated => '更新';

  @override
  String get lanSyncResultSkipped => 'スキップ';

  @override
  String get lanSyncResultMissing => '未一致';

  @override
  String get lanSyncResultAmbiguous => '候補が複数';

  @override
  String lanSyncResultMoreSamples(int count) {
    return '他 $count 件…';
  }

  @override
  String get lanSyncViewDetails => '詳細を表示';

  @override
  String get lanSyncLastSync => '前回の同期';

  @override
  String get lanSyncLastSyncNever => 'この端末はまだ同期していません';

  @override
  String get animationsAndEffectsGroup => 'アニメーションと視覚効果';

  @override
  String get playingIndicatorAnimation => '再生中アイコンのアニメーション';

  @override
  String get playingIndicatorAnimationDescription =>
      'オフにすると、再生中の曲はアニメーション付きイコライザーの代わりに静止した一時停止／再生アイコンを表示します。';

  @override
  String get miniPlayerSpectrum => 'ミニプレーヤーのスペクトラム';

  @override
  String get miniPlayerSpectrumDescription =>
      'オフにすると、フローティングドックのミニプレーヤー背面の FFT スペクトラムを表示しません。';

  @override
  String get blurEffect => 'すりガラス・ぼかし効果';

  @override
  String get blurEffectDescription =>
      'ドック、ダイアログ、フローティングシートですりガラスのぼかしを使用します。無効にすると GPU 負荷が軽減され滑らかさが向上します。';

  @override
  String get lyricsBlurEffect => '歌詞のぼかし効果';

  @override
  String get lyricsBlurEffectDescription =>
      '歌詞モードの非フォーカス行にガウスぼかしを適用します。オフにすると展開やスクロールのフレームレートが向上します。';

  @override
  String get searchResultsCurrentFolder => '現在のフォルダとサブフォルダ';

  @override
  String get searchResultsGlobal => '全体の検索結果';

  @override
  String get searchResultsFolders => '一致するフォルダ';

  @override
  String get searchResultsSongs => '一致する曲';

  @override
  String get remoteSearchCachedTitle => 'キャッシュ済みの項目';

  @override
  String get remoteSearchDeepAction => 'リモートサーバーを詳細検索';

  @override
  String get remoteSearchDeepSearching => 'リモートディレクトリを詳細検索中...';

  @override
  String get remoteSearchDeepStop => '検索を停止';

  @override
  String get remoteSearchDeepCompleted => '詳細検索が完了しました';

  @override
  String get searchFolderHint => '曲やフォルダを検索...';

  @override
  String get spatialAudio => '空間オーディオ';

  @override
  String get spatialAudioOff => 'オフ';

  @override
  String get spatialAudioConcertHall => 'コンサートホール';

  @override
  String get spatialAudioNaturalEcho => '軽めのエコー';

  @override
  String get spatialAudioOffDescription => '空間リバーブを加えない原音のままの再生';

  @override
  String get spatialAudioConcertHallDescription => '広がりと立体感のあるコンサートホールの音場を再現';

  @override
  String get spatialAudioNaturalEchoDescription =>
      '原音のディテールを忠実に保ちつつ、控えめで自然な残響を加えます';

  @override
  String get proFeatureUsbAudioExclusiveTitle => 'USB DAC 排他モード';

  @override
  String get proFeatureUsbAudioExclusiveDesc =>
      'Android のシステムミキサーをバイパスし、外部 USB DAC へ PCM 音声を直接出力します';

  @override
  String get androidUsbAudioTitle => 'USB オーディオ出力';

  @override
  String get androidUsbAudioDescription =>
      'Android システムのリサンプリングをバイパスし、外部 USB DAC へ直接出力します。排他モード有効中は他のアプリは消音されます。';

  @override
  String get androidUsbExclusiveModeTitle => 'USB 排他モード';

  @override
  String get androidUsbExclusiveModeDescription =>
      '接続された USB DAC を排他的に占有し、ビットパーフェクト出力を行います';

  @override
  String get androidUsbDeviceTitle => 'USB オーディオデバイス';

  @override
  String get androidUsbNoDeviceDetected =>
      'USB オーディオデバイスが検出されません。DAC を接続して更新してください。';

  @override
  String get androidUsbRefreshDevices => 'デバイスを更新';

  @override
  String get androidUsbExclusiveDetachedNotice =>
      'USB オーディオデバイスが切断されました。システム音声出力に戻しました。';

  @override
  String get androidUsbExclusiveBadgeTooltip =>
      'USB 排他モードが有効です（タップしてオーディオ設定を開く）';

  @override
  String get androidUsbExclusiveEffectsDisabledBanner =>
      'USB DAC 排他モード（ビットパーフェクト）が有効なため、サウンドエフェクトと再生速度の調整は無効になっています。';

  @override
  String get androidUsbExclusiveEffectsDisabledStatus =>
      'USB DAC 排他モードでは利用できません';

  @override
  String get androidUsbExclusiveFadeDisabledHint =>
      'USB DAC 排他モードではオーディオのフェード効果が自動的に無効になります';

  @override
  String get applyCoverToDirectorySongs => '同じフォルダ内のすべての曲にカバーを適用';

  @override
  String applyCoverToDirectoryEligibleHint(Object album, Object count) {
    return 'このフォルダ内の $count 曲が「$album」で一致しています。カバーのみ更新されます';
  }

  @override
  String get applyCoverToDirectoryExternalHint => '外部から開いた曲やライブラリ外の曲では利用できません';

  @override
  String get applyCoverToDirectorySingleTrackHint => '同じフォルダ内に他の曲がありません';

  @override
  String get applyCoverToDirectoryAlbumMismatchHint =>
      '同じフォルダ内の曲のアルバム名が一致しないか空のため無効です';

  @override
  String tagCompletionSuccessWithDirectoryCover(Object count) {
    return 'タグを補完して保存し、同じフォルダ内の $count 曲にカバーを適用しました';
  }

  @override
  String get smbShareLabel => '共有フォルダ / Share (任意)';

  @override
  String get smbShareHint => '例: music (空欄で共有リストを参照)';

  @override
  String get smbDomainLabel => 'ワークグループ / ドメイン (任意)';

  @override
  String get detectedSharesHint => '次の共有フォルダが検出されました (タップして入力):';

  @override
  String get noDirectoriesAddedTitle => 'フォルダがまだ追加されていません';

  @override
  String get noDirectoriesAddedDesc =>
      '音楽のルートフォルダがまだ追加されていません。アプリに入って後で追加しますか？';

  @override
  String get exploreAppFirst => 'まずは見てみる';

  @override
  String get selectFoldersToScan => 'スキャンする音楽フォルダを選択';

  @override
  String get noRootFoldersSelected => '選択されたルートフォルダはありません';

  @override
  String get tapAddFolderTip => '下のボタンをタップしてローカルの音楽フォルダを追加してください';

  @override
  String get addFolder => 'ローカルフォルダー';

  @override
  String get saveAndScan => '保存してスキャン';

  @override
  String get filterBySource => 'ソースで絞り込み';

  @override
  String get collapsePlaybackTip => '下に引くかタップして閉じる';

  @override
  String get collapsePlayback => '再生画面を閉じる';

  @override
  String get loadingPlaylistTracks => 'プレイリストの曲を読み込み中...';

  @override
  String get loadingRemoteLibrary => 'リモートライブラリを読み込み中...';

  @override
  String get noIndexedRemoteFolders => 'インデックス済みのリモートフォルダはありません';

  @override
  String get noIndexedRemoteFoldersDesc =>
      'SMB / WebDAV ブラウザでフォルダを右クリックまたは複数選択してライブラリに追加できます。';

  @override
  String get miniMode => 'ミニモード';

  @override
  String errorLoadingServers(String error) {
    return 'サーバーの読み込みに失敗しました: $error';
  }

  @override
  String userLabel(String username) {
    return 'ユーザー: $username';
  }

  @override
  String get anonymousUser => '匿名';

  @override
  String get transcodeBitrateRaw => 'オリジナル (変換なし)';

  @override
  String get transcodeBitrate320 => '320 kbps (高音質)';

  @override
  String get transcodeBitrate192 => '192 kbps (標準)';

  @override
  String get transcodeBitrate128 => '128 kbps (低帯域幅)';

  @override
  String songsFoundCount(int count) {
    return '見つかった曲: $count';
  }

  @override
  String autoDetectedPath(String path) {
    return '自動検出されたパス: $path';
  }

  @override
  String get directoryNotSelected => '未選択';

  @override
  String errorWithDetails(String error) {
    return 'エラー: $error';
  }

  @override
  String get renamePlaylistFailed => 'プレイリスト名の変更に失敗しました';

  @override
  String get emptyParen => '(空)';

  @override
  String lyricsLinesCount(int count) {
    return '$count 行';
  }

  @override
  String timelineOffsetMs(String offset) {
    return 'オフセット: ${offset}ms';
  }

  @override
  String get smbConnectedNoShares => '接続に成功しましたが、共有フォルダーが見つかりませんでした。';

  @override
  String smbConnectedFoundShares(int count) {
    return '接続に成功しました！$count 個の共有フォルダーが見つかりました。';
  }

  @override
  String get loudnessNormalizationGroup => 'ラウドネスノーマライゼーション';

  @override
  String get loudnessNormalizationTitle => '曲の音量を自動調整';

  @override
  String get loudnessNormalizationDescription =>
      'ITU-R BS.1770 / ReplayGain 規格に基づき曲ごとの再生音量を自動調整し、曲切り替え時の音量差を抑えます。';

  @override
  String get loudnessNormalizationModeLabel => 'ノーマライズモード';

  @override
  String get loudnessModeTrack => 'トラック別';

  @override
  String get loudnessModeAlbum => 'アルバム別';

  @override
  String get loudnessTargetLufsLabel => 'ターゲットラウドネス';

  @override
  String get loudnessClippingProtectionTitle => 'トゥルーピーク・クリッピング保護';

  @override
  String get loudnessClippingProtectionDescription =>
      '測定されたトゥルーピークに基づきプラスゲインの上限を -1.0 dBTP に制限し、音割れを防ぎます。';

  @override
  String get loudnessMultithreadedAnalysisTitle => 'マルチスレッド解析';

  @override
  String get loudnessMultithreadedAnalysisDescription =>
      'CPUコア数に応じて複数のワーカースレッドを自動的に使用し、ラウドネス解析を高速化します。CPU使用率やディスクI/Oが増加する場合があります。';

  @override
  String get loudnessBackfillButton => '不足分のラウドネスを解析';

  @override
  String get loudnessBackfillStopButton => '解析を停止';

  @override
  String get loudnessBackfillStopping => '停止中...';

  @override
  String loudnessBackfillProgress(int analyzed, int total) {
    return 'ラウドネスデータ取得済み: $analyzed / $total 曲（ローカル）';
  }

  @override
  String loudnessBackfillRunningDetail(String name, int completed) {
    return '解析中: $name（$completed 曲完了）';
  }

  @override
  String loudnessBackfillFailedSummary(int failed) {
    return 'ファイルが見つからないかデコードできないため、$failed 曲のローカル楽曲がスキップされました';
  }

  @override
  String loudnessBackfillLastError(String error) {
    return '最新のエラー: $error';
  }

  @override
  String loudnessBackfillRetryFailedButton(int count) {
    return '失敗した曲を再試行（$count）';
  }

  @override
  String get serverTypeMediaLibrary => 'メディアライブラリ';

  @override
  String get serverTypeRemoteDirectory => 'リモートディレクトリ';

  @override
  String serverTypeMismatchWarning(String detectedType, String selectedType) {
    return '検出されたサーバーは $detectedType ですが、現在は $selectedType が選択されています。';
  }

  @override
  String switchToServerType(String type) {
    return '$type に切り替え';
  }

  @override
  String cueFilesSectionTitle(int count) {
    return 'CUE シート（$count）';
  }

  @override
  String get cueParseAction => '解析';

  @override
  String get cueDialogTitle => 'CUE 解析・分割';

  @override
  String get cueTextEncoding => '文字エンコーディング';

  @override
  String get cueEncodingAuto => '自動検出';

  @override
  String cueDetectedEncodingHint(String encoding) {
    return '検出済み: $encoding';
  }

  @override
  String get cueSourceAudio => 'ソース音声';

  @override
  String get cueSourceAudioMissing => '対応する音声ファイルが見つかりません';

  @override
  String cueSourceAudioFallbackHint(String fileName) {
    return '同名ファイルと一致: $fileName';
  }

  @override
  String get cueSelectSourceAudio => '音声ファイルを選択';

  @override
  String cueTracksSelected(int selected, int total) {
    return '$selected / $total 曲を選択中';
  }

  @override
  String get cueSelectAllTracks => 'すべて選択';

  @override
  String get cueDeselectAllTracks => 'すべて選択解除';

  @override
  String get cueEditTrackTooltip => 'トラック情報を編集';

  @override
  String get cueCreateAlbumSubfolder => 'アルバム名のサブフォルダーを作成';

  @override
  String get cueCopyCoverArt => 'アルバムアートワークを引き継ぐ';

  @override
  String get cueKeepOriginalHint => '元の CUE シートと音声ファイルは変更・削除されずそのまま保持されます。';

  @override
  String get cueStartSplit => '分割を開始';

  @override
  String cueSplittingProgress(int current, int total) {
    return '分割中 $current/$total';
  }

  @override
  String cueSplitCompleted(int count) {
    return '分割完了：$count 曲を書き出しました';
  }

  @override
  String cueSplitCompletedWithFailures(int success, int failed) {
    return '$success 曲を書き出し、$failed 曲が失敗しました';
  }

  @override
  String cueSplitCancelled(int count) {
    return '分割をキャンセルしました（$count 曲書き出し済み）';
  }

  @override
  String get cueNoTracksFound => 'この CUE シートから有効なトラックが見つかりませんでした';

  @override
  String get cueLoadFailed => 'CUE ファイルの読み込みまたは解析に失敗しました';

  @override
  String get cueUnknownAlbum => '不明なアルバム';

  @override
  String get cueUnknownArtist => '不明なアーティスト';

  @override
  String get autoCheckUpdatesTitle => '起動時にアップデートを自動確認';

  @override
  String get autoCheckUpdatesDescription => 'ローカル再生を妨げずに新しいリリースを静かに確認します';

  @override
  String get ignoreThisVersion => 'このバージョンを無視';

  @override
  String get viewUpdate => '表示';

  @override
  String updateAvailableToast(String version) {
    return '新しいバージョン v$version が利用可能です';
  }

  @override
  String updateAvailableBannerSubtitle(String currentVersion) {
    return '現在のバージョン v$currentVersion。リリースページから最新版を入手できます。';
  }

  @override
  String get includePrereleaseUpdatesTitle => 'ベータ版アップデートを受信';

  @override
  String get includePrereleaseUpdatesDescription =>
      '正式リリース前の新機能をいち早く試せます。動作が不安定な場合があります。';

  @override
  String get enablePrereleaseDialogTitle => 'ベータ版アップデートチャンネルを有効化';

  @override
  String get enablePrereleaseDialogContent =>
      'ベータ版には検証中の新機能や変更が含まれており、予期せぬ不具合が発生する可能性があります。また、ローカルのデータ構造が更新された場合、古い安定版へ直接ダウングレードすることはできません。ベータ版アップデートを受信しますか？';

  @override
  String get enablePrereleaseConfirm => '有効にする';

  @override
  String get disablePrereleaseReturnToStableHint =>
      'ベータ版アップデートを無効にしました。より新しい安定版がリリースされると、自動的に安定チャンネルに戻ります。';

  @override
  String get betaReleaseBadge => 'ベータ版';

  @override
  String betaUpdateAvailableToast(String version) {
    return '新しいベータ版 v$version が利用可能です';
  }

  @override
  String discNumberLabel(int number) {
    return 'ディスク $number';
  }

  @override
  String discNumberLabelWithTotal(int number, int total) {
    return 'ディスク $number/$total';
  }

  @override
  String get cloudBackupSectionTitle => 'クラウドバックアップ';

  @override
  String get cloudBackupDescription => '設定、歌詞、プレイリストを自分のクラウドフォルダーにバックアップします。';

  @override
  String get cloudBackupStatusTitle => 'バックアップ状況';

  @override
  String get cloudBackupNoTargetTitle => 'バックアップ先が未設定です';

  @override
  String get cloudBackupNoTargetSubtitle =>
      'WebDAV または SMB のバックアップ先を追加するとバックアップを開始できます。';

  @override
  String cloudBackupLastBackup(String time, String target) {
    return '最終バックアップ：$time · $target';
  }

  @override
  String cloudBackupLastSummary(int settings, int lyrics, int playlists) {
    return '設定 $settings 件 · 歌詞 $lyrics 件 · プレイリスト $playlists 件';
  }

  @override
  String get cloudBackupNeverBackedUp => '現在のバックアップ先にはまだバックアップがありません';

  @override
  String get cloudBackupBackupNow => '今すぐバックアップ';

  @override
  String get cloudBackupAddTarget => 'バックアップ先を追加';

  @override
  String get cloudBackupScopeTitle => 'バックアップ範囲';

  @override
  String get cloudBackupScopeSettings => '設定';

  @override
  String get cloudBackupScopeSettingsDesc =>
      '画面、再生、音響、歌詞 AI の設定。API キーやアカウントのパスワードは含まれません';

  @override
  String get cloudBackupScopeLyrics => '歌詞';

  @override
  String get cloudBackupScopeLyricsDesc => '歌詞キャッシュと翻訳キャッシュ';

  @override
  String get cloudBackupScopePlaylists => 'プレイリスト';

  @override
  String get cloudBackupScopePlaylistsDesc =>
      'すべてのプレイリストとお気に入り。復元時にメタデータでローカルの曲と照合します';

  @override
  String cloudBackupSettingsCount(int count) {
    return '$count 件';
  }

  @override
  String cloudBackupLyricsCount(int lyrics, int translations) {
    return '歌詞 $lyrics 件 · 翻訳 $translations 件';
  }

  @override
  String cloudBackupPlaylistsCount(int count) {
    return 'プレイリスト $count 件';
  }

  @override
  String get cloudBackupTargetsTitle => 'バックアップ先';

  @override
  String get cloudBackupNoTargets => 'バックアップ先はまだありません';

  @override
  String get cloudBackupActiveTag => '現在';

  @override
  String get cloudBackupTestConnection => '接続テスト';

  @override
  String get cloudBackupEditTarget => '編集';

  @override
  String get cloudBackupDeleteTarget => '削除';

  @override
  String get cloudBackupDeleteTargetConfirm =>
      'このバックアップ先を削除しますか？クラウド上の既存のバックアップファイルは削除されません。';

  @override
  String get cloudBackupConnectionSuccess => '接続に成功しました';

  @override
  String cloudBackupConnectionFailed(String error) {
    return '接続に失敗しました：$error';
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
  String get cloudBackupComingSoon => '近日公開';

  @override
  String get cloudBackupChooseType => 'バックアップ先の種類を選択';

  @override
  String get cloudBackupRestoreTitle => 'クラウドから復元';

  @override
  String get cloudBackupRestoreDesc => 'バックアップを選択し、変更内容を確認して競合を処理します';

  @override
  String get cloudBackupHistoryTitle => 'バックアップ履歴';

  @override
  String get cloudBackupHistoryDesc => '直近のバックアップ結果とサイズを確認します';

  @override
  String get cloudBackupChooseBackup => '復元するバックアップを選択';

  @override
  String get cloudBackupRestoreEmpty => 'クラウドフォルダーにバックアップファイルがまだありません';

  @override
  String get cloudBackupPreviewTitle => '復元プレビュー';

  @override
  String cloudBackupPreviewSource(
    String device,
    String appVersion,
    String time,
  ) {
    return 'ソース：$device · $appVersion · $time';
  }

  @override
  String cloudBackupPreviewSettings(int count) {
    return '設定：$count 件を書き込みます';
  }

  @override
  String cloudBackupPreviewLyrics(int added, int modified, int unchanged) {
    return '歌詞：新規 $added 件、変更 $modified 件、変更なし $unchanged 件';
  }

  @override
  String cloudBackupPreviewPlaylists(
    int count,
    int matched,
    int missing,
    int ambiguous,
  ) {
    return 'プレイリスト：$count 件、照合済み $matched 曲、未照合 $missing 曲、候補複数 $ambiguous 曲';
  }

  @override
  String get cloudBackupPreviewNoScope => 'このバックアップには復元可能なデータが含まれていません';

  @override
  String get cloudBackupRestoreLyricsPolicy => '歌詞の競合処理';

  @override
  String get cloudBackupLyricsKeepLocal => 'ローカルの既存の歌詞を保持する';

  @override
  String get cloudBackupLyricsPreferCloud => 'バックアップでローカルの歌詞を上書きする';

  @override
  String get cloudBackupRestorePlaylistPolicy => '同名プレイリストの処理';

  @override
  String get cloudBackupPlaylistMerge => '曲をマージする';

  @override
  String get cloudBackupPlaylistOverwrite => 'ローカルの同名プレイリストを置き換える';

  @override
  String get cloudBackupPlaylistCopy => 'コピーとして保存する';

  @override
  String get cloudBackupRestoreConfirm => '復元を開始';

  @override
  String get cloudBackupCancel => 'キャンセル';

  @override
  String get cloudBackupDone => '完了';

  @override
  String get cloudBackupProgressBackup => 'バックアップ中…';

  @override
  String get cloudBackupProgressRestore => '復元中…';

  @override
  String get cloudBackupProgressList => 'クラウドのバックアップを読み込み中…';

  @override
  String get cloudBackupProgressDownload => 'バックアップをダウンロードして解析中…';

  @override
  String cloudBackupBackupSuccess(int settings, int lyrics, int playlists) {
    return 'バックアップが完了しました：設定 $settings 件、歌詞 $lyrics 件、プレイリスト $playlists 件';
  }

  @override
  String cloudBackupBackupFailed(String error) {
    return 'バックアップに失敗しました：$error';
  }

  @override
  String cloudBackupRestoreFailed(String error) {
    return '復元に失敗しました：$error';
  }

  @override
  String get cloudBackupRestoreDoneTitle => '復元が完了しました';

  @override
  String cloudBackupRestoreSettingsSummary(int count) {
    return '設定を $count 件書き込みました';
  }

  @override
  String cloudBackupRestoreLyricsSummary(
    int added,
    int updated,
    int unchanged,
    int translations,
  ) {
    return '歌詞：新規 $added 件、更新 $updated 件、変更なし $unchanged 件、翻訳 $translations 件を書き込みました';
  }

  @override
  String cloudBackupRestorePlaylistsSummary(
    int created,
    int updated,
    int songsAdded,
    int missing,
    int ambiguous,
  ) {
    return 'プレイリスト：新規 $created 件、更新 $updated 件、曲を追加 $songsAdded 曲、未照合 $missing 曲、候補複数 $ambiguous 曲';
  }

  @override
  String get cloudBackupRestartNeeded => '一部の設定はアプリを再起動すると反映されます。';

  @override
  String get cloudBackupMissingSamples => '照合できなかった曲（サンプル）';

  @override
  String get cloudBackupAmbiguousSamples => '候補が複数ある曲（サンプル）';

  @override
  String get cloudBackupNoScopeSelected => 'バックアップ範囲を 1 つ以上選択してください';

  @override
  String get cloudBackupNoTargetSelected => '先にバックアップ先を追加して選択してください';

  @override
  String get cloudBackupTargetName => '名前';

  @override
  String get cloudBackupTargetUrl => 'サーバーアドレス';

  @override
  String get cloudBackupTargetUsername => 'ユーザー名';

  @override
  String get cloudBackupTargetPassword => 'パスワード';

  @override
  String get cloudBackupTargetShare => 'SMB 共有名';

  @override
  String get cloudBackupTargetRemoteDir => 'リモートディレクトリ';

  @override
  String get cloudBackupTargetIgnoreSsl => 'SSL 証明書エラーを無視する';

  @override
  String get cloudBackupTargetTest => '接続テスト';

  @override
  String get cloudBackupTargetSave => '保存';

  @override
  String get cloudBackupTargetRequired => '必須項目を入力してください';

  @override
  String get cloudBackupTargetSaved => 'バックアップ先を保存しました';

  @override
  String get cloudBackupTargetDeleted => 'バックアップ先を削除しました';

  @override
  String cloudBackupTargetTestFailed(String error) {
    return 'テストに失敗しました：$error';
  }

  @override
  String cloudBackupRemoteFileSize(String size, String time) {
    return '$size · $time';
  }

  @override
  String get updateNow => '今すぐ更新';

  @override
  String get updateOnExit => '終了時に更新';

  @override
  String get updateRestartNow => '今すぐ再起動して更新';

  @override
  String get updateScheduled => 'Vynody の終了時に更新します。タスクトレイに最小化しても更新は始まりません。';

  @override
  String get updateUnavailable =>
      'アプリ内で更新できません。GitHub Releases からダウンロードしてください。';

  @override
  String get updateReady => '更新のダウンロードと検証が完了しました。';

  @override
  String get updateNotes => 'リリースノート';

  @override
  String get updateAttemptFailed =>
      '更新に失敗しました。再試行するか、GitHub Releases からダウンロードしてください。';

  @override
  String get cloudBackupRestoreSourceFallback => '不明なデバイス';

  @override
  String get cloudBackupAppVersionUnknown => '不明なバージョン';

  @override
  String get cloudBackupTargetEditTitle => 'バックアップ先を編集';

  @override
  String get cloudBackupTargetAddTitle => 'バックアップ先を追加';

  @override
  String get cloudBackupNamePlaceholder => '例：自宅の NAS';

  @override
  String get cloudBackupUrlWebdavPlaceholder =>
      '例：http://192.168.1.10:5244/dav';

  @override
  String get cloudBackupUrlSmbPlaceholder =>
      '例：192.168.1.10 または smb://192.168.1.10';

  @override
  String get cloudBackupRemoteDirPlaceholder => '例：/VynodyBackups';

  @override
  String get cloudBackupRestoreSettings => '設定を復元';

  @override
  String get cloudBackupRestoreLyrics => '歌詞を復元';

  @override
  String get cloudBackupRestorePlaylists => 'プレイリストを復元';

  @override
  String get cloudBackupDesktopOnly => '現在デスクトップ版のみ対応しています';

  @override
  String get cloudBackupNotConfigured => 'アプリの認証情報が未設定です';

  @override
  String get cloudBackupOAuthHint =>
      '「接続テスト」をタップするとシステムのブラウザーが開き、アカウントの認証を行います。認証トークンはこの端末に暗号化して保存されます。今すぐ保存して、初回のバックアップまたは復元時に認証することもできます。';

  @override
  String get aiPaletteSettingsGroup => 'AI カラーパレット提案';

  @override
  String get aiPaletteModelTitle => '画像認識モデル';

  @override
  String get aiPaletteNotConfiguredStatus => '未設定';

  @override
  String get aiPaletteVisionModelHint =>
      '画像認識に対応したマルチモーダルモデルを選択してください。AI 歌詞プロバイダーが設定済みの場合は既存の認証情報を再利用できます。';

  @override
  String get aiPaletteConfigure => '設定';

  @override
  String get aiPaletteMenuAction => 'AI パレット提案';

  @override
  String get aiPaletteSuggestionTitle => 'AI パレット提案';

  @override
  String get aiPaletteNoCover => 'この曲には利用可能なアートワークがないため、パレットを生成できません。';

  @override
  String get aiPaletteGenerating => 'アートワークの色彩と構図を解析し、ダーク・ブライトの配色案を作成しています…';

  @override
  String get aiPaletteGenerateFailed => 'パレットの生成に失敗しました';

  @override
  String get aiPalettePreviewHint =>
      '下の案を選択すると背景をリアルタイムにプレビューできます。確定したら「パレットを適用」をタップして保存してください。';

  @override
  String get aiPaletteMeshLabel => 'メッシュグラデーション（4 色）';

  @override
  String get aiPaletteBlendedLandscapeLabel => 'ブレンド · 横向き';

  @override
  String get aiPaletteBlendedPortraitLabel => 'ブレンド · 縦向き';

  @override
  String get aiPaletteApplyToSameAlbum => '同じアルバムの曲にも適用';

  @override
  String get aiPaletteApplyScopeLabel => '適用範囲';

  @override
  String get aiPaletteScopeMesh => 'ダイナミックメッシュ';

  @override
  String get aiPaletteScopeBlended => 'ブレンドアートワーク';

  @override
  String get aiPaletteSchemePanelAction => '配色スキーム';

  @override
  String get aiPaletteSchemePanelTitle => '配色スキーム';

  @override
  String get aiPaletteSchemePanelHint =>
      '各背景モードごとに、自動抽出・カスタム配色・保存済み AI パレットを個別に選択できます。';

  @override
  String get paletteSchemePanelHintNoAi =>
      '背景モードごとに、アルゴリズム抽出または手動カスタム配色を個別に選択できます。';

  @override
  String get aiPaletteAlgorithmSchemeTitle => '自動抽出パレット';

  @override
  String get aiPaletteAlgorithmSchemeDesc => 'アートワークの基調色とエッジカラーから自動抽出';

  @override
  String get aiPaletteAiSchemeTitle => 'AI パレット';

  @override
  String get aiPaletteNotGeneratedForMode => 'この背景モード用の AI パレットはまだ生成されていません';

  @override
  String get aiPaletteGenerateNow => '今すぐ生成';

  @override
  String get aiPaletteSchemeSwitchedSuccess => '配色スキームを更新しました';

  @override
  String get aiPaletteToneDark => 'ダーク';

  @override
  String get aiPaletteToneBright => 'ブライト';

  @override
  String get aiPaletteToneDarkGroup => 'ダーク案';

  @override
  String get aiPaletteToneBrightGroup => 'ブライト案';

  @override
  String get aiPalettePrimaryBadge => '推奨';

  @override
  String get aiPaletteAlternativeBadge => '候補';

  @override
  String aiPaletteSchemeSwitchedAlbum(int count) {
    return '同じアルバムの $count 曲の配色スキームを更新しました';
  }

  @override
  String get aiPaletteRegenerate => '再生成';

  @override
  String get aiPaletteApply => 'パレットを適用';

  @override
  String get aiPaletteOverwriteConfirmTitle => '既存の AI パレットがあります';

  @override
  String get aiPaletteOverwriteConfirmMessage =>
      'このアートワークには保存済みの AI パレットがあります。再生成して適用すると既存のスキームが上書きされます。プレビューのみでキャンセルした場合は既存のスキームが保持されます。';

  @override
  String get aiPaletteViewExistingAction => '保存済みの配色を表示';

  @override
  String get aiPaletteContinueGenerateAction => '生成を続ける';

  @override
  String get aiPaletteAppliedSuccess => '選択した AI パレットを適用しました';

  @override
  String aiPaletteAppliedToAlbum(int count) {
    return '選択した AI パレットを同じアルバムの $count 曲に適用しました';
  }

  @override
  String get aiPaletteResetToDefault => '既定の配色に戻す';

  @override
  String get aiPaletteResetSuccess => '既定の自動抽出パレットに戻しました';

  @override
  String get aiPaletteResetFailed =>
      '既定の配色に戻せませんでした。アートワークファイルへのアクセスを確認してください。';

  @override
  String get enableAiPaletteTitle => 'AI パレット提案を有効にする';

  @override
  String get aiPaletteEnabledDescription =>
      '試験運用機能です。有効にすると、再生画面のメニューや配色スキームパネルで視覚モデルによる背景配色の生成を利用できます。モデルごとに審美性の差が大きく、画像認識の呼び出しコストが高くなる場合があります。';

  @override
  String get whatIsAiPaletteTitle => 'AI パレット提案とは？';

  @override
  String get aiPaletteIntroDescription =>
      '自動抽出された配色が満足いかない場合、AI パレット提案はアルバムアートワークとエッジのサンプリング色を画像認識モデルに送信し、ダーク調とブライト調の 2 系統のメッシュ背景・横/縦ブレンドアートワーク配色案を一度に提案します。';

  @override
  String get paletteCustomSchemeTitle => 'カスタム配色';

  @override
  String get paletteCustomSchemeDesc => 'アートワークから色を抽出するかカラーコードを入力して設定';

  @override
  String get paletteCustomNotConfigured => 'この背景モードのカスタム配色はまだ設定されていません';

  @override
  String get paletteCustomPickAction => '色を取得';

  @override
  String get paletteCustomEditAction => '編集';

  @override
  String get paletteCustomEditorTitle => '手動カラーピッカー';

  @override
  String get paletteCustomCoverHint => 'アートワークの任意の位置をクリックまたはドラッグして色を抽出';

  @override
  String get paletteCustomNoCoverHint =>
      'この曲にはアートワークがありません。カラーコードを入力するかカラーホイールを使用してください。';

  @override
  String get paletteCustomHexLabel => '16 進カラーコード';

  @override
  String get paletteCustomHexInvalid => '6 桁の 16 進カラーコードを入力してください（例: #1E293B）';

  @override
  String get paletteCustomColorWheel => 'カラーホイール';

  @override
  String paletteCustomMeshSlot(int index) {
    return 'メッシュ色 $index';
  }

  @override
  String get paletteCustomNearColor => '手前のベース色';

  @override
  String get paletteCustomFarColor => '奥のアクセント色';

  @override
  String get paletteCustomConfirm => 'この配色を使用';

  @override
  String get syncMetadataToDeviceAction => 'このデバイスにメタデータを同期';

  @override
  String metadataSyncDialogTitle(String deviceName) {
    return '$deviceName にメタデータを同期';
  }

  @override
  String get metadataSyncScopeLyrics => '歌詞と翻訳';

  @override
  String get metadataSyncScopePalettes => 'アートワーク配色';

  @override
  String get metadataSyncScopeArtwork => 'カスタムアートワーク';

  @override
  String get metadataSyncScopeVideoCover => '動画カバー';

  @override
  String metadataSyncScopeSummary(int count, String size) {
    return '$count 件 · 推定 $size';
  }

  @override
  String metadataSyncScopeSummaryWithBlobs(int count, int blobs, String size) {
    return '$count 件 · $blobs ファイル · 推定 $size';
  }

  @override
  String get metadataSyncEmbeddedArtworkHint => '埋め込み原画の抽出を含む';

  @override
  String get metadataSyncEstimatedTotal => '推定転送量';

  @override
  String get metadataSyncEstimateFootnote =>
      '推定値はローカル候補の上限です。実際の転送量は、相手デバイスでの楽曲照合・競合解決・重複排除後に小さくなります。';

  @override
  String get metadataSyncLegacyPeerHint =>
      '相手デバイスは古い同期プロトコルを使用しているため、配色・アートワーク・動画カバーの同期に対応していません。歌詞のみの同期に切り替えました。';

  @override
  String get metadataSyncStartAction => '同期を開始';

  @override
  String get incomingMetadataSyncTitle => 'メタデータ同期リクエスト';

  @override
  String incomingMetadataSyncFrom(String senderName, int count, String size) {
    return '$senderName からメタデータ同期のリクエスト（全 $count 件、推定上限 $size）';
  }

  @override
  String metadataSyncConflictTitle(String deviceName, int count) {
    return '$deviceName との間に $count 件の競合があります';
  }

  @override
  String get metadataSyncConflictHint =>
      'カテゴリごとに処理方法を選択するか、展開して項目ごとに選択してください（チェックした項目はローカルで相手側を上書きします）。カテゴリは個別に設定できます。';

  @override
  String metadataSyncConflictSelectedCount(int selected, int total) {
    return '上書き $selected/$total';
  }

  @override
  String get metadataSyncStrategySmart => 'スマートマージ';

  @override
  String get metadataSyncStrategyOverwriteAll => 'すべて上書き';

  @override
  String get metadataSyncStrategySkipAll => 'すべてスキップ';

  @override
  String get metadataSyncConflictSenderTime => 'ローカル';

  @override
  String get metadataSyncConflictLocalTime => '相手側';

  @override
  String get metadataSyncConflictAbort => '同期を中止';

  @override
  String get metadataSyncConflictContinue => '同期を続行';

  @override
  String lanSyncMetadataReceived(int added, int updated, int skipped) {
    return 'メタデータを受信しました：追加 $added、更新 $updated、スキップ $skipped';
  }

  @override
  String lanSyncMetadataSent(int added, int updated, int skipped) {
    return 'メタデータを同期しました：追加 $added、更新 $updated、スキップ $skipped';
  }

  @override
  String get lanSyncResultFailed => '失敗';

  @override
  String lanSyncResultFailedCount(int count) {
    return 'うち $count 件が転送または検証に失敗しました';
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
    return '追加 $added · 更新 $updated · スキップ $skipped · 未一致 $missing · 複数候補 $ambiguous · 失敗 $failed';
  }

  @override
  String get searchSettingsHint => '設定を検索';

  @override
  String get audioTransitionGroup => '再生トランジション';

  @override
  String get windowsSectionDescription =>
      'ファイルの関連付けやスタートメニューのショートカットなど、Windows のシステム連携を設定します。';

  @override
  String get windowsSystemIntegrationGroup => 'システム連携';

  @override
  String get resetOnboardingConfirmTitle => 'オンボーディングをリセット';

  @override
  String get resetOnboardingConfirmContent =>
      'オンボーディング状態をクリアし、すぐにホーム画面へ戻ってウェルカムガイドを再表示しますか？';

  @override
  String get onboardingAndGuideGroup => 'ガイドとヘルプ';

  @override
  String get storageSectionDescription => 'リモート音声ストリームキャッシュとローカル波形キャッシュを管理します。';

  @override
  String get preloadLyricsAction => '歌詞を事前読み込み';

  @override
  String get preloadLyricsShort => '歌詞取得';

  @override
  String get preloadLyricsDialogTitle => '歌詞を事前読み込み';

  @override
  String get preloadingLyrics => '歌詞を事前読み込み中';

  @override
  String get lyricsPreheatLookupPhase => '検索中';

  @override
  String get lyricsPreheatLookupSource => 'ローカルおよびオンライン歌詞ソース';

  @override
  String get preloadLyricsUseAiFallback => '見つからない場合は AI で生成';

  @override
  String get preloadLyricsGenerateTranslation => '翻訳も同時に生成';

  @override
  String preloadLyricsSummaryTotal(int count) {
    return '合計 $count 曲';
  }

  @override
  String preloadLyricsSummaryCached(int count) {
    return 'キャッシュ済み $count 曲';
  }

  @override
  String preloadLyricsSummaryMissing(int count) {
    return '未取得 $count 曲';
  }

  @override
  String get preloadLyricsSkipHint =>
      '歌詞または該当言語の翻訳が既にある曲は自動的にスキップされます。処理はバックグラウンドで順次実行され、いつでも中止できます。';

  @override
  String get preloadLyricsAppendQueueHint =>
      '事前読み込みタスクが既に実行中です。新しい曲はバックグラウンドキューに追加されます。';

  @override
  String get preloadLyricsApiKeyMissingHint => '先に歌詞設定で該当モデルの API キーを設定してください';

  @override
  String get preloadLyricsProRequiredHint => 'AI 機能を利用するには Pro へのアップグレードが必要です';

  @override
  String get startPreloadLyrics => '事前読み込みを開始';

  @override
  String preloadLyricsCompletedSummary(
    int fetched,
    int generated,
    int translated,
    int skipped,
    int failed,
  ) {
    return '歌詞の事前読み込みが完了しました：取得 $fetched、AI 生成 $generated、翻訳 $translated、スキップ $skipped、失敗 $failed。';
  }

  @override
  String preloadLyricsCancelledSummary(int processed, int total) {
    return '歌詞の事前読み込みを中止しました（$processed / $total 曲処理済み）。';
  }
}
