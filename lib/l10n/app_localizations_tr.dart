// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get vinylMount => 'Plağı yerleştir';

  @override
  String get vinylBooklet => 'Şarkı sözü kitapçığı';

  @override
  String get vinylOpenBooklet => 'Kitapçığı aç';

  @override
  String get vinylLift => 'İğneyi kaldır';

  @override
  String get vinylDrop => 'İğneyi indir';

  @override
  String get vinylAuto => 'Otomatik çevir';

  @override
  String get vinylEject => 'Plağı kaldır';

  @override
  String get vinylDeckHint =>
      'İğneyi sürükleyin, çevirmek için plağı kaydırın veya parçalar için başlığa dokunun';

  @override
  String get vinylSideEnd => 'Yüzün sonu';

  @override
  String get vinylFailed => 'Çalma başarısız. İğneyi tekrar indirin.';

  @override
  String get vinylPower => 'Pikap gücü';

  @override
  String get vinylInspect => 'Plağı incele';

  @override
  String get vinylUnwrap => 'Ambalajı aç';

  @override
  String get vinylExtract => 'Plağı çıkar';

  @override
  String get vinylReturn => 'Plağı geri koy';

  @override
  String get vinylFlip => 'Ters çevir';

  @override
  String get vinylSealedHint =>
      'Döndürmek için sürükleyin veya şeridi aşağı çekin';

  @override
  String get vinylOpenHint =>
      'Döndürmek için sürükleyin veya plağı dışarı çekin';

  @override
  String get vinylSpinHint =>
      'Plağı çevirin veya açıyı ayarlamak için boş alanda sürükleyin';

  @override
  String get appTitle => 'Vynody';

  @override
  String get alwaysOnTop => 'Her Zaman Üstte';

  @override
  String get backToRootDirectory => 'Kök dizine dön';

  @override
  String get systemMediaLibrary => 'Sistem Medya Kitaplığı';

  @override
  String get scanningDirectory => 'Dizin taranıyor...';

  @override
  String filesDiscovered(Object count) {
    return '$count bulundu';
  }

  @override
  String filesFullyProcessed(Object count) {
    return '$count tamamen işlendi';
  }

  @override
  String get directoryAddedSuccess => 'Dizin başarıyla eklendi';

  @override
  String get directoryAddedNoMusic =>
      'Dizin eklendi, ancak çalınabilir ses dosyası bulunamadı';

  @override
  String get selectDirectoryHint =>
      'Seçilen öğe bir dosyadır. Lütfen bir klasör seçin veya sağ üstteki \'Aç\' düğmesine dokunun';

  @override
  String get scanDirectory => 'Kaynaklar';

  @override
  String get sort => 'Sırala';

  @override
  String get addRootDirectory => 'Kök Dizin Ekle';

  @override
  String get addMediaSource => 'Medya Kaynağı Ekle';

  @override
  String get goBack => 'Geri Dön';

  @override
  String get noMediaLibraryPermission => 'Medya kitaplığı erişim izni yok';

  @override
  String get grantPermission => 'İzin Ver';

  @override
  String get needPermissionToScan =>
      'Yerel müzikleri taramak için izin gerekli';

  @override
  String get rebuildTagDatabase => 'Etiket Veritabanını Yeniden Oluştur';

  @override
  String get rebuildDatabase => 'Veritabanını Yeniden Oluştur';

  @override
  String get confirmRebuildDatabase =>
      'Tüm şarkıların etiket bilgilerini manuel olarak yenilemek istediğinizden emin misiniz? Kapakların ve meta verilerin yeniden yüklenmesi biraz zaman alabilir.';

  @override
  String get cancel => 'İptal';

  @override
  String get confirm => 'Tamam';

  @override
  String get rebuildingDatabase =>
      'Şarkı etiket veritabanı yeniden oluşturuluyor...';

  @override
  String get sortBy => 'Sıralama Ölçütü';

  @override
  String get sortOnlyThisFolder => 'Yalnızca bu klasör';

  @override
  String get sortOrder => 'Sıralama Düzeni';

  @override
  String get title => 'Başlık';

  @override
  String get fileName => 'Dosya Adı';

  @override
  String get trackNumber => 'Parça Numarası';

  @override
  String get ascending => 'Artan';

  @override
  String get descending => 'Azalan';

  @override
  String get sortOnlyThisFolderHint => 'Bu klasör yukarıdaki ayarları kullanır';

  @override
  String get sortFollowsGlobalHint => 'Bu klasör genel sıralamayı izler';

  @override
  String get visualizerSettings => 'Çalma Sayfası Ayarları';

  @override
  String get algorithm => 'Spektrum';

  @override
  String get appearance => 'Görünüm';

  @override
  String get spectrumAppearanceGroup => 'Spektrum Görünümü';

  @override
  String get spectrumAdvancedOptions => 'Gelişmiş Spektrum Seçenekleri';

  @override
  String get resetAlgorithm => 'Algoritmayı Sıfırla';

  @override
  String get resetAppearance => 'Görünümü Sıfırla';

  @override
  String get smoothing => 'Yumuşatma (Smoothing)';

  @override
  String get gravity => 'Yerçekimi (Gravity)';

  @override
  String get logScale => 'Logaritmik Ölçek (Log Scale)';

  @override
  String get contrast => 'Kontrast (Contrast)';

  @override
  String get normalization => 'Normalizasyon (Normalization)';

  @override
  String get multiplier => 'Kazanç Çarpanı (Multiplier)';

  @override
  String get skipHighFrequency => 'Yüksek Frekansları Atla';

  @override
  String get frequencyGroups => 'Frekans Grupları (Frequency Groups)';

  @override
  String get aggregationMode => 'Toplama Modu (Aggregation Mode)';

  @override
  String get opacity => 'Opaklık (Opacity)';

  @override
  String get enableGradient => 'Degradeleri Etkinleştir';

  @override
  String get startColor => 'Başlangıç Rengi';

  @override
  String get endColor => 'Bitiş Rengi';

  @override
  String get gradientRangeStop1 => 'Degrade Aralığı Stop 1';

  @override
  String get gradientRangeStop2 => 'Degrade Aralığı Stop 2';

  @override
  String get gradientRepeatMode => 'Degrade Tekrar Modu (TileMode)';

  @override
  String get color => 'Renk';

  @override
  String get followCoverColor => 'Kapak Rengine Uyarla';

  @override
  String get selectColor => 'Renk Seç';

  @override
  String get volume => 'Ses Düzeyi';

  @override
  String get clearQueue => 'Sırayı Temizle';

  @override
  String get confirmClearQueue =>
      'Geçerli sırayı temizlemek istediğinizden emin misiniz?';

  @override
  String get queueCleared => 'Sıra temizlendi';

  @override
  String get locateCurrentSong => 'Şu An Çalanı Bul';

  @override
  String get songNotInScannedFolders =>
      'Şu an çalan şarkı taranan dizinlerde yok';

  @override
  String get remoteAlbumUnavailable =>
      'Bu şarkının albümü bulunamadı. Kaldırılmış veya sunucuya ulaşılamıyor olabilir.';

  @override
  String get queue => 'Sıra';

  @override
  String get queueEmpty => 'Sıra boş';

  @override
  String selectedSongs(int count) {
    return '$count şarkı seçildi';
  }

  @override
  String get unknownArtist => 'Bilinmeyen Sanatçı';

  @override
  String deletedSongs(int count) {
    return '$count şarkı silindi';
  }

  @override
  String get delete => 'Sil';

  @override
  String get createPlaylist => 'Çalma Listesi Oluştur';

  @override
  String get playlistName => 'Çalma Listesi Adı';

  @override
  String get enterPlaylistName => 'Çalma listesi adı girin';

  @override
  String get playlistNameExists => 'Çalma listesi adı zaten mevcut';

  @override
  String get renamePlaylist => 'Çalma Listesini Yeniden Adlandır';

  @override
  String get deletePlaylist => 'Çalma Listesini Sil';

  @override
  String confirmDeletePlaylist(String name) {
    return '\"$name\" çalma listesini silmek istediğinizden emin misiniz?';
  }

  @override
  String get deletePlaylists => 'Çalma Listelerini Sil';

  @override
  String confirmDeletePlaylists(int count) {
    return 'Seçilen $count çalma listesini silmek istediğinizden emin misiniz?';
  }

  @override
  String playlistsDeleted(int count) {
    return '$count çalma listesi silindi';
  }

  @override
  String selectedPlaylistsCount(int count) {
    return '$count çalma listesi seçildi';
  }

  @override
  String get batchDelete => 'Toplu Silme';

  @override
  String get addToPlaylist => 'Çalma Listesine Ekle';

  @override
  String get selectAll => 'Tümünü Seç';

  @override
  String get addToQueue => 'Sıraya Ekle';

  @override
  String get addedToQueue => 'Sıraya eklendi';

  @override
  String songCount(int count) {
    return '$count şarkı';
  }

  @override
  String addedToPlaylist(int count, String playlist) {
    return '$count şarkı \"$playlist\" listesine eklendi';
  }

  @override
  String get createNewList => 'Yeni Liste Oluştur';

  @override
  String createdPlaylist(String name, int count) {
    return '\"$name\" oluşturuldu ve $count şarkı eklendi';
  }

  @override
  String get rename => 'Yeniden Adlandır';

  @override
  String get playlist => 'Çalma Listesi';

  @override
  String get mostPlayed => 'En Çok Çalınanlar';

  @override
  String get recentlyPlayed => 'Son Çalınanlar';

  @override
  String get recentlyAdded => 'Son Eklenenler';

  @override
  String get recentlyReleased => 'Son Çıkanlar';

  @override
  String get albums => 'Albümler';

  @override
  String get artists => 'Sanatçılar';

  @override
  String get mostPlayedDescription => 'Tamamlanan çalma sayısına göre';

  @override
  String get recentlyPlayedDescription =>
      'Harici dosyalar dahil en son çalınma zamanına göre';

  @override
  String get recentlyAddedDescription => 'Kitaplığa eklenme zamanına göre';

  @override
  String get allTime => 'Tüm Zamanlar';

  @override
  String get pastWeek => 'Geçen Hafta';

  @override
  String get pastMonth => 'Geçen Ay';

  @override
  String get past90Days => 'Son 90 Gün';

  @override
  String get noPlayHistory => 'Henüz çalma geçmişi yok';

  @override
  String get noPlayHistoryInRange => 'Bu zaman aralığında çalma geçmişi yok';

  @override
  String get noRecentlyPlayedSongs => 'Henüz çalma geçmişi yok';

  @override
  String get noRecentlyPlayedInRange => 'Bu zaman aralığında çalma geçmişi yok';

  @override
  String get noRecentlyAddedSongs => 'Kitaplıkta henüz şarkı yok';

  @override
  String get noRecentlyAddedInRange => 'Bu zaman aralığında eklenen şarkı yok';

  @override
  String get addedOn => 'Eklenme Tarihi';

  @override
  String get externalSourceTag => 'Harici';

  @override
  String get lastPlayed => 'Son Çalma';

  @override
  String playCountLabel(int count) {
    return '$count kez';
  }

  @override
  String get playAll => 'Tümünü Çal';

  @override
  String get shufflePlay => 'Karışık Çal';

  @override
  String get noAlbums => 'Henüz görüntülenecek albüm yok';

  @override
  String get noArtists => 'Henüz görüntülenecek sanatçı yok';

  @override
  String get searchAlbums => 'Albüm veya sanatçı ara';

  @override
  String get searchArtists => 'Sanatçı ara';

  @override
  String get albumSort => 'Sırala';

  @override
  String get sortArtistAsc => 'Sanatçı A-Z';

  @override
  String get sortTitleAsc => 'Albüm Adı A-Z';

  @override
  String get sortTrackCount => 'Şarkı Sayısı';

  @override
  String get sortDuration => 'Toplam Süre';

  @override
  String get sortRecentAdded => 'Son Eklenenler';

  @override
  String get sortAscending => 'Artan';

  @override
  String get sortDescending => 'Azalan';

  @override
  String get playNext => 'Sonrakini Çal';

  @override
  String get addToFavorites => 'Favorilere Ekle';

  @override
  String get removeFromFavorites => 'Favorilerden Kaldır';

  @override
  String get addToLocalFavorites => 'Yerel Favoriler';

  @override
  String get addToCloudFavorites => 'Bulut Favorileri';

  @override
  String get batchAddedToCloudFavorites => 'Bulut favorilerine eklendi';

  @override
  String get batchAddedToLocalFavorites => 'Yerel favorilere eklendi';

  @override
  String get viewAlbumDetails => 'Albüm Ayrıntılarını Görüntüle';

  @override
  String get viewArtistDetails => 'Sanatçı Ayrıntılarını Görüntüle';

  @override
  String get openFileLocation => 'Dosya Konumunu Aç';

  @override
  String get copyAlbumTitle => 'Albüm Adını Kopyala';

  @override
  String get copyArtistName => 'Sanatçı Adını Kopyala';

  @override
  String albumCount(int count) {
    return '$count albüm';
  }

  @override
  String playlistCount(int count) {
    return '$count çalma listesi';
  }

  @override
  String get emptyList => 'Liste boş';

  @override
  String get dragToAddMusic =>
      'Müzik eklemek için dosya veya klasörleri buraya sürükleyin';

  @override
  String get unknownAlbum => 'Bilinmeyen Albüm';

  @override
  String get managePlaylists => 'Çalma Listelerini Yönet';

  @override
  String get createNewPlaylist => 'Yeni Çalma Listesi Oluştur';

  @override
  String get defaultList => 'Varsayılan Liste';

  @override
  String get playbackMode => 'Çalma Modu';

  @override
  String get playbackOptions => 'Oynatma Seçenekleri';

  @override
  String get setVisualizerDisplay => 'Spektrum Görünümünü Ayarla';

  @override
  String get noPlaybackContent => 'Şu anda çalan içerik yok';

  @override
  String get file => 'Dosya';

  @override
  String get play => 'Çal';

  @override
  String get list => 'Kitaplık';

  @override
  String get queueTab => 'Sıra';

  @override
  String get more => 'Daha Fazla';

  @override
  String get settings => 'Ayarlar';

  @override
  String get themeMode => 'Tema Modu';

  @override
  String get themeModeSystem => 'Sistem';

  @override
  String get themeModeLight => 'Açık';

  @override
  String get themeModeDark => 'Koyu';

  @override
  String get iconStyle => 'Simge Stili';

  @override
  String get iconStyleDesktop => 'Masaüstü';

  @override
  String get iconStyleMobile => 'Mobil';

  @override
  String get themeColor => 'Tema Rengi';

  @override
  String get customThemeColor => 'Özel Tema Rengi';

  @override
  String get themeColorMikuTeal => 'Miku Camgöbeği';

  @override
  String get themeColorClassicBlue => 'Klasik Mavi';

  @override
  String get themeColorIrisPurple => 'İris Moru';

  @override
  String get themeColorViolet => 'Menekşe Moru';

  @override
  String get themeColorSakuraPink => 'Sakura Pembesi';

  @override
  String get themeColorCoralOrange => 'Mercan Turuncusu';

  @override
  String get themeColorAmberGold => 'Kehribar Sarısı';

  @override
  String get themeColorForestGreen => 'Orman Yeşili';

  @override
  String get themeColorAuroraCyan => 'Kutup Camgöbeği';

  @override
  String get themeColorCrimsonRed => 'Kızıl Kırmızı';

  @override
  String get themeColorSlateGrey => 'Arduvaz Grisi';

  @override
  String get immersiveTabBar => 'Sürükleyici Gezinme Çubuğu';

  @override
  String get immersiveTabBarDescription =>
      'Oynatma sayfasında alt gezinme çubuğunu gizleyerek alt alanı genişletir';

  @override
  String get collapseButtonsInLandscapeLyrics =>
      'Yatay şarkı sözü modunda düğmeleri daralt';

  @override
  String get collapseButtonsInLandscapeLyricsDescription =>
      'Yatay sözler modunda 7 düğmeli satırı daralt, başlığı sola hizala ve sağda işlem düğmelerini göster';

  @override
  String get expandPortraitLyricsControlsOnScroll =>
      'Dikey şarkı sözü kaydırmasında kontrolleri genişlet';

  @override
  String get expandPortraitLyricsControlsOnScrollDescription =>
      'Dikey şarkı sözü modunda kaydırırken oynatma kontrollerini ve ilerleme çubuğunu otomatik genişlet';

  @override
  String get floatingDockScrollCollapse => 'Kaydırmada dock\'u daralt';

  @override
  String get floatingDockScrollCollapseDescription =>
      'Aşağı kaydırırken yüzen dock\'u tek satırlık mini oynatıcıya daraltır; yukarı kaydırdığınızda veya listenin başına ya da sonuna geldiğinizde yeniden genişletir. Kapalıyken dock her zaman tamamen geniş kalır.';

  @override
  String get sampleStride => 'Örnekleme Adımı';

  @override
  String get sampleStrideDescription =>
      'Daha büyük değerler daha hızlı tarar ancak dalga formu hassasiyetini düşürür (varsayılan: 4)';

  @override
  String get waveformSegments => 'Dalga Formu Dilimleri';

  @override
  String get waveformSegmentsDescription =>
      'Görüntülenecek dalga formu çubuklarının sayısı (varsayılan: 80)';

  @override
  String get showDeveloperOptions => 'Geliştirici Seçeneklerini Göster';

  @override
  String get playbackBackground => 'Oynatma Arka Planı';

  @override
  String get playbackRadialGradient => 'Merkez Koyu Degrade';

  @override
  String get blurIntensity => 'Bulanıklık Yoğunluğu';

  @override
  String get blurredArtwork => 'Bulanık Kapak Resmi (Varsayılan)';

  @override
  String get dynamicMesh => 'Dinamik Akışkan Gradyan';

  @override
  String get dynamicMeshV2 => 'Dinamik Akışkan Gradyan v2';

  @override
  String get meshFlowEdgeStyle => 'Akış Kenar Stili';

  @override
  String get meshFlowEdgeStyleRandom => 'Rastgele Geçiş';

  @override
  String get meshFlowEdgeStyleSoft => 'Yumuşak ve Difüz';

  @override
  String get meshFlowEdgeStyleSharp => 'Keskin ve Prizmatik';

  @override
  String get solidColor => 'Düz Renk';

  @override
  String get customImage => 'Özel Resim';

  @override
  String get blendedArtwork => 'Harmanlanmış Kapak';

  @override
  String get blendedArtworkRequirementHint =>
      'Masaüstünde geniş yatay pencerelerde, mobilde ise bölünmemiş tam ekran geniş ekranlarda etkindir. Diğer pencere modlarında otomatik olarak bulanık kapağa döner.';

  @override
  String get presetColors => 'Önceden Tanımlı Renkler';

  @override
  String get customColor => 'Özel Renk';

  @override
  String get uploadImage => 'Resim Seç';

  @override
  String get normalOpacity => 'Normal Koyu Katman Opaklığı';

  @override
  String get autoDarkLayer => 'Otomatik Koyu Katman';

  @override
  String get autoDarkLayerDesc =>
      'Koyu katmanı arka plan parlaklığına göre otomatik olarak ayarlar';

  @override
  String get lyricsOpacity => 'Şarkı Sözü Koyu Katman Opaklığı';

  @override
  String get chooseImageError => 'Resim seçilemedi';

  @override
  String get noImageSelected => 'Resim seçilmedi';

  @override
  String get unknown => 'Bilinmeyen';

  @override
  String get playlistModeSingle => 'Tek Parça';

  @override
  String get playlistModeSingleLoop => 'Tek Parça Tekrar';

  @override
  String get playlistModeQueue => 'Çalma Sırası';

  @override
  String get playlistModeQueueLoop => 'Sıra Tekrarı';

  @override
  String get playlistModeAutoQueueLoop => 'Otomatik Sıra Tekrarı';

  @override
  String get visualizer => 'Görselleştirici';

  @override
  String get previous => 'Önceki';

  @override
  String get next => 'Sonraki';

  @override
  String get pause => 'Duraklat';

  @override
  String get autoMode => 'Otomatik Mod';

  @override
  String get advancedOptions => 'Gelişmiş Seçenekler';

  @override
  String get spectrumQuantity => 'Spektrum Çubuk Sayısı';

  @override
  String get speed => 'Hız';

  @override
  String get quantityHigh => 'Yüksek';

  @override
  String get quantityMedium => 'Orta';

  @override
  String get quantityLow => 'Düşük';

  @override
  String get speedFast => 'Hızlı';

  @override
  String get speedMedium => 'Orta';

  @override
  String get speedSlow => 'Yavaş';

  @override
  String get portraitFrequencyGroups => 'Dikey Frekans Grupları';

  @override
  String get landscapeFrequencyGroups => 'Yatay Frekans Grupları';

  @override
  String get portraitGap => 'Dikey Aralık';

  @override
  String get landscapeGap => 'Yatay Aralık';

  @override
  String get enableWaveformProgressBar =>
      'Dalga Formu İlerleme Çubuğunu Etkinleştir';

  @override
  String get enableWaveformProgressBarDescription =>
      'Klasik ilerleme çubuğu yerine parçanın gerçek dalga formunu göster';

  @override
  String get playbackElementsGroup => 'Arayüz Öğeleri';

  @override
  String get progressBarStyle => 'İlerleme Çubuğu Stili';

  @override
  String get progressBarStyleDescription =>
      'Oynatma ilerleme çubuğu görüntüleme stilini seçin';

  @override
  String get progressBarStyleStandard => 'Standart Kaydırıcı';

  @override
  String get progressBarStyleFullWaveform => 'Tam Dalga Formu';

  @override
  String get progressBarStyleScrollingWaveform => 'Kayan Dalga Formu';

  @override
  String get showPlaybackAudioInfo => 'Ses Özelliklerini Göster';

  @override
  String get showPlaybackAudioInfoDescription =>
      'Oynatma kontrollerinin altında ses formatı, örnekleme hızı ve bit hızını göster';

  @override
  String get showSongRating => 'Şarkı Puanını Göster';

  @override
  String get showSongRatingDescription =>
      'Oynatma sayfasındaki kapak görselinin sol alt köşesinde beş yıldızlı puanlamayı göster';

  @override
  String get playbackCoverDisplayMode => 'Kapak Görüntüleme Modu';

  @override
  String get playbackCoverDisplayModeDescription =>
      '1:1 olmayan kapakların döngü alanına nasıl sığdırılacağını seçin';

  @override
  String get playbackCoverDisplayModeContain => 'Tamamını Göster';

  @override
  String get playbackCoverDisplayModeCover => 'Ortadan Kırp';

  @override
  String get topDragHandleSectionTitle => 'Üst Gösterge Çubuğu';

  @override
  String get showPlaybackTopDragHandle => 'Üst Sürükleme Çubuğunu Göster';

  @override
  String get showPlaybackTopDragHandleDescription =>
      'Oynatma sayfasının üst kısmında aşağı çekerek kapatma tutamacını göster';

  @override
  String get playbackStatusBarMode => 'Oynatma Durum Çubuğu';

  @override
  String get playbackStatusBarModeDescription =>
      'Oynatma sayfasında mobil üst durum çubuğunun davranışını seçin';

  @override
  String get playbackStatusBarLandscapeOnly => 'Yalnızca yatay modda gizle';

  @override
  String get playbackStatusBarAlwaysHide => 'Her zaman gizle';

  @override
  String get playbackStatusBarAlwaysShow => 'Her zaman göster';

  @override
  String get waveformLongPressSeekSpeed =>
      'Dalga Formu Uzun Basarak Sarma Hızı';

  @override
  String get waveformLongPressSeekSpeedDescription =>
      'Dalga formuna uzun basıldığında sarma hızını ayarlar';

  @override
  String get enableWaveformLongPressSeek =>
      'Dalga Formuna Uzun Basarak Sarmayı Etkinleştir';

  @override
  String get enableWaveformLongPressSeekDescription =>
      'Dalga formuna basılı tutarak hızlı ileri/geri sarın';

  @override
  String get clearWaveformCache => 'Dalga Formu Önbelleğini Temizle';

  @override
  String get clearWaveformCacheDescription =>
      'Veritabanındaki önbelleğe alınmış dalga formu verilerini temizle ve yeniden hesapla';

  @override
  String get waveformCacheCleared => 'Dalga formu önbelleği temizlendi';

  @override
  String get storageAndCache => 'Depolama ve Önbellek';

  @override
  String get remoteAudioCache => 'Uzak Ses Önbelleği';

  @override
  String get remoteAudioCacheDescription =>
      'Navidrome ve WebDAV akışı ve önceden yükleme için yerel önbellek';

  @override
  String get remoteCacheLimit => 'Uzak Önbellek Sınırı';

  @override
  String get remotePrefetchCount => 'Önceden Yüklenecek Uzak Parça Sayısı';

  @override
  String get remotePrefetchCountDescription =>
      'Kusursuz parça geçişi için çalma sırasındaki sonraki parçaları önceden indir';

  @override
  String get clearRemoteCache => 'Uzak Önbelleği Temizle';

  @override
  String get remoteCacheCleared => 'Uzak ses önbelleği temizlendi';

  @override
  String get unlimited => 'Sınırsız';

  @override
  String get off => 'Kapalı';

  @override
  String get randomMode => 'Rastgele Modu';

  @override
  String get randomHistory => 'Rastgele Çalma Geçmişi';

  @override
  String get randomRange => 'Rastgele Kapsamı';

  @override
  String get randomMethod => 'Rastgele Çalma Yöntemi';

  @override
  String get currentQueue => 'Geçerli Sıra';

  @override
  String get globalRange => 'Genel Kitaplık';

  @override
  String get completeRandom => 'Tamamen Rastgele';

  @override
  String get shuffleRandom => 'Karışık Rastgele';

  @override
  String get randomQueue => 'Rastgele Sıra';

  @override
  String get notSelected => 'Seçilmedi';

  @override
  String get saveTagsToFile => 'Etiketleri Dosyaya Kaydet';

  @override
  String get saveCurrentTagsToFile => 'Geçerli Etiketleri Dosyaya Kaydet';

  @override
  String get saveQueueTagsToFile => 'Sıradaki Etiketleri Dosyaya Kaydet';

  @override
  String get tagsSaved => 'Etiketler kaydedildi';

  @override
  String tagsSavedCount(Object count) {
    return 'Etiketler kaydedildi ($count şarkı)';
  }

  @override
  String get tagsSaveFailed => 'Etiketler kaydedilemedi';

  @override
  String tagsSaveFailedCount(Object count) {
    return '$count şarkı kaydedilemedi';
  }

  @override
  String unsupportedFormat(Object count) {
    return '$count şarkının formatı etiket yazmayı desteklemiyor';
  }

  @override
  String get unsupportedFormatSingle =>
      'Bu format etiket yazmayı desteklemiyor';

  @override
  String get savingTags => 'Etiketler kaydediliyor...';

  @override
  String get noModifiedTagsToSave => 'Kaydedilecek değiştirilmiş etiket yok';

  @override
  String get clearPlaylist => 'Çalma Listesini Temizle';

  @override
  String confirmClearPlaylist(String name) {
    return '\"$name\" çalma listesindeki tüm şarkıları temizlemek istediğinizden emin misiniz?';
  }

  @override
  String get copyTitle => 'Başlığı Kopyala';

  @override
  String get transcodeAction => 'Dönüştür';

  @override
  String get transcodeSectionTitle => 'Ses Dönüştürme';

  @override
  String get transcodeSectionDescription =>
      'Ses formatı dönüştürme ve FFmpeg motoru ayarlarını yapılandırın.';

  @override
  String get transcodeDefaultFormat => 'Varsayılan Format';

  @override
  String get transcodeDefaultQuality => 'Varsayılan Kalite';

  @override
  String get transcodeTitle => 'Ses Dönüştürme';

  @override
  String transcodeSongCount(int count) {
    return '$count şarkı';
  }

  @override
  String transcodeCompletedCount(int count) {
    return '$count dosya dönüştürüldü';
  }

  @override
  String transcodeCompletedWithFailures(int success, int total, int failed) {
    return '$success / $total dosya dönüştürüldü, $failed başarısız';
  }

  @override
  String get transcodeFailedGeneric => 'Dönüştürme başarısız oldu';

  @override
  String get transcodePreparing => 'Hazırlanıyor...';

  @override
  String transcodeProgress(int current, int total) {
    return 'Dönüştürülüyor: $current / $total';
  }

  @override
  String get transcoding => 'Dönüştürülüyor...';

  @override
  String get startTranscode => 'Dönüştürmeyi Başlat';

  @override
  String transcodeEngine(Object engine) {
    return 'Motor: $engine';
  }

  @override
  String get transcodeUsingSystemFfmpeg => 'Sistem FFmpeg kullanılıyor';

  @override
  String transcodeUsingCustomFfmpeg(Object path) {
    return 'Özel FFmpeg kullanılıyor: $path';
  }

  @override
  String get transcodeFormat => 'Format';

  @override
  String get transcodeQualityPreset => 'Kalite Önayarı';

  @override
  String get transcodeQualityLow => 'Düşük (128 kbps)';

  @override
  String get transcodeQualityMedium => 'Orta (192 kbps)';

  @override
  String get transcodeQualityHigh => 'Yüksek (320 kbps)';

  @override
  String get transcodeQualityExtreme => 'En Yüksek Kalite';

  @override
  String get transcodeLosslessPresetHint =>
      'Kayıpsız formatlar (FLAC/WAV) orijinal ses kalitesini korur.';

  @override
  String get transcodeAdvancedOptions => 'Gelişmiş Dönüştürme Seçenekleri';

  @override
  String get transcodeAdvancedCustomized => 'Özel Parametreler';

  @override
  String get transcodeAdvancedFollowingPreset => 'Önayarı Takip Ediyor';

  @override
  String get transcodeLosslessAdvancedHint =>
      'Kayıpsız formatlarda bit hızı ayarı gerekmez.';

  @override
  String get transcodeBitRateInvalid => 'Geçersiz bit hızı değeri';

  @override
  String get transcodeBitRate => 'Bit Hızı';

  @override
  String get transcodeBitRateMode => 'Bit Hızı Modu (CBR/VBR)';

  @override
  String get transcodeEncodingEngine => 'Kodlama Motoru';

  @override
  String get transcodeSystemEncoder => 'Sistem Kodlayıcısı';

  @override
  String get transcodeFfmpegRustEncoder => 'Rust Native FFmpeg';

  @override
  String get transcodeAacEncoder => 'AAC Kodlayıcı';

  @override
  String get transcodeSampleRate => 'Örnekleme Hızı';

  @override
  String get transcodeChannels => 'Kanallar';

  @override
  String get transcodeResetToPreset => 'Önayara Sıfırla';

  @override
  String get transcodeResetLosslessOptions => 'Kayıpsız Seçenekleri Sıfırla';

  @override
  String get transcodeOutputDirectory => 'Çıktı Dizini';

  @override
  String get transcodeOutputPreview => 'Çıktı Önizlemesi';

  @override
  String get transcodeChooseDirectory => 'Dizin Seçin';

  @override
  String get transcodeUseSourceDirectory => 'Kaynak Dizinini Kullan';

  @override
  String get transcodeKeepSource => 'Kaynak Dosyayı Koru';

  @override
  String get transcodeMono => 'Mono (Tek Kanal)';

  @override
  String get transcodeStereo => 'Stereo (Çift Kanal)';

  @override
  String get openFolderLocation => 'Klasör Konumunu Aç';

  @override
  String get songTagsSavedToSourceFileAndApp =>
      'Etiketler kaynak dosyaya ve uygulamaya kaydedildi';

  @override
  String get songTagsSavedToApp => 'Etiketler uygulamaya kaydedildi';

  @override
  String get durationZero => '0:00';

  @override
  String get generateLyrics => 'Söz Oluştur';

  @override
  String get generateTimeline => 'Zaman Çizelgesi Oluştur';

  @override
  String get convertToKaraoke => 'Kelime Kelime Şarkı Sözüne Dönüştür';

  @override
  String get queueGenerateLyrics => 'Sıradaki İçin Söz Oluştur';

  @override
  String get pauseAutoScroll => 'Otomatik Kaydırmayı Duraklat';

  @override
  String get resumeAutoScroll => 'Otomatik Kaydırmayı Sürdür';

  @override
  String get returnToCurrentLine => 'Mevcut Satıra Dön';

  @override
  String get translateLyrics => 'Sözleri Çevir';

  @override
  String get switchTranslationLanguage => 'Çeviri dilini değiştir';

  @override
  String get translateToOtherLanguage => 'Başka bir dile çevir…';

  @override
  String get translationFollowGlobalSetting => 'Genel ayarı izle';

  @override
  String get clearLyricsCache => 'Söz Önbelleğini Temizle';

  @override
  String get clearTranslationCache => 'Çeviri Önbelleğini Temizle';

  @override
  String get requery => 'Yeniden Sorgula';

  @override
  String get sleepTimerTitle => 'Uyku Zamanlayıcısı';

  @override
  String get sleepTimerDescription =>
      'Belirli bir süre sonra oynatmayı durdurun.';

  @override
  String get sleepTimerRunningTitle => 'Uyku Zamanlayıcısı Çalışıyor';

  @override
  String get sleepTimerRunningDescription =>
      'Kalan süre dolduğunda oynatma otomatik olarak duracaktır.';

  @override
  String get sleepTimerStopAfterCurrentSong => 'Geçerli Şarkı Bitince Durdur';

  @override
  String get remainingTime => 'Kalan Süre';

  @override
  String get startCountdown => 'Geri Sayımı Başlat';

  @override
  String get end => 'Bitir';

  @override
  String get equalizer => 'Ekolayzer';

  @override
  String get equalizerEnabledStatus => 'Ekolayzer etkinleştirildi';

  @override
  String get equalizerDisabledStatus => 'Ekolayzer devre dışı bırakıldı';

  @override
  String get eqPresetFlat => 'Düz';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetVocal => 'Vokal';

  @override
  String get eqPresetBassBoost => 'Bas Güçlendirme';

  @override
  String get eqPresetElectronic => 'Elektronik';

  @override
  String get eqPresetJazz => 'Caz';

  @override
  String get eqPresetClassical => 'Klasik';

  @override
  String get eqPresetAcoustic => 'Akustik';

  @override
  String get eqPresetDance => 'Dans';

  @override
  String get eqPresetHifi => 'Hi-Fi';

  @override
  String get eqPresets => 'Ekolayzer Önayarları';

  @override
  String get customPresets => 'Özel Önayarlar';

  @override
  String get builtInPresets => 'Yerleşik Önayarlar';

  @override
  String get saveAsPreset => 'Önayar Olarak Kaydet';

  @override
  String get saveCurrentAsPreset =>
      'Geçerli Ayarları Yeni Önayar Olarak Kaydet';

  @override
  String get enterPresetName => 'Önayar adını girin';

  @override
  String get presetName => 'Önayar Adı';

  @override
  String get presetNameAlreadyExists => 'Bu önayar adı zaten var';

  @override
  String get presetNameCannotBeEmpty => 'Önayar adı boş olamaz';

  @override
  String get presetSaved => 'Önayar kaydedildi';

  @override
  String get updatePreset => 'Önayarı Güncelle';

  @override
  String get presetUpdated => 'Önayar güncellendi';

  @override
  String get renamePreset => 'Önayarı Yeniden Adlandır';

  @override
  String get presetRenamed => 'Önayar yeniden adlandırıldı';

  @override
  String get saveAsNewPreset => 'Yeni Önayar Olarak Kaydet';

  @override
  String get updateWithCurrentSettings => 'Geçerli Ayarlarla Üzerine Yaz';

  @override
  String get modified => 'Değiştirildi';

  @override
  String get deletePreset => 'Önayarı Sil';

  @override
  String get deletePresetConfirm =>
      'Bu önayarı silmek istediğinizden emin misiniz?';

  @override
  String get custom => 'Özel';

  @override
  String get noCustomPresets => 'Henüz özel önayar yok';

  @override
  String get savePresetPrompt =>
      'Geçerli EQ bant kazançlarını, bas güçlendirmeyi ve ön kazancı kaydet';

  @override
  String get effects => 'Efektler';

  @override
  String get playbackSpeed => 'Oynatma Hızı';

  @override
  String get playbackSpeedLimit5x => '5x Hız Sınırı';

  @override
  String get normal => 'Normal';

  @override
  String get bassBoost => 'Bas Güçlendirme';

  @override
  String get preampGain => 'Ön Kazanç';

  @override
  String get reset => 'Sıfırla';

  @override
  String get close => 'Kapat';

  @override
  String get timelineAdjustmentTitle => 'Zaman Çizelgesi Ayarı';

  @override
  String get timelineAdjustmentDescription =>
      'Şarkı sözlerinin zamanlamasını milisaniye cinsinden kaydırın.';

  @override
  String timelineOffsetEarlier(Object seconds) {
    return '${seconds}s ileri';
  }

  @override
  String timelineOffsetLater(Object seconds) {
    return '${seconds}s geri';
  }

  @override
  String get timelineOffsetCurrent => 'Mevcut kayma: 0.0s';

  @override
  String get timelineMaxRangeLabel => 'Maks. aralık (sn)';

  @override
  String get timelineApplyToLyrics => 'Şarkı sözlerine kaydet';

  @override
  String get timelineAppliedToLyrics =>
      'Kaydırma şarkı sözlerine yazıldı ve 0 olarak sıfırlandı';

  @override
  String get enterAcoustidApiKeyTitle => 'AcoustID API Anahtarını Girin';

  @override
  String get acoustidApiKeyDescription =>
      'Ses parmak izi alma için kullanılır. Boş bırakırsanız yerleşik varsayılan anahtar kullanılır.';

  @override
  String get acoustidApiKeyHint => 'AcoustID API Anahtarınızı yapıştırın';

  @override
  String get apiKey => 'API Anahtarı';

  @override
  String get save => 'Kaydet';

  @override
  String get enterLyricsTitle => 'Şarkı Sözlerini Girin';

  @override
  String get lyricsInputHint =>
      'Şarkı sözlerini buraya yapıştırın veya yazın. Çok satırlı metin desteklenir.';

  @override
  String get enterGoogleAiStudioApiKeyTitle =>
      'Google AI Studio API Anahtarını Girin';

  @override
  String get googleAiStudioApiKeyDescription =>
      'Google AI Studio\'da söz oluşturma, zaman çizelgesi hizalama ve çeviri için kullanılır.';

  @override
  String get pasteGoogleAiStudioApiKey =>
      'Google AI Studio API Anahtarını yapıştırın';

  @override
  String get enterOpenRouterApiKeyTitle => 'OpenRouter API Anahtarını Girin';

  @override
  String get openRouterApiKeyDescription =>
      'OpenRouter\'da söz oluşturma, zaman çizelgesi hizalama ve söz çevirisi için kullanılır.';

  @override
  String get pasteOpenRouterApiKey => 'OpenRouter API Anahtarını yapıştırın';

  @override
  String get enterGeminiApiKeyTitle => 'Gemini API Anahtarını Girin';

  @override
  String get geminiApiKeyDescription => 'Şarkı sözü çevirisi için kullanılır.';

  @override
  String get pasteGeminiApiKey => 'Gemini API Anahtarını yapıştırın';

  @override
  String get testConnection => 'Bağlantıyı Test Et';

  @override
  String get enterApiKey => 'API anahtarınızı girin';

  @override
  String get testingConnection => 'Bağlantı test ediliyor...';

  @override
  String get getKey => 'Anahtar al';

  @override
  String get editTagsAction => 'Etiketleri Düzenle';

  @override
  String get editSongTagsTitle => 'Şarkı Etiketlerini Düzenle';

  @override
  String get changeArtwork => 'Kapağı Değiştir';

  @override
  String get chooseFromPhotos => 'Fotoğraflardan Seç';

  @override
  String get chooseFromFiles => 'Dosyalardan Seç';

  @override
  String get clearArtwork => 'Kapağı Temizle';

  @override
  String get exportArtwork => 'Kapağı Dışa Aktar';

  @override
  String get exportArtworkSuccess => 'Kapak başarıyla dışa aktarıldı';

  @override
  String get exportArtworkFailed => 'Kapak dışa aktarılamadı';

  @override
  String get importArtwork => 'Kapak İçe Aktar';

  @override
  String get importArtworkSuccess => 'Kapak başarıyla içe aktarıldı';

  @override
  String get importArtworkFailed => 'Kapak içe aktarılamadı';

  @override
  String get editSongTagsDescription =>
      'Değişiklikler kaynak dosyaya yazılır; format yazılamıyorsa yalnızca uygulamaya kaydedilir.';

  @override
  String get artistLabel => 'Sanatçı';

  @override
  String get albumArtistLabel => 'Albüm Sanatçısı';

  @override
  String get albumLabel => 'Albüm';

  @override
  String get trackNumberLabel => 'Parça Numarası';

  @override
  String get trackNumberMustBeInteger =>
      'Parça numarası bir tam sayı olmalıdır';

  @override
  String get genreLabel => 'Tür';

  @override
  String get yearLabel => 'Yıl';

  @override
  String get yearMustBeInteger => 'Yıl bir tam sayı olmalıdır';

  @override
  String get genresSeparatorHint => 'Birden fazla türü virgülle ayırın';

  @override
  String get leaveBlankKeepsCurrentValue =>
      'Bu alanı temizlemek için boş bırakın';

  @override
  String get currentFileFormatCannotWriteBack =>
      'Bu dosya formatı kaynak dosyaya yazmayı desteklemiyor. Değişiklikler yalnızca uygulamaya kaydedilir.';

  @override
  String get leaveBlankDoesNotClearOriginalValue =>
      'İpucu: Bir alanı boş bırakmak değerini temizler.';

  @override
  String get saveToApp => 'Uygulamaya Kaydet';

  @override
  String get saveToSourceFileAndApp => 'Kaynak Dosyaya ve Uygulamaya Kaydet';

  @override
  String get saveToSourceFileFailed =>
      'Kaynak dosyaya kaydedilemedi. Dosya formatının yazmayı desteklediğinden ve kullanımda olmadığından emin olun.';

  @override
  String get fileOccupiedByOtherApp =>
      'Dosya başka bir uygulama tarafından kullanılıyor ve yazılamıyor';

  @override
  String get saveFailed =>
      'Kaydetme başarısız oldu. Lütfen daha sonra tekrar deneyin.';

  @override
  String get batchEditSongTagsTitle => 'Şarkı Etiketlerini Toplu Düzenle';

  @override
  String get batchEditSongTagsDescription =>
      'Değişiklikler kaynak dosyalara yazılır; format yazılamıyorsa yalnızca uygulamaya kaydedilir. <keep> içeren alanlar orijinal değerlerini korur.';

  @override
  String get keepFieldHint =>
      'İpucu: <keep> içeren alanlar orijinal değerlerini korur.';

  @override
  String get multipleArtworkKeep => 'Ayrı kapakları koru';

  @override
  String tagSavePartiallyWritten(int written, int appOnly) {
    return '$written tanesi kaynak dosyaya yazıldı, $appOnly tanesi yalnızca uygulamaya kaydedildi';
  }

  @override
  String batchSongTagsSavedToApp(int count) {
    return '$count şarkının etiketi uygulamaya kaydedildi';
  }

  @override
  String batchSongTagsSavedToSourceFileAndApp(int count) {
    return '$count şarkının etiketi kaynak dosyalara ve uygulamaya kaydedildi';
  }

  @override
  String apiKeySaved(Object provider) {
    return '$provider API anahtarı kaydedildi';
  }

  @override
  String get apiKeySavedAcoustid => 'AcoustID API anahtarı kaydedildi';

  @override
  String get generalSectionTitle => 'Arayüz ve Davranış';

  @override
  String get generalSectionDescription =>
      'Görünüm, oynatma etkileşimleri ve pencere sistemi davranışlarını yapılandırın.';

  @override
  String get uiAppearanceGroup => 'Görünüm ve Ekran';

  @override
  String get playbackBehaviorGroup => 'Oynatma ve Etkileşim';

  @override
  String get systemWindowBehaviorGroup => 'Pencere ve Sistem Davranışı';

  @override
  String get interfaceLanguage => 'Arayüz Dili';

  @override
  String get interfaceLanguageDescription => 'Uygulama dilini değiştirin';

  @override
  String get scanSectionTitle => 'Tarama';

  @override
  String get scanSectionDescription =>
      'Bu seçenekler kitaplık taramasının ses dosyalarını nasıl ele alacağını denetler.';

  @override
  String get skipShortAudioDuringScan => 'Tarama sırasında kısa sesleri atla';

  @override
  String get skipShortAudioDuringScanDescription =>
      'Eşik değerinden kısa sesler kitaplığa eklenmez.';

  @override
  String get shortAudioScanThreshold => 'Kısa Ses Dosyalarını Filtrele';

  @override
  String get shortAudioScanThresholdDescription =>
      'Belirtilen süreden kısa ses dosyalarını atla';

  @override
  String shortAudioScanThresholdValue(Object seconds) {
    return '$seconds sn';
  }

  @override
  String get shortcutSettingsTitle => 'Kısayol Ayarları';

  @override
  String get shortcutSettingsDescription =>
      'Oynatıcı eylemleri için kısayolları yeniden atamak ve kaydetmek için tıklayın.';

  @override
  String get shortcutPhysicalKeyboardHint =>
      'Kısayollar harici fiziksel klavyeler için tasarlanmıştır (örn. Bluetooth veya Magic Keyboard).';

  @override
  String get edit => 'Düzenle';

  @override
  String get done => 'Bitti';

  @override
  String get lyricsSectionTitle => 'Şarkı Sözleri';

  @override
  String get lyricsSectionDescription =>
      'Şarkı sözü görünümünü, masaüstü sözlerini, depolamayı, yedekleri ve yapay zeka söz hizmetlerini yapılandırın.';

  @override
  String get lyricsTranslationTargetLanguageLabel => 'Çeviri hedef dili';

  @override
  String get lyricsTranslationTargetLanguageDescription =>
      'Varsayılan olarak sistem dilini kullanır veya manuel olarak seçebilirsiniz.';

  @override
  String get lyricsSaveMethodLabel => 'Şarkı Sözü Depolama Yeri';

  @override
  String get lyricsSaveMethodDescription =>
      'Dosyaya yazarken sözlerin nereye kaydedileceğini seçin.';

  @override
  String get lyricsSaveMethodOriginal => 'Kaynak Gibi';

  @override
  String get lyricsSaveMethodEmbedded => 'Gömülü';

  @override
  String get lyricsSaveMethodLrcFile => 'LRC Dosyası';

  @override
  String get lyricsStyleLabel => 'Şarkı Sözü Panel Stili';

  @override
  String get lyricsStyleDescription =>
      'Şarkı sözü paneli için görüntüleme ve etkileşim stilini seçin.';

  @override
  String get lyricsStyleTraditional => 'Geleneksel';

  @override
  String get lyricsStyleApple => 'Satır Satır Odaklı';

  @override
  String get lyricsLatinFontLabel => 'Şarkı Sözü Latin Yazı Tipi';

  @override
  String get lyricsLatinFontDescription =>
      'Şarkı sözlerindeki Latin karakterler, sayılar ve semboller için kullanılan yazı tipini ayarlayın.';

  @override
  String get lyricsCjkFontLabel => 'Şarkı Sözü Çince/CJK Yazı Tipi';

  @override
  String get lyricsCjkFontDescription =>
      'Şarkı sözlerindeki Çince/CJK karakterler için kullanılan yazı tipini ayarlayın.';

  @override
  String get customFontOption => 'Özel yazı tipi...';

  @override
  String get customFontDialogTitle => 'Yazı Tipi Adını Girin';

  @override
  String get customFontDialogHint => 'örn. LXGW WenKai, Inter, Fira Code';

  @override
  String get selectLyricsFont => 'Şarkı Sözü Yazı Tipini Seç';

  @override
  String get systemFonts => 'Sistem Yazı Tipleri';

  @override
  String get recommendedFonts => 'Önerilenler';

  @override
  String get cjkFonts => 'CJK Yazı Tipleri';

  @override
  String get latinFonts => 'Latin Yazı Tipleri';

  @override
  String get allFonts => 'Tüm Yazı Tipleri';

  @override
  String get searchFontHint => 'Yazı tipi adı ara...';

  @override
  String get lyricsFontPreview => 'Yazı Tipi Önizlemesi';

  @override
  String get defaultFontOption => 'Varsayılan (Sistemi Takip Et)';

  @override
  String get importFontFile => 'Yazı Tipi Dosyası İçe Aktar';

  @override
  String get importedFonts => 'İçe Aktarılan Yazı Tipleri';

  @override
  String get noImportedFontsHint =>
      'İçe aktarılmış yazı tipi yok. Yerel .ttf / .otf dosyasını içe aktarmak için aşağıya dokunun.';

  @override
  String deleteFontConfirm(String name) {
    return '\"$name\" yazı tipini silmek istediğinizden emin misiniz?';
  }

  @override
  String get fontImportSuccess => 'Yazı tipi başarıyla içe aktarıldı';

  @override
  String get fontImportFailed => 'Yazı tipi içe aktarılamadı';

  @override
  String get resumeLyricsSync => 'Eşitlemeyi Sürdür';

  @override
  String get followSystemLanguage => 'Sistem Dilini Takip Et';

  @override
  String get autoSwitchLyricsProvider =>
      'Şarkı sözü sağlayıcısını otomatik değiştir';

  @override
  String get autoSwitchLyricsProviderEnabledDesc =>
      'Önce Google AI Studio denenir. Birincil ve yedek modeller 429 veya 5xx hatası verirse uygulama otomatik olarak OpenRouter\'a geçer.';

  @override
  String get autoSwitchLyricsProviderDisabledDesc =>
      'Otomatik geçişi etkinleştirmeden önce hem Google AI Studio hem de OpenRouter için API anahtarları gereklidir.';

  @override
  String get lyricsAiProviderTitle => 'Şarkı Sözü AI Sağlayıcısı';

  @override
  String get lyricsAiProviderDescription =>
      'Bu yalnızca söz oluşturma ve zaman çizelgesi hizalamayı etkiler. Çeviri her zaman Google AI Studio kullanır.';

  @override
  String get googleAiStudioApiKeySaved =>
      'Google AI Studio API anahtarı kaydedildi';

  @override
  String get googleAiStudioApiKeyMissing =>
      'Henüz Google AI Studio API anahtarı kaydedilmedi. Söz ve zaman çizelgesi oluşturma sizden anahtar isteyecektir.';

  @override
  String get openRouterApiKeySaved => 'OpenRouter API anahtarı kaydedildi';

  @override
  String get openRouterApiKeyMissing =>
      'Henüz OpenRouter API anahtarı kaydedilmedi. Söz ve zaman çizelgesi oluşturma sizden anahtar isteyecektir.';

  @override
  String get apiKeySavedStatus => 'Kaydedildi';

  @override
  String get apiKeyMissingStatus => 'Doldurulmadı';

  @override
  String get platformApiKeysSectionTitle => 'Platform API Anahtarları';

  @override
  String get fill => 'Doldur';

  @override
  String get modify => 'Değiştir';

  @override
  String get geminiModelsSectionTitle => 'Model Seç';

  @override
  String get geminiModelsSectionDescription =>
      'Bu modeller Google AI Studio\'da söz oluşturma, zaman çizelgesi hizalama ve çeviri için kullanılır.';

  @override
  String get primaryModelLabel => 'Birincil model';

  @override
  String get backupModelLabel => 'Yedek model';

  @override
  String get translationModelLabel => 'Çeviri modeli';

  @override
  String get fetching => 'Getiriliyor...';

  @override
  String get fetchModelList => 'Model listesini getir';

  @override
  String get restoreDefault => 'Varsayılana dön';

  @override
  String get acoustidSectionTitle => 'Parmak İzi Alma';

  @override
  String get acoustidApiKeyTitle => 'AcoustID API Anahtarı';

  @override
  String get acoustidApiKeyHelp =>
      'AcoustID ses parmak izi alma için kullanılır. Kendi API anahtarınızı kullanmanızı öneririz.';

  @override
  String get acoustidApiKeySaved => 'AcoustID API anahtarı kaydedildi';

  @override
  String get acoustidApiKeyDefault =>
      'Şu anda yerleşik varsayılan anahtar kullanılıyor. Kendi anahtarınızla değiştirmenizi öneririz.';

  @override
  String get applyForApiKey =>
      'API anahtarı edinin: https://acoustid.org/new-application';

  @override
  String get queueTabBarFavoriteAdded => 'Favorilere eklendi';

  @override
  String get queueTabBarFavoriteRemoved => 'Favorilerden kaldırıldı';

  @override
  String get tagCompletion => 'Etiket tamamlama';

  @override
  String get tagCompletionDescription =>
      'Etiketleri AcoustID ve MusicBrainz sonuçlarıyla eşleştirin';

  @override
  String get goToSettings => 'Ayarlara Git';

  @override
  String get searchReleaseTitles => 'Yayın başlıklarını ara';

  @override
  String get closeSearch => 'Aramayı kapat';

  @override
  String get refreshResults => 'Sonuçları yenile';

  @override
  String get filterMusicBrainzReleaseTitle =>
      'MusicBrainz yayın başlıklarını filtrele';

  @override
  String get clearSearch => 'Aramayı temizle';

  @override
  String get localTitle => 'Yerel başlık';

  @override
  String get queryConditions => 'Sorgu koşulları';

  @override
  String get musicBrainzLoading => 'MusicBrainz yükleniyor';

  @override
  String get musicBrainzLoadingWithResults =>
      'Mevcut sonuçlar panelde kalacaktır';

  @override
  String get musicBrainzLoadingHint => 'Lütfen bekleyin';

  @override
  String get musicBrainzQueryFailed => 'MusicBrainz sorgusu başarısız';

  @override
  String get musicBrainzNetworkErrorHint =>
      'İstek başarısız oldu; genellikle kararsız ağ, zaman aşımı veya sunucu reddinden kaynaklanır. Daha sonra tekrar deneyin.';

  @override
  String get musicBrainzFilteredEmptyHint =>
      'Geçerli filtreler altında bu anahtar kelimeyi içeren yayın başlığı bulunamadı.';

  @override
  String get musicBrainzEmptyHint =>
      'MusicBrainz kullanılabilir sonuç döndürmedi. Başlık, sanatçı veya albüm filtrelerini gevşetmeyi deneyin.';

  @override
  String get musicBrainzEmptyMoreCompleteHint =>
      'Daha sonra tekrar deneyin veya mevcut başlık/sanatçı bilgisinin eksiksiz olduğunu doğrulayın.';

  @override
  String get retry => 'Yeniden Dene';

  @override
  String get noMatchingRelease => 'Eşleşen yayın sürümü bulunamadı';

  @override
  String get noMatchingResults => 'Eşleşen sonuç bulunamadı';

  @override
  String get networkConnectionFailed => 'Ağ bağlantısı başarısız oldu';

  @override
  String get searchAgain => 'Tekrar ara';

  @override
  String get acoustidRecognitionRecords => 'AcoustID tanıma kayıtları';

  @override
  String get musicBrainzRecordings => 'MusicBrainz kayıtları';

  @override
  String get noExpandableReleaseGroups => 'Genişletilebilir yayın grubu yok';

  @override
  String get noExpandableReleases => 'Genişletilebilir yayın sürümü yok';

  @override
  String get noMatchingResultHint =>
      'Daha sonra tekrar deneyebilir veya şarkı başlığı/sanatçı bilgisinin doğruluğunu kontrol edebilirsiniz.';

  @override
  String releaseCountLabel(int count) {
    return '$count yayın sürümü';
  }

  @override
  String recordingCountLabel(int count) {
    return '$count kayıt';
  }

  @override
  String trackCountShort(int count) {
    return '$count parça';
  }

  @override
  String scoreLabel(int score) {
    return 'Skor: $score';
  }

  @override
  String matchScoreLabel(int score) {
    return 'Eşleşme %$score';
  }

  @override
  String get editQueryCondition => 'Sorgu Koşulunu Düzenle';

  @override
  String get enterNewQueryText => 'Yeni sorgu metnini girin';

  @override
  String get durationLabel => 'Süre';

  @override
  String get customShortcuts => 'Özel Kısayollar';

  @override
  String get pressShortcutCombo => 'Lütfen kısayol tuş kombinasyonuna basın';

  @override
  String get clickToRecord => 'Kaydetmek için tıklayın';

  @override
  String get searchingLyrics => 'Şarkı sözleri aranıyor...';

  @override
  String get noLyrics => 'Şarkı sözü bulunamadı';

  @override
  String get providerLabel => 'Sağlayıcı';

  @override
  String get modelLabel => 'Model';

  @override
  String get unspecified => 'Belirtilmemiş';

  @override
  String targetTimeLabel(String duration) {
    return 'Hedef süre: $duration';
  }

  @override
  String get songDeletedSkipped => 'Şarkı silindi, atlandı';

  @override
  String get songDeleted => 'Şarkı silindi';

  @override
  String get songCorruptedSkipped => 'Şarkı bozuk, atlandı';

  @override
  String get songCorrupted => 'Şarkı bozuk';

  @override
  String get lyricsTaskUploading => 'Yükleniyor';

  @override
  String get lyricsTaskWaiting => 'Hazır olması bekleniyor';

  @override
  String get lyricsTaskRequesting => 'İstek gönderiliyor';

  @override
  String get lyricsTaskGenerating => 'Oluşturuluyor';

  @override
  String get lyricsTaskRetrying => 'Yeniden deneniyor';

  @override
  String get lyricsTaskProcessing => 'İşleniyor';

  @override
  String get unknownModel => 'Bilinmeyen model';

  @override
  String selectedFolders(int count) {
    return '$count klasör seçildi';
  }

  @override
  String foldersDeleted(int count) {
    return '$count klasör silindi';
  }

  @override
  String get persistentAccessDenied => 'Kalıcı klasör erişim izni reddedildi.';

  @override
  String get folderAddFailed => 'Klasör ekleme başarısız oldu.';

  @override
  String get sleepTimer => 'Uyku Zamanlayıcısı';

  @override
  String sleepTimerRemaining(Object duration) {
    return 'Uyku zamanlayıcısı: $duration';
  }

  @override
  String get unknownArtistOrAlbum => 'Bilinmeyen';

  @override
  String get pressAgainToExit => 'Çıkmak için tekrar basın';

  @override
  String get tagCompletionSuccessWithCover =>
      'Etiketler tamamlandı ve kaydedildi, kapak resmi geçici dizine indirildi';

  @override
  String get tagCompletionSuccess => 'Etiketler tamamlandı ve kaydedildi';

  @override
  String get selectOnlineLyrics => 'Çevrimiçi söz seçin';

  @override
  String get increaseLyricsFont => 'Söz yazı boyutunu artır';

  @override
  String get decreaseLyricsFont => 'Söz yazı boyutunu azalt';

  @override
  String get restoreDefaultSize => 'Varsayılan Boyuta Sıfırla';

  @override
  String get adjustLyricsFont => 'Söz Yazı Tipini Ayarla';

  @override
  String get searchingOnlineLyrics => 'Çevrimiçi sözler aranıyor...';

  @override
  String get onlineLyricsResults => 'Çevrimiçi Söz Sonuçları';

  @override
  String get untitledLyrics => 'Başlıksız sözler';

  @override
  String get hasTimeline => 'Zaman çizgili';

  @override
  String get viewLyricsDetails => 'Söz ayrıntılarını görüntüle';

  @override
  String get lyricsDetails => 'Şarkı Sözü Ayrıntıları';

  @override
  String get lyricsContent => 'Şarkı Sözü İçeriği';

  @override
  String get noLyricsContent => 'Söz içeriği yok';

  @override
  String get queryContentLabel => 'İçerik';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String get remoteCollectionDropFailed =>
      'Uzak sunucudan parçalar yüklenemedi. Ağ veya sunucu durumunu kontrol edin.';

  @override
  String dropAddedSongs(int addedCount) {
    return '$addedCount şarkı eklendi';
  }

  @override
  String dropAddedSongsWithExisting(int addedCount, int existingCount) {
    return '$addedCount şarkı eklendi, $existingCount zaten mevcuttu';
  }

  @override
  String get copyCover => 'Kapağı Panoya Kopyala';

  @override
  String get copyCoverSuccess => 'Kapak resmi panoya kopyalandı';

  @override
  String get searchLyricsPlaceholder =>
      'Aramak için şarkı adı, sanatçı veya söz girin';

  @override
  String get share => 'Paylaş';

  @override
  String get windowsSettingsTitle => 'Windows Özel Ayarları';

  @override
  String get fileAssociationTitle => 'Dosya İlişkilendirmesi';

  @override
  String get fileAssociationDescription =>
      'Yaygın müzik formatlarını (mp3, flac, wav vb.) bu uygulamayla ilişkilendirerek çift tıklamayla açın.';

  @override
  String get associateButton => 'İlişkilendir';

  @override
  String get disassociateButton => 'İlişkilendirmeyi Kaldır';

  @override
  String get associationSuccess =>
      'İlişkilendirme başarılı! Çift tıklama çalışmazsa Windows Varsayılan Uygulamalar ayarlarından Vynody\'yi seçin.';

  @override
  String get disassociationSuccess =>
      'Dosya ilişkilendirmesi başarıyla kaldırıldı.';

  @override
  String associationFailed(Object error) {
    return 'İlişkilendirme başarısız: $error';
  }

  @override
  String get onboardingTitle => 'Vynody\'ye Hoş Geldiniz';

  @override
  String get onboardingSubtitle =>
      'Müzik yolculuğunuza başlamak için birkaç basit adım.';

  @override
  String onboardingProTrialBadge(int days) {
    return '$days günlük tüm özellikler ücretsiz deneme süresi başladı';
  }

  @override
  String get onboardingProPurchasedBadge => 'Vynody Pro Etkinleştirildi';

  @override
  String get onboardingProExpiredBadge =>
      'Pro deneme süresi bitti · Temel çalma kalıcı olarak ücretsiz';

  @override
  String get onboardingStepFileAssociation => 'Dosya Türlerini İlişkilendir';

  @override
  String get onboardingFileAssociationDesc =>
      'Yaygın müzik formatlarını (mp3, flac, wav vb.) Vynody ile ilişkilendirerek dosya yöneticisinden çift tıklamayla doğrudan çalın.';

  @override
  String get onboardingFileAssociationTip =>
      'İlişkilendirmenin ardından sistem \'Birlikte aç\' menüsü gösterebilir. Listeden \'Vynody\'yi seçtiğinizden ve \'Her zaman bu uygulamayı kullan\'ı işaretlediğinizden emin olun.';

  @override
  String get onboardingStepRootDirectory => 'Müzik Kök Dizinini Ekle';

  @override
  String get onboardingRootDirectoryDesc =>
      'Müzik dosyalarınızın saklandığı klasörü seçin. Vynody yerel müzik kitaplığınızı otomatik olarak tarayacak ve oluşturacaktır.';

  @override
  String get onboardingAndroidPermissionTip =>
      'Not: Android\'de yerel müzikleri içe aktarmak ve taramak için medya kitaplığı erişim izni vermeniz gerekir. [Klasör Seç] düğmesine bastığınızda izin istenecektir, lütfen izin verin.';

  @override
  String get onboardingSelectDirectory => 'Klasör Seç';

  @override
  String get onboardingStepProgressBarStyle => 'İlerleme Çubuğu Stili';

  @override
  String get onboardingProgressBarStyleDesc =>
      'Masaüstü deneyimi için tercih ettiğiniz oynatma ilerleme çubuğu stilini seçin.';

  @override
  String get onboardingProgressBarStyleFullWaveformDesc =>
      'Geniş ekran için en iyisi. Vurgulu arama ile tüm parçayı bir bakışta görün.';

  @override
  String get onboardingProgressBarStyleScrollingWaveformDesc =>
      'Dinamik deneyim. Dalga formu ses çalındıkça sorunsuz kayar.';

  @override
  String get onboardingProgressBarStyleStandardDesc =>
      'Klasik minimalist kaydırıcı çubuğu.';

  @override
  String get onboardingRecommendedTag => 'Önerilen';

  @override
  String get onboardingSuccessTitle => 'Her Şey Hazır!';

  @override
  String get onboardingSuccessDesc =>
      'Medya kitaplığınız başarıyla eklendi. Müziğin keyfini çıkarmaya başlayalım!';

  @override
  String get onboardingStartButton => 'Vynody\'ye Başla';

  @override
  String get onboardingSkip => 'Daha Sonra Kur';

  @override
  String get onboardingNext => 'İleri';

  @override
  String get onboardingBack => 'Geri';

  @override
  String get resetOnboarding => 'Başlangıç Rehberini Sıfırla';

  @override
  String get resetOnboardingDesc =>
      'Başlangıç rehberi durumunu temizler ve rehberi yeniden göstermek için hemen ana ekrana döner.';

  @override
  String get songProperties => 'Şarkı Özellikleri';

  @override
  String get failedToLoadDetails => 'Ayrıntılar alınamadı';

  @override
  String get remoteAudioNotCachedHint =>
      'Bu parça bulutta ve yerel olarak önbelleğe alınmamış. Tüm ses özelliklerini görmek için parçayı çalın veya indirin.';

  @override
  String get noPropertiesAvailable => 'Ayrıntılı şarkı özelliği bulunamadı';

  @override
  String get detailFilePath => 'Dosya Yolu';

  @override
  String get detailFormat => 'Format';

  @override
  String get detailCodec => 'Kod Çözücü (Codec)';

  @override
  String get detailDuration => 'Süre';

  @override
  String get detailFileSize => 'Dosya Boyutu';

  @override
  String get detailBitrate => 'Bit Hızı';

  @override
  String get detailSampleRate => 'Örnekleme Hızı';

  @override
  String get detailChannels => 'Kanal Sayısı';

  @override
  String get detailBitDepth => 'Örnekleme Derinliği';

  @override
  String get detailMono => 'Tek Kanal (Mono)';

  @override
  String get detailStereo => 'Çift Kanal (Stereo)';

  @override
  String detailChannelsCount(int count) {
    return '$count Kanal';
  }

  @override
  String get localNetworkPermissionDeniedTitle => 'Yerel Ağ Erişimi Kısıtlandı';

  @override
  String get localNetworkPermissionDeniedMessage =>
      'Yerel IP adresi bulunamadı veya yerel ağ erişim izni reddedildi.\n\nLütfen şunları kontrol edin:\n1. Cihazınızın Wi-Fi veya yerel bir ağa bağlı olduğundan emin olun.\n2. Sistem ayarlarında uygulamanın yerel ağa erişmesine izin verildiğinden emin olun:\n   - iOS/macOS: Ayarlar > Gizlilik ve Güvenlik > Yerel Ağ bölümüne gidin ve Vynody\'yi etkinleştirin.\n   - Windows: Bağlı olduğunuzdan emin olun ve Windows Güvenlik Duvarı\'nın Vynody\'ye izin verdiğini kontrol edin.';

  @override
  String get localNetworkPermissionWindowsMessage =>
      'Yerel IP adresi algılanamadı.\n\nKontrol edin:\n1. Yerel ağ bağlantısı.\n2. Vynody\'ye izin vermek için Windows Güvenlik Duvarı\'nı kontrol edin.';

  @override
  String get openSettingsButton => 'Ayarları Aç';

  @override
  String get closeButton => 'Kapat';

  @override
  String get copyTranslationResults => 'Çeviri sonuçlarını kopyala';

  @override
  String get copyTranslation => 'Çeviriyi kopyala';

  @override
  String get copyTranslationWithTimestamps =>
      'Zaman damgalarıyla çeviriyi kopyala';

  @override
  String get writeLyricsToFile => 'Sözleri dosyaya yaz';

  @override
  String get selectLyricSource => 'Söz kaynağını seçin';

  @override
  String get regenerateLyrics => 'Şarkı Sözlerini Yeniden Oluştur';

  @override
  String get regenerateLyricsConfirmation =>
      'Mevcut sözler temizlenecek ve yeniden oluşturulacaktır. Devam edilsin mi?';

  @override
  String get regenerateTimeline => 'Zaman Çizelgesini Yeniden Oluştur';

  @override
  String get regenerateTimelineConfirmation =>
      'Mevcut zaman çizelgesi temizlenecek ve yeniden oluşturulacaktır. Devam edilsin mi?';

  @override
  String get convertToKaraokeConfirmation =>
      'Mevcut sözler kelime kelime dönüştürülecek ve zaman çizelgesi yeniden oluşturulacaktır. Devam edilsin mi?';

  @override
  String get retranslateLyrics => 'Şarkı Sözlerini Yeniden Çevir';

  @override
  String get retranslateLyricsConfirmation =>
      'Geçerli dil yeniden çevrilecek. Yeni satırlar gelene kadar mevcut çeviri korunur. Devam edilsin mi?';

  @override
  String get translationCopiedToClipboard =>
      'Çeviri sonuçları panoya kopyalandı';

  @override
  String get writingLyrics => 'Sözler yazılıyor...';

  @override
  String get lyricsWrittenToFile => 'Şarkı sözleri dosyaya başarıyla yazıldı';

  @override
  String get writeLyricsFailed => 'Sözler dosyaya yazılamadı';

  @override
  String get externalLrcFile => 'Aynı isimli harici LRC dosyası';

  @override
  String get embeddedLyrics => 'Gömülü Şarkı Sözleri';

  @override
  String get manuallyAdjustedLyrics => 'Manuel olarak düzenlenen sözler';

  @override
  String get lrclibOnlineLyrics => 'LrcLib çevrimiçi sözleri';

  @override
  String get aiGeneratedLyrics => 'AI ile oluşturulan sözler';

  @override
  String get matchScore => 'Eşleşme Skoru';

  @override
  String get untitledRelease => 'Başlıksız Yayın';

  @override
  String get localSongFileNotFoundForGeneration =>
      'Yerel şarkı dosyası bulunamadı, söz oluşturulamıyor.';

  @override
  String get localSongFileNotFoundForTimeline =>
      'Yerel şarkı dosyası bulunamadı, zaman çizelgesi oluşturulamıyor.';

  @override
  String get noLyricsForTimelineGeneration =>
      'Kullanılabilir söz yok, zaman çizelgesi oluşturulamıyor.';

  @override
  String get karaokeRequiresSyncedLyrics =>
      'Yalnızca zaman damgalı senkronize şarkı sözleri kelime kelime dönüştürülebilir. Düz metin şarkı sözleri desteklenmez.';

  @override
  String get noLyricsAvailableForTranslation =>
      'Çeviri için uygun şarkı sözü bulunamadı.';

  @override
  String get noCurrentSongAvailable => 'Şu anda çalınan şarkı yok.';

  @override
  String get invalidTargetLanguage => 'Hedef dil geçersiz.';

  @override
  String get songAlreadyQueuedForTranslation =>
      'Geçerli şarkının söz çevirisi zaten kuyrukta veya işleniyor.';

  @override
  String get songAlreadyQueuedForGeneration =>
      'Geçerli şarkının söz oluşturma görevi zaten kuyrukta veya işleniyor.';

  @override
  String get songNoLongerExistsForTranslation =>
      'Geçerli şarkı artık mevcut değil, sözler çevrilemiyor.';

  @override
  String get generationFailed => 'Oluşturma başarısız oldu.';

  @override
  String get generatingLyrics => 'AI şarkı sözlerini oluşturuyor...';

  @override
  String get generatingTimeline => 'AI zaman çizelgesini oluşturuyor...';

  @override
  String get convertingToKaraoke => 'Kelime kelime şarkı sözüne dönüştürülüyor';

  @override
  String get regeneratingLyrics => 'Şarkı sözleri yeniden oluşturuluyor';

  @override
  String get translatingLyrics => 'AI şarkı sözlerini çeviriyor...';

  @override
  String get transcodingSongFile => 'Şarkı dosyası dönüştürülüyor';

  @override
  String get uploadingSongFile => 'Şarkı dosyası yükleniyor';

  @override
  String get fileUploadedWaitingForReadiness =>
      'Dosya yüklendi, hazır olması bekleniyor';

  @override
  String get waitingForFileReadiness => 'Dosyanın hazır olması bekleniyor';

  @override
  String get requestingModelResponse => 'Model yanıtı isteniyor';

  @override
  String retryingTaskKindGeneration(Object taskKind) {
    return '$taskKind oluşturma yeniden deneniyor';
  }

  @override
  String get retrying => 'Yeniden deneniyor';

  @override
  String get processing => 'İşleniyor';

  @override
  String get timeline => 'zaman çizelgesi';

  @override
  String get lyrics => 'Şarkı Sözleri';

  @override
  String lyricGenerationError(Object error) {
    return 'Söz oluşturulurken hata: $error';
  }

  @override
  String timelineGenerationError(Object error) {
    return 'Zaman çizelgesi oluşturulurken hata: $error';
  }

  @override
  String get unknownGenerationError =>
      'Sözler oluşturulurken bilinmeyen bir hata meydana geldi.';

  @override
  String get unknownTimelineGenerationError =>
      'Zaman çizelgesi oluşturulurken bilinmeyen bir hata meydana geldi.';

  @override
  String get unknownTranslationError =>
      'Sözler çevrilirken bilinmeyen bir hata meydana geldi.';

  @override
  String get unknownError => 'Bilinmeyen hata';

  @override
  String get modelRefusedToGenerateLyrics =>
      'Model sözleri oluşturmayı reddetti.';

  @override
  String get modelRefusedToGenerateTimeline =>
      'Model zaman çizelgesini oluşturmayı reddetti.';

  @override
  String get doubaoPreUploadTranscodingFailed =>
      'Doubao yüklemesi öncesinde ses dönüştürme başarısız oldu.';

  @override
  String get doubaoTempTranscodeNotInTempDir =>
      'Geçici dönüştürülen dosya geçici dizinde oluşturulamadı.';

  @override
  String get doubaoEmptyStreamingResponse =>
      'Doubao boş bir akış yanıtı döndürdü.';

  @override
  String get doubaoEmptyResponse => 'Doubao boş bir yanıt döndürdü.';

  @override
  String get geminiEmptyStreamingResponse =>
      'Gemini boş bir akış yanıtı döndürdü.';

  @override
  String get geminiEmptyResponse => 'Gemini boş bir yanıt döndürdü.';

  @override
  String get openRouterEmptyStreamingResponse =>
      'OpenRouter boş bir akış yanıtı döndürdü.';

  @override
  String get openRouterEmptyResponse => 'OpenRouter boş bir yanıt döndürdü.';

  @override
  String get deepseekEmptyStreamingResponse =>
      'DeepSeek boş bir akış yanıtı döndürdü.';

  @override
  String get deepseekEmptyResponse => 'DeepSeek boş bir yanıt döndürdü.';

  @override
  String get customProviderEmptyStreamingResponse =>
      'Özel sağlayıcı boş bir akış yanıtı döndürdü.';

  @override
  String get customProviderEmptyResponse =>
      'Özel sağlayıcı boş bir yanıt döndürdü.';

  @override
  String get fileUploadFailed => 'Dosya yüklenemedi. Lütfen tekrar deneyin.';

  @override
  String get uploadedFileNotReady =>
      'Yüklenen dosya henüz hazır değil. Lütfen biraz sonra tekrar deneyin.';

  @override
  String get audioTranscodingFailed => 'Ses dönüştürme işlemi başarısız oldu.';

  @override
  String get tempTranscodeNotInTempDir =>
      'Geçici dönüştürülen dosya geçici dizinde bulunamadı.';

  @override
  String get networkRequestFailedCheckProxy =>
      'Ağ isteği başarısız oldu. Lütfen ağ ve vekil sunucu (proxy) ayarlarınızı kontrol edin.';

  @override
  String get quotaExhaustedToday =>
      'Bugünkü kota tükendi. Lütfen yarın sıfırlandıktan sonra tekrar deneyin.';

  @override
  String get googleAiHeavyLoad =>
      'Google AI sunucularında yoğunluk var ve geçici olarak kullanılamıyor.';

  @override
  String lyricsGenerationFailedWithError(Object error) {
    return 'Söz oluşturma başarısız: $error';
  }

  @override
  String missingApiKeyForAction(Object action, Object providerName) {
    return '$providerName API anahtarı bulunamadı, $action kullanılamaz.';
  }

  @override
  String locationNotSupportedForModel(String modelName) {
    return 'Konumunuz $modelName için desteklenmiyor';
  }

  @override
  String get apiKeyInvalidCheckKey =>
      'Geçersiz API anahtarı. Lütfen anahtarın geçerliliğini kontrol edin.';

  @override
  String get aiBadRequestError =>
      'Geçersiz istek parametreleri veya model bu özelliği desteklemiyor (400).';

  @override
  String get aiAccessForbiddenError =>
      'Erişim reddedildi veya bu model bölgenizde kullanılamıyor (403).';

  @override
  String get aiNotFoundError =>
      'Model veya uç nokta bulunamadı. Lütfen model kimliğini ve Base URL\'yi kontrol edin (404).';

  @override
  String get aiRateLimitError =>
      'İstek sınırına ulaşıldı veya kota tükendi. Lütfen daha sonra tekrar deneyin veya sağlayıcı değiştirin (429).';

  @override
  String aiServerError(int statusCode) {
    return 'Hizmet geçici olarak meşgul veya kullanılamıyor. Lütfen daha sonra tekrar deneyin ($statusCode).';
  }

  @override
  String get googleServerFlaky =>
      'Google sunucuları şu anda yanıt vermekte zorlanıyor. Lütfen tekrar deneyin.';

  @override
  String get translateLyricsAction => 'şarkı sözlerini çevir';

  @override
  String get generateLyricsAction => 'şarkı sözü oluştur';

  @override
  String get generateTimelineAction => 'zaman çizelgesi oluştur';

  @override
  String get convertToKaraokeAction => 'kelime kelime şarkı sözüne dönüştür';

  @override
  String get deepseekOnlyTranslation =>
      'DeepSeek yalnızca şarkı sözü çevirisi için kullanılabilir.';

  @override
  String get customProviderOnlyTranslation =>
      'Özel sağlayıcı yalnızca şarkı sözü çevirisi için kullanılabilir.';

  @override
  String get customProviderNoBaseUrl =>
      'Özel sağlayıcı API Base URL adresi yapılandırılmamış.';

  @override
  String get pleaseEnterApiKey => 'Lütfen bir API anahtarı girin.';

  @override
  String get connectionSuccessVerificationPassed =>
      'Bağlantı başarılı, doğrulama geçti.';

  @override
  String connectionSuccessDetectedModels(Object count) {
    return 'Bağlantı başarılı, $count model algılandı.';
  }

  @override
  String testFailedWithStatus(Object message, Object statusCode) {
    return 'Test başarısız ($statusCode): $message';
  }

  @override
  String get testFailedCheckNetworkOrApiKey =>
      'Test başarısız oldu. Lütfen ağ bağlantınızı veya API anahtarınızı kontrol edin.';

  @override
  String testFailedStatusCheckApiKey(Object statusCode) {
    return 'Test başarısız ($statusCode). Lütfen API anahtarının geçerli olduğunu kontrol edin.';
  }

  @override
  String get enterGoogleAiStudioApiKeyFirst =>
      'Lütfen önce bir Google AI Studio API anahtarı girin.';

  @override
  String get enterDoubaoApiKeyFirst =>
      'Lütfen önce bir Doubao API anahtarı girin.';

  @override
  String get enterDeepseekApiKeyFirst =>
      'Lütfen önce bir DeepSeek API anahtarı girin.';

  @override
  String get enterCustomApiKeyAndBaseUrl =>
      'Lütfen önce özel API anahtarını ve Base URL adresini girin.';

  @override
  String fetchedCountModels(Object count) {
    return '$count model başarıyla getirildi.';
  }

  @override
  String requestFailedWithStatus(Object message, Object statusCode) {
    return 'İstek başarısız ($statusCode): $message';
  }

  @override
  String get requestFailedCheckNetwork =>
      'İstek başarısız oldu. Ağ bağlantınızı kontrol edin.';

  @override
  String requestFailedStatus(Object statusCode) {
    return 'İstek başarısız ($statusCode).';
  }

  @override
  String get doubao => 'Doubao';

  @override
  String get noModelSelected => 'Model seçilmedi';

  @override
  String get acoustidRequestFailed => 'AcoustID isteği başarısız oldu';

  @override
  String acoustidRequestReturnedStatus(Object statusCode) {
    return 'AcoustID isteği $statusCode kodu döndürdü. Lütfen kendi AcoustID API anahtarınızı alın ve ayarlara girin.';
  }

  @override
  String get writeTagDatabaseFailed => 'Etiket veritabanına yazılamadı';

  @override
  String get playPause => 'Çal / Duraklat';

  @override
  String get nextTrack => 'Sonraki';

  @override
  String get previousTrack => 'Önceki';

  @override
  String get volumeUp => 'Sesi Artır';

  @override
  String get volumeDown => 'Sesi Azalt';

  @override
  String get toggleMute => 'Sesi Aç/Kapat';

  @override
  String get seekForward5s => '5s İleri Al';

  @override
  String get seekBackward5s => '5s Geri Al';

  @override
  String get toggleFullScreen => 'Tam Ekranı Aç/Kapat';

  @override
  String get playPauseDescription => 'Geçerli oynatma durumunu kontrol eder.';

  @override
  String get nextDescription => 'Sonraki şarkıya geçer.';

  @override
  String get previousDescription => 'Önceki şarkıya döner.';

  @override
  String get volumeUpDescription => 'Ses düzeyini her seferinde %5 artırır.';

  @override
  String get volumeDownDescription => 'Ses düzeyini her seferinde %5 azaltır.';

  @override
  String get toggleMuteDescription => 'Sesi tamamen kapatır veya açar.';

  @override
  String get seekForward5sDescription => 'Oynatmayı 5 saniye ileri sarar.';

  @override
  String get seekBackward5sDescription => 'Oynatmayı 5 saniye geri sarar.';

  @override
  String get toggleFullScreenDescription =>
      'Pencereli mod ile tam ekran modu arasında geçiş yapar.';

  @override
  String get unknownKey => 'Bilinmeyen tuş';

  @override
  String get removeFromQueue => 'Sıradan Kaldır';

  @override
  String get removeFromPlaylist => 'Çalma Listesinden Kaldır';

  @override
  String get alreadyLatestVersion => 'Zaten en güncel sürümü kullanıyorsunuz.';

  @override
  String get updateAvailable => 'Güncelleme Mevcut';

  @override
  String newVersionAvailable(Object version) {
    return 'Yeni sürüm v$version mevcut. GitHub Release sayfasından indirin.';
  }

  @override
  String get openRelease => 'Yayın Sayfasını Aç';

  @override
  String get checkUpdateFailedNetwork =>
      'Güncellemeler denetlenemedi. Ağ sorunu veya GitHub hız sınırı olabilir.';

  @override
  String get tags => 'Etiketler';

  @override
  String get about => 'Hakkında';

  @override
  String get rebuildIndex => 'Dizini Yeniden Oluştur';

  @override
  String get rebuildIndexDescription =>
      'Harici kaynaklar hariç tüm şarkı kayıtlarını temizler ve tüm kök dizinleri yeniden tarar.';

  @override
  String get rebuildIndexConfirmation =>
      'Harici kaynaklar hariç tüm şarkı kayıtlarını temizlemek ve tüm kök dizinleri yeniden taramak istediğinizden emin misiniz? Bu işlem biraz zaman alabilir.';

  @override
  String get rebuildIndexStarted => 'Dizini yeniden oluşturma başlatıldı';

  @override
  String get rebuild => 'Yeniden Oluştur';

  @override
  String get advanced => 'Gelişmiş';

  @override
  String get advancedOptionsDescription =>
      'Hata ayıklama ve davranış ayarlama seçenekleri.';

  @override
  String get showDeveloperOptionsDescription =>
      'Hata ayıklamaya yönelik gelişmiş seçenekleri gösterir.';

  @override
  String get onboardingReset =>
      'Başlangıç kurulumu sıfırlandı. Bir sonraki başlatmada geçerli olacaktır.';

  @override
  String get tagsSectionDescription =>
      'Ses dosyası meta verilerini ve otomatik tamamlamayı yapılandırın.';

  @override
  String get autoSaveToSourceFile => 'Kaynak Dosyaya Otomatik Kaydet';

  @override
  String get autoSaveToSourceFileDescription =>
      'Tamamlandığında etiketleri otomatik olarak fiziksel ses dosyasına geri yazar.';

  @override
  String get aboutSectionDescription =>
      'Sürüm bilgisi, proje bağlantıları ve ilgili ayrıntılar.';

  @override
  String get checkForUpdates => 'Güncellemeleri Denetle';

  @override
  String get storeUpdateNotice =>
      'Bu uygulamanın güncellemeleri Microsoft Store tarafından yönetilmektedir. En son sürümü Microsoft Store\'dan kontrol edebilirsiniz.';

  @override
  String get openMicrosoftStore => 'Microsoft Store\'a Git';

  @override
  String get appStoreUpdateNotice =>
      'Bu uygulamanın güncellemeleri App Store tarafından yönetilmektedir. En son sürümü App Store\'dan kontrol edebilirsiniz.';

  @override
  String get openAppStore => 'App Store\'a Git';

  @override
  String get lyricsGenerationModel => 'Şarkı Sözü Oluşturma Modeli';

  @override
  String get lyricsGenerationModelDescription =>
      'AI ile söz oluşturma ve zaman çizelgesi hizalama için kullanılır.';

  @override
  String get lyricsKaraokeModel => 'Karaoke Şarkı Sözü Modeli';

  @override
  String get lyricsKaraokeModelDescription =>
      'Şarkı sözlerini kelime kelime karaoke zaman çizelgesine dönüştürmek için kullanılan yüksek hassasiyetli ses hizalama modeli.';

  @override
  String get lyricsTranslationModel => 'Şarkı Sözü Çeviri Modeli';

  @override
  String get lyricsTranslationModelDescription =>
      'Şarkı sözlerini hedef dile çevirmek için kullanılır.';

  @override
  String get onlyForLyricTranslation => 'Yalnızca şarkı sözü çevirisi için';

  @override
  String get fillApiKeyFirstEnablesModels =>
      'Model seçimini etkinleştirmek için lütfen en az bir API anahtarı girin.';

  @override
  String get customApiProvider => 'Özel API Sağlayıcı';

  @override
  String get customLyricsProcessingApi => 'Özel Şarkı Sözü İşleme API\'si';

  @override
  String get clearedGoogleAiStudioApiKey =>
      'Google AI Studio API anahtarı temizlendi';

  @override
  String get clearedOpenRouterApiKey => 'OpenRouter API anahtarı temizlendi';

  @override
  String get clearedDoubaoApiKey => 'Doubao API anahtarı temizlendi';

  @override
  String get clearedDeepseekApiKey => 'DeepSeek API anahtarı temizlendi';

  @override
  String get clearedCustomProviderConfig =>
      'Özel sağlayıcı yapılandırması temizlendi';

  @override
  String get savedDoubaoApiKey => 'Doubao API anahtarı kaydedildi';

  @override
  String get savedDeepseekApiKey => 'DeepSeek API anahtarı kaydedildi';

  @override
  String get savedCustomProviderConfig =>
      'Özel sağlayıcı yapılandırması kaydedildi';

  @override
  String get addCustomProvider => 'Sağlayıcı Ekle';

  @override
  String get deleteCustomProviderTitle => 'Özel Sağlayıcıyı Sil';

  @override
  String deleteCustomProviderConfirm(String name) {
    return '\"$name\" özel sağlayıcısını silmek istediğinizden emin misiniz?';
  }

  @override
  String get deletedCustomProviderConfig => 'Özel sağlayıcı silindi';

  @override
  String get customProviderNameOptionalHint =>
      'İsteğe bağlı; boş bırakılırsa alan adı kullanılır';

  @override
  String get noCustomProvidersYet =>
      'Henüz özel sağlayıcı eklenmedi. Sağ üstteki Ekle düğmesine dokunun.';

  @override
  String get enterBaseUrlAndApiKey =>
      'Lütfen hem Base URL hem de API Anahtarını girin.';

  @override
  String get advancedSettings => 'Gelişmiş Ayarlar';

  @override
  String get apiProtocol => 'API Protokolü';

  @override
  String get protocolAutoDetect => 'Otomatik Algıla';

  @override
  String get protocolOpenAiCompatible => 'OpenAI Uyumlu';

  @override
  String get protocolGeminiNative => 'Gemini Yerel';

  @override
  String get openAiAudioFormat => 'OpenAI Ses Yükleme Biçimi';

  @override
  String get openAiAudioFormatFile =>
      'file alanı (Önerilen, daha iyi uyumluluk)';

  @override
  String get openAiAudioFormatInputAudio => 'input_audio alanı (Standart)';

  @override
  String get geminiAudioUploadMode => 'Gemini Ses Yükleme Modu';

  @override
  String get geminiAudioUploadInline => 'Satır içi Base64 (Proxy uyumlu)';

  @override
  String get geminiAudioUploadFilesApi => 'Files API (Resmî önerilen)';

  @override
  String get noMatchingFoldersOrSongs => 'Eşleşen klasör veya şarkı bulunamadı';

  @override
  String get searching => 'Aranıyor...';

  @override
  String get listView => 'Liste Görünümü';

  @override
  String get gridView => 'Izgara Görünümü';

  @override
  String get zoomTierMinimal => 'Minimal';

  @override
  String get zoomTierCompact => 'Kompakt';

  @override
  String get zoomTierStandard => 'Standart';

  @override
  String get zoomTierLargeList => 'Büyük';

  @override
  String get zoomTierSmallGrid => 'Küçük';

  @override
  String get zoomTierMediumGrid => 'Orta';

  @override
  String get zoomTierLargeGrid => 'Büyük';

  @override
  String zoomTierShortcutHint(String modifier) {
    return '$modifier + kaydırma veya sıkıştırma ile kademe ayarı';
  }

  @override
  String get hybridView => 'Karma Görünüm';

  @override
  String get masterDetailView => 'Ana-Ayrıntı Görünümü';

  @override
  String get hybridViewSettings => 'Karma Görünüm Ayarları';

  @override
  String get hybridViewFolderItemLabel => 'Klasör Öğeleri';

  @override
  String get hybridViewSongItemLabel => 'Şarkı Öğeleri';

  @override
  String songsCountFormat(Object count) {
    return '$count şarkı';
  }

  @override
  String get searchInFolderAndSubfolders => 'Klasör ve alt klasörlerde ara...';

  @override
  String get shuffle => 'Karışık Çal';

  @override
  String get search => 'Ara';

  @override
  String get selectFolders => 'Klasörleri Seç';

  @override
  String get removeDirectory => 'Dizini Kaldır';

  @override
  String removeRootDirectoryConfirmation(Object name) {
    return '\"$name\" kök dizinini kaldırmak istediğinizden emin misiniz? Bu işlem diskteki fiziksel dosyaları silmez.';
  }

  @override
  String get deselectAll => 'Seçimi Kaldır';

  @override
  String get favorites => 'Favoriler';

  @override
  String get aggregationPeak => 'Tepe Değer (Peak)';

  @override
  String get aggregationMean => 'Ortalama (Mean)';

  @override
  String get aggregationRms => 'RMS';

  @override
  String get filesToTranscode => 'Dönüştürülecek Dosyalar';

  @override
  String get chooseAndroidOutputDirectoryFirst =>
      'Lütfen önce bir Android çıktı dizini seçin.';

  @override
  String currentSongProgressPercent(Object percent) {
    return 'Geçerli şarkı %$percent';
  }

  @override
  String overallProgressPercent(Object percent) {
    return 'Genel %$percent';
  }

  @override
  String get pleaseChooseOutputDirectory =>
      'Lütfen önce bir çıktı dizini seçin.';

  @override
  String selectedArtistsCount(Object count) {
    return '$count sanatçı seçildi';
  }

  @override
  String selectedAlbumsCount(Object count) {
    return '$count albüm seçildi';
  }

  @override
  String get simplifiedChinese => 'Basitleştirilmiş Çince';

  @override
  String get traditionalChinese => 'Geleneksel Çince';

  @override
  String get chineseLanguage => 'Çince';

  @override
  String get englishLanguage => 'İngilizce';

  @override
  String get japaneseLanguage => 'Japonca';

  @override
  String get koreanLanguage => 'Korece';

  @override
  String get frenchLanguage => 'Fransızca';

  @override
  String get germanLanguage => 'Almanca';

  @override
  String get spanishLanguage => 'İspanyolca';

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
  String get portugueseLanguage => 'Portekizce';

  @override
  String get russianLanguage => 'Rusça';

  @override
  String get systemLanguage => 'Sistem Dili';

  @override
  String get targetLanguage => 'Hedef Dil';

  @override
  String get whatAreAiLyrics => 'AI Şarkı Sözleri Nedir?';

  @override
  String get whatIsAiLyricTranslation => 'AI Şarkı Sözü Çevirisi Nedir?';

  @override
  String get aiLyricsIntroGeneration =>
      'AI, şarkı içeriğine göre sözleri oluşturabilir ve zaman çizelgesiyle otomatik eşleştirebilir.';

  @override
  String get aiLyricsIntroTranslation =>
      'AI, şarkı sözlerini anlamanızı kolaylaştırmak için bildiğiniz bir dile çevirebilir.';

  @override
  String get whyNeedApiKey => 'Neden bir API anahtarına ihtiyacım var?';

  @override
  String get apiKeyExplanation =>
      'AI modellerini kullanabilmek için ilgili sağlayıcının (OpenRouter, DeepSeek vb.) API anahtarı gereklidir. Anahtarınız yerel olarak saklanır.';

  @override
  String get apiKeyLocalOnly =>
      'API anahtarınız yalnızca cihazınızda yerel olarak saklanır ve asla harici sunuculara gönderilmez.';

  @override
  String get chooseAnAiProvider => 'Bir AI sağlayıcısı seçin:';

  @override
  String get googleProviderPros =>
      'Güçlü Gemini modelleri ve cömert ücretsiz kotalar sunan resmi Google kanalı.';

  @override
  String get googleProviderCons =>
      'Yüksek trafik zaman zaman 429 hatasına neden olabilir. Bu durumda başka bir sağlayıcıya geçebilirsiniz.';

  @override
  String get openRouterProviderPros =>
      'Birçok sağlayıcıya ve bazı ücretsiz modellere erişim sunan bir model toplayıcı.';

  @override
  String get openRouterProviderCons =>
      'Bakiye yüklemeleri işlem ücreti içerebilir ve web sitesi yalnızca İngilizcedir.';

  @override
  String get doubaoProviderPros =>
      'ByteDance tarafından geliştirilmiştir, Çince ve çoklu dilde güçlüdür. Yeni kullanıcılara model başına 500 bin ücretsiz belirteç verilir.';

  @override
  String get doubaoProviderCons =>
      'Kayıt işlemi nispeten karmaşıktır ve gerçek isim doğrulaması gerektirir.';

  @override
  String get deepseekProviderPros =>
      'İyi anlama yeteneği, düşük fiyatlandırma ve şarkı sözü çevirisi için çok uygundur.';

  @override
  String get deepseekProviderCons =>
      'Yalnızca metin girişi destekler. Söz oluşturma ve zaman çizelgesi hizalama için başka bir sağlayıcıdan API anahtarı gerekir.';

  @override
  String get highlights => 'Öne Çıkanlar';

  @override
  String get notes => 'Notlar';

  @override
  String enterProviderApiKey(Object provider) {
    return '$provider API anahtarınızı girin:';
  }

  @override
  String get pasteYourApiKey => 'API anahtarınızı buraya yapıştırın';

  @override
  String get getApiKey => 'API anahtarı al';

  @override
  String get testConnectionButton => 'Bağlantıyı test et';

  @override
  String get enableAiLyricGeneration => 'AI Şarkı Sözü Oluşturmayı Etkinleştir';

  @override
  String get enableAiLyricTranslation => 'AI Şarkı Sözü Çevirisini Etkinleştir';

  @override
  String get notNow => 'Şimdi Değil';

  @override
  String get startSetup => 'Kuruluma Başla';

  @override
  String get chooseAiProvider => 'AI Sağlayıcısı Seçin';

  @override
  String get backStep => 'Geri';

  @override
  String get continueAction => 'Devam Et';

  @override
  String get nextStep => 'İleri';

  @override
  String get configureApiKey => 'API Anahtarını Yapılandır';

  @override
  String get saveAndFinish => 'Kaydet ve Bitir';

  @override
  String get testing => 'Test ediliyor...';

  @override
  String get noteTitle => 'Not';

  @override
  String get deepseekTextInputOnlyNote =>
      'DeepSeek yalnızca metin girişini destekler. Söz oluşturma ve zaman çizelgesi hizalama için başka bir sağlayıcıdan API anahtarı gerekir.';

  @override
  String retryAttemptOfMax(Object attempt, Object maxRetry) {
    return 'Yeniden deneme: $attempt / $maxRetry';
  }

  @override
  String generatingTaskKind(Object taskKind) {
    return '$taskKind oluşturuluyor';
  }

  @override
  String connectionTestException(Object error) {
    return 'Bağlantı testi hatası: $error';
  }

  @override
  String get testingConnectionProgress => 'Bağlantı test ediliyor...';

  @override
  String get clear => 'Temizle';

  @override
  String get enterDoubaoApiKey => 'Doubao API Anahtarını Girin';

  @override
  String get doubaoApiKeyDescription =>
      'Söz oluşturma ve çeviri için lütfen Volcano/Doubao API anahtarınızı girin.';

  @override
  String get enterDeepseekApiKey => 'DeepSeek API Anahtarını Girin';

  @override
  String get deepseekApiKeyDescription =>
      'Yalnızca söz çevirisi için lütfen DeepSeek API anahtarınızı girin.';

  @override
  String get pleaseEnterApiKeyHint => 'Lütfen API anahtarını girin';

  @override
  String get platform => 'Platform';

  @override
  String get showRecommendedOnly => 'Yalnızca önerilenleri göster';

  @override
  String get noAvailableChannels => 'Kullanılabilir kanal yok';

  @override
  String get noMatchingModels => 'Eşleşen model bulunamadı';

  @override
  String get leaveEmpty => 'Boş bırak';

  @override
  String get leaveEmptyFallbackDescription =>
      'Yedek model ayarlamamak için bunu seçin.';

  @override
  String get modelSearchHint => 'Model adı veya ID girin';

  @override
  String sendFilesFailed(Object error) {
    return 'Dosya gönderme başarısız: $error';
  }

  @override
  String get scanningFolderMusic => 'Klasördeki müzik dosyaları taranıyor...';

  @override
  String scanFolderFailed(Object error) {
    return 'Klasör tarama başarısız: $error';
  }

  @override
  String get noMusicFilesFound =>
      'Bu klasörde desteklenen müzik dosyası bulunamadı';

  @override
  String sendFolderFailed(Object error) {
    return 'Klasör gönderme başarısız: $error';
  }

  @override
  String get lanSharingStartFailed =>
      'Yerel ağ paylaşımı başlatılamadı. Lütfen yerel ağ izinlerini kontrol edin.';

  @override
  String syncingLyricsToDevice(Object deviceName) {
    return '$deviceName cihazına şarkı sözleri senkronize ediliyor...';
  }

  @override
  String syncLyricsSuccess(Object matched, Object overwritten, Object skipped) {
    return 'Senkronizasyon tamamlandı: $matched eşleşti, $overwritten güncellendi, $skipped atlandı';
  }

  @override
  String syncLyricsFailed(Object error) {
    return 'Söz senkronizasyonu başarısız: $error';
  }

  @override
  String syncingLyricsFromDevice(Object deviceName) {
    return '$deviceName cihazından şarkı sözleri senkronize ediliyor...';
  }

  @override
  String get transferInProgressDoNotLeave =>
      'Aktarım devam ediyor, lütfen paylaşım sayfasından ayrılmayın';

  @override
  String get lanSharingTitle => 'Yerel Ağ Paylaşımı';

  @override
  String get lanSharingEnabledStatus => 'Yerel ağ paylaşımı etkinleştirildi';

  @override
  String get lanSharingDisabledStatus => 'Yerel ağ paylaşımı devre dışı';

  @override
  String lanSharingRunningStatus(Object ip, Object port) {
    return 'Yerel IP: $ip (Port: $port)';
  }

  @override
  String get lanSharingDefaultOffHint =>
      'Varsayılan olarak kapalıdır. Etkinleştirildiğinde yerel ağ izni istenecektir.';

  @override
  String get receiveDirectoryNotSetWarning =>
      'Dosya alabilmek için bir alıcı dizini ayarlanmalıdır. Lütfen bir dizin seçin.';

  @override
  String get receiveDirectoryNoWritePermission =>
      'Mevcut kayıt dizini için yazma izni yok. Lütfen değiştirin.';

  @override
  String get restoreDefaultDirectory => 'Varsayılan Dizini Geri Yükle';

  @override
  String get chooseOtherDirectory => 'Başka Bir Dizin Seç';

  @override
  String get receiveDirectoryRestoredDefault =>
      'Varsayılan alıcı dizini geri yüklendi';

  @override
  String receiveDirectoryUpdated(Object path) {
    return 'Alıcı dizini güncellendi: $path';
  }

  @override
  String get receiveDirectoryTitle => 'Alıcı Dizini';

  @override
  String get linkCopiedToClipboard => 'Bağlantı panoya kopyalandı';

  @override
  String get nearbyDevices => 'Yakındaki Cihazlar';

  @override
  String get searchingDevices => 'Yerel ağdaki diğer cihazlar aranıyor...';

  @override
  String get startSharingToFindDevices =>
      'Cihazları bulmak için paylaşımı etkinleştirin';

  @override
  String get deviceOnline => 'Çevrimiçi';

  @override
  String get deviceOffline => 'Çevrimdışı';

  @override
  String get sendMusicFiles => 'Müzik Dosyaları Gönder';

  @override
  String get sendFolder => 'Klasör Gönder';

  @override
  String get syncLyricsToDeviceAction => 'Sözleri Cihaza Eşitle';

  @override
  String loadDevicesError(Object error) {
    return 'Cihazlar yüklenemedi: $error';
  }

  @override
  String incomingFilesFormat(Object name1, Object name2, Object count) {
    return '$name1, $name2 ve $count diğer dosya';
  }

  @override
  String get incomingTransferRequestTitle => 'Gelen Dosya Aktarım İsteği';

  @override
  String incomingTransferFrom(Object senderName) {
    return '\"$senderName\" cihazından aktarım isteği:';
  }

  @override
  String fileSizeMb(Object sizeMb) {
    return 'Dosya boyutu: $sizeMb MB';
  }

  @override
  String get receiveFileHint =>
      'Alınan dosyalar müzik klasörüne kaydedilecek ve kitaplığa eklenecektir.';

  @override
  String get reject => 'Reddet';

  @override
  String get accept => 'Kabul Et';

  @override
  String get incomingLyricsImportTitle => 'Şarkı Sözü İçe Aktarma İsteği';

  @override
  String incomingLyricsImportFrom(Object senderName, Object count) {
    return '\"$senderName\" cihazı $count şarkı için söz içe aktarmak istiyor.';
  }

  @override
  String get lyricsRequestRejected =>
      'Uzak cihaz şarkı sözü eşitleme isteğini reddetti.';

  @override
  String sendCompleted(Object fileName) {
    return '\"$fileName\" gönderildi';
  }

  @override
  String receiveCompleted(int count) {
    return '$count şarkı başarıyla alındı';
  }

  @override
  String transferCancelledWithReason(Object direction, Object reason) {
    return '$direction iptal edildi ($reason)';
  }

  @override
  String transferFailedFormat(Object direction, Object fileName) {
    return '$direction \"$fileName\" başarısız oldu';
  }

  @override
  String sendingToDevice(Object deviceName) {
    return '$deviceName cihazına gönderiliyor';
  }

  @override
  String receivingFromDevice(Object deviceName) {
    return '$deviceName cihazından alınıyor';
  }

  @override
  String progressFormat(Object percent) {
    return 'İlerleme: %$percent';
  }

  @override
  String get currentlyTransferring => 'Şu Anda Aktarılıyor';

  @override
  String get fileConflictTitle => 'Dosya Çakışması';

  @override
  String get fileConflictMessage =>
      'Hedef cihazda aynı ada sahip bir dosya zaten mevcut:';

  @override
  String get fileConflictChooseAction => 'Lütfen bir işlem seçin:';

  @override
  String get skipAction => 'Atla';

  @override
  String get overwriteAction => 'Üzerine Yaz';

  @override
  String get skipAllAction => 'Tümünü Atla';

  @override
  String get overwriteAllAction => 'Tümünün Üzerine Yaz';

  @override
  String get sendDirection => 'Gönder';

  @override
  String get receiveDirection => 'Al';

  @override
  String get fileAssociationEnabled => 'İlişkilendirildi';

  @override
  String get fileAssociationDisabled => 'İlişkilendirilmedi';

  @override
  String get windowsAutoRepairShortcut =>
      'Başlat Menüsü Kısayolunu Otomatik Onar';

  @override
  String get windowsAutoRepairShortcutDescription =>
      'Doğru medya denetim adını ve simgesini görüntülemek için her başlangıçta Başlat Menüsü kısayolunu otomatik kontrol et ve oluştur';

  @override
  String get confirmDisableShortcutRepair =>
      'Bu özellik devre dışı bırakılsın mı?';

  @override
  String get confirmDisableShortcutRepairContent =>
      'Başlat Menüsü kısayolu olmadan, Windows medya kontrolleri uygulamayı \"Bilinmeyen\" olarak gösterebilir ve simge görüntülemeyebilir. Bunu devre dışı bırakmak istediğinizden emin misiniz?';

  @override
  String get confirmDisable => 'Devre Dışı Bırak';

  @override
  String get enableSystemTray => 'Sistem Tepsisini Etkinleştir';

  @override
  String get enableSystemTrayDescription =>
      'Hızlı oynatma kontrolü için sistem tepsisinde simge göster';

  @override
  String get closeToTray => 'Kapatıldığında Sistem Tepsisine Küçült';

  @override
  String get closeToTrayDescription =>
      'Pencere kapatıldığında arka planda çalışmaya devam et';

  @override
  String get closeWindowActionTitle => 'Pencere kapatıldığında';

  @override
  String get closeWindowActionDescription =>
      'Kapat düğmesine tıklandığında ne olacağını seçin';

  @override
  String get closeWindowActionAsk => 'Her zaman sor';

  @override
  String get closeWindowActionMinimize => 'Sistem tepsisine küçült';

  @override
  String get closeWindowActionExit => 'Uygulamadan çık';

  @override
  String get closeWindowActionRemember => 'Seçimimi hatırla ve tekrar sorma';

  @override
  String get closeWindowActionTrayDisabledTip =>
      '(Sistem tepsisi etkin olmalıdır)';

  @override
  String get closeWindowDialogTitle => 'Pencereyi Kapat';

  @override
  String get closeWindowDialogContent =>
      'Lütfen kapat düğmesine tıklandığında ne olacağını seçin:';

  @override
  String get googleAiStudioApiKey => 'Google AI Studio API Anahtarı';

  @override
  String get openRouterApiKey => 'OpenRouter API Anahtarı';

  @override
  String get doubaoApiKey => 'Doubao API Anahtarı';

  @override
  String get deepseekApiKey => 'DeepSeek API Anahtarı';

  @override
  String get unexpectedResponseFormat => 'Beklenmeyen yanıt formatı.';

  @override
  String get baseUrl => 'Base URL';

  @override
  String get openaiCompatibleEndpoint => 'OpenAI uyumlu API uç noktası';

  @override
  String onboardingAddedDirectoriesCount(Object count) {
    return 'Eklenen dizinler ($count):';
  }

  @override
  String get gnomeDisksOpenFailed =>
      'Disk Yöneticisi otomatik olarak açılamadı. Lütfen uygulama menünüzden \"Diskler\"i manuel olarak açın.';

  @override
  String get gnomeDisksNotInstalled =>
      'gnome-disks yüklü değil. Yapılandırmak için lütfen sisteminizin disk yöneticisini açın.';

  @override
  String get linuxMountGuideTitle => 'Linux Disk Bağlama Rehberi';

  @override
  String get linuxMountGuideDescription =>
      'Varsayılan olarak Linux harici bölümleri otomatik bağlamaz. Başlangıçta bağlamayı yapılandırmazsanız harici bölümlerin bağlama yolu her yeniden başlatmada değişebilir ve oynatıcının müzik dizinine erişmesini engelleyebilir. Bunu önlemek için lütfen müziğinizi içeren bölümü başlangıçta otomatik bağlanacak şekilde ayarlayın.';

  @override
  String get linuxMountGuideWarning =>
      'Uyarı: Müziğiniz bağlama gerektiren harici veya dahili bir sürücü bölümündeyse, \"sistem başlangıcında otomatik bağla\" olarak yapılandırmalısınız. Aksi takdirde, yeniden başlatmanın ardından müzik dizini bulunamayabilir veya erişmek için şifre girmeniz gerekebilir.';

  @override
  String get linuxMountGuideStep1 =>
      '1. Sistem \"Diskler\" (Disks) uygulamasını açın';

  @override
  String get linuxMountGuideStep2 =>
      '2. Müzik bölümünüzü seçin, ⚙️ dişli simgesine (Ek bölüm seçenekleri) tıklayın';

  @override
  String get linuxMountGuideStep3 =>
      '3. \"Bağlama Seçeneklerini Düzenle\"yi seçin, \"Kullanıcı Oturumu Varsayılanları\"nı kapatın ve \"Sistem başlangıcında bağla\"yı işaretleyin';

  @override
  String get linuxMountGuideOpenButton => 'Disk Yöneticisini Aç (Disks)';

  @override
  String get unmute => 'Sesi Aç';

  @override
  String get mute => 'Sesi Kapat';

  @override
  String get disableSystemTray => 'Sistem Tepsisini Devre Dışı Bırak';

  @override
  String get restoreWindow => 'Pencereyi Geri Yükle';

  @override
  String get hideWindow => 'Pencereyi Gizle';

  @override
  String get onboardingAndroidBatteryTitle => 'Arka Planda Çalma Koruması';

  @override
  String get onboardingAndroidBatteryDescription =>
      'Android\'in katı pil optimizasyon politikaları nedeniyle müziğin arka planda durmasını önlemek için Vynody\'nin pil kısıtlamasını \"Kısıtlamasız\" olarak ayarlamanızı öneririz.';

  @override
  String get onboardingAndroidBatteryStep1 =>
      '1. Aşağıdaki \"Ayarlara Git\" düğmesine dokunun.';

  @override
  String get onboardingAndroidBatteryStep2 =>
      '2. Sistem isteminde pil optimizasyonlarını yoksaymaya izin verin veya pil ayarlarına gidin.';

  @override
  String get onboardingAndroidBatteryStep3 =>
      '3. Ayarlara yönlendirilirseniz \"Kısıtlamasız\" veya \"Kısıtlama Yok\" seçeneğini belirleyin.';

  @override
  String get onboardingAndroidBatteryButton => 'Ayarlara Git';

  @override
  String get onboardingAndroidBatteryStatusOptimized =>
      'Durum: Kısıtlı (arka planda oynatma durabilir)';

  @override
  String get onboardingAndroidBatteryStatusUnrestricted =>
      'Durum: Kısıtlamasız (önerilen, oynatma korunur)';

  @override
  String get onboardingAndroidMediaTitle => 'Müzik Kitaplığınıza Erişin';

  @override
  String get onboardingAndroidMediaDescription =>
      'İzin verildiğinde Vynody, sistem medya kitaplığınızdaki tüm müzikleri doğrudan okuyabilir — klasörleri manuel olarak seçmenize gerek kalmaz. İzin vermeden de belirli klasörlerden müzik aktarabilirsiniz.';

  @override
  String get onboardingAndroidMediaStep1 =>
      '1. Hemen Hazır: Telefonunuzdaki tüm müzikleri anında gösterir';

  @override
  String get onboardingAndroidMediaStep2 =>
      '2. Otomatik Keşif: Yeni indirilen veya aktarılan müzikler otomatik görünür';

  @override
  String get onboardingAndroidMediaStep3 =>
      '3. Gizlilik Güvenli: Yalnızca yerel ses dosyalarını okur ve kitaplığınızı dışarıya yüklemez (AI sözleri gibi bulut servisleri hariç)';

  @override
  String get onboardingAndroidMediaButton =>
      'Medya Kitaplığına Erişim İzni Ver';

  @override
  String get onboardingAndroidMediaStatusGranted =>
      'Durum: İzin Verildi (Önerilen)';

  @override
  String get onboardingAndroidMediaStatusNotGranted =>
      'Durum: İzin Verilmedi (daha sonra klasörleri manuel ekleyebilirsiniz)';

  @override
  String get exitApp => 'Çıkış';

  @override
  String get openPlaybackOnDirectorySongTap =>
      'Şarkıya dokunulduğunda oynatma sayfasını aç';

  @override
  String get openPlaybackOnDirectorySongTapDescription =>
      'Dizin görünümünde bir şarkıya dokunulduğunda otomatik olarak oynatma sayfasını açar.';

  @override
  String get defaultToLyricsModeOnPlaybackOpen =>
      'Oynatma sayfasında varsayılan olarak sözler modunu aç';

  @override
  String get defaultToLyricsModeOnPlaybackOpenDescription =>
      'Oynatma sayfası açıldığında otomatik olarak şarkı sözü görünümünü gösterir.';

  @override
  String get rewindToStartOnPrevious => 'Öncekine basıldığında başa sar';

  @override
  String get rewindToStartOnPreviousDescription =>
      'Çalma süresi 3 saniyeyi aştığında, öncekine basıldığında parça değiştirmek yerine parçanın başına sarılır';

  @override
  String get tapCoverToEnterLyricsMode =>
      'Söz moduna geçmek için kapağa dokunun';

  @override
  String get longPressLyricsPanelToOpenMenu =>
      'Menüyü açmak için sözler paneline uzun basın';

  @override
  String get gotIt => 'Anladım';

  @override
  String get doubleSpeedPlayingSwipeUpToLock =>
      'Hızlı sarılıyor... Kilitlemek için yukarı kaydırın';

  @override
  String get doubleSpeedLockedSwipeDownToUnlock =>
      'Hızlı sarma kilitlendi. Kilidi açmak için basılı tutup aşağı kaydırın';

  @override
  String get doubleSpeedUnlocked => 'Hızlı sarma kilidi açıldı';

  @override
  String get lyricsImportExportHeader => 'İçe ve Dışa Aktarma';

  @override
  String get exportAction => 'Dışa Aktar';

  @override
  String get importAction => 'İçe Aktar';

  @override
  String get exportLyricsLabel => 'Şarkı Sözü Yedeğini Dışa Aktar';

  @override
  String get exportLyricsDescription =>
      'Önbelleğe alınmış ve ayarlanmış tüm şarkı sözlerini JSON dosyası olarak dışa aktarın';

  @override
  String get importLyricsLabel => 'Şarkı Sözü Yedeğini İçe Aktar';

  @override
  String get importLyricsDescription =>
      'Dışa aktarılmış bir JSON dosyasından şarkı sözü önbelleğini içe aktarın';

  @override
  String get importLyrics => 'Şarkı Sözünü İçe Aktar';

  @override
  String get importLyricsSuccess => 'Şarkı sözü başarıyla içe aktarıldı';

  @override
  String get importLyricsFailed => 'Şarkı sözü içe aktarılamadı';

  @override
  String get emptyLyricsFile => 'Şarkı sözü dosyası boş';

  @override
  String exportSuccess(int count) {
    return '$count şarkı sözü başarıyla dışa aktarıldı.';
  }

  @override
  String exportFailed(String error) {
    return 'Dışa aktarma başarısız: $error';
  }

  @override
  String importSuccess(int count) {
    return 'İçe aktarma tamamlandı! $count şarkı sözü başarıyla içe aktarıldı.';
  }

  @override
  String importFailed(String error) {
    return 'İçe aktarma başarısız: $error';
  }

  @override
  String get importConflictsTitle => 'İçe Aktarma Çakışmaları';

  @override
  String importConflictsMessage(int conflictCount) {
    return 'Yedekte $conflictCount adet çakışan şarkı sözü bulundu (yerel olarak mevcut ancak farklı). Lütfen nasıl devam etmek istediğinizi seçin:';
  }

  @override
  String get overwriteAll => 'Tümünün Üzerine Yaz';

  @override
  String get skipAllConflicts => 'Çakışmaları Atla';

  @override
  String get decideOneByOne => 'Tek Tek Karar Ver';

  @override
  String conflictResolutionTitle(int current, int total) {
    return 'Çakışmayı Çöz ($current/$total)';
  }

  @override
  String get conflictExistingLabel => 'Mevcut Sözler';

  @override
  String get conflictImportedLabel => 'İçe Aktarılan Sözler';

  @override
  String conflictSourceLabel(String source) {
    return 'Kaynak: $source';
  }

  @override
  String conflictTimeLabel(String time) {
    return 'Zaman: $time';
  }

  @override
  String get overwriteThis => 'Üzerine Yaz';

  @override
  String get skipThis => 'Atla';

  @override
  String get overwriteRemaining => 'Kalanların Tümünün Üzerine Yaz';

  @override
  String get skipRemaining => 'Kalanların Tümünü Atla';

  @override
  String get invalidBackupFile => 'Geçersiz yedek dosyası';

  @override
  String get exportLogs => 'Günlükleri Dışa Aktar';

  @override
  String get supportOnAfdian => 'Afdian\'da bizi destekle';

  @override
  String get exportLogsSuccess => 'Günlükler başarıyla dışa aktarıldı';

  @override
  String get exportLogsFailed => 'Günlükler dışa aktarılamadı';

  @override
  String get noLogFileFound => 'Günlük dosyası bulunamadı';

  @override
  String get uiDisplayScale => 'Arayüz Ölçeği';

  @override
  String get uiDisplayScaleDescription =>
      'Arayüz öğelerinin boyutunu ayarlayın';

  @override
  String get uiDisplayScaleDialogTitle => 'Arayüz Ölçeği / Araç Modu';

  @override
  String uiDisplayScaleCurrent(int percent) {
    return 'Geçerli ölçek: $percent%';
  }

  @override
  String get audioSettings => 'Ses Ayarları';

  @override
  String get audioSettingsDescription =>
      'Ses çıkışı, ekolayzer, geçiş efektleri ve ses seviyesi dengeleme ayarlarını yönetin.';

  @override
  String get equalizerBandCount => 'Ekolayzer Bant Sayısı';

  @override
  String get equalizerBandCountDescription =>
      'Ekolayzer panelindeki bant sayısını yapılandırın. Yüksek bant modları otomatik olarak yatay kaydırmayı etkinleştirir.';

  @override
  String bandsCountOption(int count) {
    return '$count Bant';
  }

  @override
  String get enableFadeEffect => 'Ses Karartma (Fade) Efekti';

  @override
  String get enableFadeEffectDescription =>
      'Şarkı değiştirme, çalma ve duraklatma sırasında yumuşak ses geçiş efektini etkinleştirin';

  @override
  String get buttonLayoutSettings => 'Düğme Düzeni';

  @override
  String get playbackButtonLayoutTitle => 'Oynatma Sayfası Kontrol Düzeni';

  @override
  String get playbackButtonLayoutDescription =>
      'Oynatma sayfasındaki düğme sırasını ve simgelerini özelleştirin';

  @override
  String get topButtonsRowTitle => '7 Düğmeli Satır Sırası';

  @override
  String get mainButtonsRowTitle => '5 Düğmeli Satır Sol ve Sağ Düğmeleri';

  @override
  String get mainControlsLeftButton => 'Sol Düğme';

  @override
  String get mainControlsRightButton => 'Sağ Düğme';

  @override
  String get lyricsHeaderRightButtonTitle =>
      'Sözler Başlık Çubuğu Daraltılmış Düğmesi';

  @override
  String get resetButtonOrder => 'Varsayılana Sıfırla';

  @override
  String get btnMore => 'Daha Fazla Menüsü';

  @override
  String get btnFavorite => 'Favori';

  @override
  String get btnPlaylistMode => 'Çalma Modu';

  @override
  String get btnShuffle => 'Karışık';

  @override
  String get btnTagCompletion => 'Etiket Tamamlama';

  @override
  String get btnSleepTimer => 'Uyku Zamanlayıcısı';

  @override
  String get btnEqualizer => 'Ekolayzer';

  @override
  String get btnVisualizer => 'Görselleştirici';

  @override
  String get btnVolume => 'Ses';

  @override
  String get remoteControlAction => 'Uzaktan Kontrol';

  @override
  String get remoteControlRequestTitle => 'Uzaktan Kontrol İsteği';

  @override
  String remoteControlRequestFrom(String name) {
    return '\"$name\" cihazı uzaktan kontrol izni istiyor';
  }

  @override
  String get remotePinPairHint =>
      'Lütfen kontrol eden cihazınıza aşağıdaki eşleştirme PIN kodunu girin:';

  @override
  String get remotePinExpiresIn => 'PIN geçerlilik süresi:';

  @override
  String get allowDirectly => 'Doğrudan İzin Ver';

  @override
  String get enterRemotePinTitle => 'Cihaz Eşleştirme';

  @override
  String enterRemotePinPrompt(String name) {
    return '\"$name\" üzerinde gösterilen 4 haneli PIN kodunu girin:';
  }

  @override
  String get remotePinInvalid =>
      'Geçersiz veya süresi dolmuş PIN. Lütfen tekrar deneyin.';

  @override
  String remotePinCooldown(int seconds) {
    return 'Yanlış PIN, $seconds sn sonra tekrar deneyin';
  }

  @override
  String remotePinAttemptsRemaining(int count) {
    return '(Kalan deneme hakkı: $count)';
  }

  @override
  String get remotePinTooManyAttempts =>
      'Çok fazla başarısız deneme. Eşleştirme oturumu sona erdi.';

  @override
  String get remoteConnected => 'Bağlandı';

  @override
  String get remoteConnecting => 'Bağlanıyor...';

  @override
  String get remoteDisconnect => 'Bağlantıyı Kes';

  @override
  String get remoteConnectFailed => 'Uzaktan bağlantı başarısız oldu';

  @override
  String controlledByRemoteDevices(String devices) {
    return 'Uzaktan kontrol eden cihaz(lar): $devices';
  }

  @override
  String get trustedDevicesTitle => 'Güvenilen Uzak Cihazlar';

  @override
  String get manageTrustedDevicesTitle => 'Güvenilen Uzak Cihazları Yönet';

  @override
  String get removeTrustedDevice => 'Güveni Kaldır';

  @override
  String get noMusicPlaying => 'Çalan müzik yok';

  @override
  String get previousSong => 'Önceki';

  @override
  String get nextSong => 'Sonraki';

  @override
  String get shufflePlayback => 'Karışık Çal';

  @override
  String get allowRemoteControlTitle => 'Uzaktan Kontrole İzin Ver';

  @override
  String get allowRemoteControlSubtitle =>
      'Eşleştirmeden sonra yerel ağdaki diğer cihazların müzik çalmayı kontrol etmesine izin verin';

  @override
  String get onlyAllowTrustedRemoteControlTitle =>
      'Yalnızca Güvenilen Cihazlara İzin Ver';

  @override
  String get onlyAllowTrustedRemoteControlSubtitle =>
      'Yalnızca güvenilen cihazların doğrudan bağlanmasına izin verin, yeni cihaz eşleştirme isteklerini sessizce reddedin';

  @override
  String get onlyTrustedDevicesNoDevicesHint =>
      'Henüz güvenilen cihaz yok. Lütfen önce bir cihaz eşleştirin.';

  @override
  String get onlyTrustedRemoteDevicesAllowed =>
      'Ana cihaz yalnızca güvenilen cihazların bağlanmasına izin veriyor';

  @override
  String get remoteControlDisabledOnHost =>
      'Hedef cihazda uzaktan kontrol devre dışı bırakılmış';

  @override
  String get trustThisDevice =>
      'Bu cihaza güven ve gelecekte otomatik olarak izin ver';

  @override
  String get remoteRequestRejected =>
      'Bağlantı isteği hedef cihaz tarafından reddedildi.';

  @override
  String get turkishLanguage => 'Türkçe';

  @override
  String get nativeLanguageTr => 'Türkçe';

  @override
  String trustedDevicesCount(int count) {
    return '$count güvenilen cihaz';
  }

  @override
  String get noTrustedDevices => 'Güvenilen cihaz yok';

  @override
  String get noTrustedDevicesHint =>
      'Eşleme sırasında \"Bu cihaza güven\" seçildiğinde cihazlar burada görünür';

  @override
  String pairedAtFormat(String time) {
    return 'Eşleşme zamanı: $time';
  }

  @override
  String transferCancelled(String direction) {
    return '$direction iptal edildi';
  }

  @override
  String get audioFiles => 'Ses Dosyaları';

  @override
  String get remotePairCancelledByClient =>
      'Eşleştirme isteği hedef cihaz tarafından iptal edildi.';

  @override
  String get proFeatureAiLyricsTitle =>
      'Yapay Zeka Kelime Kelime Şarkı Sözleri ve Çeviri';

  @override
  String get proFeatureAiLyricsDesc =>
      'Yapay zeka ile kelime kelime karaoke şarkı sözü oluşturma, zaman çizelgesi hizalama ve çeviri';

  @override
  String get proFeatureTagCompletionTitle =>
      'Şarkı Meta Verilerini Otomatik Tamamlama';

  @override
  String get proFeatureTagCompletionDesc =>
      'MusicBrainz ile şarkı etiketlerini ve albüm meta verilerini otomatik tamamlama';

  @override
  String get proFeatureEqualizerTitle => 'Çok Bantlı EQ ve Oynatma Hızı (EQ)';

  @override
  String get proFeatureEqualizerDesc =>
      'Profesyonel frekans ayarı, 0.5x–5.0x oynatma hızı, preamp kazancı ve ses stilleri';

  @override
  String get proFeatureCustomThemeColorTitle =>
      'Tam Spektrum Temalar ve Gelişmiş Renkler';

  @override
  String get proFeatureCustomThemeColorDesc =>
      'Serbest renk seçici paletini ve özel premium önceden tanımlı tema renklerini açın';

  @override
  String get proFeatureFftVisualizerTitle => 'Gerçek Zamanlı FFT Ses Spektrumu';

  @override
  String get proFeatureFftVisualizerDesc =>
      '6 spektrum stili (Klasik Çubuklar, Pürüzsüz Dalga, Kayan Başlıklar, Radyal Işık Halkası, Neon Matris, Aynalanmış Dalga) ve tam ekran ortam modu';

  @override
  String get proFeatureWaveformBarTitle =>
      'Dinamik Ses Dalgası İlerleme Çubuğu';

  @override
  String get proFeatureWaveformBarDesc =>
      'Gerçek zamanlı dalga formu çıkarma ve akıcı etkileşimli arama';

  @override
  String get proFeatureLanSharingTitle =>
      'Cihazlar Arası Çalma Listesi ve Söz Senkronizasyonu';

  @override
  String get proFeatureLanSharingDesc =>
      'Yerel ağ üzerinden cihazlar arası çalma listesi, şarkı sözü ve müzik senkronizasyonu';

  @override
  String get proFeatureRemoteControlTitle => 'Çoklu Cihaz Uzaktan Kontrol';

  @override
  String get proFeatureRemoteControlDesc =>
      'Cihazlar arasında kesintisiz bağlantı ve kablosuz oynatma kontrolü';

  @override
  String get proFeatureTranscoderTitle => 'Toplu Ses Dönüştürücü';

  @override
  String get proFeatureTranscoderDesc =>
      'Kayıpsız formatları hızlı dönüştürme ve taşınabilir cihazlar için toplu dışa aktarma';

  @override
  String get proFeatureCloudLibraryTitle => 'Bulut Medya Kitaplığı';

  @override
  String get proFeatureCloudLibraryDesc =>
      'WebDAV, Navidrome, Jellyfin ve SMB üzerinden uzak medya sunucularını yayınlayın ve göz atın';

  @override
  String get proFeatureDynamicMeshBackgroundTitle => 'Dinamik Mesh Arka Planı';

  @override
  String get proFeatureDynamicMeshBackgroundDesc =>
      'Albüm kapağı renklerinden üretilen akıcı gradyan animasyonu ve ayarlanabilir hız';

  @override
  String get proFeatureCustomImageBackgroundTitle =>
      'Özel Çalma Arka Plan Duvar Kağıdı';

  @override
  String get proFeatureCustomImageBackgroundDesc =>
      'Favori yerel resimlerinizi ve fotoğraflarınızı oynatıcı arka planı olarak ayarlayın';

  @override
  String get proFeatureBlendedArtworkBackgroundTitle =>
      'Harmanlanmış Kapak Arka Planı';

  @override
  String get proFeatureBlendedArtworkBackgroundDesc =>
      'Geniş ekranlar için yumuşak odak geçişli ve iki tonlu ortam gradyanına sahip kenarlıksız kapak';

  @override
  String get proFeatureWasapiExclusiveTitle => 'WASAPI Özel Mod ve Bit-Perfect';

  @override
  String get proFeatureWasapiExclusiveDesc =>
      'Saf ses kalitesi ve bit-perfect doğrudan donanım çıkışı için Windows mikserini atlayın';

  @override
  String get proCommunityUnlocked =>
      'Topluluk Sürümü: Tüm Pro özelliklerinin kilidi kalıcı olarak açıldı';

  @override
  String proTrialActive(int days) {
    return 'Ücretsiz deneme süresi etkin ($days gün kaldı)';
  }

  @override
  String get proTrialExpired =>
      'Ücretsiz deneme süresi doldu. Pro\'ya yükseltin';

  @override
  String get proPermanentlyActivated =>
      'Tüm Pro özellikleri kalıcı olarak etkinleştirildi';

  @override
  String proStatusTrialTitle(int days) {
    return 'Lisans Durumu: $days günlük ücretsiz deneme etkin';
  }

  @override
  String get proStatusTrialExpiredTitle =>
      'Lisans Durumu: Deneme süresi doldu (Sınırlı özellikler)';

  @override
  String get proStatusActivatedTitle =>
      'Lisans Durumu: Vynody Pro etkinleştirildi';

  @override
  String proSettingsTrialRemaining(int days) {
    return '$days gün deneme süresi kaldı';
  }

  @override
  String get proSettingsUpgradePrompt =>
      'Yapay zeka sözleri, FFT spektrumu ve Pro özelliklerinin kilidini açın';

  @override
  String get proSettingsLifetimeNotice =>
      'Tüm Pro özellikleri ve gelecek güncellemeler dahil';

  @override
  String proSettingsCardTrialSubtitle(int days) {
    return '$days gün kaldı · Yapay zeka senkronize sözler, cihazlar arası senkronizasyon ve fazlası';
  }

  @override
  String get proSettingsCardExpiredSubtitle =>
      'Yapay zeka senkronize sözler, cihazlar arası senkronizasyon ve gelişmiş özellikler için yükseltin';

  @override
  String get proSettingsCardActivatedSubtitle =>
      'Yapay zeka senkronize sözler, cihazlar arası senkronizasyon ve tüm özelliklerin kilidi açıldı';

  @override
  String get proSettingsUpgrade => 'Yükselt';

  @override
  String get proSettingsView => 'Görüntüle';

  @override
  String get connectingToStore => 'Mağazaya bağlanılıyor...';

  @override
  String get buyFullVersionWindowsTrial =>
      'Microsoft Store\'dan Tam Sürümü Satın Alın';

  @override
  String get buyFullVersionWindows =>
      'Microsoft Store\'dan Tam Sürümü Satın Alın';

  @override
  String unlockProLifetimeWithPrice(String price) {
    return '$price Pro Tam Sürüm Kilidini Aç';
  }

  @override
  String get buyProTrialEarly => 'Ömür Boyu Pro Lisansı Satın Alın';

  @override
  String get upgradeToProNow => 'Şimdi Pro\'ya Yükseltin';

  @override
  String get iUnderstand => 'Anladım';

  @override
  String get restorePurchases => 'Satın Alımları Geri Yükle';

  @override
  String get redeemCode => 'Kodu Kullan';

  @override
  String get restoringPurchases => 'Satın alımlar geri yükleniyor...';

  @override
  String get sharingProDescription =>
      'LAN bağlantısı, Vynody Pro\'ya özel gelişmiş bir özelliktir. Aynı yerel ağda ultra hızlı müzik aktarımı, kütüphane senkronizasyonu ve kablosuz uzaktan kontrolün keyfini çıkarın.';

  @override
  String get sharingHighlightSpeedTitle => 'Ultra Hızlı LAN Aktarımı';

  @override
  String get sharingHighlightSpeedDesc =>
      'Wi-Fi LAN içinde veri tüketimi veya sıkıştırma olmadan doğrudan P2P kayıpsız ses aktarımı.';

  @override
  String get sharingHighlightSyncTitle =>
      'Kütüphane ve Şarkı Sözü Senkronizasyonu';

  @override
  String get sharingHighlightSyncDesc =>
      'Cihazlarınız arasında müzik kütüphanenizi güncel tutmak için tek tıkla aktarım.';

  @override
  String get sharingHighlightRemoteTitle => 'Kablosuz Uzaktan Kontrol';

  @override
  String get sharingHighlightRemoteDesc =>
      'Telefon, tablet ve bilgisayarlar arasında kesintisiz oynatma, parça değiştirme ve ses kontrolü.';

  @override
  String get sharingHighlightSecurityTitle =>
      'Uçtan Uca TLS Güvenlik Şifrelemesi';

  @override
  String get sharingHighlightSecurityDesc =>
      'Gizli ve güvenli aktarım için tam TLS sertifika şifrelemesi ve cihaz güven eşleştirmesi.';

  @override
  String get upgradeToProToUnlock => 'Vynody Pro\'ya Yükseltin';

  @override
  String get proOneTimePurchaseNotice =>
      'Tek seferlik satın alma, bu platformdaki tüm Pro özelliklerini ömür boyu açar';

  @override
  String get proOneTimePurchaseNoticeApple =>
      'Tek seferlik satın alma, tüm Apple platformlarındaki (iPhone / iPad / Mac) Pro özelliklerini ömür boyu açar';

  @override
  String get proUniversalPurchaseNoticeApple =>
      'Tek satın alma, iPhone, iPad ve Mac\'te kullanılabilir';

  @override
  String get iapPurchaseSuccess =>
      'Vynody Pro başarıyla satın alındı! Desteğiniz için teşekkür ederiz!';

  @override
  String get iapRestoreSuccess =>
      'Vynody Pro satın alımları başarıyla geri yüklendi!';

  @override
  String iapPurchaseCancelledOrFailed(String message) {
    return 'Satın alma tamamlanamadı veya iptal edildi: $message';
  }

  @override
  String get tabLanSharing => 'LAN Paylaşımı ve Uzaktan Kontrol';

  @override
  String get tabCloudServers => 'Bulut Medya Sunucuları';

  @override
  String get addRemoteServer => 'Medya Sunucusu Ekle';

  @override
  String get editRemoteServer => 'Medya Sunucusunu Düzenle';

  @override
  String get serverName => 'Sunucu Adı';

  @override
  String get serverNameAlreadyExists =>
      'Sunucu adı zaten var. Lütfen başka bir ad seçin.';

  @override
  String get serverType => 'Sunucu Türü';

  @override
  String get serverUrl => 'Sunucu URL\'si';

  @override
  String get serverUsername => 'Kullanıcı Adı';

  @override
  String get serverPassword => 'Şifre / Token';

  @override
  String get customPath => 'Özel Yol (İsteğe Bağlı)';

  @override
  String get maxBitRate => 'Maksimum Kod Dönüştürme Bit Hızı (kbps)';

  @override
  String get ignoreSsl => 'SSL Sertifika Hatalarını Yoksay';

  @override
  String get connectionSuccess => 'Başarıyla bağlandı';

  @override
  String get connectionFailed => 'Bağlantı başarısız';

  @override
  String get noRemoteServers => 'Eklenmiş medya sunucusu yok';

  @override
  String get noRemoteServersDesc =>
      'Kendi müziklerinizi dinlemek için Navidrome (Subsonic) veya WebDAV sunucusu ekleyin';

  @override
  String get browseServer => 'Göz At';

  @override
  String get manageServer => 'Yönet';

  @override
  String get deleteServerConfirm =>
      'Bu medya sunucusu bağlantısını kaldırmak istediğinizden emin misiniz?';

  @override
  String get remoteSongCannotEditTags =>
      'Uzak şarkıların etiketleri değiştirilemez';

  @override
  String get addToServerPlaylist => 'Sunucu Çalma Listesine Ekle';

  @override
  String get addToLocalPlaylist => 'Yerel Çalma Listesine Ekle';

  @override
  String get serverPlaylists => 'Sunucu Çalma Listeleri';

  @override
  String get localPlaylists => 'Yerel Çalma Listeleri';

  @override
  String get createNewServerPlaylist => 'Sunucu Çalma Listesi Oluştur';

  @override
  String get downloadSong => 'Şarkıyı İndir';

  @override
  String get downloadAlbum => 'Tüm Albümü İndir';

  @override
  String get downloadArtist => 'Sanatçının Tüm Şarkılarını İndir';

  @override
  String downloadStarted(Object title) {
    return 'İndiriliyor: $title';
  }

  @override
  String downloadCompleted(Object title) {
    return 'Yerel kitaplığa kaydedildi: $title';
  }

  @override
  String downloadFailed(Object error) {
    return 'İndirme başarısız: $error';
  }

  @override
  String get alreadyDownloaded => 'Bu şarkı zaten yerel kitaplıkta mevcut';

  @override
  String get starItem => 'Sunucu Favorilerine Ekle';

  @override
  String get unstarItem => 'Sunucu Favorilerinden Çıkar';

  @override
  String get starredSuccess => 'Sunucuda favorilere eklendi';

  @override
  String get unstarredSuccess => 'Sunucuda favorilerden çıkarıldı';

  @override
  String batchDownloadStarted(Object count) {
    return '$count şarkı arka planda indiriliyor...';
  }

  @override
  String batchDownloadCompleted(Object count) {
    return '$count şarkı yerel kitaplığa indirildi';
  }

  @override
  String get viewAlbum => 'Albümü Görüntüle';

  @override
  String get viewArtist => 'Sanatçıyı Görüntüle';

  @override
  String get downloadManager => 'İndirme Yöneticisi';

  @override
  String get downloadingTab => 'İndirilenler';

  @override
  String get completedTab => 'Tamamlananlar';

  @override
  String get pauseAll => 'Tümünü Duraklat';

  @override
  String get resumeAll => 'Tümünü Devam Ettir';

  @override
  String get cancelAll => 'Tümünü İptal Et';

  @override
  String get clearCompleted => 'Geçmişi Temizle';

  @override
  String get noActiveDownloads => 'Devam eden indirme yok';

  @override
  String get noCompletedDownloads => 'Tamamlanmış indirme yok';

  @override
  String get viewDownloadProgress => 'İlerlemeyi Gör';

  @override
  String get addedToDownloadQueue => 'İndirme kuyruğuna eklendi';

  @override
  String batchAddedToDownloadQueue(Object count) {
    return '$count şarkı indirme kuyruğuna eklendi';
  }

  @override
  String get downloadFolder => 'İndirme Konumu';

  @override
  String get downloadAllAudio => 'Klasördeki Tüm Sesleri İndir';

  @override
  String get starredSongs => 'Beğenilen Şarkılar';

  @override
  String get starredSongsDesc => 'Navidrome sunucusundaki yıldızlı şarkılar';

  @override
  String get starredArtists => 'Yıldızlı Sanatçılar';

  @override
  String get starredAlbums => 'Yıldızlı Albümler';

  @override
  String get shuffleAlbumOrder => 'Albüm Sırasını Karıştır';

  @override
  String get threeDView => '3D Görünüm';

  @override
  String receiveFailed(Object fileName) {
    return '«$fileName» alınamadı';
  }

  @override
  String get quickPresets => 'Hızlı Önayarlar';

  @override
  String get presetStandard => '%100 Standart';

  @override
  String get presetModerate => '%125 Orta';

  @override
  String get presetCarRecommended => '%135 Araç İçi Önerilen';

  @override
  String get presetLarge => '%150 Büyük';

  @override
  String get safFallbackScanningNotice =>
      '(Medya izni verilmedi, SAF uyumluluk taraması etkinleştirildi, tarama daha yavaş olabilir)';

  @override
  String get justNow => 'Az önce';

  @override
  String minutesAgo(Object minutes) {
    return '$minutes dk. önce';
  }

  @override
  String todayTime(Object time) {
    return 'Bugün $time';
  }

  @override
  String yesterdayTime(Object time) {
    return 'Dün $time';
  }

  @override
  String get playlists => 'Çalma Listeleri';

  @override
  String get songs => 'Şarkılar';

  @override
  String createdPlaylistSuccess(String name) {
    return 'Çalma listesi oluşturuldu: $name';
  }

  @override
  String get loadingAlbumTracks => 'Albüm parçaları yükleniyor...';

  @override
  String get loadingArtistTracks => 'Sanatçı parçaları yükleniyor...';

  @override
  String get downloadPrepLoadingTracks => 'Parçalar yükleniyor';

  @override
  String get downloadPrepQueueingTracks => 'İndirme kuyruğuna ekleniyor';

  @override
  String trackLoadLoadedKnown(int loaded, int total) {
    return '$total parçadan $loaded tanesi yüklendi';
  }

  @override
  String trackLoadLoadedUnknown(int loaded) {
    return '$loaded parça yüklendi';
  }

  @override
  String trackLoadQueuedKnown(int loaded, int total) {
    return '$total parçadan $loaded tanesi eklendi';
  }

  @override
  String trackLoadQueuedUnknown(int loaded) {
    return '$loaded parça eklendi';
  }

  @override
  String get loadingFolderAudio => 'Klasör sesi yükleniyor...';

  @override
  String get noAudioFilesInFolder => 'Bu klasörde ses dosyası yok';

  @override
  String failedToLoadFolder(String error) {
    return 'Klasör yüklenemedi: $error';
  }

  @override
  String get starFailed => 'Yıldızlama başarısız';

  @override
  String playAlbumFailed(String error) {
    return 'Albüm çalınamadı: $error';
  }

  @override
  String get sortAllAZ => 'Tümü (A-Z)';

  @override
  String get sortRecentlyPlayed => 'Son Çalınanlar';

  @override
  String get sortMostPlayed => 'En Çok Çalınanlar';

  @override
  String get sortStarred => 'Yıldızlı';

  @override
  String get sortRandom => 'Rastgele';

  @override
  String get filterAlbums => 'Albümleri filtrele...';

  @override
  String get filterSongs => 'Şarkıları filtrele...';

  @override
  String get noSongsOnServer => 'Sunucuda şarkı bulunamadı';

  @override
  String get noMatchingSongs => 'Eşleşen şarkı yok';

  @override
  String get searchInGenre => 'Bu türde albüm veya şarkı ara';

  @override
  String get noMatchingInGenre => 'Eşleşen albüm veya şarkı yok';

  @override
  String get searchInArtist =>
      'Bu sanatçının albümlerinde veya şarkılarında ara';

  @override
  String get noMatchingInArtist => 'Eşleşen albüm veya şarkı yok';

  @override
  String get searchInYear => 'Bu yılın albümlerinde veya şarkılarında ara';

  @override
  String get noMatchingInYear => 'Eşleşen albüm veya şarkı yok';

  @override
  String errorLoadingSongs(String error) {
    return 'Şarkılar yüklenirken hata oluştu: $error';
  }

  @override
  String get starredSongsOnly => 'Yıldızlı';

  @override
  String get loadMore => 'Daha fazla yükle';

  @override
  String get filterArtists => 'Sanatçıları filtrele...';

  @override
  String get searchPlaylists => 'Çalma listelerinde ara...';

  @override
  String get searchRemoteHint => 'Şarkı, albüm, sanatçı ara...';

  @override
  String get searchLibraryHint => 'Şarkı, albüm, sanatçı, çalma listesi ara...';

  @override
  String errorLoadingAlbums(String error) {
    return 'Albümler yüklenirken hata oluştu: $error';
  }

  @override
  String get noAlbumsOnServer => 'Sunucuda albüm bulunamadı';

  @override
  String get noMatchingAlbums => 'Eşleşen albüm yok';

  @override
  String get playAlbum => 'Albümü Çal';

  @override
  String get shuffleAlbum => 'Albümü Karışık Çal';

  @override
  String errorLoadingArtists(String error) {
    return 'Sanatçılar yüklenirken hata oluştu: $error';
  }

  @override
  String get noArtistsFound => 'Sanatçı bulunamadı';

  @override
  String get noMatchingArtists => 'Eşleşen sanatçı yok';

  @override
  String get noArtistSelected => 'Sanatçı seçilmedi';

  @override
  String errorLoadingPlaylists(String error) {
    return 'Çalma listeleri yüklenirken hata oluştu: $error';
  }

  @override
  String get noPlaylistsFound => 'Çalma listesi bulunamadı';

  @override
  String get noMatchingPlaylists => 'Eşleşen çalma listesi yok';

  @override
  String get noPlaylistSelected => 'Çalma listesi seçilmedi';

  @override
  String get typeToSearch => 'Aramak için bir şeyler yazın';

  @override
  String get albumNotFound => 'Albüm detayları bulunamadı';

  @override
  String playingTracksCount(int count) {
    return '$count parça çalınıyor';
  }

  @override
  String get artistNotFound => 'Sunucuda sanatçı detayları bulunamadı';

  @override
  String get noTracksForArtist => 'Bu sanatçı için parça bulunamadı';

  @override
  String get noAlbumsForArtist => 'Bu sanatçı için albüm bulunamadı';

  @override
  String get playlistNotFound => 'Sunucuda çalma listesi detayları bulunamadı';

  @override
  String removedFromPlaylistSuccess(String title) {
    return '\"$title\" çalma listesinden kaldırıldı';
  }

  @override
  String get removeTrackFailed => 'Parça kaldırılamadı';

  @override
  String get playlistDeleted => 'Çalma listesi silindi';

  @override
  String get deletePlaylistFailed => 'Çalma listesi silinemedi';

  @override
  String byAuthor(String author) {
    return 'oluşturan: $author';
  }

  @override
  String get downloadAllTracks => 'Tümünü İndir';

  @override
  String get downloadFailedGeneric => 'İndirme başarısız';

  @override
  String downloadPaused(String progress) {
    return 'Duraklatıldı (%$progress)';
  }

  @override
  String get waitingInQueue => 'Kuyrukta bekleniyor...';

  @override
  String get downloadCancelled => 'İptal edildi';

  @override
  String get remoteServerDownloadsDisabled =>
      'Bu sunucuda indirmeler devre dışı';

  @override
  String get remoteDownloadNotAudioResponse =>
      'Sunucu ses yerine bir hata sayfası döndürdü. Ters proxy ayarlarını kontrol edin';

  @override
  String get remoteDownloadUnauthorized =>
      'Sunucu indirmeyi reddetti: kimlik doğrulama başarısız veya indirme izni yok';

  @override
  String get remoteDownloadTrackMissing =>
      'Bu parça artık sunucuda yok. Silinmiş veya erişilemiyor olabilir';

  @override
  String fileNotFoundAtPath(String path) {
    return '$path konumunda dosya bulunamadı';
  }

  @override
  String addedTracksToPlaylistSuccess(int count, String name) {
    return '\"$name\" listesine $count parça eklendi';
  }

  @override
  String get addToPlaylistFailed => 'Çalma listesine eklenemedi';

  @override
  String errorAddingToPlaylist(String error) {
    return 'Çalma listesine eklenirken hata: $error';
  }

  @override
  String createdPlaylistWithTracksSuccess(String name, int count) {
    return '\"$name\" çalma listesi $count parça ile oluşturuldu';
  }

  @override
  String get createServerPlaylistFailed =>
      'Sunucu çalma listesi oluşturulamadı';

  @override
  String errorCreatingPlaylist(String error) {
    return 'Çalma listesi oluşturulurken hata: $error';
  }

  @override
  String get noServerPlaylistsFound => 'Sunucu çalma listesi bulunamadı';

  @override
  String get download => 'İndir';

  @override
  String get resume => 'Devam Et';

  @override
  String get remove => 'Kaldır';

  @override
  String get refresh => 'Yenile';

  @override
  String get copyFilePath => 'Dosya Yolunu Kopyala';

  @override
  String get openFolder => 'Klasörü Aç';

  @override
  String get copyFolderName => 'Klasör Adını Kopyala';

  @override
  String get copyFolderPath => 'Klasör Yolunu Kopyala';

  @override
  String errorWithMessage(String error) {
    return 'Hata: $error';
  }

  @override
  String get importPlaylist => 'Çalma Listesini İçe Aktar';

  @override
  String get exportPlaylist => 'Çalma Listesini Dışa Aktar';

  @override
  String get exportPlaylistAsM3u => 'M3U Olarak Dışa Aktar';

  @override
  String importPlaylistSuccess(String name, int count) {
    return '\"$name\" çalma listesi başarıyla içe aktarıldı ($count şarkı)';
  }

  @override
  String get exportPlaylistSuccess => 'Çalma listesi başarıyla dışa aktarıldı';

  @override
  String importPlaylistFailed(String error) {
    return 'Çalma listesi içe aktarılamadı: $error';
  }

  @override
  String exportPlaylistFailed(String error) {
    return 'Çalma listesi dışa aktarılamadı: $error';
  }

  @override
  String get noSongsInPlaylist => 'Çalma listesinde şarkı yok';

  @override
  String get sendPlaylistsToDeviceAction => 'Çalma Listelerini Cihaza Gönder';

  @override
  String get selectPlaylistsToSend => 'Gönderilecek Çalma Listelerini Seç';

  @override
  String sendPlaylistsSuccess(int count) {
    return '$count çalma listesi başarıyla gönderildi';
  }

  @override
  String receivePlaylistsSuccess(int count) {
    return '$count çalma listesi başarıyla alındı';
  }

  @override
  String sendPlaylistsFailed(String error) {
    return 'Çalma listeleri gönderilemedi: $error';
  }

  @override
  String syncingPlaylistsToDevice(String device) {
    return 'Çalma listeleri \"$device\" cihazına gönderiliyor...';
  }

  @override
  String get incomingPlaylistImportTitle => 'Çalma Listesi Paylaşım İsteği';

  @override
  String incomingPlaylistImportFrom(
    String senderName,
    int count,
    int songsCount,
  ) {
    return '\"$senderName\" cihazı size $count çalma listesi ($songsCount şarkı) göndermek istiyor.';
  }

  @override
  String get noPlaylistsAvailable => 'Kullanılabilir çalma listesi yok';

  @override
  String get playlistRequestRejected =>
      'Çalma listesi isteği karşı tarafça reddedildi';

  @override
  String get windowsAudioOutputTitle => 'Ses Çıkış Modu (Windows)';

  @override
  String get windowsAudioOutputDescription =>
      'Paylaşımlı mod veya WASAPI Özel modunu seçin (Özel mod, Bit-Perfect yüksek kaliteli çıkış için Windows Ses Motorunu atlar).';

  @override
  String get audioOutputModeShared => 'Standart Paylaşımlı Mod';

  @override
  String get audioOutputModeExclusive => 'WASAPI Özel Modu (Bit-Perfect)';

  @override
  String get audioOutputDeviceTitle => 'Ses Çıkış Cihazı';

  @override
  String get audioOutputDeviceDefault => 'Sistem Varsayılan Ses Cihazı';

  @override
  String get wasapiBitPerfectTitle =>
      'Örnekleme Hızını Otomatik Eşle (Bit-Perfect)';

  @override
  String get wasapiBitPerfectDescription =>
      'Yeniden örnekleme yapmadan parçalarla eşleşecek şekilde DAC donanım örnekleme hızını otomatik olarak yapılandırır.';

  @override
  String get wasapiReleaseOnPauseTitle =>
      'Duraklatıldığında Cihazı Serbest Bırak';

  @override
  String get wasapiReleaseOnPauseDescription =>
      'Diğer uygulamaların ses çalabilmesi için duraklatıldığında ses çıkış noktasını geçici olarak serbest bırakır.';

  @override
  String get activeHardwareFormatTitle => 'Aktif Donanım Formatı';

  @override
  String get activeHardwareFormatDescription =>
      'DAC aktif örnekleme hızı ve bit derinliği';

  @override
  String get activeHardwareBitPerfectBadge => 'Bit-Perfect Doğrudan';

  @override
  String get exclusiveModeTitle => 'Özel Mod';

  @override
  String get exclusiveModeTooltip =>
      'WASAPI Özel Modu etkin (ses cihazı özel olarak tutuluyor)';

  @override
  String get toggleWasapiExclusive => 'WASAPI Özel Modunu Aç/Kapat';

  @override
  String get toggleWasapiExclusiveDescription =>
      'WASAPI Özel ve Paylaşımlı ses çıkışı arasında hızlıca geçiş yapın (Windows)';

  @override
  String get wasapiExclusiveShortcutTitle => 'Hızlı Geçiş Kısayolu';

  @override
  String get wasapiExclusiveShortcutDescription =>
      'Özel ve Paylaşımlı mod arasında hızlıca geçiş yapmak için kısayol kullanın';

  @override
  String get wasapiExclusiveEnabledNotice => 'WASAPI Özel Modu etkinleştirildi';

  @override
  String get audioSharedModeEnabledNotice => 'Paylaşımlı Ses Moduna geçildi';

  @override
  String get editShortcutTitle => 'Kısayolu Düzenle';

  @override
  String get nonRecommendedModelWarningTitle => 'Önerilmeyen Model Bildirimi';

  @override
  String nonRecommendedModelWarningMessage(
    String currentModel,
    String recommendedModel,
  ) {
    return 'Geçerli şarkı sözü oluşturma modeli \"$currentModel\", ancak \"$recommendedModel\" önerilir. Önerilmeyen modeller hatalı sözlere veya zaman damgası kaymalarına neden olabilir. Önerilen modele geçmek ister misiniz?';
  }

  @override
  String get switchAndGenerate => 'Önerilene Geç';

  @override
  String get continueGeneration => 'Devam Et';

  @override
  String get abortGeneration => 'İptal Et';

  @override
  String get doNotShowAgain => 'Bir daha gösterme';

  @override
  String get proxySettingsTitle => 'Ağ Vekil Sunucusu (Proxy)';

  @override
  String get proxySettingsDescription =>
      'Ağ istekleri, kapak resimleri ve ses akışı için kullanılacak proxy sunucusunu yapılandırın';

  @override
  String get proxyMode => 'Proxy Modu';

  @override
  String get proxyModeSystem => 'Sistemi Takip Et';

  @override
  String get proxyModeSystemDesc =>
      'İşletim sistemi ağ proxy ayarlarını otomatik olarak algıla';

  @override
  String get proxyModeDirect => 'Doğrudan Bağlantı (Proxy Yok)';

  @override
  String get proxyModeDirectDesc =>
      'Herhangi bir proxy kullanmadan doğrudan ağa bağlan';

  @override
  String get proxyModeCustom => 'Özel Proxy';

  @override
  String get proxyModeCustomDesc =>
      'HTTP proxy sunucu adresini ve bağlantı noktasını manuel olarak belirtin';

  @override
  String get proxyHost => 'Proxy Sunucu Adresi';

  @override
  String get proxyHostHint => 'örn. 127.0.0.1 veya proxy.example.com';

  @override
  String get proxyPort => 'Proxy Bağlantı Noktası (Port)';

  @override
  String get proxyPortHint => 'örn. 7890';

  @override
  String get proxyBypass => 'Proxy\'yi Atla (Beyaz Liste)';

  @override
  String get proxyBypassHint =>
      'Virgül veya noktalı virgülle ayırın, örn. localhost, 127.0.0.1, <local>';

  @override
  String get proxyTestConnection => 'Bağlantıyı Test Et';

  @override
  String get proxyTestSuccess => 'Proxy bağlantı testi başarılı';

  @override
  String get proxyTestFailed => 'Proxy bağlantı testi başarısız';

  @override
  String get proxyHostPortInvalid =>
      'Lütfen geçerli bir proxy adresi ve bağlantı noktası girin';

  @override
  String get sortPlaylists => 'Çalma Listelerini Sırala';

  @override
  String get sortServerOrder => 'Sunucu sırası';

  @override
  String get sortRecentlyUpdated => 'Son Güncellenenler';

  @override
  String get sortRecentlyCreated => 'Son Oluşturulanlar';

  @override
  String get sortCustom => 'Özel Sıralama';

  @override
  String get addToMediaLibrary => 'Medya Kitaplığına Ekle';

  @override
  String get removeFromMediaLibrary => 'Medya Kitaplığından Kaldır';

  @override
  String get addedToMediaLibrary =>
      'Medya kitaplığına eklendi, arka planda taranıyor...';

  @override
  String get removedFromMediaLibrary => 'Medya kitaplığından kaldırıldı';

  @override
  String get indexingRemoteFolders => 'Uzak klasörler dizine ekleniyor...';

  @override
  String get remoteMediaFolders => 'Uzak Ağ Klasörleri';

  @override
  String get remoteFolderAlreadyIndexed =>
      'Klasör zaten medya kitaplığında dizine eklenmiş';

  @override
  String get remoteLibraryDisconnectConfirm =>
      'Bu kitaplıktan bağlantı kesilsin mi? Yeniden açmak için tekrar bağlanmanız gerekir. Çalma etkilenmez.';

  @override
  String get remoteLibrary => 'Uzak Kitaplık';

  @override
  String get remoteLibraryOverview => 'Genel bakış';

  @override
  String get remoteLibraryBadge => 'Bulut';

  @override
  String get remoteLibraryTooltip => 'Uzak medya kitaplığından';

  @override
  String get remoteSourceTitle => 'Uzak Medya Kaynağı';

  @override
  String get remoteServer => 'Sunucu';

  @override
  String get remoteChannel => 'Kanal Türü';

  @override
  String get remoteFolder => 'Uzak Klasör';

  @override
  String get remoteFilePath => 'Uzak Yol';

  @override
  String get copyPath => 'Yolu Kopyala';

  @override
  String get pathCopied => 'Yol panoya kopyalandı';

  @override
  String get viewInRemoteFolder => 'Uzak Klasörde Görüntüle';

  @override
  String get remoteServerNotFound => 'İlişkili uzak sunucu bulunamadı';

  @override
  String get visualizerCapDropSpeed => 'Kapak Düşme Hızı';

  @override
  String get desktopLyrics => 'Masaüstü Sözleri';

  @override
  String get enableDesktopLyrics => 'Masaüstü Sözlerini Etkinleştir';

  @override
  String get enableDesktopLyricsDescription =>
      'Masaüstünde her zaman üstte duran yarı saydam kayan sözler göster';

  @override
  String get desktopLyricsWaylandPinHint =>
      'Wayland kısıtlamaları nedeniyle uygulama pencereyi otomatik olarak her zaman üstte tutamaz. Pencere menüsünü açmak için Alt+Space tuşlarına basın veya sağ tık menüsü ya da sistem ayarlarından \"Her Zaman Üstte\" seçeneğini etkinleştirin.';

  @override
  String get lockDesktopLyrics => 'Söz Konumunu Kilitle';

  @override
  String get lockDesktopLyricsDescription =>
      'Pencere konumunu sabitleyin ve sürüklemeyi kapatın; kontroller için üzerine gelin';

  @override
  String get desktopLyricsShowTranslation =>
      'Çeviriyi / Çift Satırlı Sözleri Göster';

  @override
  String get desktopLyricsShowTranslationDescription =>
      'Geçerli şarkının çevirisi varsa masaüstü sözlerinde iki satırı aynı anda göster';

  @override
  String get desktopLyricsShowBackground => 'Kalıcı Koyu Arka Plan';

  @override
  String get desktopLyricsShowBackgroundDescription =>
      'Açık renkli duvar kağıtlarında okunabilirliği artırmak için masaüstü sözlerinin altında yarı saydam bir kapsül arka plan göster';

  @override
  String desktopLyricsFontSize(int size) {
    return 'Söz Yazı Tipi Boyutu ($size px)';
  }

  @override
  String get noTranslationAiPrompt =>
      'Geçerli şarkının çevirisi yok. Yapay zeka ile çeviri oluşturulsun mu?';

  @override
  String get noKaraokeAiPrompt =>
      'Geçerli şarkının kelime kelime sözleri yok. Yapay zeka ile kelime kelime/karaoke sözlere dönüştürülsün mü?';

  @override
  String get wordByWordLyricsEnabled => 'Kelime kelime sözler etkinleştirildi';

  @override
  String get wordByWordLyricsDisabled =>
      'Kelime kelime sözler devre dışı bırakıldı';

  @override
  String get ignoreSslDescription =>
      'Kendinden imzalı veya dahili SSL sertifikaları için';

  @override
  String get copyCoverFailed => 'Kapak kopyalanamadı';

  @override
  String get folderIsEmpty => 'Klasör boş';

  @override
  String get openDesktopLyrics => 'Masaüstü Sözlerini Aç';

  @override
  String get closeDesktopLyrics => 'Masaüstü Sözlerini Kapat';

  @override
  String get unlockDesktopLyrics =>
      'Masaüstü Sözlerinin Kilidini Aç (Sürüklemeyi Etkinleştir)';

  @override
  String get lockDesktopLyricsTray =>
      'Masaüstü Sözlerini Kilitle (Sabit Konum)';

  @override
  String get msStoreLaunchFailed =>
      'Microsoft Store başlatılamadı. Lütfen mağazada arayıp satın alın.';

  @override
  String get storeConnectFailed =>
      'Ürün bilgileri için uygulama mağazasına bağlanılamıyor. Lütfen ağı kontrol edip tekrar deneyin.';

  @override
  String get msStoreSyncSuccess =>
      'Microsoft Store satın alma ve lisans durumu senkronize edildi';

  @override
  String get allProFeaturesUnlocked =>
      'Geçerli sürüm için kod kullanmaya gerek yok. Tüm Pro özelliklerinin kilidi tamamen açıldı.';

  @override
  String get cannotConnectToMediaServer =>
      'Medya kitaplığı sunucusuna bağlanılamıyor. Lütfen servisin çalıştığını kontrol edin.';

  @override
  String get playQueue => 'Çalma Sırası';

  @override
  String get clearPlaybackQueue => 'Çalma Sırasını Temizle';

  @override
  String get confirmClearPlaybackQueue =>
      'Kuyruktaki tüm bekleyen şarkıları temizlemek istediğinizden emin misiniz?';

  @override
  String get exitMultiSelect => 'Çoklu Seçimden Çık';

  @override
  String selectedItemsCount(Object count) {
    return '$count seçildi';
  }

  @override
  String removeFromQueueWithCount(Object count) {
    return 'Sıradan kaldır ($count şarkı)';
  }

  @override
  String get cancelSelection => 'Seçimi Kaldır';

  @override
  String get multiSelect => 'Çoklu Seçim';

  @override
  String get create => 'Oluştur';

  @override
  String get moreOptions => 'Daha Fazla Seçenek';

  @override
  String get detachToStandaloneWindow => 'Bağımsız Pencereye Ayır';

  @override
  String get closeDrawer => 'Çekmeceyi Kapat';

  @override
  String get queueEmptyDragHint =>
      'Kitaplıktan, klasörlerden veya çalma listelerinden şarkıları buraya sürükleyin';

  @override
  String get appendToQueueEnd => 'Kuyruğun Sonuna Ekle';

  @override
  String addedSongsToQueueEnd(Object count) {
    return '$count şarkı sıranın sonuna eklendi';
  }

  @override
  String playlistSongsCleared(Object name) {
    return '\"$name\" temizlendi';
  }

  @override
  String playlistDeletedWithName(Object name) {
    return '\"$name\" çalma listesi silindi';
  }

  @override
  String get clearSongs => 'Şarkıları Temizle';

  @override
  String get playlistEmptyDragHint =>
      'Kitaplıktan şarkıları sürükleyin\nveya yerel ses dosyalarını doğrudan buraya bırakın';

  @override
  String get standaloneQueueWindowTitle => 'Çalma Sırası ve Listeler - Vynody';

  @override
  String get standaloneQueueManagerTitle => 'Çalma Sırası - Vynody';

  @override
  String get dockBackToMainWindow => 'Ana Pencereye Sabitle';

  @override
  String get unpin => 'Sabitlemeyi Kaldır';

  @override
  String get playNow => 'Şimdi Çal';

  @override
  String get standalonePlaylistDragHint =>
      'Eklemek için yerel ses dosyalarını doğrudan buraya sürükleyin';

  @override
  String get standaloneQueueDragHint =>
      'Şarkıları kitaplıktan, klasörlerden veya dışarıdan buraya sürükleyin';

  @override
  String get closeStandaloneQueue => 'Bağımsız Çalma Sırasını Kapat';

  @override
  String get collapsePlayQueue => 'Çalma Sırasını Daralt';

  @override
  String get expandPlayQueue => 'Çalma Sırasını Genişlet';

  @override
  String get enableLyricsTranslation => 'Şarkı Sözü Çevirisini Aç';

  @override
  String get disableLyricsTranslation => 'Şarkı Sözü Çevirisini Kapat';

  @override
  String get generateLyricsTranslation => 'Şarkı Sözü Çevirisi Oluştur';

  @override
  String get enableWordByWordLyrics => 'Kelime Kelime Sözleri Aç';

  @override
  String get disableWordByWordLyrics => 'Kelime Kelime Sözleri Kapat';

  @override
  String get generateWordByWordLyrics => 'Kelime Kelime Sözler Oluştur';

  @override
  String get lyricsTranslationEnabled => 'Şarkı sözü çevirisi açıldı';

  @override
  String get lyricsTranslationDisabled => 'Şarkı sözü çevirisi kapatıldı';

  @override
  String get enableDescending => 'Azalan sıralamayı etkinleştir';

  @override
  String get currentlyDescending => 'Şu anda azalan şekilde sıralı';

  @override
  String get currentlyAscending => 'Şu anda artan şekilde sıralı';

  @override
  String get librarySourceFilterTitle => 'Kitaplık Kaynağı Filtresi';

  @override
  String get librarySourceAll => 'Tüm Müzikler';

  @override
  String get librarySourceAllDescription =>
      'Yerel ve tüm dizine eklenmiş uzak müzikleri içerir';

  @override
  String get librarySourceLocalOnly => 'Yalnızca Yerel Cihaz';

  @override
  String get librarySourceLocalOnlyDescription =>
      'Yalnızca bu cihazda depolanan müzikleri gösterir';

  @override
  String get librarySourceIndexedRemote => 'Dizine Eklenmiş Uzak Sunucular';

  @override
  String get visualizerStyle => 'Spektrum Stili';

  @override
  String get visualizerStyleBars => 'Klasik Çubuklar';

  @override
  String get visualizerStyleSmoothWave => 'Pürüzsüz Dalga';

  @override
  String get visualizerStyleFloatingBars => 'Yüzen Başlıklar';

  @override
  String get visualizerStyleRadial => 'Dairesel Halka';

  @override
  String get visualizerStyleMatrix => 'Neon Matris';

  @override
  String get visualizerStyleMirroredWave => 'Aynalı Dalga';

  @override
  String get replaceButton => 'Düğmeyi Değiştir';

  @override
  String selectedArtistsWithTotalSongs(Object artistCount, Object songCount) {
    return '$artistCount sanatçı seçildi ($songCount şarkı)';
  }

  @override
  String get jellyfinAlbum => 'Jellyfin Albümü';

  @override
  String get navidromeAlbum => 'Navidrome Albümü';

  @override
  String get jellyfinArtist => 'Jellyfin Sanatçısı';

  @override
  String get navidromeArtist => 'Navidrome Sanatçısı';

  @override
  String get jellyfinPlaylist => 'Jellyfin Çalma Listesi';

  @override
  String get navidromePlaylist => 'Navidrome Çalma Listesi';

  @override
  String get unknownPlaylist => 'Bilinmeyen Çalma Listesi';

  @override
  String get loadingServerPlaylists => 'Sunucu çalma listeleri yükleniyor...';

  @override
  String get jellyfinMediaDeletionPermissionHint =>
      ' (Lütfen Jellyfin kullanıcısının \"Medya silmeye izin ver\" yetkisi olup olmadığını kontrol edin)';

  @override
  String get trialResetDialogTitle => 'Deneme Süresi Sıfırlandı';

  @override
  String trialResetDialogSubtitle(Object days) {
    return '$days günlük Pro deneme süresi geri yüklendi';
  }

  @override
  String trialResetDialogMessage(Object days) {
    return 'Önceki sürümlerdeki sorunlar nedeniyle $days günlük Pro deneme süreniz sıfırlandı. Tüm premium özellikler yeniden kullanılabilir. Anlayışınız ve desteğiniz için teşekkür ederiz!';
  }

  @override
  String get trialResetDialogButton => 'Başla';

  @override
  String get eqClippingWarning =>
      'Ses çok yüksek. Bozulmayı önlemek için ön kazancı düşürün.';

  @override
  String get eqAutoPreamp => 'Otomatik Ön Kazanç';

  @override
  String get eqAutoPreampTooltip =>
      'Bozulmayı önlemek için ön kazancı otomatik olarak azaltın';

  @override
  String get lyricsTimelineTitle => 'Şarkı Sözü Zaman Tüneli';

  @override
  String lyricsTimelineSubtitle(int count) {
    return 'İstediğiniz zaman karşılaştırmak ve geri yüklemek için en fazla son $count değişiklik anlık görüntüsünü tutar';
  }

  @override
  String get lyricsTimelineMaxHistoryLabel => 'Şarkı Sözü Geçmiş Sınırı';

  @override
  String get lyricsTimelineMaxHistoryDescription =>
      'Şarkı başına tutulan maksimum geçmiş sürüm sayısı (en fazla 50)';

  @override
  String lyricsTimelineMaxHistoryCountOption(int count) {
    return '$count kayıt';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionDefault(int count) {
    return '$count kayıt (Varsayılan)';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionMax(int count) {
    return '$count kayıt (Maksimum)';
  }

  @override
  String get restoreThisVersion => 'Bu sürümü geri yükle';

  @override
  String get noTimelineHistory => 'Değişiklik geçmişi yok';

  @override
  String get noTimelineHistoryHint =>
      'Şarkı sözlerini düzenlediğinizde, zamanlamayı ayarladığınızda veya içe aktardığınızda anlık görüntüler buraya otomatik olarak kaydedilir';

  @override
  String get currentVersion => 'Geçerli sürüm';

  @override
  String get timelineActionManualEdit => 'Manuel Düzenleme';

  @override
  String get timelineActionTimelineAdjust => 'Zamanlama Ayarlandı';

  @override
  String get timelineActionOnlineMatch => 'Çevrimiçi Eşleşme';

  @override
  String get timelineActionImportFile => 'Dosyadan İçe Aktarma';

  @override
  String get timelineActionAiGenerate => 'Yapay Zekâ Üretimi';

  @override
  String get timelineActionInitial => 'İlk Sürüm';

  @override
  String get timelineActionRestore => 'Geri Alma';

  @override
  String get lyricsRestoredSuccess => 'Şarkı sözleri başarıyla geri yüklendi';

  @override
  String get genres => 'Türler';

  @override
  String get viewGenreDetails => 'Tür Ayrıntılarını Görüntüle';

  @override
  String get copyGenreName => 'Tür Adını Kopyala';

  @override
  String selectedGenresWithTotalSongs(Object genreCount, Object songCount) {
    return '$genreCount tür seçildi ($songCount şarkı)';
  }

  @override
  String get viewYearDetails => 'Yıl Ayrıntılarını Görüntüle';

  @override
  String get copyYearName => 'Yılı Kopyala';

  @override
  String get years => 'Yıllar';

  @override
  String get unknownYear => 'Bilinmeyen Yıl';

  @override
  String selectedYearsWithTotalSongs(Object yearCount, Object songCount) {
    return '$yearCount yıl seçildi ($songCount şarkı)';
  }

  @override
  String get ratedSongs => 'Puanlananlar';

  @override
  String get thisWeekTop => 'Bu Hafta En Çok Dinlenenler';

  @override
  String get thisWeekTopSubtitle => 'Son 7 günde en çok çalınan şarkılar';

  @override
  String get thisWeekTopAlbumsSubtitle => 'Son 7 günde en çok çalınan albümler';

  @override
  String get timeMachine => 'Zaman Tüneli';

  @override
  String get timeMachineSubtitle => 'Geçmiş favorilerinizi yeniden keşfedin';

  @override
  String get timeMachineSongsSubtitle =>
      'Geçmiş favori şarkılarınızı yeniden keşfedin';

  @override
  String get emptyTimeMachineSongs =>
      'Henüz yeniden keşfedilecek eski favori şarkı yok';

  @override
  String get topRated => 'En Yüksek Puanlılar';

  @override
  String get topRatedSubtitle => '4-5 yıldızlı koleksiyonunuz';

  @override
  String get emptyTimeMachine => 'Henüz yeniden keşfedilecek eski favori yok';

  @override
  String get emptyTopRated => 'Henüz 4-5 yıldızlı şarkı yok';

  @override
  String get emptyThisWeekTop => 'Bu hafta çalma geçmişi yok';

  @override
  String get quickEntries => 'Hızlı Erişim';

  @override
  String get viewAll => 'Tümünü Gör';

  @override
  String get ratedSongsSubtitle => 'Kitaplığınızdaki tüm puanlanmış şarkılar';

  @override
  String get emptyRatedSongs => 'Henüz puanlanmış şarkı yok';

  @override
  String get sortRating => 'Değerlendirme';

  @override
  String get sortSongTitle => 'Şarkı Başlığı';

  @override
  String get sortArtist => 'Sanatçı';

  @override
  String get sortByName => 'Ad';

  @override
  String get sortAlbumCount => 'Albüm sayısı';

  @override
  String get allStars => 'Tüm Yıldızlar';

  @override
  String get homeTab => 'Kitaplık';

  @override
  String get allPlaylists => 'Tüm Çalma Listeleri';

  @override
  String get viewPlaylistDetails => 'Çalma Listesi Ayrıntılarını Görüntüle';

  @override
  String get lastFmSectionTitle => 'Last.fm';

  @override
  String get lastFmSectionDescription =>
      'Dinlediklerini Last.fm hesabına kaydet.';

  @override
  String get lastFmScrobblingEnabledTitle => 'Scrobble\'ı etkinleştir';

  @override
  String get lastFmScrobblingEnabledDescription =>
      'Parçalar dinleme eşiğini geçtiğinde Last.fm\'e kaydedilir.';

  @override
  String get lastFmScrobbleRemoteTitle => 'Uzak kütüphaneleri dahil et';

  @override
  String get lastFmScrobbleRemoteDescription =>
      'Subsonic, Jellyfin, WebDAV ve SMB parçalarını da kaydeder. Sunucunuz zaten Last.fm\'e scrobble ediyorsa bu seçenek yinelenen kayıtlar oluşturur.';

  @override
  String get lastFmAccountTitle => 'Hesap';

  @override
  String get lastFmNotConnected => 'Bağlı değil';

  @override
  String lastFmConnectedAs(Object username) {
    return '$username olarak bağlı';
  }

  @override
  String get lastFmConnect => 'Last.fm\'e bağlan';

  @override
  String get lastFmCompleteAuthorization => 'Yetkilendirmeyi tamamladım';

  @override
  String get lastFmDisconnect => 'Bağlantıyı kes';

  @override
  String get lastFmAuthorizationPending =>
      'Yetkilendirme sayfası tarayıcınızda açıldı.';

  @override
  String get lastFmAuthorizationHint =>
      'Tarayıcıda Last.fm\'e giriş yapıp Vynody\'ye izin verin, ardından buraya dönüp \"Yetkilendirmeyi tamamladım\" düğmesine dokunun.';

  @override
  String get lastFmAuthorizationSuccess => 'Last.fm\'e bağlandı.';

  @override
  String lastFmAuthorizationFailed(Object message) {
    return 'Bağlantı başarısız: $message';
  }

  @override
  String get lastFmOpenAuthorizationPage =>
      'Yetkilendirme sayfasını yeniden aç';

  @override
  String lastFmLastScrobble(Object time) {
    return 'Son başarılı gönderim: $time';
  }

  @override
  String get lastFmNeverScrobbled => 'Henüz gönderilmiş kayıt yok';

  @override
  String lastFmPendingCount(Object count) {
    return '$count kayıt gönderilmeyi bekliyor';
  }

  @override
  String get lastFmCredentialsMissing =>
      'Bu derleme Last.fm kimlik bilgilerini içermiyor, scrobble kullanılamıyor.';

  @override
  String lanSyncLyricsReceived(int added, int updated, int skipped) {
    return 'Şarkı sözleri eşitlendi: $added eklendi, $updated güncellendi, $skipped atlandı';
  }

  @override
  String lanSyncLyricsSent(int count) {
    return 'Şarkı sözleri gönderildi: $count parça';
  }

  @override
  String lanSyncLyricsSyncResult(
    int matched,
    int added,
    int updated,
    int skipped,
  ) {
    return 'Eşitleme tamamlandı: $matched eşleşti, $added eklendi, $updated güncellendi, $skipped atlandı';
  }

  @override
  String lanSyncPlaylistsReceived(int playlists, int songs) {
    return '$playlists çalma listesi, $songs parça alındı';
  }

  @override
  String lanSyncPlaylistsReceivedPartial(
    int playlists,
    int songs,
    int missing,
  ) {
    return '$playlists çalma listesi, $songs parça alındı, $missing parça eşleşmedi';
  }

  @override
  String lanSyncPlaylistsSent(int playlists, int songs) {
    return '$playlists çalma listesi, $songs parça gönderildi';
  }

  @override
  String lanSyncErrorStatus(int status) {
    return 'Karşı cihaz bir hata döndürdü (HTTP $status)';
  }

  @override
  String get lanSyncErrorTimeout =>
      'Bağlantı zaman aşımına uğradı. İki cihazın da aynı ağda olduğundan emin olun.';

  @override
  String get lanSyncErrorNetwork => 'Cihaza bağlanılamadı';

  @override
  String lanSyncPlaylistsAmbiguous(int count) {
    return '$count parça için birden fazla aday vardı; en olası olan kullanıldı';
  }

  @override
  String get lanSyncErrorBusy => 'Bu cihazla eşitleme hâlâ sürüyor';

  @override
  String get lanSyncErrorSessionExpired =>
      'Aktarım oturumunun süresi doldu. Lütfen tekrar deneyin.';

  @override
  String get lanSyncProgressPreparing => 'Eşitlenecek içerik hazırlanıyor…';

  @override
  String get lanSyncProgressTransferring => 'Aktarılıyor';

  @override
  String get lanSyncProgressImporting => 'İçe aktarılıyor';

  @override
  String get lanSyncProgressIngesting => 'Kitaplığa ekleniyor…';

  @override
  String lanSyncProgressCount(int processed, int total) {
    return '$processed/$total';
  }

  @override
  String get lanSyncCancel => 'İptal';

  @override
  String get lanSyncCancelling => 'İptal ediliyor…';

  @override
  String get lanSyncCancelled => 'Eşitleme iptal edildi';

  @override
  String lanSyncSendingTo(String device) {
    return '$device cihazına gönderiliyor';
  }

  @override
  String lanSyncReceivingFrom(String device) {
    return '$device cihazından alınıyor';
  }

  @override
  String get lanSyncResultTitle => 'Eşitleme tamamlandı';

  @override
  String get lanSyncResultPlaylists => 'Çalma listeleri';

  @override
  String get lanSyncResultAdded => 'Eklendi';

  @override
  String get lanSyncResultUpdated => 'Güncellendi';

  @override
  String get lanSyncResultSkipped => 'Atlandı';

  @override
  String get lanSyncResultMissing => 'Eşleşmedi';

  @override
  String get lanSyncResultAmbiguous => 'Birden fazla aday';

  @override
  String lanSyncResultMoreSamples(int count) {
    return '$count tane daha…';
  }

  @override
  String get lanSyncViewDetails => 'Ayrıntıları gör';

  @override
  String get lanSyncLastSync => 'Son eşitleme';

  @override
  String get lanSyncLastSyncNever => 'Bu cihaz henüz eşitlenmedi';

  @override
  String get animationsAndEffectsGroup => 'Animasyonlar ve efektler';

  @override
  String get playingIndicatorAnimation => 'Oynatma göstergesi animasyonu';

  @override
  String get playingIndicatorAnimationDescription =>
      'Kapalıyken geçerli şarkı, animasyonlu ekolayzer yerine duraklat/oynat simgesini sabit olarak gösterir.';

  @override
  String get miniPlayerSpectrum => 'Mini oynatıcı spektrumu';

  @override
  String get miniPlayerSpectrumDescription =>
      'Kapalıyken yüzen dock mini oynatıcısının arkasındaki FFT spektrumu gizlenir.';

  @override
  String get blurEffect => 'Buzlu cam ve bulanıklık efektleri';

  @override
  String get blurEffectDescription =>
      'Dock, iletişim kutuları ve kayan panellerde bulanıklık efekti kullanır. Kapatılması GPU yükünü azaltır ve akıcılığı artırır.';

  @override
  String get lyricsBlurEffect => 'Şarkı sözü bulanıklık efekti';

  @override
  String get lyricsBlurEffectDescription =>
      'Şarkı sözü modundaki odaklanmamış satırlara Gauss bulanıklığı uygular.';

  @override
  String get searchResultsCurrentFolder => 'Geçerli Klasör ve Alt Klasörler';

  @override
  String get searchResultsGlobal => 'Genel Sonuçlar';

  @override
  String get searchResultsFolders => 'Eşleşen Klasörler';

  @override
  String get searchResultsSongs => 'Eşleşen Şarkılar';

  @override
  String get remoteSearchCachedTitle => 'Önbelleğe Alınmış Öğeler';

  @override
  String get remoteSearchDeepAction => 'Uzak sunucuda derin arama yap';

  @override
  String get remoteSearchDeepSearching =>
      'Uzak dizin derinlemesine aranıyor...';

  @override
  String get remoteSearchDeepStop => 'Aramayı durdur';

  @override
  String get remoteSearchDeepCompleted => 'Derin arama tamamlandı';

  @override
  String get searchFolderHint => 'Şarkı veya klasör ara...';

  @override
  String get spatialAudio => 'Uzamsal Ses';

  @override
  String get spatialAudioOff => 'Kapalı';

  @override
  String get spatialAudioConcertHall => 'Konser Salonu';

  @override
  String get spatialAudioNaturalEcho => 'Hafif Yankı';

  @override
  String get spatialAudioOffDescription => 'Uzamsal yankı olmadan orijinal ses';

  @override
  String get spatialAudioConcertHallDescription =>
      'Geniş ve sürükleyici konser salonu ses sahnesi';

  @override
  String get spatialAudioNaturalEchoDescription =>
      'Orijinal ayrıntıları koruyan hafif ve doğal yankı';

  @override
  String get proFeatureUsbAudioExclusiveTitle => 'USB DAC Özel Modu';

  @override
  String get proFeatureUsbAudioExclusiveDesc =>
      'Android sistem ses yeniden örneklemesini atlayarak PCM sesini doğrudan harici USB DAC cihazlarına iletir';

  @override
  String get androidUsbAudioTitle => 'USB Ses Çıkışı';

  @override
  String get androidUsbAudioDescription =>
      'Android sistem mikserini atlayarak PCM akışını doğrudan harici USB DAC\'a gönderir. Özel mod etkinken diğer uygulamaların sesi kapatılır.';

  @override
  String get androidUsbExclusiveModeTitle => 'USB Özel Modu';

  @override
  String get androidUsbExclusiveModeDescription =>
      'Bağlı USB DAC cihazını doğrudan devralarak bit-perfect donanım çıkışı sağlar';

  @override
  String get androidUsbDeviceTitle => 'USB Ses Cihazı';

  @override
  String get androidUsbNoDeviceDetected =>
      'USB ses cihazı algılanmadı. Bir USB DAC bağlayıp yenileyin.';

  @override
  String get androidUsbRefreshDevices => 'Cihazları yenile';

  @override
  String get androidUsbExclusiveDetachedNotice =>
      'USB ses cihazının bağlantısı kesildi. Sistem ses çıkışı geri yüklendi.';

  @override
  String get androidUsbExclusiveBadgeTooltip =>
      'USB Özel Modu etkin (ses ayarlarını açmak için dokunun)';

  @override
  String get androidUsbExclusiveEffectsDisabledBanner =>
      'USB DAC özel modu (bit-perfect) etkin. Ses efektleri ve oynatma hızı devre dışı bırakıldı.';

  @override
  String get androidUsbExclusiveEffectsDisabledStatus =>
      'USB DAC özel modunda kullanılamaz';

  @override
  String get androidUsbExclusiveFadeDisabledHint =>
      'USB DAC özel modunda ses geçiş efektleri otomatik olarak devre dışı bırakılır';

  @override
  String get applyCoverToDirectorySongs =>
      'Kapağı aynı klasördeki tüm şarkılara uygula';

  @override
  String applyCoverToDirectoryEligibleHint(Object album, Object count) {
    return 'Bu klasördeki $count parça \"$album\" albümünü paylaşıyor; yalnızca kapak güncellenecek';
  }

  @override
  String get applyCoverToDirectoryExternalHint =>
      'Harici olarak açılan veya kitaplık dışı parçalar için kullanılamaz';

  @override
  String get applyCoverToDirectorySingleTrackHint =>
      'Aynı klasörde başka parça yok';

  @override
  String get applyCoverToDirectoryAlbumMismatchHint =>
      'Bu klasördeki parçaların albüm adları farklı veya boş olduğu için devre dışı';

  @override
  String tagCompletionSuccessWithDirectoryCover(Object count) {
    return 'Etiketler tamamlandı ve kaydedildi; kapak klasördeki $count parçaya uygulandı';
  }

  @override
  String get smbShareLabel => 'Paylaşılan Klasör / Share (İsteğe bağlı)';

  @override
  String get smbShareHint =>
      'örn. music (paylaşımlara göz atmak için boş bırakın)';

  @override
  String get smbDomainLabel => 'Çalışma Grubu / Etki Alanı (İsteğe bağlı)';

  @override
  String get detectedSharesHint =>
      'Algılanan paylaşılan klasörler (doldurmak için dokunun):';

  @override
  String get noDirectoriesAddedTitle => 'Henüz Klasör Eklenmedi';

  @override
  String get noDirectoriesAddedDesc =>
      'Henüz müzik kök klasörü eklemediniz. Uygulamaya girip daha sonra eklemek ister misiniz?';

  @override
  String get exploreAppFirst => 'Önce Keşfet';

  @override
  String get selectFoldersToScan => 'Taranacak müzik klasörlerini seçin';

  @override
  String get noRootFoldersSelected => 'Seçili Kök Klasör Yok';

  @override
  String get tapAddFolderTip =>
      'Yerel müzik klasörlerinizi eklemek için aşağıdaki düğmeye dokunun';

  @override
  String get addFolder => 'Yerel Klasör';

  @override
  String get saveAndScan => 'Kaydet ve Tara';

  @override
  String get filterBySource => 'Kaynağa Göre Filtrele';

  @override
  String get collapsePlaybackTip =>
      'Daraltmak için aşağı sürükleyin veya dokunun';

  @override
  String get collapsePlayback => 'Oynatmayı Daralt';

  @override
  String get loadingPlaylistTracks => 'Çalma listesi parçaları yükleniyor...';

  @override
  String get loadingRemoteLibrary => 'Uzak Kitaplık Yükleniyor...';

  @override
  String get noIndexedRemoteFolders => 'Dizinlenmiş uzak klasör yok';

  @override
  String get noIndexedRemoteFoldersDesc =>
      'Medya kitaplığına eklemek için SMB / WebDAV tarayıcısında klasörlere sağ tıklayın veya çoklu seçim yapın.';

  @override
  String get miniMode => 'Mini Mod';

  @override
  String errorLoadingServers(String error) {
    return 'Sunucular yüklenirken hata: $error';
  }

  @override
  String userLabel(String username) {
    return 'Kullanıcı: $username';
  }

  @override
  String get anonymousUser => 'Anonim';

  @override
  String get transcodeBitrateRaw => 'Ham (Kod Dönüştürmesiz)';

  @override
  String get transcodeBitrate320 => '320 kbps (Yüksek Kalite)';

  @override
  String get transcodeBitrate192 => '192 kbps (Standart)';

  @override
  String get transcodeBitrate128 => '128 kbps (Düşük Bant Genişliği)';

  @override
  String songsFoundCount(int count) {
    return 'Bulunan şarkı: $count';
  }

  @override
  String autoDetectedPath(String path) {
    return 'Otomatik algılanan yol: $path';
  }

  @override
  String get directoryNotSelected => 'Seçilmedi';

  @override
  String errorWithDetails(String error) {
    return 'Hata: $error';
  }

  @override
  String get renamePlaylistFailed => 'Çalma listesi yeniden adlandırılamadı';

  @override
  String get emptyParen => '(Boş)';

  @override
  String lyricsLinesCount(int count) {
    return '$count satır';
  }

  @override
  String timelineOffsetMs(String offset) {
    return 'Ofset: ${offset}ms';
  }

  @override
  String get smbConnectedNoShares =>
      'Bağlantı başarılı ancak paylaşılan klasör bulunamadı.';

  @override
  String smbConnectedFoundShares(int count) {
    return 'Bağlantı başarılı! $count paylaşılan klasör bulundu.';
  }

  @override
  String get loudnessNormalizationGroup => 'Ses Yüksekliği Normalizasyonu';

  @override
  String get loudnessNormalizationTitle => 'Parça Ses Düzeyini Eşitle';

  @override
  String get loudnessNormalizationDescription =>
      'Parçalar arasındaki çalma ses yüksekliğini ITU-R BS.1770 / ReplayGain standartlarına göre otomatik olarak dengeler.';

  @override
  String get loudnessNormalizationModeLabel => 'Normalizasyon Modu';

  @override
  String get loudnessModeTrack => 'Parça';

  @override
  String get loudnessModeAlbum => 'Albüm';

  @override
  String get loudnessTargetLufsLabel => 'Hedef Ses Yüksekliği';

  @override
  String get loudnessClippingProtectionTitle => 'Gerçek Tepe Kırpma Koruması';

  @override
  String get loudnessClippingProtectionDescription =>
      'Bozulmayı önlemek için ölçülen gerçek tepe değerine göre pozitif kazancı -1.0 dBTP ile sınırlar.';

  @override
  String get loudnessMultithreadedAnalysisTitle => 'Çok İş Parçacıklı Analiz';

  @override
  String get loudnessMultithreadedAnalysisDescription =>
      'Ses yüksekliği analizini hızlandırmak için CPU çekirdek sayısına göre otomatik olarak birden fazla iş parçacığı kullanır. CPU kullanımını ve disk G/Ç yükünü artırabilir.';

  @override
  String get loudnessBackfillButton =>
      'Eksik Ses Yüksekliği Verilerini Analiz Et';

  @override
  String get loudnessBackfillStopButton => 'Analizi Durdur';

  @override
  String get loudnessBackfillStopping => 'Durduruluyor...';

  @override
  String loudnessBackfillProgress(int analyzed, int total) {
    return 'Ses yüksekliği verisi hazır: $analyzed / $total yerel parça';
  }

  @override
  String loudnessBackfillRunningDetail(String name, int completed) {
    return 'Analiz ediliyor: $name ($completed tamamlandı)';
  }

  @override
  String loudnessBackfillFailedSummary(int failed) {
    return 'Eksik dosya veya kod çözme hatası nedeniyle $failed yerel parça atlandı';
  }

  @override
  String loudnessBackfillLastError(String error) {
    return 'Son hata: $error';
  }

  @override
  String loudnessBackfillRetryFailedButton(int count) {
    return 'Başarısızları Yeniden Dene ($count)';
  }

  @override
  String get serverTypeMediaLibrary => 'Medya Kitaplığı';

  @override
  String get serverTypeRemoteDirectory => 'Uzak Dizin';

  @override
  String serverTypeMismatchWarning(String detectedType, String selectedType) {
    return 'Algılanan sunucu $detectedType, ancak şu anda $selectedType seçili.';
  }

  @override
  String switchToServerType(String type) {
    return '$type türüne geç';
  }

  @override
  String cueFilesSectionTitle(int count) {
    return 'CUE Dosyaları ($count)';
  }

  @override
  String get cueParseAction => 'Ayrıştır';

  @override
  String get cueDialogTitle => 'CUE Ayrıştır ve Böl';

  @override
  String get cueTextEncoding => 'Metin Kodlaması';

  @override
  String get cueEncodingAuto => 'Otomatik Algıla';

  @override
  String cueDetectedEncodingHint(String encoding) {
    return 'Algılanan: $encoding';
  }

  @override
  String get cueSourceAudio => 'Kaynak Ses';

  @override
  String get cueSourceAudioMissing => 'Eşleşen ses dosyası bulunamadı';

  @override
  String cueSourceAudioFallbackHint(String fileName) {
    return 'Dosya adıyla eşleştirildi: $fileName';
  }

  @override
  String get cueSelectSourceAudio => 'Ses Dosyası Seç';

  @override
  String cueTracksSelected(int selected, int total) {
    return '$selected / $total parça seçildi';
  }

  @override
  String get cueSelectAllTracks => 'Tümünü Seç';

  @override
  String get cueDeselectAllTracks => 'Seçimi Kaldır';

  @override
  String get cueEditTrackTooltip => 'Parça bilgisini düzenle';

  @override
  String get cueCreateAlbumSubfolder => 'Albüm alt klasörü oluştur';

  @override
  String get cueCopyCoverArt => 'Albüm kapağını koru';

  @override
  String get cueKeepOriginalHint =>
      'Orijinal CUE dosyası ve kaynak ses dosyaları değiştirilmeden veya silinmeden korunacaktır.';

  @override
  String get cueStartSplit => 'Bölmeyi Başlat';

  @override
  String cueSplittingProgress(int current, int total) {
    return 'Bölünüyor $current/$total';
  }

  @override
  String cueSplitCompleted(int count) {
    return 'Bölme tamamlandı: $count parça dışa aktarıldı';
  }

  @override
  String cueSplitCompletedWithFailures(int success, int failed) {
    return '$success parça dışa aktarıldı, $failed başarısız';
  }

  @override
  String cueSplitCancelled(int count) {
    return 'Bölme iptal edildi ($count dışa aktarıldı)';
  }

  @override
  String get cueNoTracksFound =>
      'Bu CUE dosyasında geçerli ses parçası bulunamadı';

  @override
  String get cueLoadFailed => 'CUE dosyası okunamadı veya ayrıştırılamadı';

  @override
  String get cueUnknownAlbum => 'Bilinmeyen Albüm';

  @override
  String get cueUnknownArtist => 'Bilinmeyen Sanatçı';

  @override
  String get autoCheckUpdatesTitle => 'Başlangıçta güncellemeleri denetle';

  @override
  String get autoCheckUpdatesDescription =>
      'Oynatmayı kesintiye uğratmadan yeni sürümleri sessizce denetle';

  @override
  String get ignoreThisVersion => 'Bu sürümü yoksay';

  @override
  String get viewUpdate => 'Görüntüle';

  @override
  String updateAvailableToast(String version) {
    return 'Yeni sürüm v$version mevcut';
  }

  @override
  String updateAvailableBannerSubtitle(String currentVersion) {
    return 'Geçerli sürüm v$currentVersion. İndirmek için sürüm sayfasını ziyaret edin.';
  }

  @override
  String get includePrereleaseUpdatesTitle => 'Beta güncellemelerini al';

  @override
  String get includePrereleaseUpdatesDescription =>
      'Yaklaşan özelliklere erken erişin; ön sürüm yapıları daha az kararlı olabilir.';

  @override
  String get enablePrereleaseDialogTitle =>
      'Beta Güncelleme Kanalını Etkinleştir';

  @override
  String get enablePrereleaseDialogContent =>
      'Beta sürümler henüz doğrulama aşamasındaki özellikler ve değişiklikler içerir ve beklenmedik sorunlara yol açabilir. Ayrıca bir beta sürüm yerel veritabanı şemasını güncellerse daha eski bir kararlı sürüme doğrudan düşürme desteklenmez. Beta güncellemelerini etkinleştirmek istiyor musunuz?';

  @override
  String get enablePrereleaseConfirm => 'Etkinleştir';

  @override
  String get disablePrereleaseReturnToStableHint =>
      'Beta güncellemeleri devre dışı bırakıldı. Daha yeni bir kararlı sürüm yayınlandığında otomatik olarak kararlı kanala döneceksiniz.';

  @override
  String get betaReleaseBadge => 'Beta';

  @override
  String betaUpdateAvailableToast(String version) {
    return 'Yeni beta sürümü v$version mevcut';
  }

  @override
  String discNumberLabel(int number) {
    return 'Disk $number';
  }

  @override
  String discNumberLabelWithTotal(int number, int total) {
    return 'Disk $number/$total';
  }

  @override
  String get cloudBackupSectionTitle => 'Bulut Yedeği';

  @override
  String get cloudBackupDescription =>
      'Ayarlarınızı, şarkı sözlerini ve çalma listelerinizi kendi bulut klasörünüze yedekleyin.';

  @override
  String get cloudBackupStatusTitle => 'Yedekleme durumu';

  @override
  String get cloudBackupNoTargetTitle => 'Yedekleme hedefi yapılandırılmadı';

  @override
  String get cloudBackupNoTargetSubtitle =>
      'Yedeklemeye başlamak için bir WebDAV veya SMB hedefi ekleyin.';

  @override
  String cloudBackupLastBackup(String time, String target) {
    return 'Son yedekleme: $time · $target';
  }

  @override
  String cloudBackupLastSummary(int settings, int lyrics, int playlists) {
    return '$settings ayar · $lyrics şarkı sözü · $playlists çalma listesi';
  }

  @override
  String get cloudBackupNeverBackedUp =>
      'Mevcut hedef için henüz yedekleme yapılmadı';

  @override
  String get cloudBackupBackupNow => 'Şimdi yedekle';

  @override
  String get cloudBackupAddTarget => 'Yedekleme hedefi ekle';

  @override
  String get cloudBackupScopeTitle => 'Yedekleme kapsamı';

  @override
  String get cloudBackupScopeSettings => 'Ayarlar';

  @override
  String get cloudBackupScopeSettingsDesc =>
      'Arayüz, oynatma, ses ve şarkı sözü AI tercihleri; API anahtarları ve hesap parolaları hariç';

  @override
  String get cloudBackupScopeLyrics => 'Şarkı Sözleri';

  @override
  String get cloudBackupScopeLyricsDesc =>
      'Şarkı sözü önbelleği ve çeviri önbelleği';

  @override
  String get cloudBackupScopePlaylists => 'Çalma Listeleri';

  @override
  String get cloudBackupScopePlaylistsDesc =>
      'Tüm çalma listeleri ve favoriler; geri yüklemede parçalar meta verilere göre eşleştirilir';

  @override
  String cloudBackupSettingsCount(int count) {
    return '$count öğe';
  }

  @override
  String cloudBackupLyricsCount(int lyrics, int translations) {
    return '$lyrics şarkı sözü · $translations çeviri';
  }

  @override
  String cloudBackupPlaylistsCount(int count) {
    return '$count çalma listesi';
  }

  @override
  String get cloudBackupTargetsTitle => 'Yedekleme hedefleri';

  @override
  String get cloudBackupNoTargets => 'Henüz yedekleme hedefi yok';

  @override
  String get cloudBackupActiveTag => 'Geçerli';

  @override
  String get cloudBackupTestConnection => 'Bağlantıyı Test Et';

  @override
  String get cloudBackupEditTarget => 'Düzenle';

  @override
  String get cloudBackupDeleteTarget => 'Sil';

  @override
  String get cloudBackupDeleteTargetConfirm =>
      'Bu yedekleme hedefi silinsin mi? Buluttaki mevcut yedek dosyaları silinmez.';

  @override
  String get cloudBackupConnectionSuccess => 'Bağlantı başarılı';

  @override
  String cloudBackupConnectionFailed(String error) {
    return 'Bağlantı başarısız: $error';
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
  String get cloudBackupComingSoon => 'Yakında desteklenecek';

  @override
  String get cloudBackupChooseType => 'Yedekleme hedefi türünü seçin';

  @override
  String get cloudBackupRestoreTitle => 'Buluttan geri yükle';

  @override
  String get cloudBackupRestoreDesc =>
      'Bir yedek seçin, değişiklikleri önizleyin ve çakışmaları çözün';

  @override
  String get cloudBackupHistoryTitle => 'Yedekleme kayıtları';

  @override
  String get cloudBackupHistoryDesc =>
      'Son yedekleme sonucunu ve boyutunu görüntüleyin';

  @override
  String get cloudBackupChooseBackup => 'Geri yüklenecek yedeği seçin';

  @override
  String get cloudBackupRestoreEmpty =>
      'Bulut klasöründe henüz yedek dosyası yok';

  @override
  String get cloudBackupPreviewTitle => 'Geri yükleme önizlemesi';

  @override
  String cloudBackupPreviewSource(
    String device,
    String appVersion,
    String time,
  ) {
    return 'Kaynak: $device · $appVersion · $time';
  }

  @override
  String cloudBackupPreviewSettings(int count) {
    return 'Ayarlar: $count öğe yazılacak';
  }

  @override
  String cloudBackupPreviewLyrics(int added, int modified, int unchanged) {
    return 'Şarkı sözleri: $added yeni, $modified değiştirilmiş, $unchanged değişmemiş';
  }

  @override
  String cloudBackupPreviewPlaylists(
    int count,
    int matched,
    int missing,
    int ambiguous,
  ) {
    return 'Çalma listeleri: $count; $matched parça eşleşti, $missing bulunamadı, $ambiguous belirsiz';
  }

  @override
  String get cloudBackupPreviewNoScope =>
      'Bu yedek geri yüklenebilir veri içermiyor';

  @override
  String get cloudBackupRestoreLyricsPolicy =>
      'Şarkı sözü çakışmalarını işleme';

  @override
  String get cloudBackupLyricsKeepLocal => 'Mevcut yerel şarkı sözlerini koru';

  @override
  String get cloudBackupLyricsPreferCloud =>
      'Yerel şarkı sözlerini yedekle üzerine yaz';

  @override
  String get cloudBackupRestorePlaylistPolicy =>
      'Aynı adlı çalma listelerini işleme';

  @override
  String get cloudBackupPlaylistMerge => 'Parçaları birleştir';

  @override
  String get cloudBackupPlaylistOverwrite =>
      'Yerel aynı adlı çalma listesini değiştir';

  @override
  String get cloudBackupPlaylistCopy => 'Kopya olarak kaydet';

  @override
  String get cloudBackupRestoreConfirm => 'Geri yüklemeyi başlat';

  @override
  String get cloudBackupCancel => 'İptal';

  @override
  String get cloudBackupDone => 'Bitti';

  @override
  String get cloudBackupProgressBackup => 'Yedekleniyor…';

  @override
  String get cloudBackupProgressRestore => 'Geri yükleniyor…';

  @override
  String get cloudBackupProgressList => 'Bulut yedekleri okunuyor…';

  @override
  String get cloudBackupProgressDownload =>
      'Yedek indiriliyor ve ayrıştırılıyor…';

  @override
  String cloudBackupBackupSuccess(int settings, int lyrics, int playlists) {
    return 'Yedekleme tamamlandı: $settings ayar, $lyrics şarkı sözü, $playlists çalma listesi';
  }

  @override
  String cloudBackupBackupFailed(String error) {
    return 'Yedekleme başarısız: $error';
  }

  @override
  String cloudBackupRestoreFailed(String error) {
    return 'Geri yükleme başarısız: $error';
  }

  @override
  String get cloudBackupRestoreDoneTitle => 'Geri yükleme tamamlandı';

  @override
  String cloudBackupRestoreSettingsSummary(int count) {
    return '$count ayar yazıldı';
  }

  @override
  String cloudBackupRestoreLyricsSummary(
    int added,
    int updated,
    int unchanged,
    int translations,
  ) {
    return 'Şarkı sözleri: $added eklendi, $updated güncellendi, $unchanged değişmedi, $translations çeviri yazıldı';
  }

  @override
  String cloudBackupRestorePlaylistsSummary(
    int created,
    int updated,
    int songsAdded,
    int missing,
    int ambiguous,
  ) {
    return 'Çalma listeleri: $created oluşturuldu, $updated güncellendi, $songsAdded parça eklendi, $missing bulunamadı, $ambiguous belirsiz';
  }

  @override
  String get cloudBackupRestartNeeded =>
      'Bazı ayarlar uygulama yeniden başlatıldığında etkinleşir.';

  @override
  String get cloudBackupMissingSamples => 'Eşleşmeyen parçalar (örnek)';

  @override
  String get cloudBackupAmbiguousSamples => 'Belirsiz parçalar (örnek)';

  @override
  String get cloudBackupNoScopeSelected => 'En az bir yedekleme kapsamı seçin';

  @override
  String get cloudBackupNoTargetSelected =>
      'Önce bir yedekleme hedefi ekleyip seçin';

  @override
  String get cloudBackupTargetName => 'Ad';

  @override
  String get cloudBackupTargetUrl => 'Sunucu adresi';

  @override
  String get cloudBackupTargetUsername => 'Kullanıcı adı';

  @override
  String get cloudBackupTargetPassword => 'Şifre';

  @override
  String get cloudBackupTargetShare => 'SMB paylaşım adı';

  @override
  String get cloudBackupTargetRemoteDir => 'Uzak dizin';

  @override
  String get cloudBackupTargetIgnoreSsl => 'SSL sertifika hatalarını yoksay';

  @override
  String get cloudBackupTargetTest => 'Bağlantıyı Test Et';

  @override
  String get cloudBackupTargetSave => 'Kaydet';

  @override
  String get cloudBackupTargetRequired => 'Lütfen zorunlu alanları doldurun';

  @override
  String get cloudBackupTargetSaved => 'Yedekleme hedefi kaydedildi';

  @override
  String get cloudBackupTargetDeleted => 'Yedekleme hedefi silindi';

  @override
  String cloudBackupTargetTestFailed(String error) {
    return 'Test başarısız: $error';
  }

  @override
  String cloudBackupRemoteFileSize(String size, String time) {
    return '$size · $time';
  }

  @override
  String get updateNow => 'Şimdi güncelle';

  @override
  String get updateOnExit => 'Çıkışta güncelle';

  @override
  String get updateRestartNow => 'Şimdi yeniden başlat ve güncelle';

  @override
  String get updateScheduled =>
      'Güncelleme Vynody kapatıldığında yüklenecek. Sistem tepsisine küçültmek uygulamayı açık tutar.';

  @override
  String get updateUnavailable =>
      'Uygulama içi güncelleme kullanılamıyor. Bu sürümü GitHub Releases üzerinden indirin.';

  @override
  String get updateReady => 'Güncelleme indirildi ve doğrulandı.';

  @override
  String get updateNotes => 'Sürüm notları';

  @override
  String get updateAttemptFailed =>
      'Güncelleme başarısız oldu. Tekrar deneyin veya GitHub Releases üzerinden indirin.';

  @override
  String get cloudBackupRestoreSourceFallback => 'Bilinmeyen cihaz';

  @override
  String get cloudBackupAppVersionUnknown => 'Bilinmeyen sürüm';

  @override
  String get cloudBackupTargetEditTitle => 'Yedekleme hedefini düzenle';

  @override
  String get cloudBackupTargetAddTitle => 'Yedekleme hedefi ekle';

  @override
  String get cloudBackupNamePlaceholder => 'Örn. Evdeki NAS';

  @override
  String get cloudBackupUrlWebdavPlaceholder =>
      'Örn. http://192.168.1.10:5244/dav';

  @override
  String get cloudBackupUrlSmbPlaceholder =>
      'Örn. 192.168.1.10 veya smb://192.168.1.10';

  @override
  String get cloudBackupRemoteDirPlaceholder => 'Örn. /VynodyBackups';

  @override
  String get cloudBackupRestoreSettings => 'Ayarları geri yükle';

  @override
  String get cloudBackupRestoreLyrics => 'Şarkı sözlerini geri yükle';

  @override
  String get cloudBackupRestorePlaylists => 'Çalma listelerini geri yükle';

  @override
  String get cloudBackupDesktopOnly =>
      'Şu anda yalnızca masaüstünde destekleniyor';

  @override
  String get cloudBackupNotConfigured =>
      'Uygulama kimlik bilgileri yapılandırılmadı';

  @override
  String get cloudBackupOAuthHint =>
      '«Bağlantıyı Test Et» seçeneğine dokunduğunuzda sistem tarayıcısı açılır ve hesabınızı yetkilendirirsiniz. Yetkilendirme belirteci bu cihazda şifrelenerek saklanır. Şimdi kaydedip ilk yedekleme veya geri yükleme sırasında da yetkilendirebilirsiniz.';

  @override
  String get aiPaletteSettingsGroup => 'AI Renk Paleti Önerileri';

  @override
  String get aiPaletteModelTitle => 'Görsel Model';

  @override
  String get aiPaletteNotConfiguredStatus => 'Yapılandırılmadı';

  @override
  String get aiPaletteVisionModelHint =>
      'Görüntü anlama özelliğine sahip çok modlu bir model seçin. Mevcut AI şarkı sözü sağlayıcı kimlik bilgileri yeniden kullanılabilir.';

  @override
  String get aiPaletteConfigure => 'Yapılandır';

  @override
  String get aiPaletteMenuAction => 'AI Palet Önerileri';

  @override
  String get aiPaletteSuggestionTitle => 'AI Palet Önerileri';

  @override
  String get aiPaletteNoCover =>
      'Palet önerileri oluşturmak için bu parçaya ait kullanılabilir bir kapak yok.';

  @override
  String get aiPaletteGenerating =>
      'Kapak analiz ediliyor, koyu ve aydınlık palet seçenekleri hazırlanıyor…';

  @override
  String get aiPaletteGenerateFailed => 'Palet önerileri oluşturulamadı';

  @override
  String get aiPalettePreviewHint =>
      'Arka planda canlı önizleme için aşağıdan bir seçenek belirleyin, ardından kaydetmek için «Paleti Uygula» seçeneğine dokunun.';

  @override
  String get aiPaletteMeshLabel => 'Akışkan Gradyan (4 renk)';

  @override
  String get aiPaletteBlendedLandscapeLabel => 'Harmanlanmış · Yatay';

  @override
  String get aiPaletteBlendedPortraitLabel => 'Harmanlanmış · Dikey';

  @override
  String get aiPaletteApplyToSameAlbum => 'Aynı albümdeki parçalara da uygula';

  @override
  String get aiPaletteApplyScopeLabel => 'Uygulama kapsamı';

  @override
  String get aiPaletteScopeMesh => 'Dinamik Akışkan Gradyan';

  @override
  String get aiPaletteScopeBlended => 'Harmanlanmış Kapak';

  @override
  String get aiPaletteSchemePanelAction => 'Renk Şemaları';

  @override
  String get aiPaletteSchemePanelTitle => 'Renk Şemaları';

  @override
  String get aiPaletteSchemePanelHint =>
      'Her arka plan modu için algoritmik çıkarım, özel paletiniz ve kayıtlı AI paletleri arasından bağımsız olarak seçim yapın.';

  @override
  String get paletteSchemePanelHintNoAi =>
      'Her arka plan modu için algoritmik çıkarım veya özel paletiniz arasında bağımsız olarak seçim yapın.';

  @override
  String get aiPaletteAlgorithmSchemeTitle => 'Algoritmik Palet';

  @override
  String get aiPaletteAlgorithmSchemeDesc =>
      'Kapak tonları ve kenar renklerinden otomatik olarak çıkarılır';

  @override
  String get aiPaletteAiSchemeTitle => 'AI Paleti';

  @override
  String get aiPaletteNotGeneratedForMode =>
      'Bu mod için henüz AI paleti oluşturulmadı';

  @override
  String get aiPaletteGenerateNow => 'Şimdi Oluştur';

  @override
  String get aiPaletteSchemeSwitchedSuccess => 'Renk şeması güncellendi';

  @override
  String get aiPaletteToneDark => 'Koyu';

  @override
  String get aiPaletteToneBright => 'Aydınlık';

  @override
  String get aiPaletteToneDarkGroup => 'Koyu Şemalar';

  @override
  String get aiPaletteToneBrightGroup => 'Aydınlık Şemalar';

  @override
  String get aiPalettePrimaryBadge => 'Önerilen';

  @override
  String get aiPaletteAlternativeBadge => 'Alternatif';

  @override
  String aiPaletteSchemeSwitchedAlbum(int count) {
    return 'Bu albümdeki $count parça için renk şeması güncellendi';
  }

  @override
  String get aiPaletteRegenerate => 'Yeniden Oluştur';

  @override
  String get aiPaletteApply => 'Paleti Uygula';

  @override
  String get aiPaletteOverwriteConfirmTitle => 'Mevcut AI Paleti';

  @override
  String get aiPaletteOverwriteConfirmMessage =>
      'Bu kapak için kayıtlı AI palet şemaları zaten var. Yeniden oluşturup uygulamak mevcut şemaların üzerine yazacaktır; önizleme sonrası iptal ederseniz mevcut şemalar korunur.';

  @override
  String get aiPaletteViewExistingAction => 'Kayıtlı Şemaları Gör';

  @override
  String get aiPaletteContinueGenerateAction => 'Oluşturmaya Devam Et';

  @override
  String get aiPaletteAppliedSuccess => 'Seçilen AI paleti uygulandı';

  @override
  String aiPaletteAppliedToAlbum(int count) {
    return 'Seçilen AI paleti bu albümdeki $count parçaya uygulandı';
  }

  @override
  String get aiPaletteResetToDefault => 'Varsayılan Paleti Geri Yükle';

  @override
  String get aiPaletteResetSuccess =>
      'Varsayılan çıkarılan palet geri yüklendi';

  @override
  String get aiPaletteResetFailed =>
      'Varsayılan palet geri yüklenemedi. Lütfen kapak erişimini doğrulayın.';

  @override
  String get enableAiPaletteTitle => 'AI Palet Önerilerini Etkinleştir';

  @override
  String get aiPaletteEnabledDescription =>
      'Deneysel özellik. Etkinleştirildiğinde oynatma menülerinde ve renk şeması panelinde görsel model ile arka plan paleti oluşturma görünür. Estetik kalite modele göre değişir ve görsel analiz maliyetleri daha yüksek olabilir.';

  @override
  String get whatIsAiPaletteTitle => 'AI Palet Önerileri nedir?';

  @override
  String get aiPaletteIntroDescription =>
      'Otomatik renk çıkarımı yetersiz kaldığında bu özellik, albüm kapağını ve kenarlardan örneklenen renkleri bir görsel modele göndererek hem akışkan gradyan arka plan hem de yatay/dikey harmanlanmış kapak modları için biri koyu ve sürükleyici, diğeri aydınlık ve ferah iki kontrast şema önerir.';

  @override
  String get paletteCustomSchemeTitle => 'Özel Palet';

  @override
  String get paletteCustomSchemeDesc =>
      'Kapaktan renk seçin veya onaltılık renk kodu girin';

  @override
  String get paletteCustomNotConfigured =>
      'Bu mod için henüz özel palet yapılandırılmadı';

  @override
  String get paletteCustomPickAction => 'Renk Seç';

  @override
  String get paletteCustomEditAction => 'Düzenle';

  @override
  String get paletteCustomEditorTitle => 'Manuel Renk Seçici';

  @override
  String get paletteCustomCoverHint =>
      'Renk örneklemek için kapağın herhangi bir yerine tıklayın veya sürükleyin';

  @override
  String get paletteCustomNoCoverHint =>
      'Bu parça için kapak yok. Onaltılık kod girin veya renk tekerleğini kullanın.';

  @override
  String get paletteCustomHexLabel => 'Hex Renk Kodu';

  @override
  String get paletteCustomHexInvalid =>
      '6 haneli bir hex kodu girin, örn. #1E293B';

  @override
  String get paletteCustomColorWheel => 'Renk Tekerleği';

  @override
  String paletteCustomMeshSlot(int index) {
    return 'Renk $index';
  }

  @override
  String get paletteCustomNearColor => 'Yakın Temel Renk';

  @override
  String get paletteCustomFarColor => 'Uzak Vurgu Rengi';

  @override
  String get paletteCustomConfirm => 'Bu Paleti Kullan';

  @override
  String get syncMetadataToDeviceAction => 'Meta Verileri Bu Cihaza Eşitle';

  @override
  String metadataSyncDialogTitle(String deviceName) {
    return 'Meta Verileri $deviceName ile Eşitle';
  }

  @override
  String get metadataSyncScopeLyrics => 'Şarkı Sözleri ve Çeviriler';

  @override
  String get metadataSyncScopePalettes => 'Kapak Paletleri';

  @override
  String get metadataSyncScopeArtwork => 'Özel Kapaklar';

  @override
  String get metadataSyncScopeVideoCover => 'Video Kapakları';

  @override
  String metadataSyncScopeSummary(int count, String size) {
    return '$count öğe · tahmini $size';
  }

  @override
  String metadataSyncScopeSummaryWithBlobs(int count, int blobs, String size) {
    return '$count öğe · $blobs dosya · tahmini $size';
  }

  @override
  String get metadataSyncEmbeddedArtworkHint =>
      'çıkarılacak gömülü orijinaller dahil';

  @override
  String get metadataSyncEstimatedTotal => 'Tahmini Aktarım Boyutu';

  @override
  String get metadataSyncEstimateFootnote =>
      'Tahminler yerel üst sınırı gösterir. Gerçek aktarım boyutu eşleştirme, çakışma çözümü ve tekilleştirme sonrasında daha küçük olur.';

  @override
  String get metadataSyncLegacyPeerHint =>
      'Bu cihaz daha eski bir eşitleme protokolü kullanıyor; palet, kapak veya video kapağı alamıyor. Yalnızca şarkı sözlerine düşürüldü.';

  @override
  String get metadataSyncStartAction => 'Eşitlemeyi Başlat';

  @override
  String get incomingMetadataSyncTitle => 'Gelen Meta Veri Eşitlemesi';

  @override
  String incomingMetadataSyncFrom(String senderName, int count, String size) {
    return '$senderName meta veri eşitlemek istiyor ($count öğe, tahmini en fazla $size)';
  }

  @override
  String metadataSyncConflictTitle(String deviceName, int count) {
    return '$deviceName ile $count çakışma';
  }

  @override
  String get metadataSyncConflictHint =>
      'Kategori başına bir strateji seçin veya tek tek öğe seçmek için listeyi genişletin (işaretli öğeler hedef cihazın üzerine yazar). Kategoriler birbirinden bağımsızdır.';

  @override
  String metadataSyncConflictSelectedCount(int selected, int total) {
    return 'Üzerine yaz $selected/$total';
  }

  @override
  String get metadataSyncStrategySmart => 'Akıllı birleştirme';

  @override
  String get metadataSyncStrategyOverwriteAll => 'Tümünün üzerine yaz';

  @override
  String get metadataSyncStrategySkipAll => 'Tümünü atla';

  @override
  String get metadataSyncConflictSenderTime => 'Yerel';

  @override
  String get metadataSyncConflictLocalTime => 'Hedef';

  @override
  String get metadataSyncConflictAbort => 'Eşitlemeyi durdur';

  @override
  String get metadataSyncConflictContinue => 'Eşitlemeye devam et';

  @override
  String lanSyncMetadataReceived(int added, int updated, int skipped) {
    return 'Meta veriler alındı: $added eklendi, $updated güncellendi, $skipped atlandı';
  }

  @override
  String lanSyncMetadataSent(int added, int updated, int skipped) {
    return 'Meta veriler eşitlendi: $added eklendi, $updated güncellendi, $skipped atlandı';
  }

  @override
  String get lanSyncResultFailed => 'Başarısız';

  @override
  String lanSyncResultFailedCount(int count) {
    return '$count öğenin doğrulaması veya aktarımı başarısız oldu';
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
    return 'Eklenen $added · Güncellenen $updated · Atlanan $skipped · Eşleşmeyen $missing · Belirsiz $ambiguous · Başarısız $failed';
  }

  @override
  String get searchSettingsHint => 'Ayarlarda ara';

  @override
  String get audioTransitionGroup => 'Oynatma geçişleri';

  @override
  String get windowsSectionDescription =>
      'Dosya ilişkilendirmeleri ve Başlat Menüsü kısayolları gibi Windows sistem entegrasyonlarını yapılandırın.';

  @override
  String get windowsSystemIntegrationGroup => 'Sistem entegrasyonu';

  @override
  String get resetOnboardingConfirmTitle => 'Başlangıç rehberini sıfırla';

  @override
  String get resetOnboardingConfirmContent =>
      'Başlangıç rehberi durumu temizlensin ve rehberi yeniden göstermek için hemen ana ekrana dönülsün mü?';

  @override
  String get onboardingAndGuideGroup => 'Rehber ve yardım';

  @override
  String get storageSectionDescription =>
      'Uzak ses akışı önbelleğini ve yerel dalga formu önbelleğini yönetin.';

  @override
  String get preloadLyricsAction => 'Şarkı sözlerini önceden yükle';

  @override
  String get preloadLyricsShort => 'Sözler';

  @override
  String get preloadLyricsDialogTitle => 'Şarkı sözlerini önceden yükle';

  @override
  String get preloadingLyrics => 'Şarkı sözleri önceden yükleniyor';

  @override
  String get lyricsPreheatLookupPhase => 'Aranıyor';

  @override
  String get lyricsPreheatLookupSource => 'Yerel ve çevrimiçi kaynaklar';

  @override
  String get preloadLyricsUseAiFallback =>
      'Eksik sözleri yapay zeka ile oluştur';

  @override
  String get preloadLyricsGenerateTranslation => 'Çevirileri de oluştur';

  @override
  String preloadLyricsSummaryTotal(int count) {
    return '$count parça';
  }

  @override
  String preloadLyricsSummaryCached(int count) {
    return '$count önbellekte';
  }

  @override
  String preloadLyricsSummaryMissing(int count) {
    return '$count bekliyor';
  }

  @override
  String get preloadLyricsSkipHint =>
      'Önbellekte şarkı sözü veya çevirisi bulunan parçalar otomatik olarak atlanır. Görevler arka planda yürütülür ve istenildiği zaman iptal edilebilir.';

  @override
  String get preloadLyricsAppendQueueHint =>
      'Bir ön yükleme görevi zaten çalışıyor. Yeni parçalar kuyruğa eklenecek.';

  @override
  String get preloadLyricsApiKeyMissingHint =>
      'Lütfen önce Şarkı Sözü Ayarları’ndan modelin API anahtarını yapılandırın';

  @override
  String get preloadLyricsProRequiredHint =>
      'Yapay zeka özelliklerini kullanmak için Pro’ya yükseltin';

  @override
  String get startPreloadLyrics => 'Ön yüklemeyi başlat';

  @override
  String preloadLyricsCompletedSummary(
    int fetched,
    int generated,
    int translated,
    int skipped,
    int failed,
  ) {
    return 'Ön yükleme tamamlandı: $fetched alındı, $generated AI ile oluşturuldu, $translated çevrildi, $skipped atlandı, $failed başarısız.';
  }

  @override
  String preloadLyricsCancelledSummary(int processed, int total) {
    return 'Ön yükleme iptal edildi ($processed / $total işlendi).';
  }
}
