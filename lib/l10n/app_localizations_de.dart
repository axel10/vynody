// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get vinylMount => 'Auflegen';

  @override
  String get vinylBooklet => 'Textheft';

  @override
  String get vinylOpenBooklet => 'Textheft öffnen';

  @override
  String get vinylLift => 'Nadel anheben';

  @override
  String get vinylDrop => 'Nadel senken';

  @override
  String get vinylAuto => 'Auto-Wende';

  @override
  String get vinylEject => 'Abnehmen';

  @override
  String get vinylDeckHint =>
      'Tonabnehmer ziehen, zum Wenden über die Platte wischen oder für die Titelliste auf den Titel tippen';

  @override
  String get vinylSideEnd => 'Seitenende';

  @override
  String get vinylFailed =>
      'Wiedergabe fehlgeschlagen. Nadel erneut aufsetzen.';

  @override
  String get vinylPower => 'Plattenspieler ein/aus';

  @override
  String get vinylInspect => 'Schallplatte ansehen';

  @override
  String get vinylUnwrap => 'Auspacken';

  @override
  String get vinylExtract => 'Herausziehen';

  @override
  String get vinylReturn => 'Zurückstecken';

  @override
  String get vinylFlip => 'Umdrehen';

  @override
  String get vinylSealedHint =>
      'Zum Drehen ziehen oder den Streifen nach unten abziehen';

  @override
  String get vinylOpenHint => 'Zum Drehen ziehen oder die Platte herausziehen';

  @override
  String get vinylSpinHint => 'Platte andrehen oder zum Kippen daneben ziehen';

  @override
  String get appTitle => 'Vynody';

  @override
  String get alwaysOnTop => 'Immer im Vordergrund';

  @override
  String get backToRootDirectory => 'Zurück zum Stammverzeichnis';

  @override
  String get systemMediaLibrary => 'System-Mediathek';

  @override
  String get scanningDirectory => 'Scanne Verzeichnis...';

  @override
  String filesDiscovered(Object count) {
    return '$count entdeckt';
  }

  @override
  String filesFullyProcessed(Object count) {
    return '$count vollständig verarbeitet';
  }

  @override
  String get directoryAddedSuccess => 'Verzeichnis erfolgreich hinzugefügt';

  @override
  String get directoryAddedNoMusic =>
      'Verzeichnis hinzugefügt, aber keine abspielbaren Audiodateien gefunden';

  @override
  String get selectDirectoryHint =>
      'Das ausgewählte Element ist eine Datei. Bitte wählen Sie einen Ordner aus oder tippen Sie oben rechts auf „Öffnen“';

  @override
  String get scanDirectory => 'Quellen';

  @override
  String get sort => 'Sortieren';

  @override
  String get addRootDirectory => 'Stammverzeichnis hinzufügen';

  @override
  String get addMediaSource => 'Medienquelle hinzufügen';

  @override
  String get goBack => 'Zurück';

  @override
  String get noMediaLibraryPermission => 'Kein Zugriff auf die Mediathek';

  @override
  String get grantPermission => 'Berechtigung erteilen';

  @override
  String get needPermissionToScan =>
      'Berechtigung zum Scannen lokaler Musik erforderlich';

  @override
  String get rebuildTagDatabase => 'Tag-Datenbank neu aufbauen';

  @override
  String get rebuildDatabase => 'Datenbank neu aufbauen';

  @override
  String get confirmRebuildDatabase =>
      'Sollen alle Song-Tags aktualisiert werden? Dies kann einige Zeit dauern.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get rebuildingDatabase => 'Song-Tag-Datenbank wird neu aufgebaut...';

  @override
  String get sortBy => 'Sortieren nach';

  @override
  String get sortOnlyThisFolder => 'Nur dieser Ordner';

  @override
  String get sortOrder => 'Sortierreihenfolge';

  @override
  String get title => 'Titel';

  @override
  String get fileName => 'Dateiname';

  @override
  String get trackNumber => 'Titelnummer';

  @override
  String get ascending => 'Aufsteigend';

  @override
  String get descending => 'Absteigend';

  @override
  String get sortOnlyThisFolderHint =>
      'Nur dieser Ordner verwendet die Einstellungen oben';

  @override
  String get sortFollowsGlobalHint =>
      'Dieser Ordner folgt der globalen Sortierung';

  @override
  String get visualizerSettings => 'Wiedergabeseiten-Einstellungen';

  @override
  String get algorithm => 'Spektrum';

  @override
  String get appearance => 'Aussehen';

  @override
  String get spectrumAppearanceGroup => 'Spektrum-Aussehen';

  @override
  String get spectrumAdvancedOptions => 'Erweiterte Spektrum-Optionen';

  @override
  String get resetAlgorithm => 'Algorithmus zurücksetzen';

  @override
  String get resetAppearance => 'Aussehen zurücksetzen';

  @override
  String get smoothing => 'Glättung';

  @override
  String get gravity => 'Schwerkraft';

  @override
  String get logScale => 'Logarithmische Skala';

  @override
  String get contrast => 'Kontrast';

  @override
  String get normalization => 'Normalisierung';

  @override
  String get multiplier => 'Multiplikator';

  @override
  String get skipHighFrequency => 'Hohe Frequenzen überspringen';

  @override
  String get frequencyGroups => 'Frequenzgruppen';

  @override
  String get aggregationMode => 'Aggregationsmodus';

  @override
  String get opacity => 'Deckkraft';

  @override
  String get enableGradient => 'Farbverlauf aktivieren';

  @override
  String get startColor => 'Startfarbe';

  @override
  String get endColor => 'Endfarbe';

  @override
  String get gradientRangeStop1 => 'Verlaufsstopp 1';

  @override
  String get gradientRangeStop2 => 'Verlaufsstopp 2';

  @override
  String get gradientRepeatMode => 'Wiederholungsmodus';

  @override
  String get color => 'Farbe';

  @override
  String get followCoverColor => 'Coverfarbe folgen';

  @override
  String get selectColor => 'Farbe auswählen';

  @override
  String get volume => 'Lautstärke';

  @override
  String get clearQueue => 'Warteschlange leeren';

  @override
  String get confirmClearQueue =>
      'Soll die aktuelle Warteschlange wirklich geleert werden?';

  @override
  String get queueCleared => 'Warteschlange geleert';

  @override
  String get locateCurrentSong => 'Aktuellen Song suchen';

  @override
  String get songNotInScannedFolders =>
      'Aktueller Song befindet sich nicht in gescannten Verzeichnissen';

  @override
  String get remoteAlbumUnavailable =>
      'Das Album dieses Songs konnte nicht gefunden werden. Es wurde möglicherweise entfernt oder der Server ist nicht erreichbar.';

  @override
  String get queue => 'Warteschlange';

  @override
  String get queueEmpty => 'Warteschlange ist leer';

  @override
  String selectedSongs(int count) {
    return '$count Songs ausgewählt';
  }

  @override
  String get unknownArtist => 'Unbekannter Künstler';

  @override
  String deletedSongs(int count) {
    return '$count Songs gelöscht';
  }

  @override
  String get delete => 'Löschen';

  @override
  String get createPlaylist => 'Playlist erstellen';

  @override
  String get playlistName => 'Playlist-Name';

  @override
  String get enterPlaylistName => 'Playlist-Namen eingeben';

  @override
  String get playlistNameExists => 'Playlist-Name existiert bereits';

  @override
  String get renamePlaylist => 'Playlist umbenennen';

  @override
  String get deletePlaylist => 'Playlist löschen';

  @override
  String confirmDeletePlaylist(String name) {
    return 'Soll die Playlist \"$name\" wirklich gelöscht werden?';
  }

  @override
  String get deletePlaylists => 'Playlists löschen';

  @override
  String confirmDeletePlaylists(int count) {
    return 'Möchten Sie die ausgewählten $count Playlists wirklich löschen?';
  }

  @override
  String playlistsDeleted(int count) {
    return '$count Playlists gelöscht';
  }

  @override
  String selectedPlaylistsCount(int count) {
    return '$count Playlists ausgewählt';
  }

  @override
  String get batchDelete => 'Stapel löschen';

  @override
  String get addToPlaylist => 'Zur Playlist hinzufügen';

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get addToQueue => 'Zur Warteschlange hinzufügen';

  @override
  String get addedToQueue => 'Zur Warteschlange hinzugefügt';

  @override
  String songCount(int count) {
    return '$count Songs';
  }

  @override
  String addedToPlaylist(int count, String playlist) {
    return '$count Songs zu $playlist hinzugefügt';
  }

  @override
  String get createNewList => 'Neue Liste erstellen';

  @override
  String createdPlaylist(String name, int count) {
    return 'Playlist \"$name\" mit $count Songs erstellt';
  }

  @override
  String get rename => 'Umbenennen';

  @override
  String get playlist => 'Playlist';

  @override
  String get mostPlayed => 'Am häufigsten gespielt';

  @override
  String get recentlyPlayed => 'Zuletzt gespielt';

  @override
  String get recentlyAdded => 'Kürzlich hinzugefügt';

  @override
  String get recentlyReleased => 'Kürzlich veröffentlicht';

  @override
  String get albums => 'Alben';

  @override
  String get artists => 'Künstler';

  @override
  String get mostPlayedDescription => 'Sortiert nach vollständigen Wiedergaben';

  @override
  String get recentlyPlayedDescription =>
      'Nach Wiedergabezeit sortiert, einschließlich externer Dateien';

  @override
  String get recentlyAddedDescription =>
      'Sortiert nach Aufnahmezeitpunkt in die Mediathek';

  @override
  String get allTime => 'Gesamte Zeit';

  @override
  String get pastWeek => 'Letzte Woche';

  @override
  String get pastMonth => 'Letzter Monat';

  @override
  String get past90Days => 'Letzte 90 Tage';

  @override
  String get noPlayHistory => 'Noch kein Wiedergabeverlauf';

  @override
  String get noPlayHistoryInRange =>
      'Kein Wiedergabeverlauf in diesem Zeitraum';

  @override
  String get noRecentlyPlayedSongs => 'Kein Wiedergabeverlauf';

  @override
  String get noRecentlyPlayedInRange =>
      'Kein Wiedergabeverlauf in diesem Zeitraum';

  @override
  String get noRecentlyAddedSongs => 'Noch keine Songs in der Mediathek';

  @override
  String get noRecentlyAddedInRange =>
      'In diesem Zeitraum wurden keine Songs hinzugefügt';

  @override
  String get addedOn => 'Hinzugefügt am';

  @override
  String get externalSourceTag => 'Extern';

  @override
  String get lastPlayed => 'Zuletzt gespielt';

  @override
  String playCountLabel(int count) {
    return '$count Wiedergaben';
  }

  @override
  String get playAll => 'Alle abspielen';

  @override
  String get shufflePlay => 'Zufallswiedergabe';

  @override
  String get noAlbums => 'Noch keine Alben verfügbar';

  @override
  String get noArtists => 'Noch keine Künstler verfügbar';

  @override
  String get searchAlbums => 'Alben oder Künstler suchen';

  @override
  String get searchArtists => 'Künstler suchen';

  @override
  String get albumSort => 'Sortieren';

  @override
  String get sortArtistAsc => 'Künstler A-Z';

  @override
  String get sortTitleAsc => 'Albumtitel A-Z';

  @override
  String get sortTrackCount => 'Song-Anzahl';

  @override
  String get sortDuration => 'Gesamtdauer';

  @override
  String get sortRecentAdded => 'Kürzlich hinzugefügt';

  @override
  String get sortAscending => 'Aufsteigend';

  @override
  String get sortDescending => 'Absteigend';

  @override
  String get playNext => 'Als Nächstes abspielen';

  @override
  String get addToFavorites => 'Zu Favoriten hinzufügen';

  @override
  String get removeFromFavorites => 'Aus Favoriten entfernen';

  @override
  String get addToLocalFavorites => 'Lokale Favoriten';

  @override
  String get addToCloudFavorites => 'Cloud-Favoriten';

  @override
  String get batchAddedToCloudFavorites => 'Zu Cloud-Favoriten hinzugefügt';

  @override
  String get batchAddedToLocalFavorites => 'Zu lokalen Favoriten hinzugefügt';

  @override
  String get viewAlbumDetails => 'Album-Details anzeigen';

  @override
  String get viewArtistDetails => 'Künstler-Details anzeigen';

  @override
  String get openFileLocation => 'Dateispeicherort öffnen';

  @override
  String get copyAlbumTitle => 'Albumtitel kopieren';

  @override
  String get copyArtistName => 'Künstlernamen kopieren';

  @override
  String albumCount(int count) {
    return '$count Alben';
  }

  @override
  String playlistCount(int count) {
    return '$count Wiedergabelisten';
  }

  @override
  String get emptyList => 'Liste ist leer';

  @override
  String get dragToAddMusic =>
      'Dateien oder Ordner zum Hinzufügen von Musik ziehen';

  @override
  String get unknownAlbum => 'Unbekanntes Album';

  @override
  String get managePlaylists => 'Playlists verwalten';

  @override
  String get createNewPlaylist => 'Neue Playlist erstellen';

  @override
  String get defaultList => 'Standard-Liste';

  @override
  String get playbackMode => 'Wiedergabemodus';

  @override
  String get playbackOptions => 'Wiedergabeoptionen';

  @override
  String get setVisualizerDisplay => 'Visualizer-Anzeige einstellen';

  @override
  String get noPlaybackContent => 'Kein Wiedergabeinhalt';

  @override
  String get file => 'Datei';

  @override
  String get play => 'Wiedergabe';

  @override
  String get list => 'Mediathek';

  @override
  String get queueTab => 'Warteschlange';

  @override
  String get more => 'Mehr';

  @override
  String get settings => 'Einstellungen';

  @override
  String get themeMode => 'Design';

  @override
  String get themeModeSystem => 'System folgen';

  @override
  String get themeModeLight => 'Hell';

  @override
  String get themeModeDark => 'Dunkel';

  @override
  String get iconStyle => 'Symbolstil';

  @override
  String get iconStyleDesktop => 'Desktop';

  @override
  String get iconStyleMobile => 'Mobil';

  @override
  String get themeColor => 'Designfarbe';

  @override
  String get customThemeColor => 'Benutzerdefinierte Designfarbe';

  @override
  String get themeColorMikuTeal => 'Miku-Türkis';

  @override
  String get themeColorClassicBlue => 'Klassisches Blau';

  @override
  String get themeColorIrisPurple => 'Irisviolett';

  @override
  String get themeColorViolet => 'Violett';

  @override
  String get themeColorSakuraPink => 'Kirschblütenrosa';

  @override
  String get themeColorCoralOrange => 'Korallenorange';

  @override
  String get themeColorAmberGold => 'Bernsteingold';

  @override
  String get themeColorForestGreen => 'Waldgrün';

  @override
  String get themeColorAuroraCyan => 'Polarlichzyan';

  @override
  String get themeColorCrimsonRed => 'Karmesinrot';

  @override
  String get themeColorSlateGrey => 'Schiefergrau';

  @override
  String get immersiveTabBar => 'Immersive Navigationsleiste';

  @override
  String get immersiveTabBarDescription =>
      'Blendet die untere Navigationsleiste auf der Wiedergabeseite aus, um Platz zu schaffen';

  @override
  String get collapseButtonsInLandscapeLyrics =>
      'Schaltflächen im Querformat-Songtext-Modus einklappen';

  @override
  String get collapseButtonsInLandscapeLyricsDescription =>
      'Klappt die 7-Schaltflächen-Zeile ein, richtet den Titel links aus und fügt rechte Aktionstasten im Querformat-Songtext-Modus hinzu';

  @override
  String get expandPortraitLyricsControlsOnScroll =>
      'Bedienelemente beim Scrollen im Hochformat-Songtextmodus erweitern';

  @override
  String get expandPortraitLyricsControlsOnScrollDescription =>
      'Bedienelemente und Fortschrittsbalken beim Scrollen von Songtexten im Hochformat erweitern';

  @override
  String get floatingDockScrollCollapse => 'Dock beim Scrollen einklappen';

  @override
  String get floatingDockScrollCollapseDescription =>
      'Klappt das schwebende Dock beim Scrollen nach unten zu einem einzeiligen Mini-Player zusammen und klappt es beim Scrollen nach oben oder am Anfang bzw. Ende der Liste wieder aus. Deaktiviert bleibt das Dock immer vollständig ausgeklappt.';

  @override
  String get sampleStride => 'Abtastschritt';

  @override
  String get sampleStrideDescription =>
      'Größere Werte scannen schneller, aber mit geringerer Wellenformgenauigkeit (Standard: 4)';

  @override
  String get waveformSegments => 'Wellenform-Segmente';

  @override
  String get waveformSegmentsDescription =>
      'Anzahl der Wellenbalken zur Anzeige (Standard: 80)';

  @override
  String get showDeveloperOptions => 'Entwickleroptionen anzeigen';

  @override
  String get playbackBackground => 'Wiedergabe-Hintergrund';

  @override
  String get playbackRadialGradient => 'Mittlerer Dunkelverlauf';

  @override
  String get blurIntensity => 'Unschärfe-Intensität';

  @override
  String get blurredArtwork => 'Unscharfes Cover (Standard)';

  @override
  String get dynamicMesh => 'Dynamisches Mesh';

  @override
  String get dynamicMeshV2 => 'Dynamisches Mesh v2';

  @override
  String get meshFlowEdgeStyle => 'Mesh-Kantenstil';

  @override
  String get meshFlowEdgeStyleRandom => 'Zufällig abwechselnd';

  @override
  String get meshFlowEdgeStyleSoft => 'Sanft & diffundiert';

  @override
  String get meshFlowEdgeStyleSharp => 'Scharf & prismatisch';

  @override
  String get solidColor => 'Einfarbig';

  @override
  String get customImage => 'Benutzerdefiniertes Bild';

  @override
  String get blendedArtwork => 'Verschmolzenes Cover';

  @override
  String get blendedArtworkRequirementHint =>
      'Aktiv in breiten Querformatfenstern auf dem Desktop sowie im ungeteilten Vollbild auf breiten Mobilbildschirmen. Andernfalls wird automatisch auf das unscharfe Cover zurückgefallen.';

  @override
  String get presetColors => 'Voreingestellte Farben';

  @override
  String get customColor => 'Benutzerdefinierte Farbe';

  @override
  String get uploadImage => 'Bild auswählen';

  @override
  String get normalOpacity => 'Normale Dunkelschicht-Deckkraft';

  @override
  String get autoDarkLayer => 'Automatische Dunkelschicht';

  @override
  String get autoDarkLayerDesc =>
      'Dunkelschicht automatisch an die Hintergrundhelligkeit anpassen';

  @override
  String get lyricsOpacity => 'Text-Dunkelschicht-Deckkraft';

  @override
  String get chooseImageError => 'Fehler beim Auswählen des Bildes';

  @override
  String get noImageSelected => 'Kein Bild ausgewählt';

  @override
  String get unknown => 'Unbekannt';

  @override
  String get playlistModeSingle => 'Einzeltitel';

  @override
  String get playlistModeSingleLoop => 'Einzeltitel wiederholen';

  @override
  String get playlistModeQueue => 'Wiedergabeliste';

  @override
  String get playlistModeQueueLoop => 'Wiedergabeliste wiederholen';

  @override
  String get playlistModeAutoQueueLoop => 'Auto-Wiedergabeliste wiederholen';

  @override
  String get visualizer => 'Visualizer';

  @override
  String get previous => 'Vorheriger';

  @override
  String get next => 'Nächster';

  @override
  String get pause => 'Pause';

  @override
  String get autoMode => 'Automatikmodus';

  @override
  String get advancedOptions => 'Erweiterte Optionen';

  @override
  String get spectrumQuantity => 'Spektrum-Anzahl';

  @override
  String get speed => 'Geschwindigkeit';

  @override
  String get quantityHigh => 'Hoch';

  @override
  String get quantityMedium => 'Mittel';

  @override
  String get quantityLow => 'Niedrig';

  @override
  String get speedFast => 'Schnell';

  @override
  String get speedMedium => 'Mittel';

  @override
  String get speedSlow => 'Langsam';

  @override
  String get portraitFrequencyGroups => 'Spektrum-Anzahl Hochformat';

  @override
  String get landscapeFrequencyGroups => 'Spektrum-Anzahl Querformat';

  @override
  String get portraitGap => 'Abstand Hochformat';

  @override
  String get landscapeGap => 'Abstand Querformat';

  @override
  String get enableWaveformProgressBar =>
      'Wellenform-Fortschrittsbalken aktivieren';

  @override
  String get enableWaveformProgressBarDescription =>
      'Gesamte Song-Wellenform anstelle des Standardschiebereglers verwenden';

  @override
  String get playbackElementsGroup => 'Oberflächenelemente';

  @override
  String get progressBarStyle => 'Fortschrittsbalken-Stil';

  @override
  String get progressBarStyleDescription =>
      'Wählen Sie den Anzeigestil des Wiedergabe-Fortschrittsbalkens';

  @override
  String get progressBarStyleStandard => 'Standard-Schieberegler';

  @override
  String get progressBarStyleFullWaveform => 'Gesamte Wellenform';

  @override
  String get progressBarStyleScrollingWaveform => 'Scrollende Wellenform';

  @override
  String get showPlaybackAudioInfo => 'Audio-Spezifikationen anzeigen';

  @override
  String get showPlaybackAudioInfoDescription =>
      'Format, Samplerate und Bitrate unter der Wiedergabesteuerung anzeigen';

  @override
  String get showSongRating => 'Songbewertung anzeigen';

  @override
  String get showSongRatingDescription =>
      'Sternebewertung unten links auf dem Cover der Wiedergabeseite anzeigen';

  @override
  String get playbackCoverDisplayMode => 'Cover-Anzeigemodus';

  @override
  String get playbackCoverDisplayModeDescription =>
      'Anpassung von Covern mit abweichendem Seitenverhältnis festlegen';

  @override
  String get playbackCoverDisplayModeContain => 'Vollständig anzeigen';

  @override
  String get playbackCoverDisplayModeCover => 'Zentriert zuschneiden';

  @override
  String get topDragHandleSectionTitle => 'Oberer Indikatorbalken';

  @override
  String get showPlaybackTopDragHandle => 'Oberen Ziehbalken anzeigen';

  @override
  String get showPlaybackTopDragHandleDescription =>
      'Den Griff zum Herunterziehen oben auf der Wiedergabeseite anzeigen';

  @override
  String get playbackStatusBarMode => 'Statusleiste in der Wiedergabe';

  @override
  String get playbackStatusBarModeDescription =>
      'Legt fest, wie sich die mobile obere Statusleiste auf der Wiedergabeseite verhält';

  @override
  String get playbackStatusBarLandscapeOnly => 'Nur im Querformat ausblenden';

  @override
  String get playbackStatusBarAlwaysHide => 'Immer ausblenden';

  @override
  String get playbackStatusBarAlwaysShow => 'Immer anzeigen';

  @override
  String get waveformLongPressSeekSpeed =>
      'Spulgeschwindigkeit bei langem Drücken';

  @override
  String get waveformLongPressSeekSpeedDescription =>
      'Wiedergabegeschwindigkeit beim Gedrückthalten der Wellenform-Leiste (×)';

  @override
  String get enableWaveformLongPressSeek =>
      'Wellenform-Vorspulen per langem Drücken aktivieren';

  @override
  String get enableWaveformLongPressSeekDescription =>
      'Zum Vorspulen die Wellenform-Leiste gedrückt halten';

  @override
  String get clearWaveformCache => 'Wellenform-Cache leeren';

  @override
  String get clearWaveformCacheDescription =>
      'Zwischengespeicherte Wellenformdaten aus der Datenbank löschen und neu berechnen';

  @override
  String get waveformCacheCleared => 'Wellenform-Cache geleert';

  @override
  String get storageAndCache => 'Speicher & Cache';

  @override
  String get remoteAudioCache => 'Remote-Audio-Cache';

  @override
  String get remoteAudioCacheDescription =>
      'Lokaler Cache für Navidrome- und WebDAV-Streaming & Vorabladen';

  @override
  String get remoteCacheLimit => 'Remote-Cache-Limit';

  @override
  String get remotePrefetchCount => 'Vorab geladene Remote-Titel';

  @override
  String get remotePrefetchCountDescription =>
      'Nachfolgende Remote-Titel in der Warteschlange für nahtloses Umschalten vorab herunterladen';

  @override
  String get clearRemoteCache => 'Remote-Cache leeren';

  @override
  String get remoteCacheCleared => 'Remote-Audio-Cache geleert';

  @override
  String get unlimited => 'Unbegrenzt';

  @override
  String get off => 'Aus';

  @override
  String get randomMode => 'Zufallsmodus';

  @override
  String get randomHistory => 'Zufallsverlauf';

  @override
  String get randomRange => 'Zufallsbereich';

  @override
  String get randomMethod => 'Zufallsmethode';

  @override
  String get currentQueue => 'Aktuelle Warteschlange';

  @override
  String get globalRange => 'Global (alle Playlists)';

  @override
  String get completeRandom => 'Vollständiger Zufall';

  @override
  String get shuffleRandom => 'Mischen';

  @override
  String get randomQueue => 'Zufalls-Warteschlange';

  @override
  String get notSelected => 'Keine Musik ausgewählt';

  @override
  String get saveTagsToFile => 'Tags in Datei speichern';

  @override
  String get saveCurrentTagsToFile =>
      'Tags des aktuellen Songs in Datei speichern';

  @override
  String get saveQueueTagsToFile =>
      'Alle Tags der Warteschlange in Datei speichern';

  @override
  String get tagsSaved => 'Tags erfolgreich gespeichert';

  @override
  String tagsSavedCount(Object count) {
    return 'Tags gespeichert ($count Songs)';
  }

  @override
  String get tagsSaveFailed => 'Fehler beim Speichern der Tags';

  @override
  String tagsSaveFailedCount(Object count) {
    return 'Fehler beim Speichern von $count Songs';
  }

  @override
  String unsupportedFormat(Object count) {
    return '$count Titel haben ein Format, das keine Tags schreiben kann';
  }

  @override
  String get unsupportedFormatSingle =>
      'Dieses Format unterstützt das Schreiben von Tags nicht';

  @override
  String get savingTags => 'Speichere Tags...';

  @override
  String get noModifiedTagsToSave => 'Keine geänderten Tags zu speichern';

  @override
  String get clearPlaylist => 'Liste leeren';

  @override
  String confirmClearPlaylist(String name) {
    return 'Möchten Sie wirklich alle Titel aus der Wiedergabeliste \"$name\" entfernen?';
  }

  @override
  String get copyTitle => 'Titel kopieren';

  @override
  String get transcodeAction => 'Transkodieren';

  @override
  String get transcodeSectionTitle => 'Audio-Transkodierung';

  @override
  String get transcodeSectionDescription =>
      'Standard-Ausgabeformat und Qualitätsvoreinstellung festlegen.';

  @override
  String get transcodeDefaultFormat => 'Standard-Ausgabeformat';

  @override
  String get transcodeDefaultQuality => 'Standard-Qualitätsvoreinstellung';

  @override
  String get transcodeTitle => 'Audio-Transkodierung';

  @override
  String transcodeSongCount(int count) {
    return '$count Songs';
  }

  @override
  String transcodeCompletedCount(int count) {
    return '$count Transkodierungsaufgaben abgeschlossen';
  }

  @override
  String transcodeCompletedWithFailures(int success, int total, int failed) {
    return '$success/$total Aufgaben abgeschlossen, $failed fehlgeschlagen';
  }

  @override
  String get transcodeFailedGeneric => 'Transkodierung fehlgeschlagen';

  @override
  String get transcodePreparing => 'Transkodierung wird vorbereitet...';

  @override
  String transcodeProgress(int current, int total) {
    return 'Transkodiere $current/$total';
  }

  @override
  String get transcoding => 'Transkodierung läuft...';

  @override
  String get startTranscode => 'Transkodierung starten';

  @override
  String transcodeEngine(Object engine) {
    return 'Engine: $engine';
  }

  @override
  String get transcodeUsingSystemFfmpeg =>
      'Verwende ffmpeg aus dem System-PATH.';

  @override
  String transcodeUsingCustomFfmpeg(Object path) {
    return 'Verwende benutzerdefiniertes ffmpeg: $path';
  }

  @override
  String get transcodeFormat => 'Ausgabeformat';

  @override
  String get transcodeQualityPreset => 'Qualitätsvoreinstellung';

  @override
  String get transcodeQualityLow => 'Niedrig';

  @override
  String get transcodeQualityMedium => 'Mittel';

  @override
  String get transcodeQualityHigh => 'Hoch';

  @override
  String get transcodeQualityExtreme => 'Höchste';

  @override
  String get transcodeLosslessPresetHint =>
      'Dieses verlustfreie Format verwendet keine Qualitätsstufen oder Bitratenmodi.';

  @override
  String get transcodeAdvancedOptions => 'Erweiterte Optionen';

  @override
  String get transcodeAdvancedCustomized =>
      'Erweiterte Parameter wurden manuell geändert';

  @override
  String get transcodeAdvancedFollowingPreset =>
      'Erweiterte Parameter folgen der aktuellen Voreinstellung';

  @override
  String get transcodeLosslessAdvancedHint =>
      'Dieses verlustfreie Format behält nur quellbezogene Optionen bei.';

  @override
  String get transcodeBitRateInvalid => 'Gültige Bitrate eingeben';

  @override
  String get transcodeBitRate => 'Bitrate';

  @override
  String get transcodeBitRateMode => 'Bitratenmodus';

  @override
  String get transcodeEncodingEngine => 'Codierungs-Engine';

  @override
  String get transcodeSystemEncoder => 'Media3 (System)';

  @override
  String get transcodeFfmpegRustEncoder => 'FFmpeg (Rust)';

  @override
  String get transcodeAacEncoder => 'AAC-Encoder';

  @override
  String get transcodeSampleRate => 'Abtastrate';

  @override
  String get transcodeChannels => 'Kanäle';

  @override
  String get transcodeResetToPreset =>
      'Auf aktuelle Voreinstellung zurücksetzen';

  @override
  String get transcodeResetLosslessOptions =>
      'Verlustfreie Optionen zurücksetzen';

  @override
  String get transcodeOutputDirectory => 'Ausgabeverzeichnis';

  @override
  String get transcodeOutputPreview => 'Vorschau';

  @override
  String get transcodeChooseDirectory => 'Verzeichnis auswählen';

  @override
  String get transcodeUseSourceDirectory => 'Quellverzeichnis verwenden';

  @override
  String get transcodeKeepSource => 'Quelldatei behalten';

  @override
  String get transcodeMono => 'Mono';

  @override
  String get transcodeStereo => 'Stereo';

  @override
  String get openFolderLocation => 'Ordnerspeicherort öffnen';

  @override
  String get songTagsSavedToSourceFileAndApp =>
      'Song-Tags in Quelldatei und App gespeichert';

  @override
  String get songTagsSavedToApp => 'Song-Tags in der App gespeichert';

  @override
  String get durationZero => '0:00';

  @override
  String get generateLyrics => 'Songtext generieren';

  @override
  String get generateTimeline => 'Zeitachse generieren';

  @override
  String get convertToKaraoke => 'In Wort-für-Wort-Songtext umwandeln';

  @override
  String get queueGenerateLyrics => 'Generierung einreihen';

  @override
  String get pauseAutoScroll => 'Automatisches Scrollen anhalten';

  @override
  String get resumeAutoScroll => 'Automatisches Scrollen fortsetzen';

  @override
  String get returnToCurrentLine => 'Zur aktuellen Zeile zurückkehren';

  @override
  String get translateLyrics => 'Songtext übersetzen';

  @override
  String get switchTranslationLanguage => 'Übersetzungssprache wechseln';

  @override
  String get translateToOtherLanguage => 'In eine andere Sprache übersetzen…';

  @override
  String get translationFollowGlobalSetting => 'Globale Einstellung verwenden';

  @override
  String get clearLyricsCache => 'Aktuellen Songtext-Cache leeren';

  @override
  String get clearTranslationCache => 'Aktuellen Übersetzungs-Cache leeren';

  @override
  String get requery => 'Erneut abfragen';

  @override
  String get sleepTimerTitle => 'Sleep-Timer';

  @override
  String get sleepTimerDescription =>
      'Countdown auswählen. Die Wiedergabe wird nach Ablauf pausiert.';

  @override
  String get sleepTimerRunningTitle => 'Sleep-Timer läuft';

  @override
  String get sleepTimerRunningDescription =>
      'Die Wiedergabe wird nach Ablauf des Countdowns automatisch pausiert.';

  @override
  String get sleepTimerStopAfterCurrentSong => 'Nach dem letzten Titel stoppen';

  @override
  String get remainingTime => 'Verbleibende Zeit';

  @override
  String get startCountdown => 'Countdown starten';

  @override
  String get end => 'Ende';

  @override
  String get equalizer => 'Equalizer';

  @override
  String get equalizerEnabledStatus => 'High-Fidelity-Anpassung aktiviert';

  @override
  String get equalizerDisabledStatus => 'Deaktiviert';

  @override
  String get eqPresetFlat => 'Linear';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetVocal => 'Gesang';

  @override
  String get eqPresetBassBoost => 'Bass-Verstärkung';

  @override
  String get eqPresetElectronic => 'Elektronisch';

  @override
  String get eqPresetJazz => 'Jazz';

  @override
  String get eqPresetClassical => 'Klassik';

  @override
  String get eqPresetAcoustic => 'Akustisch';

  @override
  String get eqPresetDance => 'Dance';

  @override
  String get eqPresetHifi => 'Hi-Fi';

  @override
  String get eqPresets => 'Equalizer-Voreinstellungen';

  @override
  String get customPresets => 'Benutzerdefinierte Voreinstellungen';

  @override
  String get builtInPresets => 'Integrierte Voreinstellungen';

  @override
  String get saveAsPreset => 'Als Voreinstellung speichern';

  @override
  String get saveCurrentAsPreset =>
      'Aktuelle Einstellung als neue Voreinstellung speichern';

  @override
  String get enterPresetName => 'Voreinstellungsnamen eingeben';

  @override
  String get presetName => 'Voreinstellungsname';

  @override
  String get presetNameAlreadyExists => 'Voreinstellungsname existiert bereits';

  @override
  String get presetNameCannotBeEmpty =>
      'Voreinstellungsname darf nicht leer sein';

  @override
  String get presetSaved => 'Voreinstellung gespeichert';

  @override
  String get updatePreset => 'Voreinstellung aktualisieren';

  @override
  String get presetUpdated => 'Voreinstellung aktualisiert';

  @override
  String get renamePreset => 'Voreinstellung umbenennen';

  @override
  String get presetRenamed => 'Voreinstellung umbenannt';

  @override
  String get saveAsNewPreset => 'Als neue Voreinstellung speichern';

  @override
  String get updateWithCurrentSettings =>
      'Mit aktuellen Einstellungen überschreiben';

  @override
  String get modified => 'Geändert';

  @override
  String get deletePreset => 'Voreinstellung löschen';

  @override
  String get deletePresetConfirm =>
      'Möchten Sie diese Voreinstellung wirklich löschen?';

  @override
  String get custom => 'Benutzerdefiniert';

  @override
  String get noCustomPresets =>
      'Noch keine benutzerdefinierten Voreinstellungen';

  @override
  String get savePresetPrompt =>
      'Aktuelle EQ-Bänder, Bass-Anhebung und Vorverstärkung speichern';

  @override
  String get effects => 'Effekte';

  @override
  String get playbackSpeed => 'Wiedergabegeschwindigkeit';

  @override
  String get playbackSpeedLimit5x => '5x Geschwindigkeitsbegrenzung';

  @override
  String get normal => 'Normal';

  @override
  String get bassBoost => 'Bass-Anhebung';

  @override
  String get preampGain => 'Vorverstärkung';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get close => 'Schließen';

  @override
  String get timelineAdjustmentTitle => 'Zeitachse manuell anpassen';

  @override
  String get timelineAdjustmentDescription =>
      'Nach rechts ziehen verzögert den Text, nach links beschleunigt ihn.';

  @override
  String timelineOffsetEarlier(Object seconds) {
    return '${seconds}s früher';
  }

  @override
  String timelineOffsetLater(Object seconds) {
    return '${seconds}s später';
  }

  @override
  String get timelineOffsetCurrent => 'Aktuelle Verschiebung: 0,0 s';

  @override
  String get timelineMaxRangeLabel => 'Max. Bereich (s)';

  @override
  String get timelineApplyToLyrics => 'In Songtext speichern';

  @override
  String get timelineAppliedToLyrics =>
      'Versatz in den Songtext geschrieben und auf 0 zurückgesetzt';

  @override
  String get enterAcoustidApiKeyTitle => 'AcoustID-API-Schlüssel eingeben';

  @override
  String get acoustidApiKeyDescription =>
      'Für Audio-Fingerprinting. Bei Leerung wird der integrierte Schlüssel wiederhergestellt.';

  @override
  String get acoustidApiKeyHint => 'AcoustID-API-Schlüssel einfügen';

  @override
  String get apiKey => 'API-Schlüssel';

  @override
  String get save => 'Speichern';

  @override
  String get enterLyricsTitle => 'Songtext eingeben';

  @override
  String get lyricsInputHint =>
      'Songtext hier einfügen oder eingeben. Mehrzeiliger Text wird unterstützt.';

  @override
  String get enterGoogleAiStudioApiKeyTitle =>
      'Google AI Studio-API-Schlüssel eingeben';

  @override
  String get googleAiStudioApiKeyDescription =>
      'Wird für Songtext-Generierung, Zeitachse und Übersetzung verwendet.';

  @override
  String get pasteGoogleAiStudioApiKey =>
      'Google AI Studio-API-Schlüssel einfügen';

  @override
  String get enterOpenRouterApiKeyTitle => 'OpenRouter-API-Schlüssel eingeben';

  @override
  String get openRouterApiKeyDescription =>
      'Für OpenRouter-Songtext-Generierung, Zeitachsen-Generierung und Songtext-Übersetzung.';

  @override
  String get pasteOpenRouterApiKey => 'OpenRouter-API-Schlüssel einfügen';

  @override
  String get enterGeminiApiKeyTitle => 'Gemini-API-Schlüssel eingeben';

  @override
  String get geminiApiKeyDescription =>
      'Wird für die Songtext-Übersetzung verwendet.';

  @override
  String get pasteGeminiApiKey => 'Gemini-API-Schlüssel einfügen';

  @override
  String get testConnection => 'Verbindung testen';

  @override
  String get enterApiKey => 'Bitte einen API-Schlüssel eingeben.';

  @override
  String get testingConnection => 'Verbindung wird getestet...';

  @override
  String get getKey => 'Schlüssel besorgen';

  @override
  String get editTagsAction => 'Tags bearbeiten';

  @override
  String get editSongTagsTitle => 'Song-Tags bearbeiten';

  @override
  String get changeArtwork => 'Cover ändern';

  @override
  String get chooseFromPhotos => 'Aus Fotos auswählen';

  @override
  String get chooseFromFiles => 'Aus Dateien auswählen';

  @override
  String get clearArtwork => 'Cover entfernen';

  @override
  String get exportArtwork => 'Cover exportieren';

  @override
  String get exportArtworkSuccess => 'Cover erfolgreich exportiert';

  @override
  String get exportArtworkFailed => 'Cover-Export fehlgeschlagen';

  @override
  String get importArtwork => 'Cover importieren';

  @override
  String get importArtworkSuccess => 'Cover erfolgreich importiert';

  @override
  String get importArtworkFailed => 'Cover konnte nicht importiert werden';

  @override
  String get editSongTagsDescription =>
      'Änderungen werden in die Quelldatei geschrieben; kann das Format nicht geschrieben werden, werden sie nur in der App gespeichert.';

  @override
  String get artistLabel => 'Künstler';

  @override
  String get albumArtistLabel => 'Album-Künstler';

  @override
  String get albumLabel => 'Album';

  @override
  String get trackNumberLabel => 'Titelnummer';

  @override
  String get trackNumberMustBeInteger =>
      'Die Titelnummer muss eine ganze Zahl sein';

  @override
  String get genreLabel => 'Genre';

  @override
  String get yearLabel => 'Jahr';

  @override
  String get yearMustBeInteger => 'Das Jahr muss eine ganze Zahl sein';

  @override
  String get genresSeparatorHint => 'Mehrere Genres durch Kommas trennen';

  @override
  String get leaveBlankKeepsCurrentValue =>
      'Leer lassen, um dieses Feld zu leeren';

  @override
  String get currentFileFormatCannotWriteBack =>
      'Dieses Dateiformat unterstützt das Zurückschreiben in die Quelldatei nicht.';

  @override
  String get leaveBlankDoesNotClearOriginalValue =>
      'Hinweis: Ein leeres Feld löscht seinen Wert.';

  @override
  String get saveToApp => 'In App speichern';

  @override
  String get saveToSourceFileAndApp => 'In Quelldatei und App speichern';

  @override
  String get saveToSourceFileFailed =>
      'Fehler beim Speichern in der Quelldatei. Prüfen Sie, ob das Format Schreibzugriff unterstützt.';

  @override
  String get fileOccupiedByOtherApp =>
      'Die Datei wird von einer anderen App verwendet';

  @override
  String get saveFailed =>
      'Speichern fehlgeschlagen. Bitte später erneut versuchen.';

  @override
  String get batchEditSongTagsTitle => 'Song-Tags stapelweise bearbeiten';

  @override
  String get batchEditSongTagsDescription =>
      'Änderungen werden in die Quelldateien geschrieben; kann ein Format nicht geschrieben werden, werden sie nur in der App gespeichert. Felder mit <keep> behalten ihren ursprünglichen Wert.';

  @override
  String get keepFieldHint =>
      'Tipp: Felder mit <keep> behalten ihren ursprünglichen Wert.';

  @override
  String get multipleArtworkKeep => 'Individuelle Cover behalten';

  @override
  String tagSavePartiallyWritten(int written, int appOnly) {
    return '$written in Quelldateien geschrieben, $appOnly nur in der App gespeichert';
  }

  @override
  String batchSongTagsSavedToApp(int count) {
    return 'Tags für $count Titel in App gespeichert';
  }

  @override
  String batchSongTagsSavedToSourceFileAndApp(int count) {
    return 'Tags für $count Titel in Quelldateien und App gespeichert';
  }

  @override
  String apiKeySaved(Object provider) {
    return '$provider-API-Schlüssel gespeichert';
  }

  @override
  String get apiKeySavedAcoustid => 'AcoustID-API-Schlüssel gespeichert';

  @override
  String get generalSectionTitle => 'Oberfläche & Verhalten';

  @override
  String get generalSectionDescription =>
      'Konfigurieren Sie Erscheinungsbild, Wiedergabeinteraktionen und Fenster-Systemverhalten.';

  @override
  String get uiAppearanceGroup => 'Erscheinungsbild & Anzeige';

  @override
  String get playbackBehaviorGroup => 'Wiedergabe & Interaktion';

  @override
  String get systemWindowBehaviorGroup => 'Fenster- & Systemverhalten';

  @override
  String get interfaceLanguage => 'Oberflächensprache';

  @override
  String get interfaceLanguageDescription =>
      'Wählen Sie die Anzeigesprache der Anwendung.';

  @override
  String get scanSectionTitle => 'Scannen';

  @override
  String get scanSectionDescription =>
      'Diese Optionen steuern, wie der Mediathek-Scan Audiodateien behandelt.';

  @override
  String get skipShortAudioDuringScan =>
      'Kurze Audiodateien beim Scannen überspringen';

  @override
  String get skipShortAudioDuringScanDescription =>
      'Audio kürzer als der Schwellenwert wird nicht zur Mediathek hinzugefügt.';

  @override
  String get shortAudioScanThreshold => 'Schwellenwert für kurze Audiodateien';

  @override
  String get shortAudioScanThresholdDescription =>
      'Dateien kürzer als diese Dauer werden übersprungen.';

  @override
  String shortAudioScanThresholdValue(Object seconds) {
    return '$seconds s';
  }

  @override
  String get shortcutSettingsTitle => 'Benutzerdefinierte Tastenkürzel';

  @override
  String get shortcutSettingsDescription =>
      'Klicken Sie, um Tastenkürzel für Player-Aktionen neu zu belegen.';

  @override
  String get shortcutPhysicalKeyboardHint =>
      'Tastenkürzel sind für externe physische Tastaturen gedacht (z. B. Bluetooth oder Magic Keyboard).';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get done => 'Fertig';

  @override
  String get lyricsSectionTitle => 'Songtexte';

  @override
  String get lyricsSectionDescription =>
      'Anzeige, Desktop-Songtexte, Speicherung, Sicherungen und KI-Songtextdienste konfigurieren.';

  @override
  String get lyricsTranslationTargetLanguageLabel => 'Übersetzungszielsprache';

  @override
  String get lyricsTranslationTargetLanguageDescription =>
      'Standardmäßig der Systemsprache folgen oder manuell auswählen.';

  @override
  String get lyricsSaveMethodLabel => 'Speicherort für Songtexte';

  @override
  String get lyricsSaveMethodDescription =>
      'Wählen Sie, wo Songtexte beim Schreiben gespeichert werden.';

  @override
  String get lyricsSaveMethodOriginal => 'Wie Quelle';

  @override
  String get lyricsSaveMethodEmbedded => 'Eingebettet';

  @override
  String get lyricsSaveMethodLrcFile => 'LRC-Datei';

  @override
  String get lyricsStyleLabel => 'Songtext-Stil';

  @override
  String get lyricsStyleDescription =>
      'Wählen Sie den Anzeigestil für das Songtext-Panel.';

  @override
  String get lyricsStyleTraditional => 'Traditionell';

  @override
  String get lyricsStyleApple => 'Fokus Zeile für Zeile';

  @override
  String get lyricsLatinFontLabel => 'Songtext-Schriftart (Lateinisch)';

  @override
  String get lyricsLatinFontDescription =>
      'Schriftart für lateinische Zeichen, Zahlen und Symbole in Songtexten festlegen.';

  @override
  String get lyricsCjkFontLabel => 'Songtext-Schriftart (Chinesisch/CJK)';

  @override
  String get lyricsCjkFontDescription =>
      'Schriftart für chinesische/CJK-Zeichen in Songtexten festlegen.';

  @override
  String get customFontOption => 'Benutzerdefinierte Schriftart...';

  @override
  String get customFontDialogTitle => 'Schriftartnamen eingeben';

  @override
  String get customFontDialogHint => 'z. B. LXGW WenKai, Inter, Fira Code';

  @override
  String get selectLyricsFont => 'Songtext-Schriftart auswählen';

  @override
  String get systemFonts => 'Systemschriftarten';

  @override
  String get recommendedFonts => 'Empfohlen';

  @override
  String get cjkFonts => 'CJK-Schriftarten';

  @override
  String get latinFonts => 'Lateinische Schriftarten';

  @override
  String get allFonts => 'Alle Schriftarten';

  @override
  String get searchFontHint => 'Schriftart suchen...';

  @override
  String get lyricsFontPreview => 'Schriftart-Vorschau';

  @override
  String get defaultFontOption => 'Standard (Systemstandard)';

  @override
  String get importFontFile => 'Schriftartdatei importieren';

  @override
  String get importedFonts => 'Importierte Schriftarten';

  @override
  String get noImportedFontsHint =>
      'Keine Schriftarten importiert. Tippen Sie unten, um .ttf / .otf Dateien zu importieren.';

  @override
  String deleteFontConfirm(String name) {
    return 'Möchten Sie die Schriftart \"$name\" wirklich löschen?';
  }

  @override
  String get fontImportSuccess => 'Schriftart erfolgreich importiert';

  @override
  String get fontImportFailed => 'Fehler beim Importieren der Schriftart';

  @override
  String get resumeLyricsSync => 'Synchronisierung fortsetzen';

  @override
  String get followSystemLanguage => 'System folgen';

  @override
  String get autoSwitchLyricsProvider => 'Automatischer Anbieterwechsel';

  @override
  String get autoSwitchLyricsProviderEnabledDesc =>
      'Google AI Studio wird zuerst versucht. Wenn sowohl das Haupt- als auch das Ausweichmodell mit 429- oder 5xx-Fehlern fehlschlagen, wechselt die App automatisch zu OpenRouter und versucht es weiter.';

  @override
  String get autoSwitchLyricsProviderDisabledDesc =>
      'Sie müssen die API-Schlüssel für Google AI Studio und OpenRouter eingeben, bevor der automatische Wechsel aktiviert werden kann.';

  @override
  String get lyricsAiProviderTitle => 'KI-Anbieter für Songtexte';

  @override
  String get lyricsAiProviderDescription =>
      'Betrifft nur die Generierung von Songtexten und Zeitachsen. Übersetzung verwendet immer Google AI Studio.';

  @override
  String get googleAiStudioApiKeySaved =>
      'Google AI Studio-API-Schlüssel gespeichert';

  @override
  String get googleAiStudioApiKeyMissing =>
      'Kein Google AI Studio-API-Schlüssel gespeichert. Sie werden daran erinnert.';

  @override
  String get openRouterApiKeySaved => 'OpenRouter-API-Schlüssel gespeichert';

  @override
  String get openRouterApiKeyMissing =>
      'Kein OpenRouter-API-Schlüssel gespeichert. Sie werden daran erinnert.';

  @override
  String get apiKeySavedStatus => 'Gespeichert';

  @override
  String get apiKeyMissingStatus => 'Nicht ausgefüllt';

  @override
  String get platformApiKeysSectionTitle => 'Plattform-API-Schlüssel';

  @override
  String get fill => 'Ausfüllen';

  @override
  String get modify => 'Ändern';

  @override
  String get geminiModelsSectionTitle => 'Modell auswählen';

  @override
  String get geminiModelsSectionDescription =>
      'Diese Modelle werden für die Generierung von Songtexten, Zeitachsen und Übersetzung verwendet.';

  @override
  String get primaryModelLabel => 'Primäres Modell';

  @override
  String get backupModelLabel => 'Backup-Modell';

  @override
  String get translationModelLabel => 'Übersetzungsmodell';

  @override
  String get fetching => 'Abrufen...';

  @override
  String get fetchModelList => 'Modellliste abrufen';

  @override
  String get restoreDefault => 'Standard wiederherstellen';

  @override
  String get acoustidSectionTitle => 'Audio-Fingerprinting';

  @override
  String get acoustidApiKeyTitle => 'AcoustID-API-Schlüssel';

  @override
  String get acoustidApiKeyHelp =>
      'AcoustID wird für Audio-Fingerprinting verwendet. Wir empfehlen Ihren eigenen API-Schlüssel.';

  @override
  String get acoustidApiKeySaved => 'AcoustID-API-Schlüssel gespeichert';

  @override
  String get acoustidApiKeyDefault =>
      'Der integrierte Schlüssel wird verwendet. Ersetzen Sie ihn durch Ihren eigenen.';

  @override
  String get applyForApiKey =>
      'API-Schlüssel beantragen: https://acoustid.org/new-application';

  @override
  String get queueTabBarFavoriteAdded => 'Zu Favoriten hinzugefügt';

  @override
  String get queueTabBarFavoriteRemoved => 'Aus Favoriten entfernt';

  @override
  String get tagCompletion => 'Tag-Vervollständigung';

  @override
  String get tagCompletionDescription =>
      'Tags mit AcoustID- und MusicBrainz-Ergebnissen abgleichen';

  @override
  String get goToSettings => 'Zu den Einstellungen';

  @override
  String get searchReleaseTitles => 'Veröffentlichungstitel suchen';

  @override
  String get closeSearch => 'Suche schließen';

  @override
  String get refreshResults => 'Ergebnisse aktualisieren';

  @override
  String get filterMusicBrainzReleaseTitle =>
      'MusicBrainz-Veröffentlichungstitel filtern';

  @override
  String get clearSearch => 'Suche zurücksetzen';

  @override
  String get localTitle => 'Lokaler Titel';

  @override
  String get queryConditions => 'Abfragebedingungen';

  @override
  String get musicBrainzLoading => 'MusicBrainz wird geladen';

  @override
  String get musicBrainzLoadingWithResults =>
      'Vorhandene Ergebnisse bleiben im Bereich';

  @override
  String get musicBrainzLoadingHint => 'Bitte warten';

  @override
  String get musicBrainzQueryFailed => 'MusicBrainz-Abfrage fehlgeschlagen';

  @override
  String get musicBrainzNetworkErrorHint =>
      'Die Anfrage ist fehlgeschlagen, meist aufgrund von Netzwerkproblemen oder Zeitüberschreitung.';

  @override
  String get musicBrainzFilteredEmptyHint =>
      'Keine Veröffentlichungstitel mit diesem Schlüsselwort unter den aktuellen Filtern.';

  @override
  String get musicBrainzEmptyHint =>
      'MusicBrainz hat keine verwendbaren Ergebnisse zurückgegeben. Versuchen Sie, die Filter zu lockern.';

  @override
  String get musicBrainzEmptyMoreCompleteHint =>
      'Später erneut versuchen oder prüfen, ob die Titel-/Künstlerinformationen vollständiger sind.';

  @override
  String get retry => 'Wiederholen';

  @override
  String get noMatchingRelease => 'Keine passende Veröffentlichung gefunden';

  @override
  String get noMatchingResults => 'Keine passenden Ergebnisse';

  @override
  String get networkConnectionFailed => 'Netzwerkverbindung fehlgeschlagen';

  @override
  String get searchAgain => 'Erneut suchen';

  @override
  String get acoustidRecognitionRecords => 'AcoustID-Erkennungsdatensätze';

  @override
  String get musicBrainzRecordings => 'MusicBrainz-Aufnahmen';

  @override
  String get noExpandableReleaseGroups =>
      'Keine erweiterbaren Veröffentlichungsgruppen';

  @override
  String get noExpandableReleases => 'Keine erweiterbaren Veröffentlichungen';

  @override
  String get noMatchingResultHint =>
      'Später erneut versuchen oder Informationen prüfen.';

  @override
  String releaseCountLabel(int count) {
    return '$count Veröffentlichungsversionen';
  }

  @override
  String recordingCountLabel(int count) {
    return '$count Aufnahmen';
  }

  @override
  String trackCountShort(int count) {
    return '$count Titel';
  }

  @override
  String scoreLabel(int score) {
    return 'Punktzahl $score';
  }

  @override
  String matchScoreLabel(int score) {
    return 'Übereinstimmung $score%';
  }

  @override
  String get editQueryCondition => 'Abfragebedingung bearbeiten';

  @override
  String get enterNewQueryText => 'Neuen Abfragetext eingeben';

  @override
  String get durationLabel => 'Dauer';

  @override
  String get customShortcuts => 'Benutzerdefinierte Tastenkürzel';

  @override
  String get pressShortcutCombo => 'Tastenkombination drücken';

  @override
  String get clickToRecord => 'Klicken zum Festlegen';

  @override
  String get searchingLyrics => 'Songtexte suchen';

  @override
  String get noLyrics => 'Noch keine Songtexte';

  @override
  String get providerLabel => 'Anbieter';

  @override
  String get modelLabel => 'Modell';

  @override
  String get unspecified => 'Nicht angegeben';

  @override
  String targetTimeLabel(String duration) {
    return 'Zielzeit $duration';
  }

  @override
  String get songDeletedSkipped => 'Song gelöscht, übersprungen';

  @override
  String get songDeleted => 'Song gelöscht';

  @override
  String get songCorruptedSkipped => 'Song beschädigt, übersprungen';

  @override
  String get songCorrupted => 'Song beschädigt';

  @override
  String get lyricsTaskUploading => 'Hochladen';

  @override
  String get lyricsTaskWaiting => 'Warten';

  @override
  String get lyricsTaskRequesting => 'Anfrage läuft';

  @override
  String get lyricsTaskGenerating => 'Generieren';

  @override
  String get lyricsTaskRetrying => 'Wiederholen';

  @override
  String get lyricsTaskProcessing => 'Verarbeitung';

  @override
  String get unknownModel => 'Unbekanntes Modell';

  @override
  String selectedFolders(int count) {
    return '$count Ordner ausgewählt';
  }

  @override
  String foldersDeleted(int count) {
    return '$count Ordner gelöscht';
  }

  @override
  String get persistentAccessDenied =>
      'Zugriff auf diesen Ordner konnte nicht gespeichert werden. Bitte erneut auswählen.';

  @override
  String get folderAddFailed => 'Ordner konnte nicht hinzugefügt werden';

  @override
  String get sleepTimer => 'Sleep-Timer';

  @override
  String sleepTimerRemaining(Object duration) {
    return 'Sleep-Timer $duration';
  }

  @override
  String get unknownArtistOrAlbum => 'Unbekannt';

  @override
  String get pressAgainToExit => 'Erneut drücken, um die App zu beenden';

  @override
  String get tagCompletionSuccessWithCover =>
      'Tags vervollständigt und gespeichert, Cover heruntergeladen';

  @override
  String get tagCompletionSuccess => 'Tags vervollständigt und gespeichert';

  @override
  String get selectOnlineLyrics => 'Online-Songtexte auswählen';

  @override
  String get increaseLyricsFont => 'Schriftgröße vergrößern';

  @override
  String get decreaseLyricsFont => 'Schriftgröße verkleinern';

  @override
  String get restoreDefaultSize => 'Standardgröße wiederherstellen';

  @override
  String get adjustLyricsFont => 'Textgröße anpassen';

  @override
  String get searchingOnlineLyrics => 'Online-Songtexte suchen';

  @override
  String get onlineLyricsResults => 'Online-Songtext-Ergebnisse';

  @override
  String get untitledLyrics => 'Unbenannter Songtext';

  @override
  String get hasTimeline => 'Mit Zeitachse';

  @override
  String get viewLyricsDetails => 'Songtext-Details anzeigen';

  @override
  String get lyricsDetails => 'Songtext-Details';

  @override
  String get lyricsContent => 'Songtext-Inhalt';

  @override
  String get noLyricsContent => 'Kein Songtext-Inhalt';

  @override
  String get queryContentLabel => 'Inhalt';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get remoteCollectionDropFailed =>
      'Titel konnten nicht vom Remote-Server geladen werden. Prüfe Netzwerk oder Serverstatus.';

  @override
  String dropAddedSongs(int addedCount) {
    return '$addedCount Songs hinzugefügt';
  }

  @override
  String dropAddedSongsWithExisting(int addedCount, int existingCount) {
    return '$addedCount Songs hinzugefügt, $existingCount bereits vorhanden';
  }

  @override
  String get copyCover => 'Cover in Zwischenablage kopieren';

  @override
  String get copyCoverSuccess =>
      'Cover erfolgreich in die Zwischenablage kopiert';

  @override
  String get searchLyricsPlaceholder =>
      'Songtitel, Künstler oder Text eingeben';

  @override
  String get share => 'Teilen';

  @override
  String get windowsSettingsTitle => 'Windows-Einstellungen';

  @override
  String get fileAssociationTitle => 'Dateizuordnung';

  @override
  String get fileAssociationDescription =>
      'Musikformate (mp3, flac, wav...) dieser App zuordnen.';

  @override
  String get associateButton => 'Zuordnen';

  @override
  String get disassociateButton => 'Zuordnung aufheben';

  @override
  String get associationSuccess =>
      'Zuordnung erfolgreich! Falls Doppelklick nicht funktioniert, wählen Sie Vynody in den Standard-Apps.';

  @override
  String get disassociationSuccess => 'Dateizuordnung erfolgreich entfernt.';

  @override
  String associationFailed(Object error) {
    return 'Zuordnung fehlgeschlagen: $error';
  }

  @override
  String get onboardingTitle => 'Willkommen bei Vynody';

  @override
  String get onboardingSubtitle =>
      'Ein paar einfache Schritte, um Ihre Musikreise zu beginnen.';

  @override
  String onboardingProTrialBadge(int days) {
    return '$days Tage kostenloser Test aller Funktionen aktiviert';
  }

  @override
  String get onboardingProPurchasedBadge => 'Vynody Pro aktiviert';

  @override
  String get onboardingProExpiredBadge =>
      'Pro-Testphase abgelaufen · Grundfunktionen dauerhaft kostenlos';

  @override
  String get onboardingStepFileAssociation => 'Dateitypen zuordnen';

  @override
  String get onboardingFileAssociationDesc =>
      'Ordnen Sie Musikformate Vynody zu, um per Doppelklick abzuspielen.';

  @override
  String get onboardingFileAssociationTip =>
      'Nach der Zuordnung fordert das System Sie möglicherweise auf, eine Standard-App auszuwählen. Bitte wählen Sie \'Vynody\' aus der Liste und aktivieren Sie \'Immer diese App verwenden\'.';

  @override
  String get onboardingStepRootDirectory => 'Musikverzeichnis hinzufügen';

  @override
  String get onboardingRootDirectoryDesc =>
      'Wählen Sie den Ordner mit Ihrer Musik. Vynody erstellt automatisch Ihre Mediathek.';

  @override
  String get onboardingAndroidPermissionTip =>
      'Hinweis: Unter Android ist der Zugriff auf die Medienbibliothek erforderlich, um lokale Musik zu importieren und zu scannen. Beim Tippen auf [Ordner auswählen] wird nach der Berechtigung gefragt, bitte erlauben Sie diese.';

  @override
  String get onboardingSelectDirectory => 'Ordner auswählen';

  @override
  String get onboardingStepProgressBarStyle => 'Fortschrittsbalken-Stil';

  @override
  String get onboardingProgressBarStyleDesc =>
      'Wählen Sie Ihren bevorzugten Fortschrittsbalken-Stil für die Desktop-Wiedergabe.';

  @override
  String get onboardingProgressBarStyleFullWaveformDesc =>
      'Ideal für Breitbild. Gesamte Wellenform auf einen Blick mit Hover-Suchfunktion.';

  @override
  String get onboardingProgressBarStyleScrollingWaveformDesc =>
      'Dynamisch & immersiv. Wellenform scrollt sanft mit der Audiowiedergabe mit.';

  @override
  String get onboardingProgressBarStyleStandardDesc =>
      'Klassischer minimalistischer Schieberegler.';

  @override
  String get onboardingRecommendedTag => 'Empfohlen';

  @override
  String get onboardingSuccessTitle => 'Alles bereit!';

  @override
  String get onboardingSuccessDesc =>
      'Mediathek erfolgreich hinzugefügt. Genießen Sie Ihre Musik!';

  @override
  String get onboardingStartButton => 'Vynody starten';

  @override
  String get onboardingSkip => 'Später einrichten';

  @override
  String get onboardingNext => 'Weiter';

  @override
  String get onboardingBack => 'Zurück';

  @override
  String get resetOnboarding => 'Einführungsguide zurücksetzen';

  @override
  String get resetOnboardingDesc =>
      'Einführungsstatus zurücksetzen und sofort zur Startseite zurückkehren, um die Einführung erneut anzuzeigen.';

  @override
  String get songProperties => 'Song-Eigenschaften';

  @override
  String get failedToLoadDetails => 'Details konnten nicht geladen werden';

  @override
  String get remoteAudioNotCachedHint =>
      'Dieser Titel befindet sich in der Cloud und ist nicht lokal zwischengespeichert. Streamen oder laden Sie ihn herunter, um alle Audioeigenschaften anzuzeigen.';

  @override
  String get noPropertiesAvailable =>
      'Keine detaillierten Eigenschaften verfügbar';

  @override
  String get detailFilePath => 'Dateipfad';

  @override
  String get detailFormat => 'Format';

  @override
  String get detailCodec => 'Codec';

  @override
  String get detailDuration => 'Dauer';

  @override
  String get detailFileSize => 'Dateigröße';

  @override
  String get detailBitrate => 'Bitrate';

  @override
  String get detailSampleRate => 'Abtastrate';

  @override
  String get detailChannels => 'Kanäle';

  @override
  String get detailBitDepth => 'Bittiefe';

  @override
  String get detailMono => 'Mono';

  @override
  String get detailStereo => 'Stereo';

  @override
  String detailChannelsCount(int count) {
    return '$count Kanäle';
  }

  @override
  String get localNetworkPermissionDeniedTitle =>
      'Lokaler Netzwerkzugriff eingeschränkt';

  @override
  String get localNetworkPermissionDeniedMessage =>
      'Keine lokale IP-Adresse verfügbar oder der Zugriff auf das lokale Netzwerk wurde verweigert.\n\nBitte überprüfen Sie Folgendes:\n1. Stellen Sie sicher, dass Ihr Gerät mit einem WLAN oder lokalen Netzwerk verbunden ist.\n2. Stellen Sie sicher, dass die App in den Systemeinstellungen auf das lokale Netzwerk zugreifen darf:\n   - iOS/macOS: Gehen Sie zu Einstellungen > Datenschutz & Sicherheit > Lokales Netzwerk und aktivieren Sie Vynody.\n   - Windows: Stellen Sie sicher, dass Sie verbunden sind, und überprüfen Sie die Firewall-Einstellungen, um Vynody den Zugriff zu erlauben.';

  @override
  String get localNetworkPermissionWindowsMessage =>
      'Keine lokale IP-Adresse verfügbar.\n\nPrüfen Sie:\n1. LAN-Verbindung (Wi-Fi oder Ethernet).\n2. Überprüfen Sie die Windows-Firewall für Vynody.';

  @override
  String get openSettingsButton => 'Einstellungen öffnen';

  @override
  String get closeButton => 'Schließen';

  @override
  String get copyTranslationResults => 'Übersetzungsergebnisse kopieren';

  @override
  String get copyTranslation => 'Übersetzung kopieren';

  @override
  String get copyTranslationWithTimestamps =>
      'Übersetzung mit Zeitstempeln kopieren';

  @override
  String get writeLyricsToFile => 'Songtexte in Datei schreiben';

  @override
  String get selectLyricSource => 'Songtext-Quelle auswählen';

  @override
  String get regenerateLyrics => 'Songtext neu generieren';

  @override
  String get regenerateLyricsConfirmation =>
      'Der aktuelle Songtext wird gelöscht und neu generiert. Fortfahren?';

  @override
  String get regenerateTimeline => 'Zeitachse neu generieren';

  @override
  String get regenerateTimelineConfirmation =>
      'Die aktuelle Zeitachse wird gelöscht und neu generiert. Fortfahren?';

  @override
  String get convertToKaraokeConfirmation =>
      'Aktuellen Songtext in Wort-für-Wort-Songtext umwandeln und Zeitachse neu generieren. Fortfahren?';

  @override
  String get retranslateLyrics => 'Songtext neu übersetzen';

  @override
  String get retranslateLyricsConfirmation =>
      'Die aktuelle Sprache wird neu übersetzt. Die vorhandene Übersetzung bleibt bis zum Eintreffen der neuen Zeilen erhalten. Fortfahren?';

  @override
  String get translationCopiedToClipboard =>
      'Übersetzungsergebnisse in die Zwischenablage kopiert';

  @override
  String get writingLyrics => 'Songtext wird geschrieben...';

  @override
  String get lyricsWrittenToFile => 'Songtext erfolgreich in Datei geschrieben';

  @override
  String get writeLyricsFailed => 'Fehler beim Schreiben des Songtexts';

  @override
  String get externalLrcFile => 'Gleichnamige externe LRC-Datei';

  @override
  String get embeddedLyrics => 'Eingebetteter Audio-Songtext';

  @override
  String get manuallyAdjustedLyrics => 'Manuell angepasster Songtext';

  @override
  String get lrclibOnlineLyrics => 'LrcLib-Online-Songtext';

  @override
  String get aiGeneratedLyrics => 'KI-generierter Songtext';

  @override
  String get matchScore => 'Übereinstimmung';

  @override
  String get untitledRelease => 'Ohne Titel';

  @override
  String get localSongFileNotFoundForGeneration =>
      'Lokale Songdatei existiert nicht, Songtext kann nicht generiert werden.';

  @override
  String get localSongFileNotFoundForTimeline =>
      'Lokale Songdatei existiert nicht, Zeitachse kann nicht generiert werden.';

  @override
  String get noLyricsForTimelineGeneration =>
      'Kein Songtext für die Erstellung der Zeitachse verfügbar.';

  @override
  String get karaokeRequiresSyncedLyrics =>
      'Nur synchronisierte Songtexte mit Zeitachse können in Wort-für-Wort-Songtexte umgewandelt werden. Reine Textsongtexte werden nicht unterstützt.';

  @override
  String get noLyricsAvailableForTranslation =>
      'Kein Songtext zum Übersetzen verfügbar.';

  @override
  String get noCurrentSongAvailable => 'Kein aktueller Titel verfügbar.';

  @override
  String get invalidTargetLanguage => 'Ungültige Zielsprache.';

  @override
  String get songAlreadyQueuedForTranslation =>
      'Songtext-Aufgabe für diesen Titel ist bereits in der Warteschlange oder in Übersetzung.';

  @override
  String get songAlreadyQueuedForGeneration =>
      'Songtext-Aufgabe für diesen Titel ist bereits in der Warteschlange oder in Generierung.';

  @override
  String get songNoLongerExistsForTranslation =>
      'Aktueller Titel existiert nicht mehr, Songtext kann nicht übersetzt werden.';

  @override
  String get generationFailed => 'Generierung fehlgeschlagen.';

  @override
  String get generatingLyrics => 'Songtext wird generiert';

  @override
  String get generatingTimeline => 'Zeitachse wird generiert';

  @override
  String get convertingToKaraoke =>
      'Wird in Wort-für-Wort-Songtext umgewandelt';

  @override
  String get regeneratingLyrics => 'Songtext wird neu generiert';

  @override
  String get translatingLyrics => 'Songtext wird übersetzt';

  @override
  String get transcodingSongFile => 'Titeldatei wird transkodiert';

  @override
  String get uploadingSongFile => 'Titeldatei wird hochgeladen';

  @override
  String get fileUploadedWaitingForReadiness =>
      'Datei hochgeladen, warte auf Bereitschaft';

  @override
  String get waitingForFileReadiness => 'Warte auf Dateibereitschaft';

  @override
  String get requestingModelResponse => 'Modellantwort wird angefordert';

  @override
  String retryingTaskKindGeneration(Object taskKind) {
    return '$taskKind-Generierung wird wiederholt';
  }

  @override
  String get retrying => 'Wiederholen';

  @override
  String get processing => 'Verarbeitung';

  @override
  String get timeline => 'Zeitachse';

  @override
  String get lyrics => 'Songtext';

  @override
  String lyricGenerationError(Object error) {
    return 'Fehler bei der Songtext-Generierung: $error';
  }

  @override
  String timelineGenerationError(Object error) {
    return 'Fehler bei der Zeitachsen-Generierung: $error';
  }

  @override
  String get unknownGenerationError =>
      'Unbekannter Fehler bei der Songtext-Generierung.';

  @override
  String get unknownTimelineGenerationError =>
      'Unbekannter Fehler bei der Zeitachsen-Generierung.';

  @override
  String get unknownTranslationError =>
      'Unbekannter Fehler bei der Songtext-Übersetzung.';

  @override
  String get unknownError => 'Unbekannter Fehler';

  @override
  String get modelRefusedToGenerateLyrics =>
      'Das Modell hat die Generierung des Songtexts verweigert.';

  @override
  String get modelRefusedToGenerateTimeline =>
      'Das Modell hat die Generierung der Zeitachse verweigert.';

  @override
  String get doubaoPreUploadTranscodingFailed =>
      'Audiotranskodierung vor dem Doubao-Upload fehlgeschlagen.';

  @override
  String get doubaoTempTranscodeNotInTempDir =>
      'Temporäre Doubao-Transkodierungsdatei wurde nicht im temporären Verzeichnis erstellt.';

  @override
  String get doubaoEmptyStreamingResponse =>
      'Doubao hat eine leere Streaming-Antwort zurückgegeben.';

  @override
  String get doubaoEmptyResponse =>
      'Doubao hat eine leere Antwort zurückgegeben.';

  @override
  String get geminiEmptyStreamingResponse =>
      'Gemini hat eine leere Streaming-Antwort zurückgegeben.';

  @override
  String get geminiEmptyResponse =>
      'Gemini hat eine leere Antwort zurückgegeben.';

  @override
  String get openRouterEmptyStreamingResponse =>
      'OpenRouter hat eine leere Streaming-Antwort zurückgegeben.';

  @override
  String get openRouterEmptyResponse =>
      'OpenRouter hat eine leere Antwort zurückgegeben.';

  @override
  String get deepseekEmptyStreamingResponse =>
      'DeepSeek hat eine leere Streaming-Antwort zurückgegeben.';

  @override
  String get deepseekEmptyResponse =>
      'DeepSeek hat eine leere Antwort zurückgegeben.';

  @override
  String get customProviderEmptyStreamingResponse =>
      'Benutzerdefinierter Anbieter hat eine leere Streaming-Antwort zurückgegeben.';

  @override
  String get customProviderEmptyResponse =>
      'Benutzerdefinierter Anbieter hat eine leere Antwort zurückgegeben.';

  @override
  String get fileUploadFailed =>
      'Datei-Upload fehlgeschlagen. Bitte versuchen Sie es erneut.';

  @override
  String get uploadedFileNotReady =>
      'Hochgeladene Datei ist nicht bereit. Bitte versuchen Sie es später erneut.';

  @override
  String get audioTranscodingFailed => 'Audiotranskodierung fehlgeschlagen.';

  @override
  String get tempTranscodeNotInTempDir =>
      'Temporäre Transkodierungsdatei nicht im temporären Ordner erstellt.';

  @override
  String get networkRequestFailedCheckProxy =>
      'Netzwerkanfrage fehlgeschlagen. Bitte überprüfen Sie Ihr Netzwerk und die Proxy-Einstellungen.';

  @override
  String get quotaExhaustedToday =>
      'Das heutige Kontingent ist aufgebraucht. Bitte versuchen Sie es morgen nach dem Zurücksetzen erneut.';

  @override
  String get googleAiHeavyLoad =>
      'Google AI ist derzeit stark ausgelastet und vorübergehend nicht verfügbar.';

  @override
  String lyricsGenerationFailedWithError(Object error) {
    return 'Songtext-Generierung fehlgeschlagen: $error';
  }

  @override
  String missingApiKeyForAction(Object action, Object providerName) {
    return 'API-Schlüssel für $providerName nicht gefunden, $action nicht verfügbar.';
  }

  @override
  String locationNotSupportedForModel(String modelName) {
    return 'Standort wird für $modelName nicht unterstützt';
  }

  @override
  String get apiKeyInvalidCheckKey =>
      'Ungültiger API-Schlüssel. Bitte überprüfen Sie die Gültigkeit des Schlüssels.';

  @override
  String get aiBadRequestError =>
      'Ungültige Anfrageparameter oder nicht unterstützte Modellfunktion (400).';

  @override
  String get aiAccessForbiddenError =>
      'Zugriff verweigert oder dieses Modell ist in Ihrer Region nicht verfügbar (403).';

  @override
  String get aiNotFoundError =>
      'Modell oder Endpunkt nicht gefunden. Bitte prüfen Sie Modell-ID und Base URL (404).';

  @override
  String get aiRateLimitError =>
      'Ratenlimit erreicht oder Kontingent erschöpft. Bitte versuchen Sie es später erneut oder wechseln Sie den Anbieter (429).';

  @override
  String aiServerError(int statusCode) {
    return 'Der Dienst ist vorübergehend ausgelastet oder nicht verfügbar. Bitte versuchen Sie es später erneut ($statusCode).';
  }

  @override
  String get googleServerFlaky =>
      'Google hat gerade Probleme. Ein erneuter Versuch könnte erfolgreich sein.';

  @override
  String get translateLyricsAction => 'Songtext übersetzen';

  @override
  String get generateLyricsAction => 'Songtext generieren';

  @override
  String get generateTimelineAction => 'Zeitachse generieren';

  @override
  String get convertToKaraokeAction => 'in Wort-für-Wort-Songtext umwandeln';

  @override
  String get deepseekOnlyTranslation =>
      'DeepSeek ist nur für die Songtext-Übersetzung verfügbar.';

  @override
  String get customProviderOnlyTranslation =>
      'Der benutzerdefinierte Anbieter ist nur für die Übersetzung verfügbar.';

  @override
  String get customProviderNoBaseUrl =>
      'Keine Basis-URL für den benutzerdefinierten Anbieter konfiguriert.';

  @override
  String get pleaseEnterApiKey => 'Bitte einen API-Schlüssel eingeben.';

  @override
  String get connectionSuccessVerificationPassed =>
      'Verbindung erfolgreich, Verifizierung bestanden.';

  @override
  String connectionSuccessDetectedModels(Object count) {
    return 'Verbindung erfolgreich, $count Modelle erkannt.';
  }

  @override
  String testFailedWithStatus(Object message, Object statusCode) {
    return 'Test fehlgeschlagen ($statusCode): $message';
  }

  @override
  String get testFailedCheckNetworkOrApiKey =>
      'Test fehlgeschlagen. Netzwerk oder API-Schlüssel prüfen.';

  @override
  String testFailedStatusCheckApiKey(Object statusCode) {
    return 'Test fehlgeschlagen ($statusCode). API-Schlüssel prüfen.';
  }

  @override
  String get enterGoogleAiStudioApiKeyFirst =>
      'Bitte zuerst einen Google AI Studio-API-Schlüssel eingeben.';

  @override
  String get enterDoubaoApiKeyFirst =>
      'Bitte zuerst einen Doubao-API-Schlüssel eingeben.';

  @override
  String get enterDeepseekApiKeyFirst =>
      'Bitte zuerst einen DeepSeek-API-Schlüssel eingeben.';

  @override
  String get enterCustomApiKeyAndBaseUrl =>
      'Bitte zuerst den benutzerdefinierten API-Schlüssel und die Basis-URL eingeben.';

  @override
  String fetchedCountModels(Object count) {
    return '$count Modelle abgerufen.';
  }

  @override
  String requestFailedWithStatus(Object message, Object statusCode) {
    return 'Anfrage fehlgeschlagen ($statusCode): $message';
  }

  @override
  String get requestFailedCheckNetwork =>
      'Anfrage fehlgeschlagen. Netzwerk prüfen.';

  @override
  String requestFailedStatus(Object statusCode) {
    return 'Anfrage fehlgeschlagen ($statusCode).';
  }

  @override
  String get doubao => 'Doubao';

  @override
  String get noModelSelected => 'Kein Modell ausgewählt';

  @override
  String get acoustidRequestFailed => 'AcoustID-Anfrage fehlgeschlagen';

  @override
  String acoustidRequestReturnedStatus(Object statusCode) {
    return 'AcoustID-Anfrage gab $statusCode zurück. Fordern Sie Ihren eigenen API-Schlüssel an.';
  }

  @override
  String get writeTagDatabaseFailed =>
      'Fehler beim Schreiben der Tag-Datenbank';

  @override
  String get playPause => 'Abspielen / Pause';

  @override
  String get nextTrack => 'Nächster';

  @override
  String get previousTrack => 'Vorheriger';

  @override
  String get volumeUp => 'Lauter';

  @override
  String get volumeDown => 'Leiser';

  @override
  String get toggleMute => 'Stumm schalten';

  @override
  String get seekForward5s => '5 s vorwärts';

  @override
  String get seekBackward5s => '5 s rückwärts';

  @override
  String get toggleFullScreen => 'Vollbild umschalten';

  @override
  String get playPauseDescription => 'Steuert den aktuellen Wiedergabestatus.';

  @override
  String get nextDescription => 'Zum nächsten Song springen.';

  @override
  String get previousDescription => 'Zum vorherigen Song zurückkehren.';

  @override
  String get volumeUpDescription => 'Lautstärke jedes Mal um 5% erhöhen.';

  @override
  String get volumeDownDescription => 'Lautstärke jedes Mal um 5% verringern.';

  @override
  String get toggleMuteDescription => 'Stummschaltung ein-/ausschalten.';

  @override
  String get seekForward5sDescription => '5 Sekunden vorwärts springen.';

  @override
  String get seekBackward5sDescription => '5 Sekunden rückwärts springen.';

  @override
  String get toggleFullScreenDescription =>
      'Zwischen Fenster- und Vollbildmodus wechseln.';

  @override
  String get unknownKey => 'Unbekannte Taste';

  @override
  String get removeFromQueue => 'Aus Warteschlange entfernen';

  @override
  String get removeFromPlaylist => 'Aus Playlist entfernen';

  @override
  String get alreadyLatestVersion => 'Sie haben bereits die neueste Version.';

  @override
  String get updateAvailable => 'Update verfügbar';

  @override
  String newVersionAvailable(Object version) {
    return 'Neue Version v$version verfügbar. Von GitHub Releases herunterladen.';
  }

  @override
  String get openRelease => 'Zu Release';

  @override
  String get checkUpdateFailedNetwork =>
      'Update-Prüfung fehlgeschlagen. Netzwerkproblem oder GitHub-Limit.';

  @override
  String get tags => 'Tags';

  @override
  String get about => 'Über';

  @override
  String get rebuildIndex => 'Index neu aufbauen';

  @override
  String get rebuildIndexDescription =>
      'Alle Song-Datensätze löschen (außer externe Quellen) und alle Stammverzeichnisse erneut scannen.';

  @override
  String get rebuildIndexConfirmation =>
      'Alle Datensätze löschen und erneut scannen? Dies kann einige Zeit dauern.';

  @override
  String get rebuildIndexStarted => 'Index-Neuaufbau gestartet';

  @override
  String get rebuild => 'Neu aufbauen';

  @override
  String get advanced => 'Erweitert';

  @override
  String get advancedOptionsDescription =>
      'Optionen für Debugging und Verhaltenssteuerung.';

  @override
  String get showDeveloperOptionsDescription =>
      'Erweiterte Debug-Optionen anzeigen.';

  @override
  String get onboardingReset =>
      'Einführungsguide zurückgesetzt. Wird beim Neustart wirksam.';

  @override
  String get tagsSectionDescription =>
      'Konfiguration von Audio-Metadaten und automatischer Vervollständigung.';

  @override
  String get autoSaveToSourceFile => 'Automatisch in Quelldatei speichern';

  @override
  String get autoSaveToSourceFileDescription =>
      'Tags automatisch in die physische Audiodatei schreiben.';

  @override
  String get aboutSectionDescription =>
      'Versionsinfo, Projektlinks und verwandte Ressourcen.';

  @override
  String get checkForUpdates => 'Nach Updates suchen';

  @override
  String get storeUpdateNotice =>
      'Updates für diese App werden vom Microsoft Store verwaltet. Sie können im Microsoft Store nach der neuesten Version suchen.';

  @override
  String get openMicrosoftStore => 'Zum Microsoft Store';

  @override
  String get appStoreUpdateNotice =>
      'Updates für diese App werden über den App Store verwaltet. Sie können im App Store nach der neuesten Version suchen.';

  @override
  String get openAppStore => 'Zum App Store';

  @override
  String get lyricsGenerationModel => 'Songtext-Generierungsmodell';

  @override
  String get lyricsGenerationModelDescription =>
      'Für KI-generierte Songtexte und Zeitachsen-Korrektur.';

  @override
  String get lyricsKaraokeModel => 'Karaoke-Songtext-Modell';

  @override
  String get lyricsKaraokeModelDescription =>
      'Hochpräzises Audio-Alignment-Modell zur Umwandlung von Songtexten in wortsynchrone Karaoke-Zeitachsen.';

  @override
  String get lyricsTranslationModel => 'Songtext-Übersetzungsmodell';

  @override
  String get lyricsTranslationModelDescription =>
      'Zum Übersetzen von Songtexten in die Zielsprache.';

  @override
  String get onlyForLyricTranslation => 'Nur für Übersetzung';

  @override
  String get fillApiKeyFirstEnablesModels =>
      'Füllen Sie mindestens einen API-Schlüssel aus, um die Modellauswahl zu aktivieren.';

  @override
  String get customApiProvider => 'Benutzerdefinierter API-Anbieter';

  @override
  String get customLyricsProcessingApi =>
      'Benutzerdefinierte API für Liedtextverarbeitung';

  @override
  String get clearedGoogleAiStudioApiKey =>
      'Google AI Studio-API-Schlüssel gelöscht';

  @override
  String get clearedOpenRouterApiKey => 'OpenRouter-API-Schlüssel gelöscht';

  @override
  String get clearedDoubaoApiKey => 'Doubao-API-Schlüssel gelöscht';

  @override
  String get clearedDeepseekApiKey => 'DeepSeek-API-Schlüssel gelöscht';

  @override
  String get clearedCustomProviderConfig =>
      'Benutzerdefinierte Anbieterkonfiguration gelöscht';

  @override
  String get savedDoubaoApiKey => 'Doubao-API-Schlüssel gespeichert';

  @override
  String get savedDeepseekApiKey => 'DeepSeek-API-Schlüssel gespeichert';

  @override
  String get savedCustomProviderConfig =>
      'Benutzerdefinierte Anbieterkonfiguration gespeichert';

  @override
  String get addCustomProvider => 'Anbieter hinzufügen';

  @override
  String get deleteCustomProviderTitle =>
      'Benutzerdefinierten Anbieter löschen';

  @override
  String deleteCustomProviderConfirm(String name) {
    return 'Möchten Sie den benutzerdefinierten Anbieter \"$name\" wirklich löschen?';
  }

  @override
  String get deletedCustomProviderConfig =>
      'Benutzerdefinierter Anbieter gelöscht';

  @override
  String get customProviderNameOptionalHint =>
      'Optional; verwendet standardmäßig die Domain';

  @override
  String get noCustomProvidersYet =>
      'Noch keine benutzerdefinierten Anbieter. Tippen Sie oben rechts auf Hinzufügen.';

  @override
  String get enterBaseUrlAndApiKey =>
      'Bitte geben Sie sowohl Basis-URL als auch API-Schlüssel ein.';

  @override
  String get advancedSettings => 'Erweiterte Einstellungen';

  @override
  String get apiProtocol => 'API-Protokoll';

  @override
  String get protocolAutoDetect => 'Automatisch erkennen';

  @override
  String get protocolOpenAiCompatible => 'OpenAI-kompatibel';

  @override
  String get protocolGeminiNative => 'Gemini nativ';

  @override
  String get openAiAudioFormat => 'OpenAI-Audio-Upload-Format';

  @override
  String get openAiAudioFormatFile =>
      'file-Feld (Empfohlen, bessere Kompatibilität)';

  @override
  String get openAiAudioFormatInputAudio => 'input_audio-Feld (Standard)';

  @override
  String get geminiAudioUploadMode => 'Gemini-Audio-Upload-Modus';

  @override
  String get geminiAudioUploadInline => 'Inline-Base64 (Proxy-kompatibel)';

  @override
  String get geminiAudioUploadFilesApi => 'Files API (Offiziell empfohlen)';

  @override
  String get noMatchingFoldersOrSongs =>
      'Keine passenden Ordner oder Songs gefunden';

  @override
  String get searching => 'Suchen...';

  @override
  String get listView => 'Listenansicht';

  @override
  String get gridView => 'Rasteransicht';

  @override
  String get zoomTierMinimal => 'Minimal';

  @override
  String get zoomTierCompact => 'Kompakt';

  @override
  String get zoomTierStandard => 'Standard';

  @override
  String get zoomTierLargeList => 'Groß';

  @override
  String get zoomTierSmallGrid => 'Klein';

  @override
  String get zoomTierMediumGrid => 'Mittel';

  @override
  String get zoomTierLargeGrid => 'Groß';

  @override
  String zoomTierShortcutHint(String modifier) {
    return '$modifier + Scrollen oder Pinch zum Stufenwechsel';
  }

  @override
  String get hybridView => 'Hybridansicht';

  @override
  String get masterDetailView => 'Master-Detail-Ansicht';

  @override
  String get hybridViewSettings => 'Hybridansicht-Einstellungen';

  @override
  String get hybridViewFolderItemLabel => 'Ordner-Elemente';

  @override
  String get hybridViewSongItemLabel => 'Titel-Elemente';

  @override
  String songsCountFormat(Object count) {
    return '$count Songs';
  }

  @override
  String get searchInFolderAndSubfolders =>
      'Im Ordner und Unterordnern suchen...';

  @override
  String get shuffle => 'Zufallswiedergabe';

  @override
  String get search => 'Suchen';

  @override
  String get selectFolders => 'Ordner auswählen';

  @override
  String get removeDirectory => 'Verzeichnis entfernen';

  @override
  String removeRootDirectoryConfirmation(Object name) {
    return 'Stammverzeichnis \"$name\" wirklich entfernen? Physische Dateien werden nicht gelöscht.';
  }

  @override
  String get deselectAll => 'Alle abwählen';

  @override
  String get favorites => 'Favoriten';

  @override
  String get aggregationPeak => 'Spitze';

  @override
  String get aggregationMean => 'Mittelwert';

  @override
  String get aggregationRms => 'RMS';

  @override
  String get filesToTranscode => 'Zu transkodierende Dateien';

  @override
  String get chooseAndroidOutputDirectoryFirst =>
      'Bitte zuerst ein Android-Ausgabeverzeichnis wählen.';

  @override
  String currentSongProgressPercent(Object percent) {
    return 'Aktueller Song $percent%';
  }

  @override
  String overallProgressPercent(Object percent) {
    return 'Gesamt $percent%';
  }

  @override
  String get pleaseChooseOutputDirectory =>
      'Bitte ein Ausgabeverzeichnis wählen.';

  @override
  String selectedArtistsCount(Object count) {
    return '$count Künstler ausgewählt';
  }

  @override
  String selectedAlbumsCount(Object count) {
    return '$count Alben ausgewählt';
  }

  @override
  String get simplifiedChinese => 'Vereinfachtes Chinesisch';

  @override
  String get traditionalChinese => 'Traditionelles Chinesisch';

  @override
  String get chineseLanguage => 'Chinesisch';

  @override
  String get englishLanguage => 'Englisch';

  @override
  String get japaneseLanguage => 'Japanisch';

  @override
  String get koreanLanguage => 'Koreanisch';

  @override
  String get frenchLanguage => 'Französisch';

  @override
  String get germanLanguage => 'Deutsch';

  @override
  String get spanishLanguage => 'Spanisch';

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
  String get portugueseLanguage => 'Portugiesisch';

  @override
  String get russianLanguage => 'Russisch';

  @override
  String get systemLanguage => 'Systemsprache';

  @override
  String get targetLanguage => 'Zielsprache';

  @override
  String get whatAreAiLyrics => 'Was sind KI-Songtexte?';

  @override
  String get whatIsAiLyricTranslation => 'Was ist KI-Songtext-Übersetzung?';

  @override
  String get aiLyricsIntroGeneration =>
      'KI kann Songtexte aus dem Song generieren und zeitlich ausrichten.';

  @override
  String get aiLyricsIntroTranslation =>
      'KI kann Songtexte in Ihre bevorzugte Sprache übersetzen.';

  @override
  String get whyNeedApiKey => 'Warum brauche ich einen API-Schlüssel?';

  @override
  String get apiKeyExplanation =>
      'Ein API-Schlüssel ist Ihre Zugangsberechtigung für einen KI-Anbieter. Die App verwendet ihn, um direkt Anfragen zur Songtext-Generierung, Zeitachsen-Anpassung oder Übersetzung an den Anbieter zu senden.';

  @override
  String get apiKeyLocalOnly =>
      'Ihr API-Schlüssel wird nur lokal gespeichert und niemals an Vynody-Server gesendet.';

  @override
  String get chooseAnAiProvider => 'Wählen Sie einen KI-Anbieter:';

  @override
  String get googleProviderPros =>
      'Offizieller Google-Kanal, leistungsstarke Gemini-Modelle, großzügige kostenlose Kontingente.';

  @override
  String get googleProviderCons =>
      'Kann bei hoher Last 429-Fehler verursachen. Bei Bedarf Anbieter wechseln.';

  @override
  String get openRouterProviderPros =>
      'Modell-Aggregator mit Zugang zu mehreren Anbietern und einigen kostenlosen Modellen.';

  @override
  String get openRouterProviderCons =>
      'Aufladungen können Gebühren enthalten. Website nur auf Englisch.';

  @override
  String get doubaoProviderPros =>
      'Von ByteDance, stark bei Chinesisch. 500k kostenlose Tokens pro Modell für Neulinge.';

  @override
  String get doubaoProviderCons =>
      'Registrierung erfordert echte Identitätsprüfung.';

  @override
  String get deepseekProviderPros =>
      'Gutes Chinesisch-Verständnis, niedriger Preis, ideal für Übersetzung.';

  @override
  String get deepseekProviderCons =>
      'Nur Texteingabe. Für Songtext-Generierung ist ein anderer Anbieter nötig.';

  @override
  String get highlights => 'Highlights';

  @override
  String get notes => 'Hinweise';

  @override
  String enterProviderApiKey(Object provider) {
    return 'Geben Sie Ihren $provider-API-Schlüssel ein:';
  }

  @override
  String get pasteYourApiKey => 'API-Schlüssel hier einfügen';

  @override
  String get getApiKey => 'API-Schlüssel besorgen';

  @override
  String get testConnectionButton => 'Verbindung testen';

  @override
  String get enableAiLyricGeneration => 'KI-Songtext-Generierung aktivieren';

  @override
  String get enableAiLyricTranslation => 'KI-Songtext-Übersetzung aktivieren';

  @override
  String get notNow => 'Jetzt nicht';

  @override
  String get startSetup => 'Einrichtung starten';

  @override
  String get chooseAiProvider => 'KI-Anbieter wählen';

  @override
  String get backStep => 'Zurück';

  @override
  String get continueAction => 'Fortfahren';

  @override
  String get nextStep => 'Weiter';

  @override
  String get configureApiKey => 'API-Schlüssel konfigurieren';

  @override
  String get saveAndFinish => 'Speichern und abschließen';

  @override
  String get testing => 'Test läuft...';

  @override
  String get noteTitle => 'Hinweis';

  @override
  String get deepseekTextInputOnlyNote =>
      'DeepSeek unterstützt nur Texteingabe. Für Songtext-Generierung einen anderen Anbieter nutzen.';

  @override
  String retryAttemptOfMax(Object attempt, Object maxRetry) {
    return 'Versuch $attempt/$maxRetry';
  }

  @override
  String generatingTaskKind(Object taskKind) {
    return 'Generiere $taskKind';
  }

  @override
  String connectionTestException(Object error) {
    return 'Verbindungstest-Fehler: $error';
  }

  @override
  String get testingConnectionProgress => 'Verbindung wird getestet...';

  @override
  String get clear => 'Löschen';

  @override
  String get enterDoubaoApiKey => 'Doubao-API-Schlüssel eingeben';

  @override
  String get doubaoApiKeyDescription =>
      'Geben Sie Ihren Volcano/Doubao-API-Schlüssel für Generierung und Übersetzung ein.';

  @override
  String get enterDeepseekApiKey => 'DeepSeek-API-Schlüssel eingeben';

  @override
  String get deepseekApiKeyDescription =>
      'Geben Sie Ihren DeepSeek-API-Schlüssel nur für die Übersetzung ein.';

  @override
  String get pleaseEnterApiKeyHint => 'Bitte API-Schlüssel eingeben';

  @override
  String get platform => 'Plattform';

  @override
  String get showRecommendedOnly => 'Nur empfohlene anzeigen';

  @override
  String get noAvailableChannels => 'Keine verfügbaren Kanäle';

  @override
  String get noMatchingModels => 'Keine passenden Modelle gefunden';

  @override
  String get leaveEmpty => 'Leer lassen';

  @override
  String get leaveEmptyFallbackDescription =>
      'Auswählen, um kein Backup-Modell zu verwenden.';

  @override
  String get modelSearchHint => 'Modellname oder ID eingeben';

  @override
  String sendFilesFailed(Object error) {
    return 'Senden fehlgeschlagen: $error';
  }

  @override
  String get scanningFolderMusic => 'Scanne Ordner nach Musikdateien...';

  @override
  String scanFolderFailed(Object error) {
    return 'Scannen fehlgeschlagen: $error';
  }

  @override
  String get noMusicFilesFound => 'Keine unterstützten Musikdateien gefunden';

  @override
  String sendFolderFailed(Object error) {
    return 'Senden des Ordners fehlgeschlagen: $error';
  }

  @override
  String get lanSharingStartFailed =>
      'LAN-Freigabe fehlgeschlagen. Netzwerkberechtigungen prüfen.';

  @override
  String syncingLyricsToDevice(Object deviceName) {
    return 'Songtexte zu $deviceName synchronisieren...';
  }

  @override
  String syncLyricsSuccess(Object matched, Object overwritten, Object skipped) {
    return 'Synchronisation abgeschlossen: $matched übereinstimmend, $overwritten aktualisiert, $skipped übersprungen';
  }

  @override
  String syncLyricsFailed(Object error) {
    return 'Songtext-Synchronisation fehlgeschlagen: $error';
  }

  @override
  String syncingLyricsFromDevice(Object deviceName) {
    return 'Songtexte von $deviceName empfangen...';
  }

  @override
  String get transferInProgressDoNotLeave =>
      'Übertragung läuft. Bitte verlassen Sie die Freigabeseite nicht.';

  @override
  String get lanSharingTitle => 'LAN-Verbindung';

  @override
  String get lanSharingEnabledStatus => 'LAN-Freigabe aktiviert';

  @override
  String get lanSharingDisabledStatus => 'LAN-Freigabe deaktiviert';

  @override
  String lanSharingRunningStatus(Object ip, Object port) {
    return 'Lokale IP: $ip (Port: $port)';
  }

  @override
  String get lanSharingDefaultOffHint =>
      'Standardmäßig deaktiviert. Die Aktivierung erfordert LAN-Berechtigung.';

  @override
  String get receiveDirectoryNotSetWarning =>
      'Kein Empfangsverzeichnis festgelegt. Bitte eins einrichten.';

  @override
  String get receiveDirectoryNoWritePermission =>
      'Das aktuelle Verzeichnis hat keine Schreibberechtigung. Bitte ändern.';

  @override
  String get restoreDefaultDirectory => 'Standardverzeichnis wiederherstellen';

  @override
  String get chooseOtherDirectory => 'Anderes Verzeichnis wählen';

  @override
  String get receiveDirectoryRestoredDefault =>
      'Standard-Empfangsverzeichnis wiederhergestellt';

  @override
  String receiveDirectoryUpdated(Object path) {
    return 'Empfangsverzeichnis aktualisiert auf: $path';
  }

  @override
  String get receiveDirectoryTitle => 'Empfangsverzeichnis';

  @override
  String get linkCopiedToClipboard => 'Link in die Zwischenablage kopiert';

  @override
  String get nearbyDevices => 'Geräte in der Nähe';

  @override
  String get searchingDevices => 'Suche nach anderen Geräten im LAN...';

  @override
  String get startSharingToFindDevices =>
      'Freigabe aktivieren, um Geräte zu finden';

  @override
  String get deviceOnline => 'Online';

  @override
  String get deviceOffline => 'Getrennt';

  @override
  String get sendMusicFiles => 'Musikdateien senden';

  @override
  String get sendFolder => 'Ordner senden';

  @override
  String get syncLyricsToDeviceAction => 'Songtexte an Gerät senden';

  @override
  String loadDevicesError(Object error) {
    return 'Fehler beim Laden der Geräte: $error';
  }

  @override
  String incomingFilesFormat(Object name1, Object name2, Object count) {
    return '$name1, $name2 und $count weitere Dateien';
  }

  @override
  String get incomingTransferRequestTitle =>
      'Eingehende Dateiübertragungsanfrage';

  @override
  String incomingTransferFrom(Object senderName) {
    return 'Anfrage von \"$senderName\":';
  }

  @override
  String fileSizeMb(Object sizeMb) {
    return 'Dateigröße: $sizeMb MB';
  }

  @override
  String get receiveFileHint =>
      'Empfangene Dateien werden im Musikordner gespeichert und zur Mediathek hinzugefügt.';

  @override
  String get reject => 'Ablehnen';

  @override
  String get accept => 'Annehmen';

  @override
  String get incomingLyricsImportTitle => 'Songtext-Importanfrage';

  @override
  String incomingLyricsImportFrom(Object senderName, Object count) {
    return 'Gerät \"$senderName\" möchte Songtexte für $count Titel auf Ihr Gerät importieren.';
  }

  @override
  String get lyricsRequestRejected =>
      'Die Songtext-Synchronisationsanfrage wurde abgelehnt.';

  @override
  String sendCompleted(Object fileName) {
    return '\"$fileName\" gesendet';
  }

  @override
  String receiveCompleted(int count) {
    return '$count Songs erfolgreich empfangen';
  }

  @override
  String transferCancelledWithReason(Object direction, Object reason) {
    return '$direction abgebrochen ($reason)';
  }

  @override
  String transferFailedFormat(Object direction, Object fileName) {
    return '$direction \"$fileName\" fehlgeschlagen';
  }

  @override
  String sendingToDevice(Object deviceName) {
    return 'Sende an $deviceName';
  }

  @override
  String receivingFromDevice(Object deviceName) {
    return 'Empfange von $deviceName';
  }

  @override
  String progressFormat(Object percent) {
    return 'Fortschritt: $percent%';
  }

  @override
  String get currentlyTransferring => 'Derzeit wird übertragen';

  @override
  String get fileConflictTitle => 'Dateikonflikt';

  @override
  String get fileConflictMessage =>
      'Auf dem Zielgerät existiert bereits eine Datei mit demselben Namen:';

  @override
  String get fileConflictChooseAction => 'Bitte wählen Sie eine Aktion:';

  @override
  String get skipAction => 'Überspringen';

  @override
  String get overwriteAction => 'Überschreiben';

  @override
  String get skipAllAction => 'Alle überspringen';

  @override
  String get overwriteAllAction => 'Alle überschreiben';

  @override
  String get sendDirection => 'Senden';

  @override
  String get receiveDirection => 'Empfangen';

  @override
  String get fileAssociationEnabled => 'Verknüpfung aktiviert';

  @override
  String get fileAssociationDisabled => 'Verknüpfung deaktiviert';

  @override
  String get windowsAutoRepairShortcut =>
      'Startmenü-Verknüpfung automatisch reparieren';

  @override
  String get windowsAutoRepairShortcutDescription =>
      'Überprüft und erstellt die Startmenü-Verknüpfung bei jedem Start, um den korrekten Namen und das Symbol der Mediensteuerung anzuzeigen';

  @override
  String get confirmDisableShortcutRepair => 'Diese Funktion deaktivieren?';

  @override
  String get confirmDisableShortcutRepairContent =>
      'Ohne die Startmenü-Verknüpfung zeigt die Windows-Mediensteuerung die App möglicherweise als \"Unbekannt\" an und kein Symbol. Möchten Sie diese Funktion wirklich deaktivieren?';

  @override
  String get confirmDisable => 'Deaktivieren';

  @override
  String get enableSystemTray => 'System Tray aktivieren';

  @override
  String get enableSystemTrayDescription =>
      'Symbol in der Taskleiste anzeigen für schnelle Wiedergabesteuerung';

  @override
  String get closeToTray => 'Beim Schließen im Hintergrund minimieren';

  @override
  String get closeToTrayDescription =>
      'Beim Schließen des Hauptfensters im Hintergrund weiterspielen, ohne die App zu beenden';

  @override
  String get closeWindowActionTitle => 'Beim Schließen des Fensters';

  @override
  String get closeWindowActionDescription =>
      'Aktion beim Klick auf die Schließen-Schaltfläche auswählen';

  @override
  String get closeWindowActionAsk => 'Jedes Mal fragen';

  @override
  String get closeWindowActionMinimize => 'In den System-Tray minimieren';

  @override
  String get closeWindowActionExit => 'Anwendung beenden';

  @override
  String get closeWindowActionRemember =>
      'Auswahl merken und nicht mehr fragen';

  @override
  String get closeWindowActionTrayDisabledTip =>
      '(System-Tray muss zuerst aktiviert werden)';

  @override
  String get closeWindowDialogTitle => 'Fenster schließen bestätigen';

  @override
  String get closeWindowDialogContent =>
      'Bitte wählen Sie die Aktion beim Schließen des Fensters:';

  @override
  String get googleAiStudioApiKey => 'Google AI Studio API Key';

  @override
  String get openRouterApiKey => 'OpenRouter API Key';

  @override
  String get doubaoApiKey => 'Doubao API Key';

  @override
  String get deepseekApiKey => 'DeepSeek API Key';

  @override
  String get unexpectedResponseFormat => 'Unerwartetes Antwortformat.';

  @override
  String get baseUrl => 'Base URL';

  @override
  String get openaiCompatibleEndpoint => 'OpenAI-kompatibler API-Endpunkt';

  @override
  String onboardingAddedDirectoriesCount(Object count) {
    return 'Hinzugefügte Verzeichnisse ($count):';
  }

  @override
  String get gnomeDisksOpenFailed =>
      'Festplatten-Dienstprogramm konnte nicht automatisch geöffnet werden. Bitte öffnen Sie \"Disks\" manuell aus Ihrem Anwendungsmenü.';

  @override
  String get gnomeDisksNotInstalled =>
      'gnome-disks ist nicht installiert. Bitte öffnen Sie Ihr Festplatten-Dienstprogramm, um zu konfigurieren.';

  @override
  String get linuxMountGuideTitle =>
      'Automatische Festplatteneinbindung konfigurieren';

  @override
  String get linuxMountGuideDescription =>
      'Standardmäßig bindet Linux externe Partitionen nicht automatisch ein. Wenn Sie keine automatische Einbindung beim Start konfigurieren, kann sich der Pfad externer Partitionen nach jedem Neustart ändern, sodass der Player nicht auf das Musikverzeichnis zugreifen kann. Um dies zu vermeiden, konfigurieren Sie bitte die automatische Einbindung der Partition mit Ihrer Musik beim Systemstart.';

  @override
  String get linuxMountGuideWarning =>
      'Achtung: Wenn sich Ihre Musik auf einer externen oder internen Partition befindet, die eingehängt werden muss, MÜSSEN Sie diese auf \"Beim Systemstart automatisch einhängen\" konfigurieren. Andernfalls wird das Musikverzeichnis nach einem Neustart möglicherweise nicht gefunden oder Sie müssen ein Passwort eingeben, um darauf zuzugreifen.';

  @override
  String get linuxMountGuideStep1 =>
      '1. Öffnen Sie das \"Disks\"-Dienstprogramm des Systems';

  @override
  String get linuxMountGuideStep2 =>
      '2. Wählen Sie Ihre Musikpartition aus und klicken Sie auf das ⚙️ Zahnradsymbol (Zusätzliche Partitionsoptionen)';

  @override
  String get linuxMountGuideStep3 =>
      '3. Wählen Sie \"Mount-Optionen bearbeiten\", deaktivieren Sie \"Benutzersitzungs-Standardwerte\" und aktivieren Sie \"Beim Systemstart einbinden\"';

  @override
  String get linuxMountGuideOpenButton =>
      'Datenträgerverwaltung (Disks) öffnen';

  @override
  String get unmute => 'Stummschaltung aufheben';

  @override
  String get mute => 'Stumm';

  @override
  String get disableSystemTray => 'System Tray deaktivieren';

  @override
  String get restoreWindow => 'Fenster wiederherstellen';

  @override
  String get hideWindow => 'Fenster ausblenden';

  @override
  String get onboardingAndroidBatteryTitle =>
      'Schutz für Hintergrund-Wiedergabe';

  @override
  String get onboardingAndroidBatteryDescription =>
      'Aufgrund der strengen Akku-Optimierungsrichtlinien von Android empfehlen wir, die Akku-Einschränkung für Vynody auf „Nicht eingeschränkt“ (Unrestricted) zu setzen, um zu verhindern, dass die Musikwiedergabe im Hintergrund beendet wird.';

  @override
  String get onboardingAndroidBatteryStep1 =>
      '1. Tippen Sie unten auf die Schaltfläche „Zu den Einstellungen“.';

  @override
  String get onboardingAndroidBatteryStep2 =>
      '2. Erlauben Sie im Systemdialog das Ignorieren der Akku-Optimierung oder navigieren Sie zu den Akku-Einstellungen.';

  @override
  String get onboardingAndroidBatteryStep3 =>
      '3. Wenn Sie zu den Einstellungen weitergeleitet werden, wählen Sie „Nicht eingeschränkt“ oder „Keine Einschränkung“.';

  @override
  String get onboardingAndroidBatteryButton => 'Zu den Einstellungen';

  @override
  String get onboardingAndroidBatteryStatusOptimized =>
      'Status: Eingeschränkt (Wiedergabe stoppt eventuell im Hintergrund)';

  @override
  String get onboardingAndroidBatteryStatusUnrestricted =>
      'Status: Nicht eingeschränkt (empfohlen, Wiedergabe geschützt)';

  @override
  String get onboardingAndroidMediaTitle => 'Zugriff auf die Musikbibliothek';

  @override
  String get onboardingAndroidMediaDescription =>
      'Nach der Freigabe kann Vynody alle Musikdateien aus der Systemmedienbibliothek direkt lesen – ohne ordnerweise Auswählen. Sie können Musik auch ohne Freigabe manuell aus Ordnern importieren.';

  @override
  String get onboardingAndroidMediaStep1 =>
      '1. Sofort einsatzbereit: Zeigt alle Musikstücke auf Ihrem Telefon direkt an';

  @override
  String get onboardingAndroidMediaStep2 =>
      '2. Automatisch entdecken: Neue Musik erscheint automatisch in der Bibliothek';

  @override
  String get onboardingAndroidMediaStep3 =>
      '3. Datenschutz sicher: Liest nur lokale Audiodateien und lädt Ihre Bibliothek nicht automatisch hoch (ausgenommen Cloud-Dienste wie AI-Songtexte)';

  @override
  String get onboardingAndroidMediaButton =>
      'Zugriff auf Musikbibliothek gewähren';

  @override
  String get onboardingAndroidMediaStatusGranted =>
      'Status: Gewährt (Empfohlen)';

  @override
  String get onboardingAndroidMediaStatusNotGranted =>
      'Status: Nicht gewährt (Ordner können später manuell importiert werden)';

  @override
  String get exitApp => 'Beenden';

  @override
  String get openPlaybackOnDirectorySongTap =>
      'Beim Tippen auf einen Titel zur Wiedergabeseite wechseln';

  @override
  String get openPlaybackOnDirectorySongTapDescription =>
      'Wechselt automatisch zur Wiedergabeseite, wenn im Ordneransicht ein Titel angetippt wird.';

  @override
  String get defaultToLyricsModeOnPlaybackOpen =>
      'Standardmäßig Songtext-Modus auf der Wiedergabeseite';

  @override
  String get defaultToLyricsModeOnPlaybackOpenDescription =>
      'Wechselt beim Öffnen der Wiedergabeseite automatisch in den Songtext-Modus.';

  @override
  String get rewindToStartOnPrevious =>
      'Bei Vorheriger an den Anfang zurückkehren';

  @override
  String get rewindToStartOnPreviousDescription =>
      'Wenn die Wiedergabe länger als 3 Sekunden läuft, springt Vorheriger zum Anfang statt zum vorherigen Titel';

  @override
  String get tapCoverToEnterLyricsMode =>
      'Cover antippen, um den Textmodus zu öffnen';

  @override
  String get longPressLyricsPanelToOpenMenu =>
      'Lange auf das Songtext-Panel drücken, um das Menü zu öffnen';

  @override
  String get gotIt => 'Verstanden';

  @override
  String get doubleSpeedPlayingSwipeUpToLock =>
      'Schnellvorlauf aktiv... Nach oben wischen zum Sperren';

  @override
  String get doubleSpeedLockedSwipeDownToUnlock =>
      'Schnellvorlauf gesperrt. Lange drücken und nach unten wischen zum Entsperren';

  @override
  String get doubleSpeedUnlocked => 'Schnellvorlauf entsperrt';

  @override
  String get lyricsImportExportHeader => 'Import & Export';

  @override
  String get exportAction => 'Exportieren';

  @override
  String get importAction => 'Importieren';

  @override
  String get exportLyricsLabel => 'Songtext-Sicherung exportieren';

  @override
  String get exportLyricsDescription =>
      'Alle zwischengespeicherten und angepassten Songtexte als JSON-Datei exportieren';

  @override
  String get importLyricsLabel => 'Songtext-Sicherung importieren';

  @override
  String get importLyricsDescription =>
      'Songtext-Cache aus einer exportierten JSON-Datei importieren';

  @override
  String get importLyrics => 'Songtext importieren';

  @override
  String get importLyricsSuccess => 'Songtext erfolgreich importiert';

  @override
  String get importLyricsFailed => 'Fehler beim Importieren des Songtexts';

  @override
  String get emptyLyricsFile => 'Songtext-Datei ist leer';

  @override
  String exportSuccess(int count) {
    return '$count Songtexte erfolgreich exportiert.';
  }

  @override
  String exportFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String importSuccess(int count) {
    return 'Import abgeschlossen! $count Songtexte erfolgreich importiert.';
  }

  @override
  String importFailed(String error) {
    return 'Import fehlgeschlagen: $error';
  }

  @override
  String get importConflictsTitle => 'Import-Konflikte';

  @override
  String importConflictsMessage(int conflictCount) {
    return '$conflictCount widersprüchliche Songtexte in der Sicherung gefunden (existieren lokal, sind aber unterschiedlich). Bitte wählen Sie eine Vorgehensweise:';
  }

  @override
  String get overwriteAll => 'Alle überschreiben';

  @override
  String get skipAllConflicts => 'Konflikte überspringen';

  @override
  String get decideOneByOne => 'Einzeln entscheiden';

  @override
  String conflictResolutionTitle(int current, int total) {
    return 'Konflikt lösen ($current/$total)';
  }

  @override
  String get conflictExistingLabel => 'Vorhandene Songtexte';

  @override
  String get conflictImportedLabel => 'Importierte Songtexte';

  @override
  String conflictSourceLabel(String source) {
    return 'Quelle: $source';
  }

  @override
  String conflictTimeLabel(String time) {
    return 'Zeit: $time';
  }

  @override
  String get overwriteThis => 'Überschreiben';

  @override
  String get skipThis => 'Überspringen';

  @override
  String get overwriteRemaining => 'Alle verbleibenden überschreiben';

  @override
  String get skipRemaining => 'Alle verbleibenden überspringen';

  @override
  String get invalidBackupFile => 'Ungültige Sicherungsdatei';

  @override
  String get exportLogs => 'Protokolle exportieren';

  @override
  String get supportOnAfdian => 'Auf Afdian unterstützen';

  @override
  String get exportLogsSuccess => 'Protokolle erfolgreich exportiert';

  @override
  String get exportLogsFailed => 'Exportieren der Protokolle fehlgeschlagen';

  @override
  String get noLogFileFound => 'Keine Protokolldatei gefunden';

  @override
  String get uiDisplayScale => 'UI-Skalierung';

  @override
  String get uiDisplayScaleDescription =>
      'Größe aller UI-Elemente und Texte global anpassen, optimiert für Fahrzeug-Displays';

  @override
  String get uiDisplayScaleDialogTitle => 'UI-Skalierung / Fahrzeugmodus';

  @override
  String uiDisplayScaleCurrent(int percent) {
    return 'Aktuelle Skalierung: $percent%';
  }

  @override
  String get audioSettings => 'Audio-Einstellungen';

  @override
  String get audioSettingsDescription =>
      'Audioausgabe, Equalizer, Überblendung und Lautheitsnormalisierung verwalten.';

  @override
  String get equalizerBandCount => 'Anzahl der Equalizer-Bänder';

  @override
  String get equalizerBandCountDescription =>
      'Anzahl der im Equalizer angezeigten Bänder konfigurieren. Bei vielen Bändern wird automatisches horizontales Scrollen aktiviert.';

  @override
  String bandsCountOption(int count) {
    return '$count Bänder';
  }

  @override
  String get enableFadeEffect => 'Audio-Überblendungseffekt';

  @override
  String get enableFadeEffectDescription =>
      'Sanfte Ein-/Ausblendungen und Überblendungen beim Titelwechsel, Abspielen und Pausieren aktivieren';

  @override
  String get buttonLayoutSettings => 'Schaltflächen-Layout';

  @override
  String get playbackButtonLayoutTitle =>
      'Schaltflächen-Layout der Wiedergabeseite';

  @override
  String get playbackButtonLayoutDescription =>
      'Passen Sie die Reihenfolge und Anzeige der Schaltflächen in den 7- und 5-Schaltflächen-Zeilen an';

  @override
  String get topButtonsRowTitle => 'Reihenfolge der 7-Schaltflächen-Zeile';

  @override
  String get mainButtonsRowTitle =>
      'Linker & rechter Button der 5-Schaltflächen-Zeile';

  @override
  String get mainControlsLeftButton => 'Linke Schaltfläche';

  @override
  String get mainControlsRightButton => 'Rechte Schaltfläche';

  @override
  String get lyricsHeaderRightButtonTitle =>
      'Rechte Schaltfläche bei eingeklappter Songtext-Titelleiste';

  @override
  String get resetButtonOrder => 'Standard-Layout wiederherstellen';

  @override
  String get btnMore => 'Mehr-Menü';

  @override
  String get btnFavorite => 'Favorit';

  @override
  String get btnPlaylistMode => 'Wiedergabemodus';

  @override
  String get btnShuffle => 'Zufallswiedergabe';

  @override
  String get btnTagCompletion => 'Tag-Vervollständigung';

  @override
  String get btnSleepTimer => 'Sleeptimer';

  @override
  String get btnEqualizer => 'Equalizer';

  @override
  String get btnVisualizer => 'Visualizer';

  @override
  String get btnVolume => 'Lautstärke';

  @override
  String get remoteControlAction => 'Fernsteuerung';

  @override
  String get remoteControlRequestTitle => 'Fernsteuerungsanfrage';

  @override
  String remoteControlRequestFrom(String name) {
    return 'Gerät \"$name\" möchte die Wiedergabe steuern';
  }

  @override
  String get remotePinPairHint =>
      'Bitte gib den folgenden Kopplungs-PIN-Code auf dem Steuergerät ein:';

  @override
  String get remotePinExpiresIn => 'PIN läuft ab in:';

  @override
  String get allowDirectly => 'Direkt zulassen';

  @override
  String get enterRemotePinTitle => 'Gerätekopplung';

  @override
  String enterRemotePinPrompt(String name) {
    return 'Gib die 4-stellige PIN ein, die auf \"$name\" angezeigt wird:';
  }

  @override
  String get remotePinInvalid =>
      'Ungültige oder abgelaufene PIN. Bitte versuche es erneut.';

  @override
  String remotePinCooldown(int seconds) {
    return 'Falsche PIN, erneuter Versuch in ${seconds}s';
  }

  @override
  String remotePinAttemptsRemaining(int count) {
    return '(noch $count Versuche)';
  }

  @override
  String get remotePinTooManyAttempts =>
      'Zu viele Fehlversuche. Kopplungssitzung abgelaufen.';

  @override
  String get remoteConnected => 'Verbunden';

  @override
  String get remoteConnecting => 'Verbinde...';

  @override
  String get remoteDisconnect => 'Trennen';

  @override
  String get remoteConnectFailed => 'Fernverbindung fehlgeschlagen';

  @override
  String controlledByRemoteDevices(String devices) {
    return 'Wird von folgenden Remote-Geräten gesteuert: $devices';
  }

  @override
  String get trustedDevicesTitle => 'Vertrauenswürdige Fernbedienungsgeräte';

  @override
  String get manageTrustedDevicesTitle =>
      'Vertrauenswürdige Fernbedienungsgeräte verwalten';

  @override
  String get removeTrustedDevice => 'Vertrauen entfernen';

  @override
  String get noMusicPlaying => 'Keine Musikwiedergabe';

  @override
  String get previousSong => 'Vorheriger Titel';

  @override
  String get nextSong => 'Nächster Titel';

  @override
  String get shufflePlayback => 'Zufallswiedergabe';

  @override
  String get allowRemoteControlTitle => 'Fernsteuerung zulassen';

  @override
  String get allowRemoteControlSubtitle =>
      'Ermöglicht anderen LAN-Geräten nach der Kopplung die Steuerung der Musikwiedergabe';

  @override
  String get onlyAllowTrustedRemoteControlTitle =>
      'Nur vertrauenswürdige Geräte zulassen';

  @override
  String get onlyAllowTrustedRemoteControlSubtitle =>
      'Nur vertrauenswürdigen Geräten die direkte Verbindung erlauben und neue Kopplungsanfragen ablehnen';

  @override
  String get onlyTrustedDevicesNoDevicesHint =>
      'Noch keine vertrauenswürdigen Geräte. Bitte koppeln Sie zuerst ein Gerät.';

  @override
  String get onlyTrustedRemoteDevicesAllowed =>
      'Dieser Host erlaubt nur Verbindungen von vertrauenswürdigen Geräten';

  @override
  String get remoteControlDisabledOnHost =>
      'Fernsteuerung ist auf dem Zielgerät deaktiviert';

  @override
  String get trustThisDevice =>
      'Diesem Gerät vertrauen und künftig automatisch zulassen';

  @override
  String get remoteRequestRejected =>
      'Die Verbindungsanfrage wurde vom Zielgerät abgelehnt.';

  @override
  String get turkishLanguage => 'Türkisch';

  @override
  String get nativeLanguageTr => 'Türkçe';

  @override
  String trustedDevicesCount(int count) {
    return '$count vertrauenswürdige Geräte';
  }

  @override
  String get noTrustedDevices => 'Keine vertrauenswürdigen Geräte';

  @override
  String get noTrustedDevicesHint =>
      'Geräte werden hier angezeigt, wenn beim Koppeln „Diesem Gerät vertrauen“ ausgewählt wurde';

  @override
  String pairedAtFormat(String time) {
    return 'Gekoppelt am: $time';
  }

  @override
  String transferCancelled(String direction) {
    return '$direction abgebrochen';
  }

  @override
  String get audioFiles => 'Audiodateien';

  @override
  String get remotePairCancelledByClient =>
      'Die Kopplungsanfrage wurde vom Zielgerät abgebrochen.';

  @override
  String get proFeatureAiLyricsTitle =>
      'KI-Wort-für-Wort-Songtexte & Übersetzung';

  @override
  String get proFeatureAiLyricsDesc =>
      'KI-basierte Wort-für-Wort-Karaoke-Songtextgenerierung, Zeitachsen-Synchronisation und Übersetzung';

  @override
  String get proFeatureTagCompletionTitle => 'Metadaten-Autovervollständigung';

  @override
  String get proFeatureTagCompletionDesc =>
      'Automatische Vervollständigung von Tags und Album-Metadaten über MusicBrainz';

  @override
  String get proFeatureEqualizerTitle =>
      'Mehrband-Equalizer & Geschwindigkeit (EQ)';

  @override
  String get proFeatureEqualizerDesc =>
      'Professionelle Frequenzabstimmung, 0,5x–5,0x Wiedergabegeschwindigkeit, Vorverstärkung und Soundstile';

  @override
  String get proFeatureCustomThemeColorTitle =>
      'Vollspektrum-Designs & Erweiterte Farbgebung';

  @override
  String get proFeatureCustomThemeColorDesc =>
      'Schalten Sie die freie Farbauswahlpalette und exklusive Premium-Voreinstellungen frei';

  @override
  String get proFeatureFftVisualizerTitle => 'Echtzeit-FFT-Audiospektrum';

  @override
  String get proFeatureFftVisualizerDesc =>
      '6 Spektrum-Stile (Klassische Balken, Glatte Welle, Schwebende Kappen, Radial Halo, Neon-Matrix, Gespiegelte Welle) & Vollbild-Ambient-Modus';

  @override
  String get proFeatureWaveformBarTitle =>
      'Dynamische Wellenform-Fortschrittsleiste';

  @override
  String get proFeatureWaveformBarDesc =>
      'Echtzeit-Wellenformextraktion mit flüssiger interaktiver Suche';

  @override
  String get proFeatureLanSharingTitle =>
      'Geräteübergreifende Playlist- & Songtext-Synchronisation';

  @override
  String get proFeatureLanSharingDesc =>
      'Blitzschnelle geräteübergreifende Synchronisation von Playlists, Songtexten und Musikdateien im LAN';

  @override
  String get proFeatureRemoteControlTitle =>
      'Geräteübergreifende Fernsteuerung';

  @override
  String get proFeatureRemoteControlDesc =>
      'Nahtlose Verbindung und kabellose Wiedergabesteuerung zwischen Geräten';

  @override
  String get proFeatureTranscoderTitle => 'Stapel-Audiokonverter';

  @override
  String get proFeatureTranscoderDesc =>
      'Schnelle verlustfreie Formatkonvertierung und Export für tragbare Geräte';

  @override
  String get proFeatureCloudLibraryTitle => 'Cloud-Mediathek';

  @override
  String get proFeatureCloudLibraryDesc =>
      'Remote-Medienserver über WebDAV, Navidrome, Jellyfin und SMB streamen und durchsuchen';

  @override
  String get proFeatureDynamicMeshBackgroundTitle =>
      'Dynamischer Mesh-Hintergrund';

  @override
  String get proFeatureDynamicMeshBackgroundDesc =>
      'Fließende Farbverlaufsanimationen basierend auf Album-Cover mit anpassbarer Geschwindigkeit';

  @override
  String get proFeatureCustomImageBackgroundTitle =>
      'Benutzerdefiniertes Hintergrundbild';

  @override
  String get proFeatureCustomImageBackgroundDesc =>
      'Importieren Sie Ihre Lieblingsfotos und Hintergrundbilder für ein immersives Wiedergabeerlebnis';

  @override
  String get proFeatureBlendedArtworkBackgroundTitle =>
      'Verschmolzenes Cover-Hintergrundbild';

  @override
  String get proFeatureBlendedArtworkBackgroundDesc =>
      'Randloses Cover mit weichem Fokusübergang und zweifarbigem Ambient-Verlauf für große Bildschirme';

  @override
  String get proFeatureWasapiExclusiveTitle =>
      'WASAPI Exklusivmodus & Bit-Perfect';

  @override
  String get proFeatureWasapiExclusiveDesc =>
      'Windows-Audiomixer umgehen für bitgenaue audiophile Direktausgabe';

  @override
  String get proCommunityUnlocked =>
      'Community-Edition: Alle Pro-Funktionen dauerhaft freigeschaltet';

  @override
  String proTrialActive(int days) {
    return 'Kostenlose Testphase aktiv (noch $days Tage)';
  }

  @override
  String get proTrialExpired =>
      'Testphase abgelaufen. Upgrade auf Pro für alle Funktionen';

  @override
  String get proPermanentlyActivated =>
      'Alle Pro-Funktionen dauerhaft aktiviert';

  @override
  String proStatusTrialTitle(int days) {
    return 'Lizenzstatus: $days Tage kostenlose Testphase aktiv';
  }

  @override
  String get proStatusTrialExpiredTitle =>
      'Lizenzstatus: Testphase abgelaufen (Funktionen eingeschränkt)';

  @override
  String get proStatusActivatedTitle => 'Lizenzstatus: Vynody Pro aktiviert';

  @override
  String proSettingsTrialRemaining(int days) {
    return 'Noch $days Tage Testphase';
  }

  @override
  String get proSettingsUpgradePrompt =>
      'Upgrade für KI-Texte, FFT-Spektrum und Pro-Funktionen';

  @override
  String get proSettingsLifetimeNotice =>
      'Alle Pro-Funktionen und zukünftige Updates inklusive';

  @override
  String proSettingsCardTrialSubtitle(int days) {
    return 'Noch $days Tage · AI-Synchrontexte, geräteübergreifende Synchronisierung & mehr';
  }

  @override
  String get proSettingsCardExpiredSubtitle =>
      'Upgrade auf Pro für AI-Synchrontexte, geräteübergreifende Synchronisierung & mehr';

  @override
  String get proSettingsCardActivatedSubtitle =>
      'Alle Funktionen inklusive AI-Synchrontexte und geräteübergreifender Synchronisierung freigeschaltet';

  @override
  String get proSettingsUpgrade => 'Upgrade';

  @override
  String get proSettingsView => 'Ansehen';

  @override
  String get connectingToStore => 'Verbindung zum Store wird hergestellt...';

  @override
  String get buyFullVersionWindowsTrial =>
      'Vollversion im Microsoft Store kaufen';

  @override
  String get buyFullVersionWindows => 'Vollversion im Microsoft Store kaufen';

  @override
  String unlockProLifetimeWithPrice(String price) {
    return '$price Dauerhafte Pro-Freischaltung';
  }

  @override
  String get buyProTrialEarly => 'Dauerhafte Pro-Lizenz kaufen';

  @override
  String get upgradeToProNow => 'Jetzt auf Pro upgraden';

  @override
  String get iUnderstand => 'Verstanden';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get redeemCode => 'Code einlösen';

  @override
  String get restoringPurchases => 'Käufe werden wiederhergestellt...';

  @override
  String get sharingProDescription =>
      'Die LAN-Verbindung ist eine exklusive Vynody Pro-Funktion. Schalten Sie sie frei, um blitzschnelle Dateiübertragung, Mediathek-Synchronisation und drahtlose Fernsteuerung im lokalen Netzwerk zu nutzen.';

  @override
  String get sharingHighlightSpeedTitle => 'Schnelle LAN-Übertragung';

  @override
  String get sharingHighlightSpeedDesc =>
      'Direkte verlustfreie Übertragung im WLAN ohne Datenverbrauch oder Komprimierung.';

  @override
  String get sharingHighlightSyncTitle => 'Mediathek- & Text-Synchronisation';

  @override
  String get sharingHighlightSyncDesc =>
      'Ein-Klick-Übertragung heruntergeladener Texte und Lieder zur geräteübergreifenden Synchronisation.';

  @override
  String get sharingHighlightRemoteTitle => 'Kabellose Fernsteuerung';

  @override
  String get sharingHighlightRemoteDesc =>
      'Nahtlose Steuerung von Wiedergabe, Titeln und Lautstärke über Smartphones, Tablets und PCs.';

  @override
  String get sharingHighlightSecurityTitle =>
      'Ende-zu-Ende TLS-Verschlüsselung';

  @override
  String get sharingHighlightSecurityDesc =>
      'Vollständige TLS-Zertifikatsverschlüsselung und Geräte-Pairing für sichere Übertragungen.';

  @override
  String get upgradeToProToUnlock => 'Auf Vynody Pro upgraden';

  @override
  String get proOneTimePurchaseNotice =>
      'Einmaliger Kauf, schaltet alle Pro-Funktionen auf dieser Plattform dauerhaft frei';

  @override
  String get proOneTimePurchaseNoticeApple =>
      'Einmaliger Kauf, schaltet alle Pro-Funktionen auf Apple-Plattformen (iPhone / iPad / Mac) dauerhaft frei';

  @override
  String get proUniversalPurchaseNoticeApple =>
      'Einmaliger Kauf, nutzbar auf iPhone, iPad und Mac';

  @override
  String get iapPurchaseSuccess =>
      'Vynody Pro erfolgreich gekauft! Vielen Dank für Ihre Unterstützung!';

  @override
  String get iapRestoreSuccess =>
      'Vynody Pro-Käufe erfolgreich wiederhergestellt!';

  @override
  String iapPurchaseCancelledOrFailed(String message) {
    return 'Kauf nicht abgeschlossen oder abgebrochen: $message';
  }

  @override
  String get tabLanSharing => 'LAN-Freigabe & Fernbedienung';

  @override
  String get tabCloudServers => 'Cloud-Mediaserver';

  @override
  String get addRemoteServer => 'Mediaserver hinzufügen';

  @override
  String get editRemoteServer => 'Mediaserver bearbeiten';

  @override
  String get serverName => 'Servername';

  @override
  String get serverNameAlreadyExists =>
      'Servername existiert bereits. Bitte wählen Sie einen anderen Namen.';

  @override
  String get serverType => 'Servertyp';

  @override
  String get serverUrl => 'Server-URL';

  @override
  String get serverUsername => 'Benutzername';

  @override
  String get serverPassword => 'Passwort / Token';

  @override
  String get customPath => 'Benutzerdefinierter Pfad (optional)';

  @override
  String get maxBitRate => 'Max. Transkodierungsbitrate (kbps)';

  @override
  String get ignoreSsl => 'SSL-Zertifikatsfehler ignorieren';

  @override
  String get connectionSuccess => 'Erfolgreich verbunden';

  @override
  String get connectionFailed => 'Verbindung fehlgeschlagen';

  @override
  String get noRemoteServers => 'Keine Mediaserver hinzugefügt';

  @override
  String get noRemoteServersDesc =>
      'Fügen Sie Navidrome (Subsonic) oder WebDAV-Server hinzu, um Ihre private Cloud-Musik zu streamen';

  @override
  String get browseServer => 'Durchsuchen';

  @override
  String get manageServer => 'Verwalten';

  @override
  String get deleteServerConfirm =>
      'Möchten Sie diese Mediaserver-Verbindung wirklich entfernen?';

  @override
  String get remoteSongCannotEditTags =>
      'Tags von Remote-Titeln können nicht geändert werden';

  @override
  String get addToServerPlaylist => 'Zur Server-Wiedergabeliste hinzufügen';

  @override
  String get addToLocalPlaylist => 'Zur lokalen Wiedergabeliste hinzufügen';

  @override
  String get serverPlaylists => 'Server-Wiedergabelisten';

  @override
  String get localPlaylists => 'Lokale Wiedergabelisten';

  @override
  String get createNewServerPlaylist => 'Server-Wiedergabeliste erstellen';

  @override
  String get downloadSong => 'Titel herunterladen';

  @override
  String get downloadAlbum => 'Ganzes Album herunterladen';

  @override
  String get downloadArtist => 'Alle Titel des Interpreten herunterladen';

  @override
  String downloadStarted(Object title) {
    return 'Wird heruntergeladen: $title';
  }

  @override
  String downloadCompleted(Object title) {
    return 'In lokaler Bibliothek gespeichert: $title';
  }

  @override
  String downloadFailed(Object error) {
    return 'Download fehlgeschlagen: $error';
  }

  @override
  String get alreadyDownloaded =>
      'Dieser Titel existiert bereits in der lokalen Bibliothek';

  @override
  String get starItem => 'Auf Server als Favorit markieren';

  @override
  String get unstarItem => 'Vom Server-Favoriten entfernen';

  @override
  String get starredSuccess => 'Zu Server-Favoriten hinzugefügt';

  @override
  String get unstarredSuccess => 'Aus Server-Favoriten entfernt';

  @override
  String batchDownloadStarted(Object count) {
    return '$count Titel werden im Hintergrund heruntergeladen...';
  }

  @override
  String batchDownloadCompleted(Object count) {
    return '$count Titel in die lokale Bibliothek heruntergeladen';
  }

  @override
  String get viewAlbum => 'Album anzeigen';

  @override
  String get viewArtist => 'Interpret anzeigen';

  @override
  String get downloadManager => 'Download-Manager';

  @override
  String get downloadingTab => 'Wird heruntergeladen';

  @override
  String get completedTab => 'Abgeschlossen';

  @override
  String get pauseAll => 'Alle pausieren';

  @override
  String get resumeAll => 'Alle fortsetzen';

  @override
  String get cancelAll => 'Alle abbrechen';

  @override
  String get clearCompleted => 'Verlauf löschen';

  @override
  String get noActiveDownloads => 'Keine aktiven Downloads';

  @override
  String get noCompletedDownloads =>
      'Keine abgeschlossenen Downloads vorhanden';

  @override
  String get viewDownloadProgress => 'Fortschritt anzeigen';

  @override
  String get addedToDownloadQueue => 'Zur Download-Warteschlange hinzugefügt';

  @override
  String batchAddedToDownloadQueue(Object count) {
    return '$count Titel zur Download-Warteschlange hinzugefügt';
  }

  @override
  String get downloadFolder => 'Download-Speicherort';

  @override
  String get downloadAllAudio => 'Alle Audiodateien im Ordner herunterladen';

  @override
  String get starredSongs => 'Lieblingslieder';

  @override
  String get starredSongsDesc => 'Favorisierte Titel auf dem Navidrome-Server';

  @override
  String get starredArtists => 'Favorisierte Interpreten';

  @override
  String get starredAlbums => 'Favorisierte Alben';

  @override
  String get shuffleAlbumOrder => 'Album-Reihenfolge mischen';

  @override
  String get threeDView => '3D-Ansicht';

  @override
  String receiveFailed(Object fileName) {
    return 'Empfangen von \"$fileName\" fehlgeschlagen';
  }

  @override
  String get quickPresets => 'Schnellvoreinstellungen';

  @override
  String get presetStandard => '100% Standard';

  @override
  String get presetModerate => '125% Moderat';

  @override
  String get presetCarRecommended => '135% Für Fahrzeuge empfohlen';

  @override
  String get presetLarge => '150% Groß';

  @override
  String get safFallbackScanningNotice =>
      '(Medienberechtigung nicht erteilt, SAF-Kompatibilitätsscan aktiviert, Scan kann langsamer sein)';

  @override
  String get justNow => 'Gerade eben';

  @override
  String minutesAgo(Object minutes) {
    return 'Vor $minutes Min.';
  }

  @override
  String todayTime(Object time) {
    return 'Heute $time';
  }

  @override
  String yesterdayTime(Object time) {
    return 'Gestern $time';
  }

  @override
  String get playlists => 'Playlists';

  @override
  String get songs => 'Titel';

  @override
  String createdPlaylistSuccess(String name) {
    return 'Playlist erstellt: $name';
  }

  @override
  String get loadingAlbumTracks => 'Lade Albumtitel...';

  @override
  String get loadingArtistTracks => 'Lade Künstlertitel...';

  @override
  String get downloadPrepLoadingTracks => 'Titel werden geladen';

  @override
  String get downloadPrepQueueingTracks =>
      'Wird zur Download-Warteschlange hinzugefügt';

  @override
  String trackLoadLoadedKnown(int loaded, int total) {
    return '$loaded von $total geladen';
  }

  @override
  String trackLoadLoadedUnknown(int loaded) {
    return '$loaded geladen';
  }

  @override
  String trackLoadQueuedKnown(int loaded, int total) {
    return '$loaded von $total eingereiht';
  }

  @override
  String trackLoadQueuedUnknown(int loaded) {
    return '$loaded eingereiht';
  }

  @override
  String get loadingFolderAudio => 'Lade Ordner-Audio...';

  @override
  String get noAudioFilesInFolder => 'Keine Audiodateien in diesem Ordner';

  @override
  String failedToLoadFolder(String error) {
    return 'Fehler beim Laden des Ordners: $error';
  }

  @override
  String get starFailed => 'Favorisieren fehlgeschlagen';

  @override
  String playAlbumFailed(String error) {
    return 'Album konnte nicht abgespielt werden: $error';
  }

  @override
  String get sortAllAZ => 'Alle (A-Z)';

  @override
  String get sortRecentlyPlayed => 'Kürzlich gespielt';

  @override
  String get sortMostPlayed => 'Meistgespielt';

  @override
  String get sortStarred => 'Favorisiert';

  @override
  String get sortRandom => 'Zufällig';

  @override
  String get filterAlbums => 'Alben filtern...';

  @override
  String get filterSongs => 'Titel filtern...';

  @override
  String get noSongsOnServer => 'Keine Titel auf dem Server gefunden';

  @override
  String get noMatchingSongs => 'Keine passenden Titel';

  @override
  String get searchInGenre => 'Alben oder Titel in diesem Genre suchen';

  @override
  String get noMatchingInGenre => 'Keine passenden Alben oder Titel';

  @override
  String get searchInArtist => 'Alben oder Titel dieses Künstlers suchen';

  @override
  String get noMatchingInArtist => 'Keine passenden Alben oder Titel';

  @override
  String get searchInYear => 'Alben oder Titel dieses Jahres suchen';

  @override
  String get noMatchingInYear => 'Keine passenden Alben oder Titel';

  @override
  String errorLoadingSongs(String error) {
    return 'Fehler beim Laden der Titel: $error';
  }

  @override
  String get starredSongsOnly => 'Favorisiert';

  @override
  String get loadMore => 'Mehr laden';

  @override
  String get filterArtists => 'Künstler filtern...';

  @override
  String get searchPlaylists => 'Playlists suchen...';

  @override
  String get searchRemoteHint => 'Titel, Alben, Künstler suchen...';

  @override
  String get searchLibraryHint => 'Titel, Alben, Künstler, Playlists suchen...';

  @override
  String errorLoadingAlbums(String error) {
    return 'Fehler beim Laden der Alben: $error';
  }

  @override
  String get noAlbumsOnServer => 'Keine Alben auf dem Server gefunden';

  @override
  String get noMatchingAlbums => 'Keine passenden Alben';

  @override
  String get playAlbum => 'Album abspielen';

  @override
  String get shuffleAlbum => 'Album zufällig abspielen';

  @override
  String errorLoadingArtists(String error) {
    return 'Fehler beim Laden der Künstler: $error';
  }

  @override
  String get noArtistsFound => 'Keine Künstler gefunden';

  @override
  String get noMatchingArtists => 'Keine passenden Künstler';

  @override
  String get noArtistSelected => 'Kein Künstler ausgewählt';

  @override
  String errorLoadingPlaylists(String error) {
    return 'Fehler beim Laden der Playlists: $error';
  }

  @override
  String get noPlaylistsFound => 'Keine Playlists gefunden';

  @override
  String get noMatchingPlaylists => 'Keine passenden Playlists';

  @override
  String get noPlaylistSelected => 'Keine Playlist ausgewählt';

  @override
  String get typeToSearch => 'Tippen Sie etwas ein, um zu suchen';

  @override
  String get albumNotFound => 'Albumdetails nicht gefunden';

  @override
  String playingTracksCount(int count) {
    return 'Spiele $count Titel';
  }

  @override
  String get artistNotFound => 'Künstlerdetails nicht auf dem Server gefunden';

  @override
  String get noTracksForArtist => 'Keine Titel für diesen Künstler gefunden';

  @override
  String get noAlbumsForArtist => 'Keine Alben für diesen Künstler gefunden';

  @override
  String get playlistNotFound =>
      'Playlistdetails nicht auf dem Server gefunden';

  @override
  String removedFromPlaylistSuccess(String title) {
    return '„$title“ aus Playlist entfernt';
  }

  @override
  String get removeTrackFailed => 'Titel konnte nicht entfernt werden';

  @override
  String get playlistDeleted => 'Playlist gelöscht';

  @override
  String get deletePlaylistFailed => 'Playlist konnte nicht gelöscht werden';

  @override
  String byAuthor(String author) {
    return 'von $author';
  }

  @override
  String get downloadAllTracks => 'Alle herunterladen';

  @override
  String get downloadFailedGeneric => 'Download fehlgeschlagen';

  @override
  String downloadPaused(String progress) {
    return 'Pausiert ($progress%)';
  }

  @override
  String get waitingInQueue => 'In Warteschlange...';

  @override
  String get downloadCancelled => 'Abgebrochen';

  @override
  String get remoteServerDownloadsDisabled =>
      'Downloads sind auf diesem Server deaktiviert';

  @override
  String get remoteDownloadNotAudioResponse =>
      'Der Server hat eine Fehlerseite statt Audio geliefert. Bitte die Reverse-Proxy-Einstellungen prüfen';

  @override
  String get remoteDownloadUnauthorized =>
      'Der Server hat den Download abgelehnt: Anmeldung fehlgeschlagen oder keine Download-Berechtigung';

  @override
  String get remoteDownloadTrackMissing =>
      'Dieser Titel ist auf dem Server nicht mehr vorhanden. Er wurde möglicherweise gelöscht oder ist nicht zugänglich';

  @override
  String fileNotFoundAtPath(String path) {
    return 'Datei nicht gefunden unter $path';
  }

  @override
  String addedTracksToPlaylistSuccess(int count, String name) {
    return '$count Titel zu „$name“ hinzugefügt';
  }

  @override
  String get addToPlaylistFailed =>
      'Konnte nicht zur Playlist hinzugefügt werden';

  @override
  String errorAddingToPlaylist(String error) {
    return 'Fehler beim Hinzufügen zur Playlist: $error';
  }

  @override
  String createdPlaylistWithTracksSuccess(String name, int count) {
    return 'Playlist „$name“ mit $count Titeln erstellt';
  }

  @override
  String get createServerPlaylistFailed =>
      'Server-Playlist konnte nicht erstellt werden';

  @override
  String errorCreatingPlaylist(String error) {
    return 'Fehler beim Erstellen der Playlist: $error';
  }

  @override
  String get noServerPlaylistsFound => 'Keine Server-Playlists gefunden';

  @override
  String get download => 'Herunterladen';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get remove => 'Entfernen';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get copyFilePath => 'Dateipfad kopieren';

  @override
  String get openFolder => 'Ordner öffnen';

  @override
  String get copyFolderName => 'Ordnernamen kopieren';

  @override
  String get copyFolderPath => 'Ordnerpfad kopieren';

  @override
  String errorWithMessage(String error) {
    return 'Fehler: $error';
  }

  @override
  String get importPlaylist => 'Playlist importieren';

  @override
  String get exportPlaylist => 'Playlist exportieren';

  @override
  String get exportPlaylistAsM3u => 'Als M3U exportieren';

  @override
  String importPlaylistSuccess(String name, int count) {
    return 'Playlist \"$name\" erfolgreich importiert ($count Titel)';
  }

  @override
  String get exportPlaylistSuccess => 'Playlist erfolgreich exportiert';

  @override
  String importPlaylistFailed(String error) {
    return 'Playlist-Import fehlgeschlagen: $error';
  }

  @override
  String exportPlaylistFailed(String error) {
    return 'Playlist-Export fehlgeschlagen: $error';
  }

  @override
  String get noSongsInPlaylist => 'Keine Titel in der Playlist';

  @override
  String get sendPlaylistsToDeviceAction => 'Playlists an Gerät senden';

  @override
  String get selectPlaylistsToSend => 'Zu sendende Playlists auswählen';

  @override
  String sendPlaylistsSuccess(int count) {
    return '$count Playlist(s) erfolgreich gesendet';
  }

  @override
  String receivePlaylistsSuccess(int count) {
    return '$count Playlist(s) erfolgreich empfangen';
  }

  @override
  String sendPlaylistsFailed(String error) {
    return 'Playlists senden fehlgeschlagen: $error';
  }

  @override
  String syncingPlaylistsToDevice(String device) {
    return 'Sende Playlists an „$device“...';
  }

  @override
  String get incomingPlaylistImportTitle => 'Playlist-Freigabeanfrage';

  @override
  String incomingPlaylistImportFrom(
    String senderName,
    int count,
    int songsCount,
  ) {
    return 'Gerät „$senderName“ möchte Ihnen $count Playlists ($songsCount Titel) senden.';
  }

  @override
  String get noPlaylistsAvailable => 'Keine Playlists verfügbar';

  @override
  String get playlistRequestRejected => 'Playlist-Anfrage wurde abgelehnt';

  @override
  String get windowsAudioOutputTitle => 'Audioausgabemodus (Windows)';

  @override
  String get windowsAudioOutputDescription =>
      'Wählen Sie den Shared-Modus oder den WASAPI-Exklusivmodus (der Exklusivmodus umgeht die Windows-Audio-Engine für eine bitgenaue High-Fidelity-Ausgabe).';

  @override
  String get audioOutputModeShared => 'Standard-Shared-Modus';

  @override
  String get audioOutputModeExclusive => 'WASAPI-Exklusivmodus (Bit-Perfect)';

  @override
  String get audioOutputDeviceTitle => 'Audioausgabegerät';

  @override
  String get audioOutputDeviceDefault => 'Systemstandard-Audiogerät';

  @override
  String get wasapiBitPerfectTitle =>
      'Abtastrate automatisch anpassen (Bit-Perfect)';

  @override
  String get wasapiBitPerfectDescription =>
      'Konfiguriert die DAC-Hardware-Abtastrate automatisch passend zur Audiodatei ohne Resampling.';

  @override
  String get wasapiReleaseOnPauseTitle => 'Gerät bei Pause freigeben';

  @override
  String get wasapiReleaseOnPauseDescription =>
      'Gibt den Audio-Endpunkt bei Pause vorübergehend frei, damit andere Anwendungen Audio wiedergeben können.';

  @override
  String get activeHardwareFormatTitle => 'Aktives Hardware-Format';

  @override
  String get activeHardwareFormatDescription =>
      'Aktive DAC-Abtastrate und Bittiefe';

  @override
  String get activeHardwareBitPerfectBadge => 'Bit-Perfect Direct';

  @override
  String get exclusiveModeTitle => 'Exklusivmodus';

  @override
  String get exclusiveModeTooltip =>
      'WASAPI-Exklusivmodus ist aktiv (Audiogerät wird exklusiv gehalten)';

  @override
  String get toggleWasapiExclusive => 'WASAPI-Exklusivmodus umschalten';

  @override
  String get toggleWasapiExclusiveDescription =>
      'Schnelles Umschalten zwischen WASAPI-Exklusiv- und Shared-Audioausgabe (Windows)';

  @override
  String get wasapiExclusiveShortcutTitle =>
      'Tastenkürzel zum schnellen Umschalten';

  @override
  String get wasapiExclusiveShortcutDescription =>
      'Verwenden Sie ein Tastenkürzel, um schnell zwischen Exklusiv- und Shared-Modus umzuschalten';

  @override
  String get wasapiExclusiveEnabledNotice => 'WASAPI-Exklusivmodus aktiviert';

  @override
  String get audioSharedModeEnabledNotice => 'Zu Shared-Audiomodus gewechselt';

  @override
  String get editShortcutTitle => 'Tastenkürzel bearbeiten';

  @override
  String get nonRecommendedModelWarningTitle =>
      'Nicht empfohlener Modellhinweis';

  @override
  String nonRecommendedModelWarningMessage(
    String currentModel,
    String recommendedModel,
  ) {
    return 'Das aktuelle Modell zur Texterstellung ist \"$currentModel\", empfohlen wird jedoch \"$recommendedModel\". Nicht empfohlene Modelle können ungenaue Texte oder Zeitstempelversatz verursachen. Möchten Sie zum empfohlenen Modell wechseln?';
  }

  @override
  String get switchAndGenerate => 'Zum empfohlenen Modell wechseln';

  @override
  String get continueGeneration => 'Fortfahren';

  @override
  String get abortGeneration => 'Abbrechen';

  @override
  String get doNotShowAgain => 'Nicht mehr anzeigen';

  @override
  String get proxySettingsTitle => 'Netzwerk-Proxy';

  @override
  String get proxySettingsDescription =>
      'Proxy-Server für Netzwerkanfragen, Coverbilder und Audio-Streaming konfigurieren';

  @override
  String get proxyMode => 'Proxy-Modus';

  @override
  String get proxyModeSystem => 'System folgen';

  @override
  String get proxyModeSystemDesc =>
      'Netzwerk-Proxy-Einstellungen des Betriebssystems automatisch erkennen';

  @override
  String get proxyModeDirect => 'Direkt (Kein Proxy)';

  @override
  String get proxyModeDirectDesc =>
      'Direkt mit dem Netzwerk verbinden, ohne einen Proxy zu verwenden';

  @override
  String get proxyModeCustom => 'Benutzerdefinierter Proxy';

  @override
  String get proxyModeCustomDesc =>
      'Adresse und Port des HTTP-Proxy-Servers manuell angeben';

  @override
  String get proxyHost => 'Proxy-Server-Adresse';

  @override
  String get proxyHostHint => 'z. B. 127.0.0.1 oder proxy.example.com';

  @override
  String get proxyPort => 'Proxy-Port';

  @override
  String get proxyPortHint => 'z. B. 7890';

  @override
  String get proxyBypass => 'Proxy umgehen für (Whitelist)';

  @override
  String get proxyBypassHint =>
      'Durch Komma oder Semikolon getrennt, z. B. localhost, 127.0.0.1, <local>';

  @override
  String get proxyTestConnection => 'Verbindung testen';

  @override
  String get proxyTestSuccess => 'Proxy-Verbindungstest erfolgreich';

  @override
  String get proxyTestFailed => 'Proxy-Verbindungstest fehlgeschlagen';

  @override
  String get proxyHostPortInvalid =>
      'Bitte geben Sie eine gültige Proxy-Adresse und einen gültigen Port ein';

  @override
  String get sortPlaylists => 'Wiedergabelisten sortieren';

  @override
  String get sortServerOrder => 'Server-Reihenfolge';

  @override
  String get sortRecentlyUpdated => 'Kürzlich aktualisiert';

  @override
  String get sortRecentlyCreated => 'Kürzlich erstellt';

  @override
  String get sortCustom => 'Benutzerdefinierte Reihenfolge';

  @override
  String get addToMediaLibrary => 'Zur Medienbibliothek hinzufügen';

  @override
  String get removeFromMediaLibrary => 'Aus Medienbibliothek entfernen';

  @override
  String get addedToMediaLibrary =>
      'Zur Medienbibliothek hinzugefügt, Scan läuft im Hintergrund...';

  @override
  String get removedFromMediaLibrary => 'Aus der Medienbibliothek entfernt';

  @override
  String get indexingRemoteFolders => 'Remote-Ordner werden indiziert...';

  @override
  String get remoteMediaFolders => 'Remote-Netzwerkordner';

  @override
  String get remoteFolderAlreadyIndexed =>
      'Ordner ist bereits in der Medienbibliothek indiziert';

  @override
  String get remoteLibraryDisconnectConfirm =>
      'Von dieser Mediathek trennen? Zum erneuten Öffnen ist eine neue Verbindung nötig. Die Wiedergabe ist nicht betroffen.';

  @override
  String get remoteLibrary => 'Remote-Mediathek';

  @override
  String get remoteLibraryOverview => 'Übersicht';

  @override
  String get remoteLibraryBadge => 'Cloud';

  @override
  String get remoteLibraryTooltip => 'Aus Remote-Medienbibliothek';

  @override
  String get remoteSourceTitle => 'Remote-Medienquelle';

  @override
  String get remoteServer => 'Server';

  @override
  String get remoteChannel => 'Kanaltyp';

  @override
  String get remoteFolder => 'Remote-Ordner';

  @override
  String get remoteFilePath => 'Remote-Pfad';

  @override
  String get copyPath => 'Pfad kopieren';

  @override
  String get pathCopied => 'Pfad in die Zwischenablage kopiert';

  @override
  String get viewInRemoteFolder => 'Im Remote-Ordner anzeigen';

  @override
  String get remoteServerNotFound => 'Zugehöriger Medienserver nicht gefunden';

  @override
  String get visualizerCapDropSpeed => 'Deckel-Fallgeschwindigkeit';

  @override
  String get desktopLyrics => 'Desktop-Songtexte';

  @override
  String get enableDesktopLyrics => 'Desktop-Songtexte aktivieren';

  @override
  String get enableDesktopLyricsDescription =>
      'Schwebende, durchscheinende Songtexte immer im Vordergrund anzeigen';

  @override
  String get desktopLyricsWaylandPinHint =>
      'Aufgrund von Wayland-Einschränkungen kann das Fenster nicht automatisch im Vordergrund bleiben. Drücken Sie Alt+Space für das Fenstermenü oder aktivieren Sie „Immer im Vordergrund“ über das Kontextmenü oder die Systemeinstellungen.';

  @override
  String get lockDesktopLyrics => 'Songtext-Position sperren';

  @override
  String get lockDesktopLyricsDescription =>
      'Fensterposition fixieren und Verschieben deaktivieren; Hovern blendet Steuerung ein';

  @override
  String get desktopLyricsShowTranslation =>
      'Übersetzung / zweizeilige Songtexte anzeigen';

  @override
  String get desktopLyricsShowTranslationDescription =>
      'Zeigt beide Zeilen gleichzeitig an, wenn eine Übersetzung vorhanden ist';

  @override
  String get desktopLyricsShowBackground => 'Dauerhafter dunkler Hintergrund';

  @override
  String get desktopLyricsShowBackgroundDescription =>
      'Zeigt einen halbtransparenten Kapselhintergrund an, um die Lesbarkeit bei hellen Hintergrundbildern zu verbessern';

  @override
  String desktopLyricsFontSize(int size) {
    return 'Songtext-Schriftgröße ($size px)';
  }

  @override
  String get noTranslationAiPrompt =>
      'Für dieses Lied ist keine Übersetzung vorhanden. Mit KI übersetzen?';

  @override
  String get noKaraokeAiPrompt =>
      'Dieses Lied hat keine wortweisen Songtexte. Mit KI in Wort-für-Wort-/Karaoke-Texte umwandeln?';

  @override
  String get wordByWordLyricsEnabled => 'Wortweise Songtexte aktiviert';

  @override
  String get wordByWordLyricsDisabled => 'Wortweise Songtexte deaktiviert';

  @override
  String get ignoreSslDescription =>
      'Für selbstsignierte oder interne SSL-Zertifikate';

  @override
  String get copyCoverFailed => 'Cover konnte nicht kopiert werden';

  @override
  String get folderIsEmpty => 'Ordner ist leer';

  @override
  String get openDesktopLyrics => 'Desktop-Songtexte öffnen';

  @override
  String get closeDesktopLyrics => 'Desktop-Songtexte schließen';

  @override
  String get unlockDesktopLyrics =>
      'Desktop-Songtexte entsperren (Verschieben aktivieren)';

  @override
  String get lockDesktopLyricsTray =>
      'Desktop-Songtexte sperren (Feste Position)';

  @override
  String get msStoreLaunchFailed =>
      'Microsoft Store konnte nicht geöffnet werden. Bitte im Store suchen und kaufen.';

  @override
  String get storeConnectFailed =>
      'Verbindung zum App Store fehlgeschlagen. Bitte Netzwerk prüfen und erneut versuchen.';

  @override
  String get msStoreSyncSuccess =>
      'Kauf- und Lizenzstatus im Microsoft Store synchronisiert';

  @override
  String get allProFeaturesUnlocked =>
      'Keine Einlösung erforderlich. Alle Pro-Funktionen sind freigeschaltet.';

  @override
  String get cannotConnectToMediaServer =>
      'Verbindung zum Medienserver fehlgeschlagen. Bitte prüfen, ob der Dienst läuft.';

  @override
  String get playQueue => 'Wiedergabewarteschlange';

  @override
  String get clearPlaybackQueue => 'Wiedergabewarteschlange leeren';

  @override
  String get confirmClearPlaybackQueue =>
      'Möchten Sie wirklich alle anstehenden Titel in der Warteschlange löschen?';

  @override
  String get exitMultiSelect => 'Mehrfachauswahl beenden';

  @override
  String selectedItemsCount(Object count) {
    return '$count ausgewählt';
  }

  @override
  String removeFromQueueWithCount(Object count) {
    return 'Aus Warteschlange entfernen ($count Titel)';
  }

  @override
  String get cancelSelection => 'Auswahl aufheben';

  @override
  String get multiSelect => 'Mehrfachauswahl';

  @override
  String get create => 'Erstellen';

  @override
  String get moreOptions => 'Weitere Optionen';

  @override
  String get detachToStandaloneWindow => 'In eigenem Fenster öffnen';

  @override
  String get closeDrawer => 'Seitenleiste schließen';

  @override
  String get queueEmptyDragHint =>
      'Ziehen Sie Titel aus Bibliothek, Ordnern oder Wiedergabelisten hierher';

  @override
  String get appendToQueueEnd => 'Ans Ende der Warteschlange anhängen';

  @override
  String addedSongsToQueueEnd(Object count) {
    return '$count Titel ans Ende der Warteschlange angehängt';
  }

  @override
  String playlistSongsCleared(Object name) {
    return '\"$name\" geleert';
  }

  @override
  String playlistDeletedWithName(Object name) {
    return 'Wiedergabeliste \"$name\" gelöscht';
  }

  @override
  String get clearSongs => 'Titel leeren';

  @override
  String get playlistEmptyDragHint =>
      'Ziehen Sie Titel aus der Bibliothek\noder lokale Audiodateien direkt hierher';

  @override
  String get standaloneQueueWindowTitle =>
      'Wiedergabewarteschlange & Playlists - Vynody';

  @override
  String get standaloneQueueManagerTitle => 'Wiedergabewarteschlange - Vynody';

  @override
  String get dockBackToMainWindow => 'Wieder an Hauptfenster andocken';

  @override
  String get unpin => 'Oben lösen';

  @override
  String get playNow => 'Jetzt abspielen';

  @override
  String get standalonePlaylistDragHint =>
      'Lokale Audiodateien direkt hierher ziehen zum Hinzufügen';

  @override
  String get standaloneQueueDragHint =>
      'Titel aus Bibliothek, Verzeichnissen oder extern hierher ziehen';

  @override
  String get closeStandaloneQueue => 'Eigenständige Warteschlange schließen';

  @override
  String get collapsePlayQueue => 'Wiedergabewarteschlange einklappen';

  @override
  String get expandPlayQueue => 'Wiedergabewarteschlange ausklappen';

  @override
  String get enableLyricsTranslation => 'Songtext-Übersetzung aktivieren';

  @override
  String get disableLyricsTranslation => 'Songtext-Übersetzung deaktivieren';

  @override
  String get generateLyricsTranslation => 'Songtext-Übersetzung generieren';

  @override
  String get enableWordByWordLyrics => 'Wortgenaue Songtexte aktivieren';

  @override
  String get disableWordByWordLyrics => 'Wortgenaue Songtexte deaktivieren';

  @override
  String get generateWordByWordLyrics => 'Wortgenaue Songtexte generieren';

  @override
  String get lyricsTranslationEnabled => 'Songtext-Übersetzung aktiviert';

  @override
  String get lyricsTranslationDisabled => 'Songtext-Übersetzung deaktiviert';

  @override
  String get enableDescending => 'Absteigend sortieren';

  @override
  String get currentlyDescending => 'Aktuell absteigend sortiert';

  @override
  String get currentlyAscending => 'Aktuell aufsteigend sortiert';

  @override
  String get librarySourceFilterTitle => 'Bibliotheksquellen-Filter';

  @override
  String get librarySourceAll => 'Alle Musik';

  @override
  String get librarySourceAllDescription =>
      'Enthält lokale und alle indexierten Remote-Titel';

  @override
  String get librarySourceLocalOnly => 'Nur lokales Gerät';

  @override
  String get librarySourceLocalOnlyDescription =>
      'Zeigt nur auf diesem Gerät gespeicherte Musik an';

  @override
  String get librarySourceIndexedRemote => 'Indexierte Remote-Server';

  @override
  String get visualizerStyle => 'Spektrum-Stil';

  @override
  String get visualizerStyleBars => 'Klassische Balken';

  @override
  String get visualizerStyleSmoothWave => 'Glatter Wellenverlauf';

  @override
  String get visualizerStyleFloatingBars => 'Schwebende Spitzen';

  @override
  String get visualizerStyleRadial => 'Kreisförmiges Halo';

  @override
  String get visualizerStyleMatrix => 'Neon-Matrix';

  @override
  String get visualizerStyleMirroredWave => 'Gespiegelte Welle';

  @override
  String get replaceButton => 'Taste ersetzen';

  @override
  String selectedArtistsWithTotalSongs(Object artistCount, Object songCount) {
    return '$artistCount Interpreten ausgewählt ($songCount Titel)';
  }

  @override
  String get jellyfinAlbum => 'Jellyfin-Album';

  @override
  String get navidromeAlbum => 'Navidrome-Album';

  @override
  String get jellyfinArtist => 'Jellyfin-Interpret';

  @override
  String get navidromeArtist => 'Navidrome-Interpret';

  @override
  String get jellyfinPlaylist => 'Jellyfin-Wiedergabeliste';

  @override
  String get navidromePlaylist => 'Navidrome-Wiedergabeliste';

  @override
  String get unknownPlaylist => 'Unbekannte Wiedergabeliste';

  @override
  String get loadingServerPlaylists =>
      'Server-Wiedergabelisten werden geladen...';

  @override
  String get jellyfinMediaDeletionPermissionHint =>
      ' (Bitte prüfen Sie, ob der Jellyfin-Benutzer die Berechtigung \"Medienlöschung zulassen\" hat)';

  @override
  String get trialResetDialogTitle => 'Testphase zurückgesetzt';

  @override
  String trialResetDialogSubtitle(Object days) {
    return 'Vollständige $days-tägige Pro-Testphase wiederhergestellt';
  }

  @override
  String trialResetDialogMessage(Object days) {
    return 'Aufgrund von Problemen in vorherigen Versionen wurde Ihr $days-tägiger Pro-Testzeitraum zurückgesetzt. Alle Premium-Funktionen sind wieder verfügbar. Vielen Dank für Ihre Unterstützung!';
  }

  @override
  String get trialResetDialogButton => 'Loslegen';

  @override
  String get eqClippingWarning =>
      'Lautstärke zu hoch. Vorverstärkung reduzieren, um Übersteuern zu vermeiden.';

  @override
  String get eqAutoPreamp => 'Auto-Preamp';

  @override
  String get eqAutoPreampTooltip =>
      'Vorverstärkung automatisch reduzieren, um Übersteuern zu vermeiden';

  @override
  String get lyricsTimelineTitle => 'Songtext-Verlauf';

  @override
  String lyricsTimelineSubtitle(int count) {
    return 'Behält bis zu $count aktuelle Änderungsschnappschüsse zum schnellen Vergleichen und Wiederherstellen';
  }

  @override
  String get lyricsTimelineMaxHistoryLabel => 'Verlaufslimit für Songtexte';

  @override
  String get lyricsTimelineMaxHistoryDescription =>
      'Maximale Anzahl gespeicherter Änderungsversionen pro Titel (bis zu 50)';

  @override
  String lyricsTimelineMaxHistoryCountOption(int count) {
    return '$count Einträge';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionDefault(int count) {
    return '$count Einträge (Standard)';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionMax(int count) {
    return '$count Einträge (Maximal)';
  }

  @override
  String get restoreThisVersion => 'Diese Version wiederherstellen';

  @override
  String get noTimelineHistory => 'Kein Änderungsverlauf vorhanden';

  @override
  String get noTimelineHistoryHint =>
      'Schnappschüsse werden hier automatisch aufgezeichnet, wenn Sie Songtexte bearbeiten, den Zeitversatz anpassen oder Songtexte importieren';

  @override
  String get currentVersion => 'Aktuelle Version';

  @override
  String get timelineActionManualEdit => 'Manuelle Bearbeitung';

  @override
  String get timelineActionTimelineAdjust => 'Zeitversatz angepasst';

  @override
  String get timelineActionOnlineMatch => 'Online-Abgleich';

  @override
  String get timelineActionImportFile => 'Datei importiert';

  @override
  String get timelineActionAiGenerate => 'KI-generiert';

  @override
  String get timelineActionInitial => 'Ursprüngliche Version';

  @override
  String get timelineActionRestore => 'Rollback';

  @override
  String get lyricsRestoredSuccess =>
      'Songtext-Version erfolgreich wiederhergestellt';

  @override
  String get genres => 'Genres';

  @override
  String get viewGenreDetails => 'Genre-Details anzeigen';

  @override
  String get copyGenreName => 'Genre-Namen kopieren';

  @override
  String selectedGenresWithTotalSongs(Object genreCount, Object songCount) {
    return '$genreCount Genres ausgewählt ($songCount Titel)';
  }

  @override
  String get viewYearDetails => 'Jahresdetails anzeigen';

  @override
  String get copyYearName => 'Jahr kopieren';

  @override
  String get years => 'Jahre';

  @override
  String get unknownYear => 'Unbekanntes Jahr';

  @override
  String selectedYearsWithTotalSongs(Object yearCount, Object songCount) {
    return '$yearCount Jahre ausgewählt ($songCount Titel)';
  }

  @override
  String get ratedSongs => 'Bewertet';

  @override
  String get thisWeekTop => 'Diese Woche am meisten gehört';

  @override
  String get thisWeekTopSubtitle =>
      'Die am häufigsten gespielten Titel der letzten 7 Tage';

  @override
  String get thisWeekTopAlbumsSubtitle =>
      'Die am häufigsten gespielten Alben der letzten 7 Tage';

  @override
  String get timeMachine => 'Zeitmaschine';

  @override
  String get timeMachineSubtitle => 'Entdecken Sie Ihre früheren Favoriten neu';

  @override
  String get timeMachineSongsSubtitle =>
      'Entdecken Sie Ihre früheren Lieblingslieder neu';

  @override
  String get emptyTimeMachineSongs =>
      'Noch keine früheren Lieblingslieder zum Wiederentdecken';

  @override
  String get topRated => 'Höchstbewertet';

  @override
  String get topRatedSubtitle => 'Ihre Sammlung mit 4–5 Sternen';

  @override
  String get emptyTimeMachine =>
      'Noch keine früheren Favoriten zum Wiederentdecken';

  @override
  String get emptyTopRated => 'Noch keine Songs mit 4–5 Sternen';

  @override
  String get emptyThisWeekTop => 'Diese Woche noch kein Wiedergabeverlauf';

  @override
  String get quickEntries => 'Schnellzugriff';

  @override
  String get viewAll => 'Alle anzeigen';

  @override
  String get ratedSongsSubtitle => 'Alle bewerteten Songs in Ihrer Bibliothek';

  @override
  String get emptyRatedSongs => 'Noch keine bewerteten Songs';

  @override
  String get sortRating => 'Bewertung';

  @override
  String get sortSongTitle => 'Songtitel';

  @override
  String get sortArtist => 'Künstler';

  @override
  String get sortByName => 'Name';

  @override
  String get sortAlbumCount => 'Albumanzahl';

  @override
  String get allStars => 'Alle Sterne';

  @override
  String get homeTab => 'Mediathek';

  @override
  String get allPlaylists => 'Alle Wiedergabelisten';

  @override
  String get viewPlaylistDetails => 'Wiedergabelistendetails anzeigen';

  @override
  String get lastFmSectionTitle => 'Last.fm';

  @override
  String get lastFmSectionDescription =>
      'Übertrage deine Hörgewohnheiten auf dein Last.fm-Konto.';

  @override
  String get lastFmScrobblingEnabledTitle => 'Scrobbeln aktivieren';

  @override
  String get lastFmScrobblingEnabledDescription =>
      'Titel werden an Last.fm übertragen, sobald die Hörschwelle erreicht ist.';

  @override
  String get lastFmScrobbleRemoteTitle => 'Remote-Bibliotheken einbeziehen';

  @override
  String get lastFmScrobbleRemoteDescription =>
      'Überträgt Titel aus Subsonic, Jellyfin, WebDAV und SMB. Wenn dein Server bereits selbst scrobbelt, entstehen dadurch Doppeleinträge.';

  @override
  String get lastFmAccountTitle => 'Konto';

  @override
  String get lastFmNotConnected => 'Nicht verbunden';

  @override
  String lastFmConnectedAs(Object username) {
    return 'Verbunden als $username';
  }

  @override
  String get lastFmConnect => 'Last.fm verbinden';

  @override
  String get lastFmCompleteAuthorization => 'Ich habe autorisiert';

  @override
  String get lastFmDisconnect => 'Trennen';

  @override
  String get lastFmAuthorizationPending =>
      'Die Autorisierungsseite wurde im Browser geöffnet.';

  @override
  String get lastFmAuthorizationHint =>
      'Melde dich im Browser bei Last.fm an und erlaube Vynody, dann kehre hierher zurück und tippe auf „Ich habe autorisiert“.';

  @override
  String get lastFmAuthorizationSuccess => 'Mit Last.fm verbunden.';

  @override
  String lastFmAuthorizationFailed(Object message) {
    return 'Verbindung fehlgeschlagen: $message';
  }

  @override
  String get lastFmOpenAuthorizationPage => 'Autorisierungsseite erneut öffnen';

  @override
  String lastFmLastScrobble(Object time) {
    return 'Zuletzt erfolgreich übertragen: $time';
  }

  @override
  String get lastFmNeverScrobbled => 'Noch keine Übertragung erfolgt';

  @override
  String lastFmPendingCount(Object count) {
    return '$count warten auf Übertragung';
  }

  @override
  String get lastFmCredentialsMissing =>
      'Dieser Build enthält keine Last.fm-Zugangsdaten, daher ist Scrobbeln nicht verfügbar.';

  @override
  String lanSyncLyricsReceived(int added, int updated, int skipped) {
    return 'Songtexte synchronisiert: $added hinzugefügt, $updated aktualisiert, $skipped übersprungen';
  }

  @override
  String lanSyncLyricsSent(int count) {
    return 'Songtexte gesendet: $count Titel';
  }

  @override
  String lanSyncLyricsSyncResult(
    int matched,
    int added,
    int updated,
    int skipped,
  ) {
    return 'Synchronisation abgeschlossen: $matched übereinstimmend, $added hinzugefügt, $updated aktualisiert, $skipped übersprungen';
  }

  @override
  String lanSyncPlaylistsReceived(int playlists, int songs) {
    return '$playlists Playlist(s) empfangen, $songs Titel';
  }

  @override
  String lanSyncPlaylistsReceivedPartial(
    int playlists,
    int songs,
    int missing,
  ) {
    return '$playlists Playlist(s) empfangen, $songs Titel, $missing nicht zugeordnet';
  }

  @override
  String lanSyncPlaylistsSent(int playlists, int songs) {
    return '$playlists Playlist(s) gesendet, $songs Titel';
  }

  @override
  String lanSyncErrorStatus(int status) {
    return 'Das andere Gerät hat einen Fehler zurückgegeben (HTTP $status)';
  }

  @override
  String get lanSyncErrorTimeout =>
      'Zeitüberschreitung. Stellen Sie sicher, dass beide Geräte im selben Netzwerk sind.';

  @override
  String get lanSyncErrorNetwork => 'Verbindung zum Gerät nicht möglich';

  @override
  String lanSyncPlaylistsAmbiguous(int count) {
    return 'Für $count Titel gab es mehrere Kandidaten; der wahrscheinlichste wurde verwendet';
  }

  @override
  String get lanSyncErrorBusy =>
      'Mit diesem Gerät läuft noch eine Synchronisierung';

  @override
  String get lanSyncErrorSessionExpired =>
      'Die Übertragungssitzung ist abgelaufen. Bitte erneut versuchen.';

  @override
  String get lanSyncProgressPreparing =>
      'Zu synchronisierende Inhalte werden vorbereitet…';

  @override
  String get lanSyncProgressTransferring => 'Wird übertragen';

  @override
  String get lanSyncProgressImporting => 'Wird importiert';

  @override
  String get lanSyncProgressIngesting => 'Wird zur Bibliothek hinzugefügt…';

  @override
  String lanSyncProgressCount(int processed, int total) {
    return '$processed/$total';
  }

  @override
  String get lanSyncCancel => 'Abbrechen';

  @override
  String get lanSyncCancelling => 'Wird abgebrochen…';

  @override
  String get lanSyncCancelled => 'Synchronisierung abgebrochen';

  @override
  String lanSyncSendingTo(String device) {
    return 'Wird an $device gesendet';
  }

  @override
  String lanSyncReceivingFrom(String device) {
    return 'Empfange von $device';
  }

  @override
  String get lanSyncResultTitle => 'Synchronisierung abgeschlossen';

  @override
  String get lanSyncResultPlaylists => 'Playlists';

  @override
  String get lanSyncResultAdded => 'Hinzugefügt';

  @override
  String get lanSyncResultUpdated => 'Aktualisiert';

  @override
  String get lanSyncResultSkipped => 'Übersprungen';

  @override
  String get lanSyncResultMissing => 'Nicht zugeordnet';

  @override
  String get lanSyncResultAmbiguous => 'Mehrere Treffer';

  @override
  String lanSyncResultMoreSamples(int count) {
    return 'Noch $count weitere…';
  }

  @override
  String get lanSyncViewDetails => 'Details anzeigen';

  @override
  String get lanSyncLastSync => 'Letzte Synchronisierung';

  @override
  String get lanSyncLastSyncNever =>
      'Dieses Gerät wurde noch nicht synchronisiert';

  @override
  String get animationsAndEffectsGroup => 'Animationen & Effekte';

  @override
  String get playingIndicatorAnimation => 'Animation des Wiedergabe-Indikators';

  @override
  String get playingIndicatorAnimationDescription =>
      'Aus: Der aktuelle Titel zeigt statt des animierten Equalizers ein statisches Pause- oder Play-Symbol.';

  @override
  String get miniPlayerSpectrum => 'Mini-Player-Spektrum';

  @override
  String get miniPlayerSpectrumDescription =>
      'Aus: Das FFT-Spektrum hinter dem Mini-Player der schwebenden Leiste wird ausgeblendet.';

  @override
  String get blurEffect => 'Milchglas- & Unschärfeeffekte';

  @override
  String get blurEffectDescription =>
      'Verwendet Milchglas-Unschärfe auf Dock, Dialogen und schwebenden Fenstern. Die Deaktivierung reduziert den GPU-Aufwand und verbessert die Bildrate.';

  @override
  String get lyricsBlurEffect => 'Songtext-Unschärfeeffekt';

  @override
  String get lyricsBlurEffectDescription =>
      'Wendet Gaußsche Unschärfe auf nicht fokussierte Zeilen im Songtext-Modus an.';

  @override
  String get searchResultsCurrentFolder => 'Aktueller Ordner & Unterordner';

  @override
  String get searchResultsGlobal => 'Globale Ergebnisse';

  @override
  String get searchResultsFolders => 'Passende Ordner';

  @override
  String get searchResultsSongs => 'Passende Songs';

  @override
  String get remoteSearchCachedTitle => 'Zwischengespeicherte Elemente';

  @override
  String get remoteSearchDeepAction => 'Tiefensuche auf dem Remote-Server';

  @override
  String get remoteSearchDeepSearching =>
      'Remote-Verzeichnis wird tief durchsucht...';

  @override
  String get remoteSearchDeepStop => 'Suche stoppen';

  @override
  String get remoteSearchDeepCompleted => 'Tiefensuche abgeschlossen';

  @override
  String get searchFolderHint => 'Songs oder Ordner durchsuchen...';

  @override
  String get spatialAudio => 'Raumklang';

  @override
  String get spatialAudioOff => 'Aus';

  @override
  String get spatialAudioConcertHall => 'Konzertsaal';

  @override
  String get spatialAudioNaturalEcho => 'Sanftes Echo';

  @override
  String get spatialAudioOffDescription => 'Originalklang ohne räumlichen Hall';

  @override
  String get spatialAudioConcertHallDescription =>
      'Weites, immersives Klangbild eines Konzertsaals';

  @override
  String get spatialAudioNaturalEchoDescription =>
      'Dezenter, natürlicher Nachhall unter Bewahrung der Originaldetails';

  @override
  String get proFeatureUsbAudioExclusiveTitle => 'USB-DAC-Exklusivmodus';

  @override
  String get proFeatureUsbAudioExclusiveDesc =>
      'Umgeht das Android-System-Resampling und gibt PCM direkt an externe USB-DACs aus';

  @override
  String get androidUsbAudioTitle => 'USB-Audioausgabe';

  @override
  String get androidUsbAudioDescription =>
      'Umgeht den Android-Audiomixer und sendet PCM direkt an einen externen USB-DAC. Andere Apps werden im Exklusivmodus stummgeschaltet.';

  @override
  String get androidUsbExclusiveModeTitle => 'USB-Exklusivmodus';

  @override
  String get androidUsbExclusiveModeDescription =>
      'Übernimmt den verbundenen USB-DAC exklusiv für bitgenaue Hardware-Ausgabe';

  @override
  String get androidUsbDeviceTitle => 'USB-Audiogerät';

  @override
  String get androidUsbNoDeviceDetected =>
      'Kein USB-Audiogerät erkannt. Verbinden Sie einen USB-DAC und aktualisieren Sie.';

  @override
  String get androidUsbRefreshDevices => 'Geräte aktualisieren';

  @override
  String get androidUsbExclusiveDetachedNotice =>
      'USB-Audiogerät getrennt. System-Audioausgabe wiederhergestellt.';

  @override
  String get androidUsbExclusiveBadgeTooltip =>
      'USB-Exklusivmodus aktiv (tippen für Audioeinstellungen)';

  @override
  String get androidUsbExclusiveEffectsDisabledBanner =>
      'Der USB-DAC-Exklusivmodus (Bit-Perfect) ist aktiv. Soundeffekte und Wiedergabegeschwindigkeit sind deaktiviert.';

  @override
  String get androidUsbExclusiveEffectsDisabledStatus =>
      'Im USB-DAC-Exklusivmodus nicht verfügbar';

  @override
  String get androidUsbExclusiveFadeDisabledHint =>
      'Audio-Ein-/Ausblendeffekte sind im USB-DAC-Exklusivmodus automatisch deaktiviert';

  @override
  String get applyCoverToDirectorySongs =>
      'Cover auf alle Titel im selben Ordner anwenden';

  @override
  String applyCoverToDirectoryEligibleHint(Object album, Object count) {
    return '$count Titel in diesem Ordner teilen \"$album\"; nur das Cover wird aktualisiert';
  }

  @override
  String get applyCoverToDirectoryExternalHint =>
      'Für extern geöffnete oder nicht in der Bibliothek enthaltene Titel nicht verfügbar';

  @override
  String get applyCoverToDirectorySingleTrackHint =>
      'Keine weiteren Titel im selben Ordner';

  @override
  String get applyCoverToDirectoryAlbumMismatchHint =>
      'Deaktiviert, da Titel in diesem Ordner unterschiedliche oder leere Albumnamen haben';

  @override
  String tagCompletionSuccessWithDirectoryCover(Object count) {
    return 'Tags vervollständigt und gespeichert; Cover auf $count Titel im Ordner angewendet';
  }

  @override
  String get smbShareLabel => 'Freigabeordner / Share (Optional)';

  @override
  String get smbShareHint =>
      'z. B. music (leer lassen, um Freigaben zu durchsuchen)';

  @override
  String get smbDomainLabel => 'Arbeitsgruppe / Domain (Optional)';

  @override
  String get detectedSharesHint =>
      'Folgende Freigabeordner erkannt (zum Ausfüllen tippen):';

  @override
  String get noDirectoriesAddedTitle => 'Noch keine Ordner hinzugefügt';

  @override
  String get noDirectoriesAddedDesc =>
      'Sie haben noch keine Musik-Stammordner hinzugefügt. App jetzt betreten und später hinzufügen?';

  @override
  String get exploreAppFirst => 'Erst umschauen';

  @override
  String get selectFoldersToScan => 'Zu scannende Musikordner auswählen';

  @override
  String get noRootFoldersSelected => 'Keine Stammordner ausgewählt';

  @override
  String get tapAddFolderTip =>
      'Tippen Sie auf die Schaltfläche unten, um lokale Musikordner hinzuzufügen';

  @override
  String get addFolder => 'Lokaler Ordner';

  @override
  String get saveAndScan => 'Speichern & Scannen';

  @override
  String get filterBySource => 'Nach Quelle filtern';

  @override
  String get collapsePlaybackTip =>
      'Nach unten ziehen oder tippen zum Einklappen';

  @override
  String get collapsePlayback => 'Wiedergabe einklappen';

  @override
  String get loadingPlaylistTracks => 'Playlist-Titel werden geladen...';

  @override
  String get loadingRemoteLibrary => 'Remote-Mediathek wird geladen...';

  @override
  String get noIndexedRemoteFolders => 'Keine indizierten Remote-Ordner';

  @override
  String get noIndexedRemoteFoldersDesc =>
      'Klicken Sie im SMB-/WebDAV-Browser mit der rechten Maustaste oder wählen Sie mehrere Ordner aus, um sie zur Mediathek hinzuzufügen.';

  @override
  String get miniMode => 'Mini-Modus';

  @override
  String errorLoadingServers(String error) {
    return 'Fehler beim Laden der Server: $error';
  }

  @override
  String userLabel(String username) {
    return 'Benutzer: $username';
  }

  @override
  String get anonymousUser => 'Anonym';

  @override
  String get transcodeBitrateRaw => 'Original (Keine Transkodierung)';

  @override
  String get transcodeBitrate320 => '320 kbps (Hohe Qualität)';

  @override
  String get transcodeBitrate192 => '192 kbps (Standard)';

  @override
  String get transcodeBitrate128 => '128 kbps (Niedrige Bandbreite)';

  @override
  String songsFoundCount(int count) {
    return 'Gefundene Titel: $count';
  }

  @override
  String autoDetectedPath(String path) {
    return 'Automatisch erkannter Pfad: $path';
  }

  @override
  String get directoryNotSelected => 'Nicht ausgewählt';

  @override
  String errorWithDetails(String error) {
    return 'Fehler: $error';
  }

  @override
  String get renamePlaylistFailed =>
      'Umbenennen der Wiedergabeliste fehlgeschlagen';

  @override
  String get emptyParen => '(Leer)';

  @override
  String lyricsLinesCount(int count) {
    return '$count Zeilen';
  }

  @override
  String timelineOffsetMs(String offset) {
    return 'Versatz: ${offset}ms';
  }

  @override
  String get smbConnectedNoShares =>
      'Verbindung hergestellt, aber keine freigegebenen Ordner gefunden.';

  @override
  String smbConnectedFoundShares(int count) {
    return 'Verbindung erfolgreich! $count freigegebene(r) Ordner gefunden.';
  }

  @override
  String get loudnessNormalizationGroup => 'Lautheitsnormalisierung';

  @override
  String get loudnessNormalizationTitle => 'Titellautstärke angleichen';

  @override
  String get loudnessNormalizationDescription =>
      'Passt die Wiedergabelautstärke zwischen Titeln automatisch nach den Standards ITU-R BS.1770 / ReplayGain an.';

  @override
  String get loudnessNormalizationModeLabel => 'Normalisierungsmodus';

  @override
  String get loudnessModeTrack => 'Titel';

  @override
  String get loudnessModeAlbum => 'Album';

  @override
  String get loudnessTargetLufsLabel => 'Ziellautheit';

  @override
  String get loudnessClippingProtectionTitle => 'True-Peak-Clipping-Schutz';

  @override
  String get loudnessClippingProtectionDescription =>
      'Begrenzt die positive Verstärkung anhand des gemessenen True Peak auf -1,0 dBTP, um Verzerrungen zu vermeiden.';

  @override
  String get loudnessMultithreadedAnalysisTitle => 'Multithread-Analyse';

  @override
  String get loudnessMultithreadedAnalysisDescription =>
      'Verwendet automatisch mehrere Worker-Threads basierend auf den CPU-Kernen, um die Lautheitsanalyse zu beschleunigen. Kann die CPU-Auslastung und Festplatten-E/A erhöhen.';

  @override
  String get loudnessBackfillButton => 'Fehlende Lautheitsdaten analysieren';

  @override
  String get loudnessBackfillStopButton => 'Analyse stoppen';

  @override
  String get loudnessBackfillStopping => 'Wird gestoppt...';

  @override
  String loudnessBackfillProgress(int analyzed, int total) {
    return 'Lautheitsdaten bereit: $analyzed / $total lokale Titel';
  }

  @override
  String loudnessBackfillRunningDetail(String name, int completed) {
    return 'Analysiere: $name ($completed abgeschlossen)';
  }

  @override
  String loudnessBackfillFailedSummary(int failed) {
    return '$failed lokale Titel wurden wegen fehlender Dateien oder Dekodierungsfehlern übersprungen';
  }

  @override
  String loudnessBackfillLastError(String error) {
    return 'Letzter Fehler: $error';
  }

  @override
  String loudnessBackfillRetryFailedButton(int count) {
    return 'Fehlgeschlagene wiederholen ($count)';
  }

  @override
  String get serverTypeMediaLibrary => 'Medienbibliothek';

  @override
  String get serverTypeRemoteDirectory => 'Remote-Verzeichnis';

  @override
  String serverTypeMismatchWarning(String detectedType, String selectedType) {
    return 'Erkannter Server ist $detectedType, aktuell ist jedoch $selectedType ausgewählt.';
  }

  @override
  String switchToServerType(String type) {
    return 'Zu $type wechseln';
  }

  @override
  String cueFilesSectionTitle(int count) {
    return 'CUE-Sheets ($count)';
  }

  @override
  String get cueParseAction => 'Analysieren';

  @override
  String get cueDialogTitle => 'CUE analysieren & aufteilen';

  @override
  String get cueTextEncoding => 'Textkodierung';

  @override
  String get cueEncodingAuto => 'Automatisch erkennen';

  @override
  String cueDetectedEncodingHint(String encoding) {
    return 'Erkannt: $encoding';
  }

  @override
  String get cueSourceAudio => 'Quell-Audio';

  @override
  String get cueSourceAudioMissing => 'Zugehörige Audiodatei nicht gefunden';

  @override
  String cueSourceAudioFallbackHint(String fileName) {
    return 'Über Dateinamen zugeordnet: $fileName';
  }

  @override
  String get cueSelectSourceAudio => 'Audiodatei auswählen';

  @override
  String cueTracksSelected(int selected, int total) {
    return '$selected / $total Titel ausgewählt';
  }

  @override
  String get cueSelectAllTracks => 'Alle auswählen';

  @override
  String get cueDeselectAllTracks => 'Alle abwählen';

  @override
  String get cueEditTrackTooltip => 'Titelinformationen bearbeiten';

  @override
  String get cueCreateAlbumSubfolder => 'Unterordner für Album erstellen';

  @override
  String get cueCopyCoverArt => 'Albumcover übernehmen';

  @override
  String get cueKeepOriginalHint =>
      'Original-CUE-Sheet und Quell-Audiodateien bleiben unverändert erhalten.';

  @override
  String get cueStartSplit => 'Aufteilen starten';

  @override
  String cueSplittingProgress(int current, int total) {
    return 'Teile auf $current/$total';
  }

  @override
  String cueSplitCompleted(int count) {
    return 'Aufteilung abgeschlossen: $count Titel exportiert';
  }

  @override
  String cueSplitCompletedWithFailures(int success, int failed) {
    return '$success Titel exportiert, $failed fehlgeschlagen';
  }

  @override
  String cueSplitCancelled(int count) {
    return 'Aufteilung abgebrochen ($count exportiert)';
  }

  @override
  String get cueNoTracksFound =>
      'Keine gültigen Audiotracks in diesem CUE-Sheet gefunden';

  @override
  String get cueLoadFailed =>
      'CUE-Datei konnte nicht gelesen oder analysiert werden';

  @override
  String get cueUnknownAlbum => 'Unbekanntes Album';

  @override
  String get cueUnknownArtist => 'Unbekannter Künstler';

  @override
  String get autoCheckUpdatesTitle => 'Beim Start nach Updates suchen';

  @override
  String get autoCheckUpdatesDescription =>
      'Neue Versionen still im Hintergrund prüfen, ohne die Wiedergabe zu stören';

  @override
  String get ignoreThisVersion => 'Diese Version ignorieren';

  @override
  String get viewUpdate => 'Ansehen';

  @override
  String updateAvailableToast(String version) {
    return 'Neue Version v$version verfügbar';
  }

  @override
  String updateAvailableBannerSubtitle(String currentVersion) {
    return 'Aktuelle Version v$currentVersion. Besuchen Sie die Release-Seite zum Herunterladen.';
  }

  @override
  String get includePrereleaseUpdatesTitle => 'Beta-Updates erhalten';

  @override
  String get includePrereleaseUpdatesDescription =>
      'Erhalten Sie frühzeitigen Zugriff auf kommende Funktionen; Vorabversionen können instabiler sein.';

  @override
  String get enablePrereleaseDialogTitle => 'Beta-Update-Kanal aktivieren';

  @override
  String get enablePrereleaseDialogContent =>
      'Beta-Versionen enthalten noch in Prüfung befindliche Funktionen und Änderungen und können unerwartete Probleme verursachen. Wenn eine Beta-Version das lokale Datenbankschema aktualisiert, wird ein direktes Downgrade auf eine ältere stabile Version nicht unterstützt. Möchten Sie Beta-Updates wirklich aktivieren?';

  @override
  String get enablePrereleaseConfirm => 'Aktivieren';

  @override
  String get disablePrereleaseReturnToStableHint =>
      'Beta-Updates deaktiviert. Sie kehren automatisch zum stabilen Kanal zurück, sobald eine neuere stabile Version veröffentlicht wird.';

  @override
  String get betaReleaseBadge => 'Beta';

  @override
  String betaUpdateAvailableToast(String version) {
    return 'Neue Beta-Version v$version verfügbar';
  }

  @override
  String discNumberLabel(int number) {
    return 'CD $number';
  }

  @override
  String discNumberLabelWithTotal(int number, int total) {
    return 'CD $number/$total';
  }

  @override
  String get cloudBackupSectionTitle => 'Cloud-Backup';

  @override
  String get cloudBackupDescription =>
      'Sichern Sie Einstellungen, Songtexte und Playlists in Ihrem eigenen Cloud-Ordner.';

  @override
  String get cloudBackupStatusTitle => 'Backup-Status';

  @override
  String get cloudBackupNoTargetTitle => 'Kein Backup-Ziel konfiguriert';

  @override
  String get cloudBackupNoTargetSubtitle =>
      'Fügen Sie ein WebDAV- oder SMB-Ziel hinzu, um mit dem Sichern zu beginnen.';

  @override
  String cloudBackupLastBackup(String time, String target) {
    return 'Letztes Backup: $time · $target';
  }

  @override
  String cloudBackupLastSummary(int settings, int lyrics, int playlists) {
    return '$settings Einstellungen · $lyrics Songtexte · $playlists Playlists';
  }

  @override
  String get cloudBackupNeverBackedUp =>
      'Für das aktuelle Ziel noch kein Backup erstellt';

  @override
  String get cloudBackupBackupNow => 'Jetzt sichern';

  @override
  String get cloudBackupAddTarget => 'Backup-Ziel hinzufügen';

  @override
  String get cloudBackupScopeTitle => 'Backup-Umfang';

  @override
  String get cloudBackupScopeSettings => 'Einstellungen';

  @override
  String get cloudBackupScopeSettingsDesc =>
      'Oberfläche, Wiedergabe, Audio und Songtext-KI-Einstellungen; ohne API-Schlüssel und Kontopasswörter';

  @override
  String get cloudBackupScopeLyrics => 'Songtexte';

  @override
  String get cloudBackupScopeLyricsDesc =>
      'Songtext-Cache und Übersetzungscache';

  @override
  String get cloudBackupScopePlaylists => 'Playlists';

  @override
  String get cloudBackupScopePlaylistsDesc =>
      'Alle Playlists und Favoriten; Titel werden beim Wiederherstellen anhand der Metadaten zugeordnet';

  @override
  String cloudBackupSettingsCount(int count) {
    return '$count Einstellungen';
  }

  @override
  String cloudBackupLyricsCount(int lyrics, int translations) {
    return '$lyrics Songtexte · $translations Übersetzungen';
  }

  @override
  String cloudBackupPlaylistsCount(int count) {
    return '$count Playlists';
  }

  @override
  String get cloudBackupTargetsTitle => 'Backup-Ziele';

  @override
  String get cloudBackupNoTargets => 'Noch keine Backup-Ziele';

  @override
  String get cloudBackupActiveTag => 'Aktuell';

  @override
  String get cloudBackupTestConnection => 'Verbindung testen';

  @override
  String get cloudBackupEditTarget => 'Bearbeiten';

  @override
  String get cloudBackupDeleteTarget => 'Löschen';

  @override
  String get cloudBackupDeleteTargetConfirm =>
      'Dieses Backup-Ziel löschen? Bereits in der Cloud vorhandene Backup-Dateien bleiben erhalten.';

  @override
  String get cloudBackupConnectionSuccess => 'Verbindung erfolgreich';

  @override
  String cloudBackupConnectionFailed(String error) {
    return 'Verbindung fehlgeschlagen: $error';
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
  String get cloudBackupComingSoon => 'Demnächst verfügbar';

  @override
  String get cloudBackupChooseType => 'Backup-Zieltyp auswählen';

  @override
  String get cloudBackupRestoreTitle => 'Aus Cloud wiederherstellen';

  @override
  String get cloudBackupRestoreDesc =>
      'Backup auswählen, Änderungen vorab prüfen und Konflikte lösen';

  @override
  String get cloudBackupHistoryTitle => 'Backup-Verlauf';

  @override
  String get cloudBackupHistoryDesc =>
      'Letztes Backup-Ergebnis und -Größe anzeigen';

  @override
  String get cloudBackupChooseBackup => 'Backup zum Wiederherstellen auswählen';

  @override
  String get cloudBackupRestoreEmpty =>
      'Im Cloud-Ordner befinden sich noch keine Backup-Dateien';

  @override
  String get cloudBackupPreviewTitle => 'Wiederherstellungsvorschau';

  @override
  String cloudBackupPreviewSource(
    String device,
    String appVersion,
    String time,
  ) {
    return 'Quelle: $device · $appVersion · $time';
  }

  @override
  String cloudBackupPreviewSettings(int count) {
    return 'Einstellungen: $count Einträge werden geschrieben';
  }

  @override
  String cloudBackupPreviewLyrics(int added, int modified, int unchanged) {
    return 'Songtexte: $added neu, $modified geändert, $unchanged unverändert';
  }

  @override
  String cloudBackupPreviewPlaylists(
    int count,
    int matched,
    int missing,
    int ambiguous,
  ) {
    return 'Playlists: $count; $matched Titel zugeordnet, $missing nicht gefunden, $ambiguous mit mehreren Treffern';
  }

  @override
  String get cloudBackupPreviewNoScope =>
      'Dieses Backup enthält keine wiederherstellbaren Daten';

  @override
  String get cloudBackupRestoreLyricsPolicy => 'Umgang mit Songtext-Konflikten';

  @override
  String get cloudBackupLyricsKeepLocal =>
      'Vorhandene lokale Songtexte behalten';

  @override
  String get cloudBackupLyricsPreferCloud =>
      'Lokale Songtexte durch Backup überschreiben';

  @override
  String get cloudBackupRestorePlaylistPolicy =>
      'Umgang mit gleichnamigen Playlists';

  @override
  String get cloudBackupPlaylistMerge => 'Titel zusammenführen';

  @override
  String get cloudBackupPlaylistOverwrite =>
      'Lokale gleichnamige Playlist ersetzen';

  @override
  String get cloudBackupPlaylistCopy => 'Als Kopie speichern';

  @override
  String get cloudBackupRestoreConfirm => 'Wiederherstellung starten';

  @override
  String get cloudBackupCancel => 'Abbrechen';

  @override
  String get cloudBackupDone => 'Fertig';

  @override
  String get cloudBackupProgressBackup => 'Backup läuft…';

  @override
  String get cloudBackupProgressRestore => 'Wiederherstellung läuft…';

  @override
  String get cloudBackupProgressList => 'Cloud-Backups werden gelesen…';

  @override
  String get cloudBackupProgressDownload =>
      'Backup wird heruntergeladen und analysiert…';

  @override
  String cloudBackupBackupSuccess(int settings, int lyrics, int playlists) {
    return 'Backup abgeschlossen: $settings Einstellungen, $lyrics Songtexte, $playlists Playlists';
  }

  @override
  String cloudBackupBackupFailed(String error) {
    return 'Backup fehlgeschlagen: $error';
  }

  @override
  String cloudBackupRestoreFailed(String error) {
    return 'Wiederherstellung fehlgeschlagen: $error';
  }

  @override
  String get cloudBackupRestoreDoneTitle => 'Wiederherstellung abgeschlossen';

  @override
  String cloudBackupRestoreSettingsSummary(int count) {
    return '$count Einstellungen geschrieben';
  }

  @override
  String cloudBackupRestoreLyricsSummary(
    int added,
    int updated,
    int unchanged,
    int translations,
  ) {
    return 'Songtexte: $added hinzugefügt, $updated aktualisiert, $unchanged unverändert, $translations Übersetzungen geschrieben';
  }

  @override
  String cloudBackupRestorePlaylistsSummary(
    int created,
    int updated,
    int songsAdded,
    int missing,
    int ambiguous,
  ) {
    return 'Playlists: $created erstellt, $updated aktualisiert, $songsAdded Titel hinzugefügt, $missing nicht gefunden, $ambiguous mit mehreren Treffern';
  }

  @override
  String get cloudBackupRestartNeeded =>
      'Einige Einstellungen werden erst nach einem Neustart der App wirksam.';

  @override
  String get cloudBackupMissingSamples => 'Nicht zugeordnete Titel (Beispiel)';

  @override
  String get cloudBackupAmbiguousSamples =>
      'Titel mit mehreren Treffern (Beispiel)';

  @override
  String get cloudBackupNoScopeSelected =>
      'Mindestens einen Backup-Umfang auswählen';

  @override
  String get cloudBackupNoTargetSelected =>
      'Zuerst ein Backup-Ziel hinzufügen und auswählen';

  @override
  String get cloudBackupTargetName => 'Name';

  @override
  String get cloudBackupTargetUrl => 'Serveradresse';

  @override
  String get cloudBackupTargetUsername => 'Benutzername';

  @override
  String get cloudBackupTargetPassword => 'Passwort';

  @override
  String get cloudBackupTargetShare => 'SMB-Freigabename';

  @override
  String get cloudBackupTargetRemoteDir => 'Remote-Verzeichnis';

  @override
  String get cloudBackupTargetIgnoreSsl => 'SSL-Zertifikatsfehler ignorieren';

  @override
  String get cloudBackupTargetTest => 'Verbindung testen';

  @override
  String get cloudBackupTargetSave => 'Speichern';

  @override
  String get cloudBackupTargetRequired => 'Bitte die Pflichtfelder ausfüllen';

  @override
  String get cloudBackupTargetSaved => 'Backup-Ziel gespeichert';

  @override
  String get cloudBackupTargetDeleted => 'Backup-Ziel gelöscht';

  @override
  String cloudBackupTargetTestFailed(String error) {
    return 'Test fehlgeschlagen: $error';
  }

  @override
  String cloudBackupRemoteFileSize(String size, String time) {
    return '$size · $time';
  }

  @override
  String get updateNow => 'Jetzt aktualisieren';

  @override
  String get updateOnExit => 'Beim Beenden aktualisieren';

  @override
  String get updateRestartNow => 'Jetzt neu starten und aktualisieren';

  @override
  String get updateScheduled =>
      'Das Update wird beim Beenden von Vynody installiert. Beim Minimieren bleibt die App geöffnet.';

  @override
  String get updateUnavailable =>
      'Kein In-App-Update verfügbar. Lade diese Version über GitHub Releases herunter.';

  @override
  String get updateReady => 'Update heruntergeladen und überprüft.';

  @override
  String get updateNotes => 'Versionshinweise';

  @override
  String get updateAttemptFailed =>
      'Update fehlgeschlagen. Versuche es erneut oder lade es über GitHub Releases herunter.';

  @override
  String get cloudBackupRestoreSourceFallback => 'Unbekanntes Gerät';

  @override
  String get cloudBackupAppVersionUnknown => 'Unbekannte Version';

  @override
  String get cloudBackupTargetEditTitle => 'Backup-Ziel bearbeiten';

  @override
  String get cloudBackupTargetAddTitle => 'Backup-Ziel hinzufügen';

  @override
  String get cloudBackupNamePlaceholder => 'z. B. NAS zu Hause';

  @override
  String get cloudBackupUrlWebdavPlaceholder =>
      'z. B. http://192.168.1.10:5244/dav';

  @override
  String get cloudBackupUrlSmbPlaceholder =>
      'z. B. 192.168.1.10 oder smb://192.168.1.10';

  @override
  String get cloudBackupRemoteDirPlaceholder => 'z. B. /VynodyBackups';

  @override
  String get cloudBackupRestoreSettings => 'Einstellungen wiederherstellen';

  @override
  String get cloudBackupRestoreLyrics => 'Songtexte wiederherstellen';

  @override
  String get cloudBackupRestorePlaylists => 'Playlists wiederherstellen';

  @override
  String get cloudBackupDesktopOnly => 'Derzeit nur für Desktop verfügbar';

  @override
  String get cloudBackupNotConfigured => 'App-Anmeldedaten nicht konfiguriert';

  @override
  String get cloudBackupOAuthHint =>
      'Tippen Sie auf „Verbindung testen“, um den Systembrowser zu öffnen und Ihr Konto zu autorisieren. Das Token wird verschlüsselt auf diesem Gerät gespeichert. Sie können auch jetzt speichern und beim ersten Backup oder bei der ersten Wiederherstellung autorisieren.';

  @override
  String get aiPaletteSettingsGroup => 'KI-Palettenvorschläge';

  @override
  String get aiPaletteModelTitle => 'Vision-Modell';

  @override
  String get aiPaletteNotConfiguredStatus => 'Nicht konfiguriert';

  @override
  String get aiPaletteVisionModelHint =>
      'Wählen Sie ein multimodales Modell mit Bildverständnis. Bestehende Zugangsdaten des KI-Liedtext-Anbieters können wiederverwendet werden.';

  @override
  String get aiPaletteConfigure => 'Konfigurieren';

  @override
  String get aiPaletteMenuAction => 'KI-Palettenvorschläge';

  @override
  String get aiPaletteSuggestionTitle => 'KI-Palettenvorschläge';

  @override
  String get aiPaletteNoCover =>
      'Für diesen Titel ist kein Cover verfügbar, um Palettenvorschläge zu erstellen.';

  @override
  String get aiPaletteGenerating =>
      'Cover wird analysiert und dunkle sowie helle Paletten werden erstellt…';

  @override
  String get aiPaletteGenerateFailed =>
      'Palettenvorschläge konnten nicht erstellt werden';

  @override
  String get aiPalettePreviewHint =>
      'Wählen Sie eine Option für die Live-Vorschau im Hintergrund und klicken Sie anschließend auf „Palette anwenden“.';

  @override
  String get aiPaletteMeshLabel => 'Mesh-Verlauf (4 Farben)';

  @override
  String get aiPaletteBlendedLandscapeLabel => 'Verschmolzen · Querformat';

  @override
  String get aiPaletteBlendedPortraitLabel => 'Verschmolzen · Hochformat';

  @override
  String get aiPaletteApplyToSameAlbum =>
      'Auch auf Titel im selben Album anwenden';

  @override
  String get aiPaletteApplyScopeLabel => 'Anwenden auf';

  @override
  String get aiPaletteScopeMesh => 'Dynamisches Mesh';

  @override
  String get aiPaletteScopeBlended => 'Verschmolzenes Cover';

  @override
  String get aiPaletteSchemePanelAction => 'Farbschemata';

  @override
  String get aiPaletteSchemePanelTitle => 'Farbschemata';

  @override
  String get aiPaletteSchemePanelHint =>
      'Wählen Sie für jeden Hintergrundmodus unabhängig zwischen automatischer Extraktion, eigener Palette und gespeicherten KI-Paletten.';

  @override
  String get paletteSchemePanelHintNoAi =>
      'Wählen Sie für jeden Hintergrundmodus unabhängig zwischen algorithmischer Extraktion und Ihrer benutzerdefinierten Farbpalette.';

  @override
  String get aiPaletteAlgorithmSchemeTitle => 'Algorithmische Palette';

  @override
  String get aiPaletteAlgorithmSchemeDesc =>
      'Automatisch aus Cover-Tönen und Randfarben extrahiert';

  @override
  String get aiPaletteAiSchemeTitle => 'KI-Palette';

  @override
  String get aiPaletteNotGeneratedForMode =>
      'Für diesen Modus wurde noch keine KI-Palette erstellt';

  @override
  String get aiPaletteGenerateNow => 'Jetzt erstellen';

  @override
  String get aiPaletteSchemeSwitchedSuccess => 'Farbschema aktualisiert';

  @override
  String get aiPaletteToneDark => 'Dunkel';

  @override
  String get aiPaletteToneBright => 'Hell';

  @override
  String get aiPaletteToneDarkGroup => 'Dunkle Schemata';

  @override
  String get aiPaletteToneBrightGroup => 'Helle Schemata';

  @override
  String get aiPalettePrimaryBadge => 'Primär';

  @override
  String get aiPaletteAlternativeBadge => 'Alternativ';

  @override
  String aiPaletteSchemeSwitchedAlbum(int count) {
    return 'Farbschema für $count Titel in diesem Album aktualisiert';
  }

  @override
  String get aiPaletteRegenerate => 'Neu generieren';

  @override
  String get aiPaletteApply => 'Palette anwenden';

  @override
  String get aiPaletteOverwriteConfirmTitle => 'Vorhandene KI-Palette';

  @override
  String get aiPaletteOverwriteConfirmMessage =>
      'Für dieses Cover sind bereits KI-Paletten gespeichert. Durch erneutes Generieren und Anwenden werden die vorhandenen Schemata überschrieben. Ein Abbruch nach der Vorschau behält die aktuellen Schemata bei.';

  @override
  String get aiPaletteViewExistingAction => 'Gespeicherte Schemata ansehen';

  @override
  String get aiPaletteContinueGenerateAction => 'Weiter generieren';

  @override
  String get aiPaletteAppliedSuccess => 'Ausgewählte KI-Palette angewendet';

  @override
  String aiPaletteAppliedToAlbum(int count) {
    return 'Ausgewählte KI-Palette auf $count Titel in diesem Album angewendet';
  }

  @override
  String get aiPaletteResetToDefault => 'Standardpalette wiederherstellen';

  @override
  String get aiPaletteResetSuccess =>
      'Standardmäßig extrahierte Palette wiederhergestellt';

  @override
  String get aiPaletteResetFailed =>
      'Standardpalette konnte nicht wiederhergestellt werden. Bitte prüfen Sie den Zugriff auf das Cover.';

  @override
  String get enableAiPaletteTitle => 'KI-Palettenvorschläge aktivieren';

  @override
  String get aiPaletteEnabledDescription =>
      'Experimentell. Wenn aktiviert, erscheint die KI-Farbpalettenerstellung in den Wiedergabemenüs und im Farbschemapanel. Die ästhetische Qualität variiert je nach Visionsmodell, und die Kosten für Bildanalysen können höher sein.';

  @override
  String get whatIsAiPaletteTitle => 'Was sind KI-Palettenvorschläge?';

  @override
  String get aiPaletteIntroDescription =>
      'Wenn die automatische Farbextraktion nicht überzeugt, sendet diese Funktion das Albumcover und abgetastete Randfarben an ein Vision-Modell, um zwei kontrastreiche Schemata – eines dunkel und atmosphärisch, eines hell und luftig – für das Mesh- sowie das verschmolzene Hintergrundbild vorzuschlagen.';

  @override
  String get paletteCustomSchemeTitle => 'Eigene Palette';

  @override
  String get paletteCustomSchemeDesc =>
      'Farben vom Cover aufnehmen oder Hex-Codes eingeben';

  @override
  String get paletteCustomNotConfigured =>
      'Für diesen Modus ist noch keine eigene Palette konfiguriert';

  @override
  String get paletteCustomPickAction => 'Farben wählen';

  @override
  String get paletteCustomEditAction => 'Bearbeiten';

  @override
  String get paletteCustomEditorTitle => 'Manueller Farbwähler';

  @override
  String get paletteCustomCoverHint =>
      'Klicken oder ziehen Sie auf dem Cover, um eine Farbe aufzunehmen';

  @override
  String get paletteCustomNoCoverHint =>
      'Kein Cover verfügbar. Geben Sie einen Hex-Code ein oder nutzen Sie das Farbrad.';

  @override
  String get paletteCustomHexLabel => 'Hex-Farbe';

  @override
  String get paletteCustomHexInvalid =>
      'Geben Sie einen 6-stelligen Hex-Code ein, z. B. #1E293B';

  @override
  String get paletteCustomColorWheel => 'Farbrad';

  @override
  String paletteCustomMeshSlot(int index) {
    return 'Farbe $index';
  }

  @override
  String get paletteCustomNearColor => 'Vordere Basisfarbe';

  @override
  String get paletteCustomFarColor => 'Ferne Akzentfarbe';

  @override
  String get paletteCustomConfirm => 'Palette verwenden';

  @override
  String get syncMetadataToDeviceAction => 'Metadaten an dieses Gerät senden';

  @override
  String metadataSyncDialogTitle(String deviceName) {
    return 'Metadaten mit $deviceName synchronisieren';
  }

  @override
  String get metadataSyncScopeLyrics => 'Liedtexte & Übersetzungen';

  @override
  String get metadataSyncScopePalettes => 'Cover-Paletten';

  @override
  String get metadataSyncScopeArtwork => 'Eigene Cover';

  @override
  String get metadataSyncScopeVideoCover => 'Video-Cover';

  @override
  String metadataSyncScopeSummary(int count, String size) {
    return '$count Einträge · ca. $size';
  }

  @override
  String metadataSyncScopeSummaryWithBlobs(int count, int blobs, String size) {
    return '$count Einträge · $blobs Dateien · ca. $size';
  }

  @override
  String get metadataSyncEmbeddedArtworkHint =>
      'inkl. eingebetteter Originale zur Extraktion';

  @override
  String get metadataSyncEstimatedTotal => 'Geschätztes Übertragungsvolumen';

  @override
  String get metadataSyncEstimateFootnote =>
      'Schätzwerte stellen die lokale Obergrenze dar. Nach Abgleich, Konfliktlösung und Deduplizierung ist die tatsächliche Datenmenge geringer.';

  @override
  String get metadataSyncLegacyPeerHint =>
      'Dieses Gerät nutzt ein älteres Synchronisationsprotokoll und kann keine Paletten, Cover oder Video-Cover empfangen. Es werden nur Liedtexte synchronisiert.';

  @override
  String get metadataSyncStartAction => 'Synchronisation starten';

  @override
  String get incomingMetadataSyncTitle =>
      'Eingehende Metadaten-Synchronisation';

  @override
  String incomingMetadataSyncFrom(String senderName, int count, String size) {
    return '$senderName möchte Metadaten synchronisieren ($count Einträge, ca. bis zu $size)';
  }

  @override
  String metadataSyncConflictTitle(String deviceName, int count) {
    return '$count Konflikte mit $deviceName';
  }

  @override
  String get metadataSyncConflictHint =>
      'Wählen Sie eine Strategie pro Kategorie oder erweitern Sie die Liste für einzelne Einträge (markierte Einträge überschreiben das Zielgerät). Kategorien sind unabhängig.';

  @override
  String metadataSyncConflictSelectedCount(int selected, int total) {
    return 'Überschreiben $selected/$total';
  }

  @override
  String get metadataSyncStrategySmart => 'Intelligentes Zusammenführen';

  @override
  String get metadataSyncStrategyOverwriteAll => 'Alle überschreiben';

  @override
  String get metadataSyncStrategySkipAll => 'Alle überspringen';

  @override
  String get metadataSyncConflictSenderTime => 'Lokal';

  @override
  String get metadataSyncConflictLocalTime => 'Zielgerät';

  @override
  String get metadataSyncConflictAbort => 'Abbrechen';

  @override
  String get metadataSyncConflictContinue => 'Fortfahren';

  @override
  String lanSyncMetadataReceived(int added, int updated, int skipped) {
    return 'Metadaten empfangen: $added hinzugefügt, $updated aktualisiert, $skipped übersprungen';
  }

  @override
  String lanSyncMetadataSent(int added, int updated, int skipped) {
    return 'Metadaten synchronisiert: $added hinzugefügt, $updated aktualisiert, $skipped übersprungen';
  }

  @override
  String get lanSyncResultFailed => 'Fehlgeschlagen';

  @override
  String lanSyncResultFailedCount(int count) {
    return '$count Einträge bei Übertragung oder Prüfung fehlgeschlagen';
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
    return 'Hinzugefügt $added · Aktualisiert $updated · Übersprungen $skipped · Nicht gefunden $missing · Mehrdeutig $ambiguous · Fehlgeschlagen $failed';
  }

  @override
  String get searchSettingsHint => 'Einstellungen suchen';

  @override
  String get audioTransitionGroup => 'Wiedergabeübergänge';

  @override
  String get windowsSectionDescription =>
      'Windows-Systemintegrationen wie Dateizuordnungen und Startmenü-Verknüpfungen konfigurieren.';

  @override
  String get windowsSystemIntegrationGroup => 'Systemintegration';

  @override
  String get resetOnboardingConfirmTitle => 'Einführung zurücksetzen';

  @override
  String get resetOnboardingConfirmContent =>
      'Einführungsstatus zurücksetzen und sofort zur Startseite zurückkehren, um die Einführung erneut anzuzeigen?';

  @override
  String get onboardingAndGuideGroup => 'Einführung & Hilfe';

  @override
  String get storageSectionDescription =>
      'Cache für Remote-Audiostreams und lokalen Wellenform-Cache verwalten.';

  @override
  String get preloadLyricsAction => 'Liedtexte vorladen';

  @override
  String get preloadLyricsShort => 'Liedtexte';

  @override
  String get preloadLyricsDialogTitle => 'Liedtexte vorladen';

  @override
  String get preloadingLyrics => 'Liedtexte werden vorgeladen';

  @override
  String get lyricsPreheatLookupPhase => 'Suche läuft';

  @override
  String get lyricsPreheatLookupSource => 'Lokale & Online-Quellen';

  @override
  String get preloadLyricsUseAiFallback =>
      'Fehlende Liedtexte mit KI erstellen';

  @override
  String get preloadLyricsGenerateTranslation =>
      'Übersetzungen ebenfalls erstellen';

  @override
  String preloadLyricsSummaryTotal(int count) {
    return '$count Titel';
  }

  @override
  String preloadLyricsSummaryCached(int count) {
    return '$count zwischengespeichert';
  }

  @override
  String preloadLyricsSummaryMissing(int count) {
    return '$count ausstehend';
  }

  @override
  String get preloadLyricsSkipHint =>
      'Titel mit bereits vorhandenen Liedtexten oder Übersetzungen werden automatisch übersprungen. Die Aufgaben laufen im Hintergrund und können jederzeit abgebrochen werden.';

  @override
  String get preloadLyricsAppendQueueHint =>
      'Eine Vorladeaufgabe läuft bereits. Neue Titel werden der Warteschlange angehängt.';

  @override
  String get preloadLyricsApiKeyMissingHint =>
      'Bitte richten Sie zuerst den API-Schlüssel des Modells in den Liedtext-Einstellungen ein';

  @override
  String get preloadLyricsProRequiredHint =>
      'Für KI-Funktionen ist ein Upgrade auf Pro erforderlich';

  @override
  String get startPreloadLyrics => 'Vorladen starten';

  @override
  String preloadLyricsCompletedSummary(
    int fetched,
    int generated,
    int translated,
    int skipped,
    int failed,
  ) {
    return 'Vorladen abgeschlossen: $fetched abgerufen, $generated KI-generiert, $translated übersetzt, $skipped übersprungen, $failed fehlgeschlagen.';
  }

  @override
  String preloadLyricsCancelledSummary(int processed, int total) {
    return 'Vorladen abgebrochen ($processed / $total verarbeitet).';
  }
}
