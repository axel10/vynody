// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get vinylMount => 'Poser le disque';

  @override
  String get vinylBooklet => 'Livret de paroles';

  @override
  String get vinylOpenBooklet => 'Ouvrir le livret';

  @override
  String get vinylLift => 'Lever le bras';

  @override
  String get vinylDrop => 'Poser le bras';

  @override
  String get vinylAuto => 'Retour auto';

  @override
  String get vinylEject => 'Retirer le disque';

  @override
  String get vinylDeckHint =>
      'Déplacez le bras, balayez le disque pour le retourner ou touchez le titre pour voir les pistes';

  @override
  String get vinylSideEnd => 'Fin de la face';

  @override
  String get vinylFailed => 'Échec de la lecture. Reposez le bras.';

  @override
  String get vinylPower => 'Alimentation de la platine';

  @override
  String get vinylInspect => 'Voir le vinyle';

  @override
  String get vinylUnwrap => 'Déballer';

  @override
  String get vinylExtract => 'Sortir le disque';

  @override
  String get vinylReturn => 'Ranger le disque';

  @override
  String get vinylFlip => 'Retourner';

  @override
  String get vinylSealedHint =>
      'Faites pivoter la pochette ou tirez la bande vers le bas';

  @override
  String get vinylOpenHint =>
      'Faites pivoter la pochette ou sortez le disque en le faisant glisser';

  @override
  String get vinylSpinHint =>
      'Faites tourner le disque ou faites glisser le fond pour incliner la vue';

  @override
  String get appTitle => 'Vynody';

  @override
  String get alwaysOnTop => 'Toujours au premier plan';

  @override
  String get backToRootDirectory => 'Retour au répertoire racine';

  @override
  String get systemMediaLibrary => 'Bibliothèque multimédia système';

  @override
  String get scanningDirectory => 'Analyse du répertoire...';

  @override
  String filesDiscovered(Object count) {
    return '$count découverts';
  }

  @override
  String filesFullyProcessed(Object count) {
    return '$count entièrement traités';
  }

  @override
  String get directoryAddedSuccess => 'Répertoire ajouté avec succès';

  @override
  String get directoryAddedNoMusic =>
      'Répertoire ajouté, mais aucun fichier audio trouvé';

  @override
  String get selectDirectoryHint =>
      'L\'élément sélectionné est un fichier. Veuillez sélectionner un dossier ou appuyer sur « Ouvrir » en haut à droite';

  @override
  String get scanDirectory => 'Sources';

  @override
  String get sort => 'Trier';

  @override
  String get addRootDirectory => 'Ajouter un répertoire racine';

  @override
  String get addMediaSource => 'Ajouter une source multimédia';

  @override
  String get goBack => 'Retour';

  @override
  String get noMediaLibraryPermission =>
      'Pas d\'accès à la bibliothèque multimédia';

  @override
  String get grantPermission => 'Accorder la permission';

  @override
  String get needPermissionToScan =>
      'Permission requise pour analyser la musique locale';

  @override
  String get rebuildTagDatabase => 'Reconstruire la base d\'étiquettes';

  @override
  String get rebuildDatabase => 'Reconstruire la base de données';

  @override
  String get confirmRebuildDatabase =>
      'Voulez-vous vraiment reconstruire toutes les étiquettes des chansons ? Cela peut prendre du temps.';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String get rebuildingDatabase =>
      'Reconstruction de la base d\'étiquettes des chansons...';

  @override
  String get sortBy => 'Trier par';

  @override
  String get sortOnlyThisFolder => 'Ce dossier uniquement';

  @override
  String get sortOrder => 'Ordre de tri';

  @override
  String get title => 'Titre';

  @override
  String get fileName => 'Nom du fichier';

  @override
  String get trackNumber => 'Numéro de piste';

  @override
  String get ascending => 'Croissant';

  @override
  String get descending => 'Décroissant';

  @override
  String get sortOnlyThisFolderHint =>
      'Ce dossier utilise les réglages ci-dessus';

  @override
  String get sortFollowsGlobalHint => 'Ce dossier suit le tri global';

  @override
  String get visualizerSettings => 'Paramètres de la page de lecture';

  @override
  String get algorithm => 'Spectre';

  @override
  String get appearance => 'Apparence';

  @override
  String get spectrumAppearanceGroup => 'Apparence du spectre';

  @override
  String get spectrumAdvancedOptions => 'Options avancées du spectre';

  @override
  String get resetAlgorithm => 'Réinitialiser l\'algorithme';

  @override
  String get resetAppearance => 'Réinitialiser l\'apparence';

  @override
  String get smoothing => 'Lissage';

  @override
  String get gravity => 'Gravité';

  @override
  String get logScale => 'Échelle logarithmique';

  @override
  String get contrast => 'Contraste';

  @override
  String get normalization => 'Normalisation';

  @override
  String get multiplier => 'Multiplicateur';

  @override
  String get skipHighFrequency => 'Ignorer les hautes fréquences';

  @override
  String get frequencyGroups => 'Groupes de fréquences';

  @override
  String get aggregationMode => 'Mode d\'agrégation';

  @override
  String get opacity => 'Opacité';

  @override
  String get enableGradient => 'Activer le dégradé';

  @override
  String get startColor => 'Couleur de début';

  @override
  String get endColor => 'Couleur de fin';

  @override
  String get gradientRangeStop1 => 'Arrêt de dégradé 1';

  @override
  String get gradientRangeStop2 => 'Arrêt de dégradé 2';

  @override
  String get gradientRepeatMode => 'Mode de répétition du dégradé';

  @override
  String get color => 'Couleur';

  @override
  String get followCoverColor => 'Suivre la couleur de la pochette';

  @override
  String get selectColor => 'Choisir une couleur';

  @override
  String get volume => 'Volume';

  @override
  String get clearQueue => 'Vider la file d\'attente';

  @override
  String get confirmClearQueue =>
      'Voulez-vous vraiment vider la file d\'attente actuelle ?';

  @override
  String get queueCleared => 'File d\'attente vidée';

  @override
  String get locateCurrentSong => 'Localiser la chanson actuelle';

  @override
  String get songNotInScannedFolders =>
      'La chanson actuelle n\'est pas dans les répertoires analysés';

  @override
  String get remoteAlbumUnavailable =>
      'Impossible de localiser l\'album de cette chanson. Il a peut-être été supprimé ou le serveur est injoignable.';

  @override
  String get queue => 'File d\'attente';

  @override
  String get queueEmpty => 'La file d\'attente est vide';

  @override
  String selectedSongs(int count) {
    return '$count chansons sélectionnées';
  }

  @override
  String get unknownArtist => 'Artiste inconnu';

  @override
  String deletedSongs(int count) {
    return '$count chansons supprimées';
  }

  @override
  String get delete => 'Supprimer';

  @override
  String get createPlaylist => 'Créer une liste de lecture';

  @override
  String get playlistName => 'Nom de la liste';

  @override
  String get enterPlaylistName => 'Entrez le nom de la liste';

  @override
  String get playlistNameExists => 'Ce nom de liste existe déjà';

  @override
  String get renamePlaylist => 'Renommer la liste';

  @override
  String get deletePlaylist => 'Supprimer la liste';

  @override
  String confirmDeletePlaylist(String name) {
    return 'Voulez-vous vraiment supprimer la liste \"$name\" ?';
  }

  @override
  String get deletePlaylists => 'Supprimer les listes de lecture';

  @override
  String confirmDeletePlaylists(int count) {
    return 'Voulez-vous vraiment supprimer les $count listes sélectionnées ?';
  }

  @override
  String playlistsDeleted(int count) {
    return '$count listes supprimées';
  }

  @override
  String selectedPlaylistsCount(int count) {
    return '$count listes sélectionnées';
  }

  @override
  String get batchDelete => 'Suppression par lot';

  @override
  String get addToPlaylist => 'Ajouter à la liste';

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get addToQueue => 'Ajouter à la file';

  @override
  String get addedToQueue => 'Ajouté à la file';

  @override
  String songCount(int count) {
    return '$count chansons';
  }

  @override
  String addedToPlaylist(int count, String playlist) {
    return '$count chansons ajoutées à $playlist';
  }

  @override
  String get createNewList => 'Nouvelle liste';

  @override
  String createdPlaylist(String name, int count) {
    return 'Liste \"$name\" créée avec $count chansons';
  }

  @override
  String get rename => 'Renommer';

  @override
  String get playlist => 'Liste de lecture';

  @override
  String get mostPlayed => 'Les plus écoutées';

  @override
  String get recentlyPlayed => 'Écoutés récemment';

  @override
  String get recentlyAdded => 'Ajoutées récemment';

  @override
  String get recentlyReleased => 'Sorties récentes';

  @override
  String get albums => 'Albums';

  @override
  String get artists => 'Artistes';

  @override
  String get mostPlayedDescription =>
      'Classées par nombre d\'écoutes complètes';

  @override
  String get recentlyPlayedDescription =>
      'Trier par heure de lecture, y compris les fichiers externes';

  @override
  String get recentlyAddedDescription =>
      'Triées par date d\'ajout à la bibliothèque';

  @override
  String get allTime => 'Tout le temps';

  @override
  String get pastWeek => 'Semaine dernière';

  @override
  String get pastMonth => 'Mois dernier';

  @override
  String get past90Days => '90 derniers jours';

  @override
  String get noPlayHistory => 'Aucun historique d\'écoute';

  @override
  String get noPlayHistoryInRange => 'Aucun historique dans cette période';

  @override
  String get noRecentlyPlayedSongs => 'Aucun historique de lecture';

  @override
  String get noRecentlyPlayedInRange =>
      'Aucun historique de lecture dans cette plage horaire';

  @override
  String get noRecentlyAddedSongs => 'Aucune chanson dans votre bibliothèque';

  @override
  String get noRecentlyAddedInRange =>
      'Aucune chanson ajoutée dans cette période';

  @override
  String get addedOn => 'Ajoutée le';

  @override
  String get externalSourceTag => 'Externe';

  @override
  String get lastPlayed => 'Dernière écoute';

  @override
  String playCountLabel(int count) {
    return '$count écoutes';
  }

  @override
  String get playAll => 'Tout lire';

  @override
  String get shufflePlay => 'Lecture aléatoire';

  @override
  String get noAlbums => 'Aucun album disponible';

  @override
  String get noArtists => 'Aucun artiste disponible';

  @override
  String get searchAlbums => 'Rechercher des albums ou artistes';

  @override
  String get searchArtists => 'Rechercher des artistes';

  @override
  String get albumSort => 'Trier';

  @override
  String get sortArtistAsc => 'Artiste A-Z';

  @override
  String get sortTitleAsc => 'Titre d\'album A-Z';

  @override
  String get sortTrackCount => 'Nombre de chansons';

  @override
  String get sortDuration => 'Durée totale';

  @override
  String get sortRecentAdded => 'Ajout récent';

  @override
  String get sortAscending => 'Croissant';

  @override
  String get sortDescending => 'Décroissant';

  @override
  String get playNext => 'Lire ensuite';

  @override
  String get addToFavorites => 'Ajouter aux favoris';

  @override
  String get removeFromFavorites => 'Retirer des favoris';

  @override
  String get addToLocalFavorites => 'Favoris locaux';

  @override
  String get addToCloudFavorites => 'Favoris dans le cloud';

  @override
  String get batchAddedToCloudFavorites => 'Ajouté aux favoris dans le cloud';

  @override
  String get batchAddedToLocalFavorites => 'Ajouté aux favoris locaux';

  @override
  String get viewAlbumDetails => 'Voir les détails de l\'album';

  @override
  String get viewArtistDetails => 'Voir les détails de l\'artiste';

  @override
  String get openFileLocation => 'Ouvrir l\'emplacement du fichier';

  @override
  String get copyAlbumTitle => 'Copier le titre de l\'album';

  @override
  String get copyArtistName => 'Copier le nom de l\'artiste';

  @override
  String albumCount(int count) {
    return '$count albums';
  }

  @override
  String playlistCount(int count) {
    return '$count playlists';
  }

  @override
  String get emptyList => 'La liste est vide';

  @override
  String get dragToAddMusic =>
      'Glissez des fichiers ou dossiers pour ajouter de la musique';

  @override
  String get unknownAlbum => 'Album inconnu';

  @override
  String get managePlaylists => 'Gérer les listes de lecture';

  @override
  String get createNewPlaylist => 'Créer une nouvelle liste';

  @override
  String get defaultList => 'Liste par défaut';

  @override
  String get playbackMode => 'Mode de lecture';

  @override
  String get playbackOptions => 'Options de lecture';

  @override
  String get setVisualizerDisplay => 'Configurer l\'affichage du visualiseur';

  @override
  String get noPlaybackContent => 'Aucun contenu en cours de lecture';

  @override
  String get file => 'Fichier';

  @override
  String get play => 'Lecture';

  @override
  String get list => 'Bibliothèque';

  @override
  String get queueTab => 'File';

  @override
  String get more => 'Plus';

  @override
  String get settings => 'Paramètres';

  @override
  String get themeMode => 'Thème';

  @override
  String get themeModeSystem => 'Suivre le système';

  @override
  String get themeModeLight => 'Clair';

  @override
  String get themeModeDark => 'Sombre';

  @override
  String get iconStyle => 'Style d\'icônes';

  @override
  String get iconStyleDesktop => 'Bureau';

  @override
  String get iconStyleMobile => 'Mobile';

  @override
  String get themeColor => 'Couleur du thème';

  @override
  String get customThemeColor => 'Couleur de thème personnalisée';

  @override
  String get themeColorMikuTeal => 'Vert Miku';

  @override
  String get themeColorClassicBlue => 'Bleu classique';

  @override
  String get themeColorIrisPurple => 'Pourpre iris';

  @override
  String get themeColorViolet => 'Violet';

  @override
  String get themeColorSakuraPink => 'Rose sakura';

  @override
  String get themeColorCoralOrange => 'Orange corail';

  @override
  String get themeColorAmberGold => 'Or ambré';

  @override
  String get themeColorForestGreen => 'Vert forêt';

  @override
  String get themeColorAuroraCyan => 'Cyan aurore';

  @override
  String get themeColorCrimsonRed => 'Rouge cramoisi';

  @override
  String get themeColorSlateGrey => 'Gris ardoise';

  @override
  String get immersiveTabBar => 'Barre de navigation immersive';

  @override
  String get immersiveTabBarDescription =>
      'Masque la barre de navigation inférieure sur la page de lecture pour libérer de l\'espace';

  @override
  String get collapseButtonsInLandscapeLyrics =>
      'Réduire les boutons en mode paroles paysage';

  @override
  String get collapseButtonsInLandscapeLyricsDescription =>
      'Réduit les 7 boutons, aligne le titre à gauche et ajoute des boutons à droite en mode paroles paysage';

  @override
  String get expandPortraitLyricsControlsOnScroll =>
      'Développer les commandes lors du défilement des paroles en portrait';

  @override
  String get expandPortraitLyricsControlsOnScrollDescription =>
      'Développer les commandes et la barre de progression lors du défilement des paroles en mode portrait';

  @override
  String get floatingDockScrollCollapse => 'Réduire le dock au défilement';

  @override
  String get floatingDockScrollCollapseDescription =>
      'Réduit le dock flottant à un mini-lecteur sur une seule ligne lors d\'un défilement vers le bas, et le redéploie lors d\'un défilement vers le haut ou à l\'approche du début ou de la fin de la liste. Désactivé, le dock reste toujours entièrement déployé.';

  @override
  String get sampleStride => 'Pas d\'échantillonnage';

  @override
  String get sampleStrideDescription =>
      'Plus la valeur est grande, plus l\'analyse est rapide mais moins précise (défaut: 4)';

  @override
  String get waveformSegments => 'Segments de forme d\'onde';

  @override
  String get waveformSegmentsDescription =>
      'Nombre de barres de forme d\'onde à afficher (défaut: 80)';

  @override
  String get showDeveloperOptions => 'Afficher les options développeur';

  @override
  String get playbackBackground => 'Arrière-plan de lecture';

  @override
  String get playbackRadialGradient => 'Dégradé radial sombre central';

  @override
  String get blurIntensity => 'Intensité du flou';

  @override
  String get blurredArtwork => 'Pochette floutée (défaut)';

  @override
  String get dynamicMesh => 'Maillage dynamique';

  @override
  String get dynamicMeshV2 => 'Maillage dynamique v2';

  @override
  String get meshFlowEdgeStyle => 'Style de bordure de maillage';

  @override
  String get meshFlowEdgeStyleRandom => 'Alterne aléatoire';

  @override
  String get meshFlowEdgeStyleSoft => 'Doux & diffus';

  @override
  String get meshFlowEdgeStyleSharp => 'Net & prismatique';

  @override
  String get solidColor => 'Couleur unie';

  @override
  String get customImage => 'Image personnalisée';

  @override
  String get blendedArtwork => 'Pochette fusionnée';

  @override
  String get blendedArtworkRequirementHint =>
      'Actif dans les fenêtres larges en mode paysage sur ordinateur, ou en plein écran non scindé sur les écrans mobiles larges. Revient automatiquement à la pochette floutée dans les autres formats.';

  @override
  String get presetColors => 'Couleurs prédéfinies';

  @override
  String get customColor => 'Couleur personnalisée';

  @override
  String get uploadImage => 'Sélectionner une image';

  @override
  String get normalOpacity => 'Opacité de la couche sombre normale';

  @override
  String get autoDarkLayer => 'Couche sombre automatique';

  @override
  String get autoDarkLayerDesc =>
      'Ajuste automatiquement la couche sombre selon la luminosité de l\'arrière-plan';

  @override
  String get lyricsOpacity => 'Opacité de la couche sombre des paroles';

  @override
  String get chooseImageError => 'Échec de la sélection de l\'image';

  @override
  String get noImageSelected => 'Aucune image sélectionnée';

  @override
  String get unknown => 'Inconnu';

  @override
  String get playlistModeSingle => 'Piste unique';

  @override
  String get playlistModeSingleLoop => 'Piste unique en boucle';

  @override
  String get playlistModeQueue => 'Liste de lecture';

  @override
  String get playlistModeQueueLoop => 'Liste en boucle';

  @override
  String get playlistModeAutoQueueLoop => 'Liste automatique en boucle';

  @override
  String get visualizer => 'Visualiseur';

  @override
  String get previous => 'Précédent';

  @override
  String get next => 'Suivant';

  @override
  String get pause => 'Pause';

  @override
  String get autoMode => 'Mode automatique';

  @override
  String get advancedOptions => 'Options avancées';

  @override
  String get spectrumQuantity => 'Quantité de spectre';

  @override
  String get speed => 'Vitesse';

  @override
  String get quantityHigh => 'Élevée';

  @override
  String get quantityMedium => 'Moyenne';

  @override
  String get quantityLow => 'Faible';

  @override
  String get speedFast => 'Rapide';

  @override
  String get speedMedium => 'Moyenne';

  @override
  String get speedSlow => 'Lente';

  @override
  String get portraitFrequencyGroups => 'Quantité de spectre portrait';

  @override
  String get landscapeFrequencyGroups => 'Quantité de spectre paysage';

  @override
  String get portraitGap => 'Espacement portrait';

  @override
  String get landscapeGap => 'Espacement paysage';

  @override
  String get enableWaveformProgressBar =>
      'Activer la barre de progression ondulée';

  @override
  String get enableWaveformProgressBarDescription =>
      'Utiliser la forme d\'onde complète au lieu du curseur standard';

  @override
  String get playbackElementsGroup => 'Éléments d\'interface';

  @override
  String get progressBarStyle => 'Style de barre de progression';

  @override
  String get progressBarStyleDescription =>
      'Sélectionnez le style d\'affichage de la barre de progression';

  @override
  String get progressBarStyleStandard => 'Curseur standard';

  @override
  String get progressBarStyleFullWaveform => 'Forme d\'onde complète';

  @override
  String get progressBarStyleScrollingWaveform => 'Forme d\'onde défilante';

  @override
  String get showPlaybackAudioInfo => 'Afficher les informations audio';

  @override
  String get showPlaybackAudioInfoDescription =>
      'Afficher le format audio, le taux d\'échantillonnage et le débit binaire sous les commandes de lecture';

  @override
  String get showSongRating => 'Afficher la note du morceau';

  @override
  String get showSongRatingDescription =>
      'Afficher la note à cinq étoiles en bas à gauche de la pochette';

  @override
  String get playbackCoverDisplayMode => 'Mode d\'affichage de la pochette';

  @override
  String get playbackCoverDisplayModeDescription =>
      'Choisir l\'ajustement des pochettes non carrées dans le carrousel';

  @override
  String get playbackCoverDisplayModeContain => 'Afficher en entier';

  @override
  String get playbackCoverDisplayModeCover => 'Recadrage centré';

  @override
  String get topDragHandleSectionTitle => 'Barre d\'indication supérieure';

  @override
  String get showPlaybackTopDragHandle =>
      'Afficher la barre de glissement supérieure';

  @override
  String get showPlaybackTopDragHandleDescription =>
      'Afficher l\'indicateur pour réduire vers le bas en haut de la page de lecture';

  @override
  String get playbackStatusBarMode => 'Barre d\'état en lecture';

  @override
  String get playbackStatusBarModeDescription =>
      'Choisir le comportement de la barre d\'état supérieure mobile sur la page de lecture';

  @override
  String get playbackStatusBarLandscapeOnly => 'Masquer en paysage uniquement';

  @override
  String get playbackStatusBarAlwaysHide => 'Toujours masquer';

  @override
  String get playbackStatusBarAlwaysShow => 'Toujours afficher';

  @override
  String get waveformLongPressSeekSpeed => 'Vitesse d\'avance appui long';

  @override
  String get waveformLongPressSeekSpeedDescription =>
      'Vitesse de lecture en maintenant la barre d\'onde (×)';

  @override
  String get enableWaveformLongPressSeek =>
      'Activer l\'avance rapide par appui long';

  @override
  String get enableWaveformLongPressSeekDescription =>
      'Maintenez la barre d\'onde pour une lecture accélérée';

  @override
  String get clearWaveformCache => 'Vider le cache des formes d\'onde';

  @override
  String get clearWaveformCacheDescription =>
      'Effacer les données de forme d\'onde en cache de la base de données et recalculer';

  @override
  String get waveformCacheCleared => 'Cache des formes d\'onde effacé';

  @override
  String get storageAndCache => 'Stockage et cache';

  @override
  String get remoteAudioCache => 'Cache audio distant';

  @override
  String get remoteAudioCacheDescription =>
      'Cache local pour le streaming et le préchargement Navidrome et WebDAV';

  @override
  String get remoteCacheLimit => 'Limite du cache distant';

  @override
  String get remotePrefetchCount => 'Nombre de pistes distantes préchargées';

  @override
  String get remotePrefetchCountDescription =>
      'Télécharger à l\'avance les pistes distantes de la file d\'attente pour une lecture fluide';

  @override
  String get clearRemoteCache => 'Vider le cache distant';

  @override
  String get remoteCacheCleared => 'Cache audio distant vidé';

  @override
  String get unlimited => 'Illimité';

  @override
  String get off => 'Désactivé';

  @override
  String get randomMode => 'Mode aléatoire';

  @override
  String get randomHistory => 'Historique aléatoire';

  @override
  String get randomRange => 'Plage aléatoire';

  @override
  String get randomMethod => 'Méthode aléatoire';

  @override
  String get currentQueue => 'File actuelle';

  @override
  String get globalRange => 'Global (toutes les listes)';

  @override
  String get completeRandom => 'Aléatoire complet';

  @override
  String get shuffleRandom => 'Mélange aléatoire';

  @override
  String get randomQueue => 'File aléatoire';

  @override
  String get notSelected => 'Aucune musique sélectionnée';

  @override
  String get saveTagsToFile => 'Sauvegarder les étiquettes dans le fichier';

  @override
  String get saveCurrentTagsToFile =>
      'Sauvegarder les étiquettes de la chanson actuelle';

  @override
  String get saveQueueTagsToFile =>
      'Sauvegarder toutes les étiquettes de la file';

  @override
  String get tagsSaved => 'Étiquettes sauvegardées avec succès';

  @override
  String tagsSavedCount(Object count) {
    return 'Étiquettes sauvegardées ($count chansons)';
  }

  @override
  String get tagsSaveFailed => 'Échec de la sauvegarde des étiquettes';

  @override
  String tagsSaveFailedCount(Object count) {
    return 'Échec de la sauvegarde de $count chansons';
  }

  @override
  String unsupportedFormat(Object count) {
    return '$count morceaux ont un format qui ne permet pas d\'écrire les étiquettes';
  }

  @override
  String get unsupportedFormatSingle =>
      'Ce format ne prend pas en charge l\'écriture des étiquettes';

  @override
  String get savingTags => 'Sauvegarde des étiquettes...';

  @override
  String get noModifiedTagsToSave => 'Aucune étiquette modifiée à sauvegarder';

  @override
  String get clearPlaylist => 'Vider la liste';

  @override
  String confirmClearPlaylist(String name) {
    return 'Voulez-vous vraiment effacer tous les morceaux de la playlist \"$name\" ?';
  }

  @override
  String get copyTitle => 'Copier le titre';

  @override
  String get transcodeAction => 'Transcoder';

  @override
  String get transcodeSectionTitle => 'Transcodage audio';

  @override
  String get transcodeSectionDescription =>
      'Définir le format de sortie par défaut et la qualité prédéfinie.';

  @override
  String get transcodeDefaultFormat => 'Format de sortie par défaut';

  @override
  String get transcodeDefaultQuality => 'Qualité prédéfinie par défaut';

  @override
  String get transcodeTitle => 'Transcodage audio';

  @override
  String transcodeSongCount(int count) {
    return '$count chansons';
  }

  @override
  String transcodeCompletedCount(int count) {
    return '$count tâches de transcodage terminées';
  }

  @override
  String transcodeCompletedWithFailures(int success, int total, int failed) {
    return '$success/$total tâches terminées, $failed échouées';
  }

  @override
  String get transcodeFailedGeneric => 'Échec du transcodage';

  @override
  String get transcodePreparing => 'Préparation du transcodage...';

  @override
  String transcodeProgress(int current, int total) {
    return 'Transcodage $current/$total';
  }

  @override
  String get transcoding => 'Transcodage en cours...';

  @override
  String get startTranscode => 'Démarrer le transcodage';

  @override
  String transcodeEngine(Object engine) {
    return 'Moteur : $engine';
  }

  @override
  String get transcodeUsingSystemFfmpeg =>
      'Utilisation de ffmpeg depuis le PATH système.';

  @override
  String transcodeUsingCustomFfmpeg(Object path) {
    return 'Utilisation de ffmpeg personnalisé : $path';
  }

  @override
  String get transcodeFormat => 'Format de sortie';

  @override
  String get transcodeQualityPreset => 'Préréglage de qualité';

  @override
  String get transcodeQualityLow => 'Faible';

  @override
  String get transcodeQualityMedium => 'Moyenne';

  @override
  String get transcodeQualityHigh => 'Élevée';

  @override
  String get transcodeQualityExtreme => 'Maximale';

  @override
  String get transcodeLosslessPresetHint =>
      'Ce format sans perte n\'utilise pas de niveaux de qualité ni de mode de débit.';

  @override
  String get transcodeAdvancedOptions => 'Options avancées';

  @override
  String get transcodeAdvancedCustomized =>
      'Paramètres avancés modifiés manuellement';

  @override
  String get transcodeAdvancedFollowingPreset =>
      'Les paramètres avancés suivent le préréglage actuel';

  @override
  String get transcodeLosslessAdvancedHint =>
      'Ce format sans perte ne conserve que les options liées à la source.';

  @override
  String get transcodeBitRateInvalid =>
      'Veuillez entrer un débit binaire valide';

  @override
  String get transcodeBitRate => 'Débit binaire';

  @override
  String get transcodeBitRateMode => 'Mode de contrôle du débit';

  @override
  String get transcodeEncodingEngine => 'Moteur d\'encodage';

  @override
  String get transcodeSystemEncoder => 'Media3 (système)';

  @override
  String get transcodeFfmpegRustEncoder => 'FFmpeg (Rust)';

  @override
  String get transcodeAacEncoder => 'Encodeur AAC';

  @override
  String get transcodeSampleRate => 'Fréquence d\'échantillonnage';

  @override
  String get transcodeChannels => 'Canaux';

  @override
  String get transcodeResetToPreset => 'Réinitialiser au préréglage actuel';

  @override
  String get transcodeResetLosslessOptions =>
      'Réinitialiser les options sans perte';

  @override
  String get transcodeOutputDirectory => 'Répertoire de sortie';

  @override
  String get transcodeOutputPreview => 'Aperçu';

  @override
  String get transcodeChooseDirectory => 'Choisir un répertoire';

  @override
  String get transcodeUseSourceDirectory => 'Utiliser le répertoire source';

  @override
  String get transcodeKeepSource => 'Conserver le fichier source';

  @override
  String get transcodeMono => 'Mono';

  @override
  String get transcodeStereo => 'Stéréo';

  @override
  String get openFolderLocation => 'Ouvrir l\'emplacement du dossier';

  @override
  String get songTagsSavedToSourceFileAndApp =>
      'Étiquettes sauvegardées dans le fichier source et l\'application';

  @override
  String get songTagsSavedToApp =>
      'Étiquettes sauvegardées dans l\'application';

  @override
  String get durationZero => '0:00';

  @override
  String get generateLyrics => 'Générer les paroles';

  @override
  String get generateTimeline => 'Générer la chronologie';

  @override
  String get convertToKaraoke => 'Convertir en paroles mot à mot';

  @override
  String get queueGenerateLyrics => 'Mettre en file de génération';

  @override
  String get pauseAutoScroll => 'Pause du défilement automatique';

  @override
  String get resumeAutoScroll => 'Reprendre le défilement automatique';

  @override
  String get returnToCurrentLine => 'Revenir à la ligne actuelle';

  @override
  String get translateLyrics => 'Traduire les paroles';

  @override
  String get switchTranslationLanguage => 'Changer la langue de traduction';

  @override
  String get translateToOtherLanguage => 'Traduire vers une autre langue…';

  @override
  String get translationFollowGlobalSetting => 'Suivre le paramètre global';

  @override
  String get clearLyricsCache => 'Vider le cache des paroles actuelles';

  @override
  String get clearTranslationCache => 'Vider le cache de traduction actuel';

  @override
  String get requery => 'Requêter à nouveau';

  @override
  String get sleepTimerTitle => 'Minuteur de sommeil';

  @override
  String get sleepTimerDescription =>
      'Choisissez un compte à rebours. La lecture se mettra en pause à la fin.';

  @override
  String get sleepTimerRunningTitle => 'Minuteur de sommeil en cours';

  @override
  String get sleepTimerRunningDescription =>
      'La lecture se mettra automatiquement en pause à la fin du compte à rebours.';

  @override
  String get sleepTimerStopAfterCurrentSong =>
      'Arrêter après la dernière chanson';

  @override
  String get remainingTime => 'Temps restant';

  @override
  String get startCountdown => 'Démarrer le compte à rebours';

  @override
  String get end => 'Fin';

  @override
  String get equalizer => 'Égaliseur';

  @override
  String get equalizerEnabledStatus => 'Réglage haute fidélité activé';

  @override
  String get equalizerDisabledStatus => 'Désactivé';

  @override
  String get eqPresetFlat => 'Plat';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetVocal => 'Voix';

  @override
  String get eqPresetBassBoost => 'Amplification des basses';

  @override
  String get eqPresetElectronic => 'Électronique';

  @override
  String get eqPresetJazz => 'Jazz';

  @override
  String get eqPresetClassical => 'Classique';

  @override
  String get eqPresetAcoustic => 'Acoustique';

  @override
  String get eqPresetDance => 'Dance';

  @override
  String get eqPresetHifi => 'Hi-Fi';

  @override
  String get eqPresets => 'Préréglages d\'égaliseur';

  @override
  String get customPresets => 'Préréglages personnalisés';

  @override
  String get builtInPresets => 'Préréglages intégrés';

  @override
  String get saveAsPreset => 'Enregistrer comme préréglage';

  @override
  String get saveCurrentAsPreset =>
      'Enregistrer le réglage actuel comme nouveau préréglage';

  @override
  String get enterPresetName => 'Entrez le nom du préréglage';

  @override
  String get presetName => 'Nom du préréglage';

  @override
  String get presetNameAlreadyExists => 'Le nom du préréglage existe déjà';

  @override
  String get presetNameCannotBeEmpty =>
      'Le nom du préréglage ne peut pas être vide';

  @override
  String get presetSaved => 'Préréglage enregistré';

  @override
  String get updatePreset => 'Mettre à jour le préréglage';

  @override
  String get presetUpdated => 'Préréglage mis à jour';

  @override
  String get renamePreset => 'Renommer le préréglage';

  @override
  String get presetRenamed => 'Préréglage renommé';

  @override
  String get saveAsNewPreset => 'Enregistrer sous un nouveau préréglage';

  @override
  String get updateWithCurrentSettings => 'Écraser avec les réglages actuels';

  @override
  String get modified => 'Modifié';

  @override
  String get deletePreset => 'Supprimer le préréglage';

  @override
  String get deletePresetConfirm =>
      'Voulez-vous vraiment supprimer ce préréglage ?';

  @override
  String get custom => 'Personnalisé';

  @override
  String get noCustomPresets => 'Aucun préréglage personnalisé pour le moment';

  @override
  String get savePresetPrompt =>
      'Enregistrer les gains de bande EQ actuels, l\'amplification des basses et le gain du préampli';

  @override
  String get effects => 'Effets';

  @override
  String get playbackSpeed => 'Vitesse de lecture';

  @override
  String get playbackSpeedLimit5x => 'Limite de vitesse 5x';

  @override
  String get normal => 'Normal';

  @override
  String get bassBoost => 'Amplification des basses';

  @override
  String get preampGain => 'Gain du préampli';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get close => 'Fermer';

  @override
  String get timelineAdjustmentTitle => 'Ajuster la chronologie manuellement';

  @override
  String get timelineAdjustmentDescription =>
      'Glisser vers la droite retarde les paroles, vers la gauche les avance.';

  @override
  String timelineOffsetEarlier(Object seconds) {
    return '${seconds}s en avance';
  }

  @override
  String timelineOffsetLater(Object seconds) {
    return '${seconds}s en retard';
  }

  @override
  String get timelineOffsetCurrent => 'Décalage actuel : 0,0 s';

  @override
  String get timelineMaxRangeLabel => 'Plage max. (s)';

  @override
  String get timelineApplyToLyrics => 'Enregistrer dans les paroles';

  @override
  String get timelineAppliedToLyrics =>
      'Décalage appliqué aux paroles et réinitialisé à 0';

  @override
  String get enterAcoustidApiKeyTitle => 'Saisir la clé API AcoustID';

  @override
  String get acoustidApiKeyDescription =>
      'Utilisé pour l\'empreinte audio. Laisser vide pour restaurer la clé intégrée.';

  @override
  String get acoustidApiKeyHint => 'Collez votre clé API AcoustID';

  @override
  String get apiKey => 'Clé API';

  @override
  String get save => 'Sauvegarder';

  @override
  String get enterLyricsTitle => 'Saisir les paroles';

  @override
  String get lyricsInputHint =>
      'Collez ou tapez les paroles ici. Le texte multiligne est pris en charge.';

  @override
  String get enterGoogleAiStudioApiKeyTitle =>
      'Saisir la clé API Google AI Studio';

  @override
  String get googleAiStudioApiKeyDescription =>
      'Utilisé pour la génération de paroles, la chronologie et la traduction.';

  @override
  String get pasteGoogleAiStudioApiKey => 'Coller la clé API Google AI Studio';

  @override
  String get enterOpenRouterApiKeyTitle => 'Saisir la clé API OpenRouter';

  @override
  String get openRouterApiKeyDescription =>
      'Utilisé pour la génération de paroles, de chronologie et la traduction de paroles dans OpenRouter.';

  @override
  String get pasteOpenRouterApiKey => 'Coller la clé API OpenRouter';

  @override
  String get enterGeminiApiKeyTitle => 'Saisir la clé API Gemini';

  @override
  String get geminiApiKeyDescription =>
      'Utilisé pour la traduction des paroles.';

  @override
  String get pasteGeminiApiKey => 'Coller la clé API Gemini';

  @override
  String get testConnection => 'Tester la connexion';

  @override
  String get enterApiKey => 'Veuillez saisir une clé API.';

  @override
  String get testingConnection => 'Test de connexion...';

  @override
  String get getKey => 'Obtenir une clé';

  @override
  String get editTagsAction => 'Modifier les tags';

  @override
  String get editSongTagsTitle => 'Modifier les étiquettes de la chanson';

  @override
  String get changeArtwork => 'Changer la pochette';

  @override
  String get chooseFromPhotos => 'Choisir dans Photos';

  @override
  String get chooseFromFiles => 'Choisir dans Fichiers';

  @override
  String get clearArtwork => 'Effacer la pochette';

  @override
  String get exportArtwork => 'Exporter la pochette';

  @override
  String get exportArtworkSuccess => 'Pochette exportée avec succès';

  @override
  String get exportArtworkFailed => 'Échec de l\'exportation de la pochette';

  @override
  String get importArtwork => 'Importer la pochette';

  @override
  String get importArtworkSuccess => 'Pochette importée avec succès';

  @override
  String get importArtworkFailed => 'Échec de l’importation de la pochette';

  @override
  String get editSongTagsDescription =>
      'Les modifications sont écrites dans le fichier source ; si le format ne le permet pas, elles sont enregistrées uniquement dans l\'application.';

  @override
  String get artistLabel => 'Artiste';

  @override
  String get albumArtistLabel => 'Artiste de l\'album';

  @override
  String get albumLabel => 'Album';

  @override
  String get trackNumberLabel => 'Numéro de piste';

  @override
  String get trackNumberMustBeInteger =>
      'Le numéro de piste doit être un entier';

  @override
  String get genreLabel => 'Genre';

  @override
  String get yearLabel => 'Année';

  @override
  String get yearMustBeInteger => 'L\'année doit être un entier';

  @override
  String get genresSeparatorHint => 'Séparez plusieurs genres par des virgules';

  @override
  String get leaveBlankKeepsCurrentValue =>
      'Laisser vide pour effacer ce champ';

  @override
  String get currentFileFormatCannotWriteBack =>
      'Ce format de fichier ne permet pas d\'écrire dans le fichier source.';

  @override
  String get leaveBlankDoesNotClearOriginalValue =>
      'Astuce : laisser un champ vide effacera sa valeur.';

  @override
  String get saveToApp => 'Sauvegarder dans l\'application';

  @override
  String get saveToSourceFileAndApp =>
      'Sauvegarder dans le fichier source et l\'application';

  @override
  String get saveToSourceFileFailed =>
      'Échec de la sauvegarde dans le fichier source. Vérifiez que le format prend en charge l\'écriture.';

  @override
  String get fileOccupiedByOtherApp =>
      'Le fichier est utilisé par une autre application';

  @override
  String get saveFailed =>
      'Échec de la sauvegarde. Veuillez réessayer plus tard.';

  @override
  String get batchEditSongTagsTitle => 'Modifier les balises par lot';

  @override
  String get batchEditSongTagsDescription =>
      'Les modifications sont écrites dans les fichiers source ; si un format ne le permet pas, elles sont enregistrées uniquement dans l\'application. Les champs avec <keep> conservent leurs valeurs.';

  @override
  String get keepFieldHint =>
      'Astuce : les champs avec <keep> conservent leurs valeurs d\'origine.';

  @override
  String get multipleArtworkKeep => 'Conserver les pochettes individuelles';

  @override
  String tagSavePartiallyWritten(int written, int appOnly) {
    return '$written écrites dans les fichiers source, $appOnly enregistrées dans l\'application uniquement';
  }

  @override
  String batchSongTagsSavedToApp(int count) {
    return 'Balises enregistrées pour $count morceaux dans l\'application';
  }

  @override
  String batchSongTagsSavedToSourceFileAndApp(int count) {
    return 'Balises enregistrées pour $count morceaux dans les fichiers source et l\'application';
  }

  @override
  String apiKeySaved(Object provider) {
    return 'Clé API $provider sauvegardée';
  }

  @override
  String get apiKeySavedAcoustid => 'Clé API AcoustID sauvegardée';

  @override
  String get generalSectionTitle => 'Interface et comportement';

  @override
  String get generalSectionDescription =>
      'Configurez l\'apparence, les interactions de lecture et le comportement des fenêtres système.';

  @override
  String get uiAppearanceGroup => 'Apparence et affichage';

  @override
  String get playbackBehaviorGroup => 'Lecture et interaction';

  @override
  String get systemWindowBehaviorGroup =>
      'Comportement de la fenêtre et du système';

  @override
  String get interfaceLanguage => 'Langue de l\'interface';

  @override
  String get interfaceLanguageDescription =>
      'Sélectionnez la langue d\'affichage de l\'application.';

  @override
  String get scanSectionTitle => 'Analyse';

  @override
  String get scanSectionDescription =>
      'Ces options contrôlent la façon dont l\'analyse de la bibliothèque traite les fichiers audio.';

  @override
  String get skipShortAudioDuringScan =>
      'Ignorer l\'audio court lors de l\'analyse';

  @override
  String get skipShortAudioDuringScanDescription =>
      'L\'audio plus court que le seuil ne sera pas ajouté à la bibliothèque.';

  @override
  String get shortAudioScanThreshold => 'Seuil d\'audio court';

  @override
  String get shortAudioScanThresholdDescription =>
      'Les fichiers plus courts que cette durée seront ignorés.';

  @override
  String shortAudioScanThresholdValue(Object seconds) {
    return '$seconds s';
  }

  @override
  String get shortcutSettingsTitle => 'Raccourcis personnalisés';

  @override
  String get shortcutSettingsDescription =>
      'Cliquez pour redéfinir et enregistrer les raccourcis des actions du lecteur.';

  @override
  String get shortcutPhysicalKeyboardHint =>
      'Les raccourcis sont conçus pour les claviers physiques externes (ex. Bluetooth ou Magic Keyboard).';

  @override
  String get edit => 'Modifier';

  @override
  String get done => 'Terminé';

  @override
  String get lyricsSectionTitle => 'Paroles';

  @override
  String get lyricsSectionDescription =>
      'Configurer l’affichage, les paroles sur le bureau, le stockage, les sauvegardes et les services IA de paroles.';

  @override
  String get lyricsTranslationTargetLanguageLabel =>
      'Langue cible de traduction';

  @override
  String get lyricsTranslationTargetLanguageDescription =>
      'Par défaut, suit la langue du système, ou choisissez manuellement.';

  @override
  String get lyricsSaveMethodLabel => 'Lieu de sauvegarde des paroles';

  @override
  String get lyricsSaveMethodDescription =>
      'Choisissez où les paroles sont sauvegardées lors de l\'écriture.';

  @override
  String get lyricsSaveMethodOriginal => 'Comme la source';

  @override
  String get lyricsSaveMethodEmbedded => 'Incrusté';

  @override
  String get lyricsSaveMethodLrcFile => 'Fichier LRC';

  @override
  String get lyricsStyleLabel => 'Style de panneau de paroles';

  @override
  String get lyricsStyleDescription =>
      'Choisissez le style d\'affichage pour le panneau de paroles.';

  @override
  String get lyricsStyleTraditional => 'Traditionnel';

  @override
  String get lyricsStyleApple => 'Focus ligne par ligne';

  @override
  String get lyricsLatinFontLabel => 'Police des paroles (latin)';

  @override
  String get lyricsLatinFontDescription =>
      'Définir la police utilisée pour les caractères latins, les chiffres et les symboles dans les paroles.';

  @override
  String get lyricsCjkFontLabel => 'Police des paroles (chinois/CJK)';

  @override
  String get lyricsCjkFontDescription =>
      'Définir la police utilisée pour les caractères chinois/CJK dans les paroles.';

  @override
  String get customFontOption => 'Police personnalisée...';

  @override
  String get customFontDialogTitle => 'Entrer le nom de la police';

  @override
  String get customFontDialogHint => 'ex. LXGW WenKai, Inter, Fira Code';

  @override
  String get selectLyricsFont => 'Sélectionner la police des paroles';

  @override
  String get systemFonts => 'Polices du système';

  @override
  String get recommendedFonts => 'Recommandé';

  @override
  String get cjkFonts => 'Polices CJK';

  @override
  String get latinFonts => 'Polices latines';

  @override
  String get allFonts => 'Toutes les polices';

  @override
  String get searchFontHint => 'Rechercher une police...';

  @override
  String get lyricsFontPreview => 'Aperçu de la police';

  @override
  String get defaultFontOption => 'Par défaut (système)';

  @override
  String get importFontFile => 'Importer un fichier de police';

  @override
  String get importedFonts => 'Polices importées';

  @override
  String get noImportedFontsHint =>
      'Aucune police importée. Appuyez ci-dessous pour importer un fichier .ttf / .otf.';

  @override
  String deleteFontConfirm(String name) {
    return 'Voulez-vous vraiment supprimer la police \"$name\" ?';
  }

  @override
  String get fontImportSuccess => 'Police importée avec succès';

  @override
  String get fontImportFailed => 'Échec de l\'importation de la police';

  @override
  String get resumeLyricsSync => 'Reprendre la synchronisation';

  @override
  String get followSystemLanguage => 'Suivre le système';

  @override
  String get autoSwitchLyricsProvider =>
      'Changement automatique de fournisseur';

  @override
  String get autoSwitchLyricsProviderEnabledDesc =>
      'Google AI Studio est essayé en premier. Si le modèle principal et le modèle de secours échouent tous deux avec des erreurs 429 ou 5xx, l\'application bascule automatiquement vers OpenRouter et continue d\'essayer.';

  @override
  String get autoSwitchLyricsProviderDisabledDesc =>
      'Vous avez besoin des clés API Google AI Studio et OpenRouter pour activer le changement automatique.';

  @override
  String get lyricsAiProviderTitle => 'Fournisseur IA de paroles';

  @override
  String get lyricsAiProviderDescription =>
      'Cela n\'affecte que la génération de paroles et de chronologie. La traduction utilise toujours Google AI Studio.';

  @override
  String get googleAiStudioApiKeySaved =>
      'Clé API Google AI Studio sauvegardée';

  @override
  String get googleAiStudioApiKeyMissing =>
      'Aucune clé API Google AI Studio sauvegardée. La génération vous le rappellera.';

  @override
  String get openRouterApiKeySaved => 'Clé API OpenRouter sauvegardée';

  @override
  String get openRouterApiKeyMissing =>
      'Aucune clé API OpenRouter sauvegardée. La génération vous le rappellera.';

  @override
  String get apiKeySavedStatus => 'Sauvegardée';

  @override
  String get apiKeyMissingStatus => 'Non renseignée';

  @override
  String get platformApiKeysSectionTitle => 'Clés API de plateforme';

  @override
  String get fill => 'Remplir';

  @override
  String get modify => 'Modifier';

  @override
  String get geminiModelsSectionTitle => 'Sélectionner un modèle';

  @override
  String get geminiModelsSectionDescription =>
      'Ces modèles sont utilisés pour la génération de paroles, la chronologie et la traduction.';

  @override
  String get primaryModelLabel => 'Modèle principal';

  @override
  String get backupModelLabel => 'Modèle de secours';

  @override
  String get translationModelLabel => 'Modèle de traduction';

  @override
  String get fetching => 'Récupération...';

  @override
  String get fetchModelList => 'Récupérer la liste des modèles';

  @override
  String get restoreDefault => 'Restaurer les valeurs par défaut';

  @override
  String get acoustidSectionTitle => 'Empreinte audio';

  @override
  String get acoustidApiKeyTitle => 'Clé API AcoustID';

  @override
  String get acoustidApiKeyHelp =>
      'AcoustID est utilisé pour l\'empreinte audio. Utilisez votre propre clé API.';

  @override
  String get acoustidApiKeySaved => 'Clé API AcoustID sauvegardée';

  @override
  String get acoustidApiKeyDefault =>
      'La clé intégrée est actuellement utilisée. Remplacez-la par votre propre clé.';

  @override
  String get applyForApiKey =>
      'Obtenir une clé API : https://acoustid.org/new-application';

  @override
  String get queueTabBarFavoriteAdded => 'Ajouté aux favoris';

  @override
  String get queueTabBarFavoriteRemoved => 'Retiré des favoris';

  @override
  String get tagCompletion => 'Complétion des étiquettes';

  @override
  String get tagCompletionDescription =>
      'Faire correspondre les étiquettes avec les résultats AcoustID et MusicBrainz';

  @override
  String get goToSettings => 'Aller aux paramètres';

  @override
  String get searchReleaseTitles => 'Rechercher des titres de sortie';

  @override
  String get closeSearch => 'Fermer la recherche';

  @override
  String get refreshResults => 'Actualiser les résultats';

  @override
  String get filterMusicBrainzReleaseTitle =>
      'Filtrer les titres de sortie MusicBrainz';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get localTitle => 'Titre local';

  @override
  String get queryConditions => 'Conditions de requête';

  @override
  String get musicBrainzLoading => 'Chargement de MusicBrainz';

  @override
  String get musicBrainzLoadingWithResults =>
      'Les résultats existants resteront dans le panneau';

  @override
  String get musicBrainzLoadingHint => 'Veuillez patienter';

  @override
  String get musicBrainzQueryFailed => 'Échec de la requête MusicBrainz';

  @override
  String get musicBrainzNetworkErrorHint =>
      'La requête a échoué, généralement en raison d\'un réseau instable ou d\'un délai d\'attente.';

  @override
  String get musicBrainzFilteredEmptyHint =>
      'Aucun titre de sortie contenant ce mot-clé sous les filtres actuels.';

  @override
  String get musicBrainzEmptyHint =>
      'MusicBrainz n\'a retourné aucun résultat. Essayez d\'assouplir les filtres.';

  @override
  String get musicBrainzEmptyMoreCompleteHint =>
      'Réessayez plus tard ou vérifiez les informations du titre/artiste.';

  @override
  String get retry => 'Réessayer';

  @override
  String get noMatchingRelease => 'Aucune sortie correspondante trouvée';

  @override
  String get noMatchingResults => 'Aucun résultat correspondant';

  @override
  String get networkConnectionFailed => 'Échec de la connexion réseau';

  @override
  String get searchAgain => 'Rechercher à nouveau';

  @override
  String get acoustidRecognitionRecords =>
      'Enregistrements de reconnaissance AcoustID';

  @override
  String get musicBrainzRecordings => 'Enregistrements MusicBrainz';

  @override
  String get noExpandableReleaseGroups => 'Aucun groupe de sorties extensible';

  @override
  String get noExpandableReleases => 'Aucune sortie extensible';

  @override
  String get noMatchingResultHint =>
      'Réessayez plus tard ou vérifiez les informations du titre/artiste.';

  @override
  String releaseCountLabel(int count) {
    return '$count versions de sortie';
  }

  @override
  String recordingCountLabel(int count) {
    return '$count enregistrements';
  }

  @override
  String trackCountShort(int count) {
    return '$count pistes';
  }

  @override
  String scoreLabel(int score) {
    return 'Score $score';
  }

  @override
  String matchScoreLabel(int score) {
    return 'Correspondance $score%';
  }

  @override
  String get editQueryCondition => 'Modifier la condition de requête';

  @override
  String get enterNewQueryText => 'Entrez un nouveau texte de requête';

  @override
  String get durationLabel => 'Durée';

  @override
  String get customShortcuts => 'Raccourcis personnalisés';

  @override
  String get pressShortcutCombo => 'Appuyez sur la combinaison de touches';

  @override
  String get clickToRecord => 'Cliquez pour définir';

  @override
  String get searchingLyrics => 'Recherche de paroles';

  @override
  String get noLyrics => 'Pas encore de paroles';

  @override
  String get providerLabel => 'Fournisseur';

  @override
  String get modelLabel => 'Modèle';

  @override
  String get unspecified => 'Non spécifié';

  @override
  String targetTimeLabel(String duration) {
    return 'Temps cible $duration';
  }

  @override
  String get songDeletedSkipped => 'Chanson supprimée, ignorée';

  @override
  String get songDeleted => 'Chanson supprimée';

  @override
  String get songCorruptedSkipped => 'Chanson corrompue, ignorée';

  @override
  String get songCorrupted => 'Chanson corrompue';

  @override
  String get lyricsTaskUploading => 'Téléversement';

  @override
  String get lyricsTaskWaiting => 'En attente';

  @override
  String get lyricsTaskRequesting => 'Requête en cours';

  @override
  String get lyricsTaskGenerating => 'Génération en cours';

  @override
  String get lyricsTaskRetrying => 'Nouvelle tentative';

  @override
  String get lyricsTaskProcessing => 'Traitement en cours';

  @override
  String get unknownModel => 'Modèle inconnu';

  @override
  String selectedFolders(int count) {
    return '$count dossiers sélectionnés';
  }

  @override
  String foldersDeleted(int count) {
    return '$count dossiers supprimés';
  }

  @override
  String get persistentAccessDenied =>
      'Impossible de sauvegarder l\'accès à ce dossier. Veuillez le sélectionner à nouveau.';

  @override
  String get folderAddFailed => 'Échec de l\'ajout du dossier';

  @override
  String get sleepTimer => 'Minuteur de sommeil';

  @override
  String sleepTimerRemaining(Object duration) {
    return 'Minuteur de sommeil $duration';
  }

  @override
  String get unknownArtistOrAlbum => 'Inconnu';

  @override
  String get pressAgainToExit =>
      'Appuyez à nouveau pour quitter l\'application';

  @override
  String get tagCompletionSuccessWithCover =>
      'Étiquettes complétées et sauvegardées, pochette téléchargée';

  @override
  String get tagCompletionSuccess => 'Étiquettes complétées et sauvegardées';

  @override
  String get selectOnlineLyrics => 'Sélectionner des paroles en ligne';

  @override
  String get increaseLyricsFont => 'Augmenter la police des paroles';

  @override
  String get decreaseLyricsFont => 'Diminuer la police des paroles';

  @override
  String get restoreDefaultSize => 'Restaurer la taille par défaut';

  @override
  String get adjustLyricsFont => 'Ajuster la taille du texte';

  @override
  String get searchingOnlineLyrics => 'Recherche de paroles en ligne';

  @override
  String get onlineLyricsResults => 'Résultats de paroles en ligne';

  @override
  String get untitledLyrics => 'Paroles sans titre';

  @override
  String get hasTimeline => 'Avec chronologie';

  @override
  String get viewLyricsDetails => 'Voir les détails des paroles';

  @override
  String get lyricsDetails => 'Détails des paroles';

  @override
  String get lyricsContent => 'Contenu des paroles';

  @override
  String get noLyricsContent => 'Aucun contenu de paroles';

  @override
  String get queryContentLabel => 'Contenu';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get remoteCollectionDropFailed =>
      'Impossible de charger les pistes du serveur distant. Vérifiez le réseau ou l\'état du serveur.';

  @override
  String dropAddedSongs(int addedCount) {
    return '$addedCount chansons ajoutées';
  }

  @override
  String dropAddedSongsWithExisting(int addedCount, int existingCount) {
    return '$addedCount chansons ajoutées, $existingCount existaient déjà';
  }

  @override
  String get copyCover => 'Copier la pochette dans le presse-papier';

  @override
  String get copyCoverSuccess => 'Pochette copiée dans le presse-papier';

  @override
  String get searchLyricsPlaceholder =>
      'Entrez le titre, l\'artiste ou les paroles pour rechercher';

  @override
  String get share => 'Partager';

  @override
  String get windowsSettingsTitle => 'Paramètres Windows';

  @override
  String get fileAssociationTitle => 'Association de fichiers';

  @override
  String get fileAssociationDescription =>
      'Associer les formats musicaux courants (mp3, flac, wav...) à cette application.';

  @override
  String get associateButton => 'Associer';

  @override
  String get disassociateButton => 'Dissocier';

  @override
  String get associationSuccess =>
      'Association réussie ! Si le double-clic ne fonctionne pas, sélectionnez Vynody dans les applications par défaut.';

  @override
  String get disassociationSuccess =>
      'Association de fichiers supprimée avec succès.';

  @override
  String associationFailed(Object error) {
    return 'Échec de l\'association : $error';
  }

  @override
  String get onboardingTitle => 'Bienvenue sur Vynody';

  @override
  String get onboardingSubtitle =>
      'Quelques étapes simples pour commencer votre voyage musical.';

  @override
  String onboardingProTrialBadge(int days) {
    return 'Essai gratuit complet de $days jours activé';
  }

  @override
  String get onboardingProPurchasedBadge => 'Vynody Pro activé';

  @override
  String get onboardingProExpiredBadge =>
      'Essai Pro terminé · Lecture de base toujours gratuite';

  @override
  String get onboardingStepFileAssociation => 'Associer les types de fichiers';

  @override
  String get onboardingFileAssociationDesc =>
      'Associez les formats musicaux à Vynody pour une lecture en double-clic.';

  @override
  String get onboardingFileAssociationTip =>
      'Après l\'association, le système peut afficher un menu. Choisissez \'Vynody\' et \'Toujours utiliser\'.';

  @override
  String get onboardingStepRootDirectory => 'Ajouter un dossier de musique';

  @override
  String get onboardingRootDirectoryDesc =>
      'Sélectionnez le dossier contenant votre musique. Vynody construira votre bibliothèque automatiquement.';

  @override
  String get onboardingAndroidPermissionTip =>
      'Remarque : Sur Android, l\'importation et l\'analyse de la musique locale nécessitent d\'accorder l\'autorisation d\'accès à la bibliothèque multimédia. Appuyer sur [Sélectionner le dossier] demandera l\'autorisation, veuillez l\'autoriser.';

  @override
  String get onboardingSelectDirectory => 'Sélectionner un dossier';

  @override
  String get onboardingStepProgressBarStyle => 'Style de barre de progression';

  @override
  String get onboardingProgressBarStyleDesc =>
      'Choisissez votre style de barre de progression préféré pour la lecture sur bureau.';

  @override
  String get onboardingProgressBarStyleFullWaveformDesc =>
      'Idéal pour écran large. Aperçu complet de la piste avec recherche au survol.';

  @override
  String get onboardingProgressBarStyleScrollingWaveformDesc =>
      'Immersion dynamique. La forme d\'onde défile en douceur avec la lecture audio.';

  @override
  String get onboardingProgressBarStyleStandardDesc =>
      'Curseur minimaliste classique.';

  @override
  String get onboardingRecommendedTag => 'Recommandé';

  @override
  String get onboardingSuccessTitle => 'Tout est prêt !';

  @override
  String get onboardingSuccessDesc =>
      'Bibliothèque ajoutée avec succès. Profitez de votre musique !';

  @override
  String get onboardingStartButton => 'Entrer dans Vynody';

  @override
  String get onboardingSkip => 'Configurer plus tard';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingBack => 'Retour';

  @override
  String get resetOnboarding => 'Réinitialiser le guide de bienvenue';

  @override
  String get resetOnboardingDesc =>
      'Efface l’état du guide de bienvenue et revient immédiatement à l’accueil pour le réafficher.';

  @override
  String get songProperties => 'Propriétés de la chanson';

  @override
  String get failedToLoadDetails => 'Impossible de charger les détails';

  @override
  String get remoteAudioNotCachedHint =>
      'Ce morceau est dans le cloud et n\'est pas mis en cache localement. Écoutez-le ou téléchargez-le pour afficher les propriétés audio complètes.';

  @override
  String get noPropertiesAvailable => 'Aucune propriété disponible';

  @override
  String get detailFilePath => 'Chemin du fichier';

  @override
  String get detailFormat => 'Format';

  @override
  String get detailCodec => 'Codec';

  @override
  String get detailDuration => 'Durée';

  @override
  String get detailFileSize => 'Taille du fichier';

  @override
  String get detailBitrate => 'Débit binaire';

  @override
  String get detailSampleRate => 'Fréquence d\'échantillonnage';

  @override
  String get detailChannels => 'Canaux';

  @override
  String get detailBitDepth => 'Profondeur de bits';

  @override
  String get detailMono => 'Mono';

  @override
  String get detailStereo => 'Stéréo';

  @override
  String detailChannelsCount(int count) {
    return '$count canaux';
  }

  @override
  String get localNetworkPermissionDeniedTitle =>
      'Accès au réseau local restreint';

  @override
  String get localNetworkPermissionDeniedMessage =>
      'Aucune adresse IP locale disponible ou l\'accès au réseau local a été refusé.\n\nVeuillez vérifier les points suivants :\n1. Assurez-vous que votre appareil est connecté à un réseau Wi-Fi ou local.\n2. Assurez-vous que l\'application est autorisée à accéder au réseau local dans les paramètres système :\n   - iOS/macOS : Allez dans Réglages > Confidentialité et sécurité > Réseau local, et activez Vynody.\n   - Windows : Assurez-vous d\'être connecté et vérifiez que le pare-feu Windows autorise l\'accès à Vynody.';

  @override
  String get localNetworkPermissionWindowsMessage =>
      'Aucune adresse IP locale détectée.\n\nVérifiez :\n1. Connexion au réseau local.\n2. Vérifiez le pare-feu Windows pour autoriser Vynody.';

  @override
  String get openSettingsButton => 'Ouvrir les paramètres';

  @override
  String get closeButton => 'Fermer';

  @override
  String get copyTranslationResults => 'Copier les résultats de traduction';

  @override
  String get copyTranslation => 'Copier la traduction';

  @override
  String get copyTranslationWithTimestamps =>
      'Copier la traduction avec horodatage';

  @override
  String get writeLyricsToFile => 'Écrire les paroles dans le fichier';

  @override
  String get selectLyricSource => 'Choisir la source des paroles';

  @override
  String get regenerateLyrics => 'Régénérer les paroles';

  @override
  String get regenerateLyricsConfirmation =>
      'Les paroles actuelles seront effacées et régénérées. Continuer ?';

  @override
  String get regenerateTimeline => 'Régénérer la chronologie';

  @override
  String get regenerateTimelineConfirmation =>
      'La chronologie actuelle sera effacée et régénérée. Continuer ?';

  @override
  String get convertToKaraokeConfirmation =>
      'Convertir les paroles actuelles en paroles mot à mot et régénérer la chronologie. Continuer ?';

  @override
  String get retranslateLyrics => 'Retraduire les paroles';

  @override
  String get retranslateLyricsConfirmation =>
      'La langue actuelle sera retraduite. La traduction existante est conservée jusqu\'à l\'arrivée des nouvelles lignes. Continuer ?';

  @override
  String get translationCopiedToClipboard =>
      'Résultats de traduction copiés dans le presse-papier';

  @override
  String get writingLyrics => 'Écriture des paroles...';

  @override
  String get lyricsWrittenToFile =>
      'Paroles écrites dans le fichier avec succès';

  @override
  String get writeLyricsFailed => 'Échec de l\'écriture des paroles';

  @override
  String get externalLrcFile => 'Fichier LRC externe';

  @override
  String get embeddedLyrics => 'Paroles intégrées';

  @override
  String get manuallyAdjustedLyrics => 'Paroles ajustées manuellement';

  @override
  String get lrclibOnlineLyrics => 'Paroles en ligne LrcLib';

  @override
  String get aiGeneratedLyrics => 'Paroles générées par IA';

  @override
  String get matchScore => 'Correspondance';

  @override
  String get untitledRelease => 'Sortie sans titre';

  @override
  String get localSongFileNotFoundForGeneration =>
      'Le fichier local n\'existe pas. Impossible de générer les paroles.';

  @override
  String get localSongFileNotFoundForTimeline =>
      'Le fichier local n\'existe pas. Impossible de générer la chronologie.';

  @override
  String get noLyricsForTimelineGeneration =>
      'Aucune parole disponible pour générer la chronologie.';

  @override
  String get karaokeRequiresSyncedLyrics =>
      'Seules les paroles synchronisées avec horodatage peuvent être converties en paroles mot à mot. Les paroles en texte brut ne sont pas prises en charge.';

  @override
  String get noLyricsAvailableForTranslation =>
      'Aucune parole disponible pour la traduction.';

  @override
  String get noCurrentSongAvailable => 'Aucune chanson en cours.';

  @override
  String get invalidTargetLanguage => 'Langue cible invalide.';

  @override
  String get songAlreadyQueuedForTranslation =>
      'La chanson est déjà en file d\'attente pour la traduction.';

  @override
  String get songAlreadyQueuedForGeneration =>
      'La chanson est déjà en file d\'attente pour la génération.';

  @override
  String get songNoLongerExistsForTranslation =>
      'La chanson n\'existe plus. Impossible de traduire.';

  @override
  String get generationFailed => 'Échec de la génération.';

  @override
  String get generatingLyrics => 'Génération des paroles';

  @override
  String get generatingTimeline => 'Génération de la chronologie';

  @override
  String get convertingToKaraoke => 'Conversion en paroles mot à mot';

  @override
  String get regeneratingLyrics => 'Régénération des paroles';

  @override
  String get translatingLyrics => 'Traduction des paroles';

  @override
  String get transcodingSongFile => 'Transcodage du fichier audio';

  @override
  String get uploadingSongFile => 'Téléversement du fichier audio';

  @override
  String get fileUploadedWaitingForReadiness =>
      'Fichier téléversé, en attente de disponibilité';

  @override
  String get waitingForFileReadiness =>
      'En attente de disponibilité du fichier';

  @override
  String get requestingModelResponse => 'Demande de réponse du modèle';

  @override
  String retryingTaskKindGeneration(Object taskKind) {
    return 'Nouvelle tentative de génération $taskKind';
  }

  @override
  String get retrying => 'Nouvelle tentative';

  @override
  String get processing => 'Traitement';

  @override
  String get timeline => 'chronologie';

  @override
  String get lyrics => 'paroles';

  @override
  String lyricGenerationError(Object error) {
    return 'Erreur lors de la génération des paroles : $error';
  }

  @override
  String timelineGenerationError(Object error) {
    return 'Erreur lors de la génération de la chronologie : $error';
  }

  @override
  String get unknownGenerationError =>
      'Erreur inconnue lors de la génération des paroles.';

  @override
  String get unknownTimelineGenerationError =>
      'Erreur inconnue lors de la génération de la chronologie.';

  @override
  String get unknownTranslationError =>
      'Erreur inconnue lors de la traduction des paroles.';

  @override
  String get unknownError => 'Erreur inconnue';

  @override
  String get modelRefusedToGenerateLyrics =>
      'Le modèle a refusé de générer les paroles.';

  @override
  String get modelRefusedToGenerateTimeline =>
      'Le modèle a refusé de générer la chronologie.';

  @override
  String get doubaoPreUploadTranscodingFailed =>
      'Échec du transcodage audio avant le téléversement Doubao.';

  @override
  String get doubaoTempTranscodeNotInTempDir =>
      'Le fichier temporaire Doubao n\'est pas dans le dossier temp.';

  @override
  String get doubaoEmptyStreamingResponse =>
      'Doubao a retourné une réponse de flux vide.';

  @override
  String get doubaoEmptyResponse => 'Doubao a retourné une réponse vide.';

  @override
  String get geminiEmptyStreamingResponse =>
      'Gemini a retourné une réponse de flux vide.';

  @override
  String get geminiEmptyResponse => 'Gemini a retourné une réponse vide.';

  @override
  String get openRouterEmptyStreamingResponse =>
      'OpenRouter a retourné une réponse de flux vide.';

  @override
  String get openRouterEmptyResponse =>
      'OpenRouter a retourné une réponse vide.';

  @override
  String get deepseekEmptyStreamingResponse =>
      'DeepSeek a retourné une réponse de flux vide.';

  @override
  String get deepseekEmptyResponse => 'DeepSeek a retourné une réponse vide.';

  @override
  String get customProviderEmptyStreamingResponse =>
      'Le fournisseur personnalisé a retourné une réponse de flux vide.';

  @override
  String get customProviderEmptyResponse =>
      'Le fournisseur personnalisé a retourné une réponse vide.';

  @override
  String get fileUploadFailed => 'Échec du téléversement. Veuillez réessayer.';

  @override
  String get uploadedFileNotReady =>
      'Le fichier téléversé n\'est pas prêt. Réessayez plus tard.';

  @override
  String get audioTranscodingFailed => 'Échec du transcodage audio.';

  @override
  String get tempTranscodeNotInTempDir =>
      'Le fichier temporaire n\'est pas dans le dossier temp.';

  @override
  String get networkRequestFailedCheckProxy =>
      'Échec de la requête réseau. Vérifiez votre connexion et proxy.';

  @override
  String get quotaExhaustedToday =>
      'Le quota d\'aujourd\'hui est épuisé. Réessayez demain.';

  @override
  String get googleAiHeavyLoad =>
      'Google AI est surchargé et temporairement indisponible.';

  @override
  String lyricsGenerationFailedWithError(Object error) {
    return 'Échec de la génération des paroles : $error';
  }

  @override
  String missingApiKeyForAction(Object action, Object providerName) {
    return 'Clé API pour $providerName introuvable. Impossible de $action.';
  }

  @override
  String locationNotSupportedForModel(String modelName) {
    return 'L\'emplacement n\'est pas pris en charge pour $modelName';
  }

  @override
  String get apiKeyInvalidCheckKey =>
      'Clé API non valide. Veuillez vérifier la validité de la clé.';

  @override
  String get aiBadRequestError =>
      'Paramètres de requête invalides ou fonctionnalité non prise en charge par le modèle (400).';

  @override
  String get aiAccessForbiddenError =>
      'Accès refusé ou modèle non disponible dans votre région (403).';

  @override
  String get aiNotFoundError =>
      'Modèle ou point de terminaison introuvable. Veuillez vérifier le modèle et l\'URL de base (404).';

  @override
  String get aiRateLimitError =>
      'Limite de requêtes atteinte ou quota épuisé. Réessayez plus tard ou changez de fournisseur (429).';

  @override
  String aiServerError(int statusCode) {
    return 'Le service est temporairement indisponible ou surchargé. Veuillez réessayer plus tard ($statusCode).';
  }

  @override
  String get googleServerFlaky =>
      'Google a des difficultés. Réessayez, cela pourrait fonctionner.';

  @override
  String get translateLyricsAction => 'traduire les paroles';

  @override
  String get generateLyricsAction => 'générer les paroles';

  @override
  String get generateTimelineAction => 'générer la chronologie';

  @override
  String get convertToKaraokeAction => 'convertir en paroles mot à mot';

  @override
  String get deepseekOnlyTranslation =>
      'DeepSeek est uniquement disponible pour la traduction de paroles.';

  @override
  String get customProviderOnlyTranslation =>
      'Le fournisseur personnalisé est uniquement disponible pour la traduction.';

  @override
  String get customProviderNoBaseUrl =>
      'L\'URL de base du fournisseur personnalisé n\'est pas configurée.';

  @override
  String get pleaseEnterApiKey => 'Veuillez entrer une clé API.';

  @override
  String get connectionSuccessVerificationPassed =>
      'Connexion réussie, vérification passée.';

  @override
  String connectionSuccessDetectedModels(Object count) {
    return 'Connexion réussie, $count modèles détectés.';
  }

  @override
  String testFailedWithStatus(Object message, Object statusCode) {
    return 'Échec du test ($statusCode) : $message';
  }

  @override
  String get testFailedCheckNetworkOrApiKey =>
      'Échec du test. Vérifiez le réseau ou la clé API.';

  @override
  String testFailedStatusCheckApiKey(Object statusCode) {
    return 'Échec du test ($statusCode). Vérifiez la validité de la clé API.';
  }

  @override
  String get enterGoogleAiStudioApiKeyFirst =>
      'Veuillez d\'abord entrer une clé API Google AI Studio.';

  @override
  String get enterDoubaoApiKeyFirst =>
      'Veuillez d\'abord entrer une clé API Doubao.';

  @override
  String get enterDeepseekApiKeyFirst =>
      'Veuillez d\'abord entrer une clé API DeepSeek.';

  @override
  String get enterCustomApiKeyAndBaseUrl =>
      'Veuillez d\'abord entrer la clé API personnalisée et l\'URL de base.';

  @override
  String fetchedCountModels(Object count) {
    return '$count modèles récupérés.';
  }

  @override
  String requestFailedWithStatus(Object message, Object statusCode) {
    return 'Requête échouée ($statusCode) : $message';
  }

  @override
  String get requestFailedCheckNetwork =>
      'Requête échouée. Vérifiez le réseau.';

  @override
  String requestFailedStatus(Object statusCode) {
    return 'Requête échouée ($statusCode).';
  }

  @override
  String get doubao => 'Doubao';

  @override
  String get noModelSelected => 'Aucun modèle sélectionné';

  @override
  String get acoustidRequestFailed => 'Requête AcoustID échouée';

  @override
  String acoustidRequestReturnedStatus(Object statusCode) {
    return 'La requête AcoustID a retourné $statusCode. Demandez votre propre clé API.';
  }

  @override
  String get writeTagDatabaseFailed =>
      'Échec d\'écriture de la base de données d\'étiquettes';

  @override
  String get playPause => 'Lecture / Pause';

  @override
  String get nextTrack => 'Suivant';

  @override
  String get previousTrack => 'Précédent';

  @override
  String get volumeUp => 'Augmenter le volume';

  @override
  String get volumeDown => 'Baisser le volume';

  @override
  String get toggleMute => 'Activer/Désactiver le son';

  @override
  String get seekForward5s => 'Avancer de 5 s';

  @override
  String get seekBackward5s => 'Reculer de 5 s';

  @override
  String get toggleFullScreen => 'Plein écran';

  @override
  String get playPauseDescription => 'Contrôler l\'état de lecture actuel.';

  @override
  String get nextDescription => 'Passer à la chanson suivante.';

  @override
  String get previousDescription => 'Revenir à la chanson précédente.';

  @override
  String get volumeUpDescription => 'Augmenter le volume de 5% à chaque fois.';

  @override
  String get volumeDownDescription => 'Baisser le volume de 5% à chaque fois.';

  @override
  String get toggleMuteDescription => 'Activer ou désactiver le son.';

  @override
  String get seekForward5sDescription => 'Avancer de 5 secondes.';

  @override
  String get seekBackward5sDescription => 'Reculer de 5 secondes.';

  @override
  String get toggleFullScreenDescription =>
      'Basculer entre le mode fenêtré et le plein écran.';

  @override
  String get unknownKey => 'Touche inconnue';

  @override
  String get removeFromQueue => 'Retirer de la file';

  @override
  String get removeFromPlaylist => 'Retirer de la liste de lecture';

  @override
  String get alreadyLatestVersion =>
      'Vous avez déjà la version la plus récente.';

  @override
  String get updateAvailable => 'Mise à jour disponible';

  @override
  String newVersionAvailable(Object version) {
    return 'Nouvelle version v$version disponible. Téléchargez depuis GitHub Releases.';
  }

  @override
  String get openRelease => 'Voir la version';

  @override
  String get checkUpdateFailedNetwork =>
      'Échec de la vérification des mises à jour. Problème réseau ou limite GitHub.';

  @override
  String get tags => 'Étiquettes';

  @override
  String get about => 'À propos';

  @override
  String get rebuildIndex => 'Reconstruire l\'index';

  @override
  String get rebuildIndexDescription =>
      'Effacer tous les enregistrements (sauf sources externes) et réanalyser tous les répertoires racine.';

  @override
  String get rebuildIndexConfirmation =>
      'Confirmez-vous l\'effacement de tous les enregistrements et la réanalyse ? Cela peut prendre du temps.';

  @override
  String get rebuildIndexStarted => 'Reconstruction de l\'index démarrée';

  @override
  String get rebuild => 'Reconstruire';

  @override
  String get advanced => 'Avancé';

  @override
  String get advancedOptionsDescription =>
      'Options de débogage et de réglage du comportement.';

  @override
  String get showDeveloperOptionsDescription =>
      'Afficher plus d\'options avancées pour le débogage.';

  @override
  String get onboardingReset =>
      'Guide de bienvenue réinitialisé. Effet au prochain démarrage.';

  @override
  String get tagsSectionDescription =>
      'Configurer les métadonnées audio et la complétion automatique.';

  @override
  String get autoSaveToSourceFile =>
      'Sauvegarde automatique dans le fichier source';

  @override
  String get autoSaveToSourceFileDescription =>
      'Écrire automatiquement les étiquettes dans le fichier audio physique.';

  @override
  String get aboutSectionDescription =>
      'Informations de version, liens du projet et ressources.';

  @override
  String get checkForUpdates => 'Vérifier les mises à jour';

  @override
  String get storeUpdateNotice =>
      'Les mises à jour de cette application sont gérées par le Microsoft Store. Vous pouvez vérifier la dernière version dans le Microsoft Store.';

  @override
  String get openMicrosoftStore => 'Ouvrir le Microsoft Store';

  @override
  String get appStoreUpdateNotice =>
      'Les mises à jour de cette application sont gérées par l\'App Store. Vous pouvez consulter ou télécharger la dernière version sur l\'App Store.';

  @override
  String get openAppStore => 'Ouvrir l\'App Store';

  @override
  String get lyricsGenerationModel => 'Modèle de génération de paroles';

  @override
  String get lyricsGenerationModelDescription =>
      'Pour la génération de paroles par IA et la correction de chronologie.';

  @override
  String get lyricsKaraokeModel => 'Modèle de paroles karaoké';

  @override
  String get lyricsKaraokeModelDescription =>
      'Modèle d\'alignement audio haute précision pour convertir les paroles en chronologie karaoké mot à mot.';

  @override
  String get lyricsTranslationModel => 'Modèle de traduction de paroles';

  @override
  String get lyricsTranslationModelDescription =>
      'Pour traduire les paroles dans la langue cible.';

  @override
  String get onlyForLyricTranslation => 'Traduction uniquement';

  @override
  String get fillApiKeyFirstEnablesModels =>
      'Remplissez au moins une clé API pour activer la sélection de modèles.';

  @override
  String get customApiProvider => 'Fournisseur d\'API personnalisé';

  @override
  String get customLyricsProcessingApi =>
      'API personnalisée de traitement des paroles';

  @override
  String get clearedGoogleAiStudioApiKey => 'Clé API Google AI Studio effacée';

  @override
  String get clearedOpenRouterApiKey => 'Clé API OpenRouter effacée';

  @override
  String get clearedDoubaoApiKey => 'Clé API Doubao effacée';

  @override
  String get clearedDeepseekApiKey => 'Clé API DeepSeek effacée';

  @override
  String get clearedCustomProviderConfig =>
      'Configuration personnalisée effacée';

  @override
  String get savedDoubaoApiKey => 'Clé API Doubao sauvegardée';

  @override
  String get savedDeepseekApiKey => 'Clé API DeepSeek sauvegardée';

  @override
  String get savedCustomProviderConfig =>
      'Configuration personnalisée sauvegardée';

  @override
  String get addCustomProvider => 'Ajouter un fournisseur';

  @override
  String get deleteCustomProviderTitle =>
      'Supprimer le fournisseur personnalisé';

  @override
  String deleteCustomProviderConfirm(String name) {
    return 'Voulez-vous vraiment supprimer le fournisseur personnalisé \"$name\" ?';
  }

  @override
  String get deletedCustomProviderConfig => 'Fournisseur personnalisé supprimé';

  @override
  String get customProviderNameOptionalHint =>
      'Facultatif ; utilise le nom de domaine par défaut';

  @override
  String get noCustomProvidersYet =>
      'Aucun fournisseur personnalisé pour le moment. Appuyez sur Ajouter en haut à droite.';

  @override
  String get enterBaseUrlAndApiKey =>
      'Veuillez saisir l\'URL de base et la clé API.';

  @override
  String get advancedSettings => 'Paramètres avancés';

  @override
  String get apiProtocol => 'Protocole API';

  @override
  String get protocolAutoDetect => 'Détection automatique';

  @override
  String get protocolOpenAiCompatible => 'Compatible OpenAI';

  @override
  String get protocolGeminiNative => 'Gemini natif';

  @override
  String get openAiAudioFormat => 'Format de téléversement audio OpenAI';

  @override
  String get openAiAudioFormatFile =>
      'Champ file (Recommandé, meilleure compatibilité)';

  @override
  String get openAiAudioFormatInputAudio => 'Champ input_audio (Standard)';

  @override
  String get geminiAudioUploadMode => 'Mode de téléversement audio Gemini';

  @override
  String get geminiAudioUploadInline => 'Base64 intégré (Compatible proxy)';

  @override
  String get geminiAudioUploadFilesApi =>
      'Files API (Recommandé officiellement)';

  @override
  String get noMatchingFoldersOrSongs =>
      'Aucun dossier ou chanson correspondant trouvé';

  @override
  String get searching => 'Recherche...';

  @override
  String get listView => 'Vue en liste';

  @override
  String get gridView => 'Vue en grille';

  @override
  String get zoomTierMinimal => 'Minimal';

  @override
  String get zoomTierCompact => 'Compact';

  @override
  String get zoomTierStandard => 'Standard';

  @override
  String get zoomTierLargeList => 'Grand';

  @override
  String get zoomTierSmallGrid => 'Petit';

  @override
  String get zoomTierMediumGrid => 'Moyen';

  @override
  String get zoomTierLargeGrid => 'Grand';

  @override
  String zoomTierShortcutHint(String modifier) {
    return '$modifier + molette ou pincement pour ajuster les niveaux';
  }

  @override
  String get hybridView => 'Vue hybride';

  @override
  String get masterDetailView => 'Vue maître-détail';

  @override
  String get hybridViewSettings => 'Paramètres de la vue hybride';

  @override
  String get hybridViewFolderItemLabel => 'Éléments de dossier';

  @override
  String get hybridViewSongItemLabel => 'Éléments de chanson';

  @override
  String songsCountFormat(Object count) {
    return '$count chansons';
  }

  @override
  String get searchInFolderAndSubfolders =>
      'Rechercher dans le dossier et les sous-dossiers...';

  @override
  String get shuffle => 'Aléatoire';

  @override
  String get search => 'Rechercher';

  @override
  String get selectFolders => 'Sélectionner des dossiers';

  @override
  String get removeDirectory => 'Supprimer le répertoire';

  @override
  String removeRootDirectoryConfirmation(Object name) {
    return 'Supprimer le répertoire racine \"$name\" ? Les fichiers physiques ne seront pas effacés.';
  }

  @override
  String get deselectAll => 'Tout désélectionner';

  @override
  String get favorites => 'Favoris';

  @override
  String get aggregationPeak => 'Crête';

  @override
  String get aggregationMean => 'Moyenne';

  @override
  String get aggregationRms => 'RMS';

  @override
  String get filesToTranscode => 'Fichiers à transcoder';

  @override
  String get chooseAndroidOutputDirectoryFirst =>
      'Choisissez d\'abord un répertoire de sortie Android.';

  @override
  String currentSongProgressPercent(Object percent) {
    return 'Chanson actuelle $percent%';
  }

  @override
  String overallProgressPercent(Object percent) {
    return 'Global $percent%';
  }

  @override
  String get pleaseChooseOutputDirectory =>
      'Veuillez d\'abord choisir un répertoire de sortie.';

  @override
  String selectedArtistsCount(Object count) {
    return '$count artistes sélectionnés';
  }

  @override
  String selectedAlbumsCount(Object count) {
    return '$count albums sélectionnés';
  }

  @override
  String get simplifiedChinese => 'Chinois simplifié';

  @override
  String get traditionalChinese => 'Chinois traditionnel';

  @override
  String get chineseLanguage => 'Chinois';

  @override
  String get englishLanguage => 'Anglais';

  @override
  String get japaneseLanguage => 'Japonais';

  @override
  String get koreanLanguage => 'Coréen';

  @override
  String get frenchLanguage => 'Français';

  @override
  String get germanLanguage => 'Allemand';

  @override
  String get spanishLanguage => 'Espagnol';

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
  String get nativeLanguageEs => 'Espagnol';

  @override
  String get portugueseLanguage => 'Portugais';

  @override
  String get russianLanguage => 'Russe';

  @override
  String get systemLanguage => 'Langue du système';

  @override
  String get targetLanguage => 'Langue cible';

  @override
  String get whatAreAiLyrics => 'Que sont les paroles IA ?';

  @override
  String get whatIsAiLyricTranslation =>
      'Qu\'est-ce que la traduction de paroles IA ?';

  @override
  String get aiLyricsIntroGeneration =>
      'L\'IA peut générer des paroles à partir de la chanson et les aligner temporellement.';

  @override
  String get aiLyricsIntroTranslation =>
      'L\'IA peut traduire les paroles dans votre langue préférée.';

  @override
  String get whyNeedApiKey => 'Pourquoi ai-je besoin d\'une clé API ?';

  @override
  String get apiKeyExplanation =>
      'Une clé API est votre identifiant d\'accès pour un fournisseur IA. L\'application l\'utilise pour envoyer des demandes directes de génération de paroles, d\'ajustement de chronologie ou de traduction.';

  @override
  String get apiKeyLocalOnly =>
      'Votre clé API est stockée localement et n\'est jamais envoyée aux serveurs Vynody.';

  @override
  String get chooseAnAiProvider => 'Choisissez un fournisseur IA :';

  @override
  String get googleProviderPros =>
      'Chaîne officielle Google, modèles Gemini puissants et quotas gratuits généreux.';

  @override
  String get googleProviderCons =>
      'Peut occasionner des erreurs 429. Changez de fournisseur si nécessaire.';

  @override
  String get openRouterProviderPros =>
      'Agrégateur de modèles avec accès à plusieurs fournisseurs.';

  @override
  String get openRouterProviderCons =>
      'Les rechargements peuvent inclure des frais. Site en anglais uniquement.';

  @override
  String get doubaoProviderPros =>
      'De ByteDance, performant en chinois. 500k tokens gratuits par modèle pour les nouveaux.';

  @override
  String get doubaoProviderCons =>
      'Inscription nécessite une vérification d\'identité réelle.';

  @override
  String get deepseekProviderPros =>
      'Bonne compréhension du chinois, prix bas, idéal pour la traduction.';

  @override
  String get deepseekProviderCons =>
      'Texte uniquement. Pour générer des paroles, un autre fournisseur est nécessaire.';

  @override
  String get highlights => 'Points forts';

  @override
  String get notes => 'Notes';

  @override
  String enterProviderApiKey(Object provider) {
    return 'Entrez votre clé API $provider :';
  }

  @override
  String get pasteYourApiKey => 'Collez votre clé API ici';

  @override
  String get getApiKey => 'Obtenir une clé API';

  @override
  String get testConnectionButton => 'Tester la connexion';

  @override
  String get enableAiLyricGeneration => 'Activer la génération IA de paroles';

  @override
  String get enableAiLyricTranslation => 'Activer la traduction IA de paroles';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get startSetup => 'Commencer la configuration';

  @override
  String get chooseAiProvider => 'Choisir un fournisseur IA';

  @override
  String get backStep => 'Retour';

  @override
  String get continueAction => 'Continuer';

  @override
  String get nextStep => 'Suivant';

  @override
  String get configureApiKey => 'Configurer la clé API';

  @override
  String get saveAndFinish => 'Sauvegarder et terminer';

  @override
  String get testing => 'Test...';

  @override
  String get noteTitle => 'Note';

  @override
  String get deepseekTextInputOnlyNote =>
      'DeepSeek ne supporte que le texte. Pour générer des paroles, utilisez un autre fournisseur.';

  @override
  String retryAttemptOfMax(Object attempt, Object maxRetry) {
    return 'Tentative $attempt/$maxRetry';
  }

  @override
  String generatingTaskKind(Object taskKind) {
    return 'Génération de $taskKind';
  }

  @override
  String connectionTestException(Object error) {
    return 'Erreur de test de connexion : $error';
  }

  @override
  String get testingConnectionProgress => 'Test de connexion...';

  @override
  String get clear => 'Effacer';

  @override
  String get enterDoubaoApiKey => 'Entrer la clé API Doubao';

  @override
  String get doubaoApiKeyDescription =>
      'Entrez votre clé API Volcano/Doubao pour la génération et la traduction.';

  @override
  String get enterDeepseekApiKey => 'Entrer la clé API DeepSeek';

  @override
  String get deepseekApiKeyDescription =>
      'Entrez votre clé API DeepSeek pour la traduction uniquement.';

  @override
  String get pleaseEnterApiKeyHint => 'Veuillez entrer la clé API';

  @override
  String get platform => 'Plateforme';

  @override
  String get showRecommendedOnly => 'Afficher uniquement les recommandés';

  @override
  String get noAvailableChannels => 'Aucun canal disponible';

  @override
  String get noMatchingModels => 'Aucun modèle correspondant trouvé';

  @override
  String get leaveEmpty => 'Laisser vide';

  @override
  String get leaveEmptyFallbackDescription =>
      'Sélectionnez ceci pour ne pas définir de modèle de secours.';

  @override
  String get modelSearchHint => 'Entrez le nom ou l\'ID du modèle';

  @override
  String sendFilesFailed(Object error) {
    return 'Échec de l\'envoi des fichiers : $error';
  }

  @override
  String get scanningFolderMusic => 'Analyse du dossier pour la musique...';

  @override
  String scanFolderFailed(Object error) {
    return 'Échec de l\'analyse du dossier : $error';
  }

  @override
  String get noMusicFilesFound => 'Aucun fichier musical pris en charge trouvé';

  @override
  String sendFolderFailed(Object error) {
    return 'Échec de l\'envoi du dossier : $error';
  }

  @override
  String get lanSharingStartFailed =>
      'Échec du démarrage du partage LAN. Vérifiez les permissions réseau.';

  @override
  String syncingLyricsToDevice(Object deviceName) {
    return 'Synchronisation des paroles vers $deviceName...';
  }

  @override
  String syncLyricsSuccess(Object matched, Object overwritten, Object skipped) {
    return 'Synchronisation réussie : $matched correspondantes, $overwritten mises à jour, $skipped ignorées';
  }

  @override
  String syncLyricsFailed(Object error) {
    return 'Échec de la synchronisation des paroles : $error';
  }

  @override
  String syncingLyricsFromDevice(Object deviceName) {
    return 'Réception des paroles de $deviceName...';
  }

  @override
  String get transferInProgressDoNotLeave =>
      'Transfert en cours. Ne quittez pas la page de partage.';

  @override
  String get lanSharingTitle => 'Connexion LAN';

  @override
  String get lanSharingEnabledStatus => 'Partage LAN activé';

  @override
  String get lanSharingDisabledStatus => 'Partage LAN désactivé';

  @override
  String lanSharingRunningStatus(Object ip, Object port) {
    return 'IP locale : $ip (Port : $port)';
  }

  @override
  String get lanSharingDefaultOffHint =>
      'Désactivé par défaut. L\'activation demandera la permission LAN.';

  @override
  String get receiveDirectoryNotSetWarning =>
      'Aucun répertoire de réception défini. Veuillez en configurer un.';

  @override
  String get receiveDirectoryNoWritePermission =>
      'Le répertoire actuel n\'a pas de permission d\'écriture. Veuillez le modifier.';

  @override
  String get restoreDefaultDirectory => 'Restaurer le répertoire par défaut';

  @override
  String get chooseOtherDirectory => 'Choisir un autre répertoire';

  @override
  String get receiveDirectoryRestoredDefault =>
      'Répertoire de réception par défaut restauré';

  @override
  String receiveDirectoryUpdated(Object path) {
    return 'Répertoire de réception mis à jour : $path';
  }

  @override
  String get receiveDirectoryTitle => 'Répertoire de réception';

  @override
  String get linkCopiedToClipboard => 'Lien copié dans le presse-papier';

  @override
  String get nearbyDevices => 'Appareils à proximité';

  @override
  String get searchingDevices => 'Recherche d\'autres appareils sur le LAN...';

  @override
  String get startSharingToFindDevices =>
      'Activez le partage pour découvrir les appareils';

  @override
  String get deviceOnline => 'En ligne';

  @override
  String get deviceOffline => 'Déconnecté';

  @override
  String get sendMusicFiles => 'Envoyer des fichiers musicaux';

  @override
  String get sendFolder => 'Envoyer un dossier';

  @override
  String get syncLyricsToDeviceAction =>
      'Synchroniser les paroles vers l\'appareil';

  @override
  String loadDevicesError(Object error) {
    return 'Erreur de chargement des appareils : $error';
  }

  @override
  String incomingFilesFormat(Object name1, Object name2, Object count) {
    return '$name1, $name2 et $count autres fichiers';
  }

  @override
  String get incomingTransferRequestTitle => 'Demande de transfert entrant';

  @override
  String incomingTransferFrom(Object senderName) {
    return 'Demande de \"$senderName\" :';
  }

  @override
  String fileSizeMb(Object sizeMb) {
    return 'Taille du fichier : $sizeMb Mo';
  }

  @override
  String get receiveFileHint =>
      'Les fichiers reçus seront sauvegardés dans le dossier musical et ajoutés à la bibliothèque.';

  @override
  String get reject => 'Refuser';

  @override
  String get accept => 'Accepter';

  @override
  String get incomingLyricsImportTitle => 'Demande d\'importation de paroles';

  @override
  String incomingLyricsImportFrom(Object senderName, Object count) {
    return 'L\'appareil \"$senderName\" demande à importer des paroles pour $count chansons.';
  }

  @override
  String get lyricsRequestRejected =>
      'L\'appareil distant a refusé la demande de synchronisation des paroles.';

  @override
  String sendCompleted(Object fileName) {
    return '\"$fileName\" envoyé';
  }

  @override
  String receiveCompleted(int count) {
    return '$count chansons reçues avec succès';
  }

  @override
  String transferCancelledWithReason(Object direction, Object reason) {
    return '$direction annulée ($reason)';
  }

  @override
  String transferFailedFormat(Object direction, Object fileName) {
    return '$direction \"$fileName\" échoué';
  }

  @override
  String sendingToDevice(Object deviceName) {
    return 'Envoi vers $deviceName';
  }

  @override
  String receivingFromDevice(Object deviceName) {
    return 'Réception de $deviceName';
  }

  @override
  String progressFormat(Object percent) {
    return 'Progression : $percent%';
  }

  @override
  String get currentlyTransferring => 'Transfert en cours';

  @override
  String get fileConflictTitle => 'Conflit de fichiers';

  @override
  String get fileConflictMessage =>
      'Un fichier du même nom existe déjà sur l\'appareil de destination :';

  @override
  String get fileConflictChooseAction => 'Choisissez une action :';

  @override
  String get skipAction => 'Ignorer';

  @override
  String get overwriteAction => 'Écraser';

  @override
  String get skipAllAction => 'Tout ignorer';

  @override
  String get overwriteAllAction => 'Tout écraser';

  @override
  String get sendDirection => 'Envoi';

  @override
  String get receiveDirection => 'Réception';

  @override
  String get fileAssociationEnabled => 'Association activée';

  @override
  String get fileAssociationDisabled => 'Association désactivée';

  @override
  String get windowsAutoRepairShortcut =>
      'Réparer automatiquement le raccourci du menu Démarrer';

  @override
  String get windowsAutoRepairShortcutDescription =>
      'Vérifier et créer le raccourci du menu Démarrer à chaque démarrage pour afficher le nom et l\'icône corrects du contrôle multimédia';

  @override
  String get confirmDisableShortcutRepair => 'Désactiver cette fonction ?';

  @override
  String get confirmDisableShortcutRepairContent =>
      'Sans le raccourci du menu Démarrer, les contrôles multimédias Windows peuvent afficher l\'application comme \"Inconnue\" et sans icône. Voulez-vous vraiment désactiver cela ?';

  @override
  String get confirmDisable => 'Désactiver';

  @override
  String get enableSystemTray => 'Activer la barre d\'état système';

  @override
  String get enableSystemTrayDescription =>
      'Afficher l\'icône dans la barre d\'état système pour un contrôle rapide de la lecture';

  @override
  String get closeToTray =>
      'Réduire dans la zone de notification à la fermeture';

  @override
  String get closeToTrayDescription =>
      'Poursuivre la lecture en arrière-plan à la fermeture de la fenêtre principale sans quitter l’application';

  @override
  String get closeWindowActionTitle => 'Lors de la fermeture de la fenêtre';

  @override
  String get closeWindowActionDescription =>
      'Choisir l’action lors du clic sur le bouton de fermeture de la fenêtre principale';

  @override
  String get closeWindowActionAsk => 'Toujours demander';

  @override
  String get closeWindowActionMinimize =>
      'Réduire dans la zone de notification';

  @override
  String get closeWindowActionExit => 'Quitter l’application';

  @override
  String get closeWindowActionRemember =>
      'Mémoriser mon choix et ne plus demander';

  @override
  String get closeWindowActionTrayDisabledTip =>
      '(La zone de notification doit être activée au préalable)';

  @override
  String get closeWindowDialogTitle => 'Confirmation de fermeture';

  @override
  String get closeWindowDialogContent =>
      'Veuillez sélectionner l’action à effectuer lors du clic sur le bouton de fermeture :';

  @override
  String get googleAiStudioApiKey => 'Google AI Studio API Key';

  @override
  String get openRouterApiKey => 'OpenRouter API Key';

  @override
  String get doubaoApiKey => 'Doubao API Key';

  @override
  String get deepseekApiKey => 'DeepSeek API Key';

  @override
  String get unexpectedResponseFormat => 'Format de réponse inattendu.';

  @override
  String get baseUrl => 'Base URL';

  @override
  String get openaiCompatibleEndpoint =>
      'Point de terminaison d\'API compatible OpenAI';

  @override
  String onboardingAddedDirectoriesCount(Object count) {
    return 'Répertoires ajoutés ($count) :';
  }

  @override
  String get gnomeDisksOpenFailed =>
      'Impossible d\'ouvrir l\'utilitaire de disque automatiquement. Veuillez ouvrir \"Disques\" manuellement depuis le menu des applications.';

  @override
  String get gnomeDisksNotInstalled =>
      'gnome-disks n\'est pas installé. Veuillez ouvrir l\'utilitaire de disque de votre système pour configurer.';

  @override
  String get linuxMountGuideTitle =>
      'Configurer le montage automatique du disque';

  @override
  String get linuxMountGuideDescription =>
      'Par défaut, Linux ne monte pas automatiquement les partitions externes. Si vous ne configurez pas le montage au démarrage, le chemin des partitions externes peut changer à chaque redémarrage, empêchant le lecteur d\'accéder au répertoire musical. Pour éviter cela, veuillez configurer le montage automatique au démarrage de la partition contenant votre musique.';

  @override
  String get linuxMountGuideWarning =>
      'Attention : Si votre musique est située sur une partition de disque externe ou interne qui nécessite un montage, vous DEVEZ la configurer sur \"montage automatique au démarrage du système\". Sinon, le répertoire de musique risque de ne pas être trouvé après un redémarrage, ou vous devez saisir un mot de passe pour y accéder.';

  @override
  String get linuxMountGuideStep1 =>
      '1. Ouvrez l\'utilitaire \"Disques\" du système';

  @override
  String get linuxMountGuideStep2 =>
      '2. Sélectionnez la partition musicale, cliquez sur l\'icône d\'engrenage ⚙️ (Options supplémentaires de partition)';

  @override
  String get linuxMountGuideStep3 =>
      '3. Sélectionnez \"Modifier les options de montage\", désactivez \"Valeurs par défaut de la session utilisateur\" et cochez \"Monter au démarrage du système\"';

  @override
  String get linuxMountGuideOpenButton =>
      'Ouvrir le gestionnaire de disques (Disks)';

  @override
  String get unmute => 'Réactiver le son';

  @override
  String get mute => 'Muet';

  @override
  String get disableSystemTray => 'Désactiver la barre d\'état système';

  @override
  String get restoreWindow => 'Restaurer la fenêtre';

  @override
  String get hideWindow => 'Masquer la fenêtre';

  @override
  String get onboardingAndroidBatteryTitle =>
      'Protection de lecture en arrière-plan';

  @override
  String get onboardingAndroidBatteryDescription =>
      'En raison des règles strictes d\'optimisation de la batterie d\'Android, pour éviter que la lecture de musique ne soit interrompue en arrière-plan, nous vous recommandons de définir la restriction de batterie de Vynody sur « Non restreinte » (Unrestricted).';

  @override
  String get onboardingAndroidBatteryStep1 =>
      '1. Appuyez sur le bouton « Aller aux paramètres » ci-dessous.';

  @override
  String get onboardingAndroidBatteryStep2 =>
      '2. Autorisez l\'ignorance des optimisations de batterie dans l\'invite système, ou accédez aux paramètres de la batterie.';

  @override
  String get onboardingAndroidBatteryStep3 =>
      '3. Si vous êtes redirigé vers les paramètres, sélectionnez « Non restreinte » ou « Aucune restriction ».';

  @override
  String get onboardingAndroidBatteryButton => 'Aller aux paramètres';

  @override
  String get onboardingAndroidBatteryStatusOptimized =>
      'Statut : Restreint (la lecture peut s\'arrêter en arrière-plan)';

  @override
  String get onboardingAndroidBatteryStatusUnrestricted =>
      'Statut : Non restreinte (recommandé, lecture protégée)';

  @override
  String get onboardingAndroidMediaTitle =>
      'Accéder à la bibliothèque musicale';

  @override
  String get onboardingAndroidMediaDescription =>
      'Une fois l’autorisation accordée, Vynody peut lire directement toute la musique de la bibliothèque système sans sélectionner de dossiers manuellement. Vous pouvez toujours importer des dossiers manuellement sans cette autorisation.';

  @override
  String get onboardingAndroidMediaStep1 =>
      '1. Prêt à l’emploi : Affiche instantanément toute la musique déjà présente sur votre téléphone';

  @override
  String get onboardingAndroidMediaStep2 =>
      '2. Découverte automatique : Les nouveaux morceaux ajoutés apparaissent automatiquement';

  @override
  String get onboardingAndroidMediaStep3 =>
      '3. Respect de la vie privée : Lit uniquement les fichiers audio locaux et n\'envoie pas automatiquement votre bibliothèque (sauf utilisation de services cloud comme les paroles IA)';

  @override
  String get onboardingAndroidMediaButton =>
      'Autoriser l’accès à la bibliothèque musicale';

  @override
  String get onboardingAndroidMediaStatusGranted =>
      'Statut : Accordé (Recommandé)';

  @override
  String get onboardingAndroidMediaStatusNotGranted =>
      'Statut : Non accordé (vous pourrez importer des dossiers manuellement plus tard)';

  @override
  String get exitApp => 'Quitter';

  @override
  String get openPlaybackOnDirectorySongTap =>
      'Ouvrir la page de lecture lors d\'un appui sur un morceau';

  @override
  String get openPlaybackOnDirectorySongTapDescription =>
      'Ouvre automatiquement la page de lecture lors d\'un appui sur un morceau dans la vue des dossiers.';

  @override
  String get defaultToLyricsModeOnPlaybackOpen =>
      'Mode paroles par défaut sur la page de lecture';

  @override
  String get defaultToLyricsModeOnPlaybackOpenDescription =>
      'Passe automatiquement en mode paroles lors de l\'ouverture de la page de lecture.';

  @override
  String get rewindToStartOnPrevious => 'Revenir au début avec précédent';

  @override
  String get rewindToStartOnPreviousDescription =>
      'Si la lecture dépasse 3 secondes, cliquer sur précédent revient au début au lieu de changer de piste';

  @override
  String get tapCoverToEnterLyricsMode =>
      'Appuyez sur la pochette pour passer en mode paroles';

  @override
  String get longPressLyricsPanelToOpenMenu =>
      'Appuie longuement sur le panneau de paroles pour ouvrir le menu';

  @override
  String get gotIt => 'J\'ai compris';

  @override
  String get doubleSpeedPlayingSwipeUpToLock =>
      'Avance rapide... Balayez vers le haut pour verrouiller';

  @override
  String get doubleSpeedLockedSwipeDownToUnlock =>
      'Avance rapide verrouillée. Maintenez et balayez vers le bas pour déverrouiller';

  @override
  String get doubleSpeedUnlocked => 'Avance rapide déverrouillée';

  @override
  String get lyricsImportExportHeader => 'Importer et exporter';

  @override
  String get exportAction => 'Exporter';

  @override
  String get importAction => 'Importer';

  @override
  String get exportLyricsLabel => 'Exporter la sauvegarde des paroles';

  @override
  String get exportLyricsDescription =>
      'Exporter toutes les paroles mises en cache et ajustées dans un fichier JSON';

  @override
  String get importLyricsLabel => 'Importer la sauvegarde des paroles';

  @override
  String get importLyricsDescription =>
      'Importer le cache de paroles depuis un fichier JSON exporté';

  @override
  String get importLyrics => 'Importer les paroles';

  @override
  String get importLyricsSuccess => 'Paroles importées avec succès';

  @override
  String get importLyricsFailed => 'Échec de l\'importation des paroles';

  @override
  String get emptyLyricsFile => 'Le fichier de paroles est vide';

  @override
  String exportSuccess(int count) {
    return '$count paroles exportées avec succès.';
  }

  @override
  String exportFailed(String error) {
    return 'Échec de l\'exportation : $error';
  }

  @override
  String importSuccess(int count) {
    return 'Importation terminée ! $count paroles importées avec succès.';
  }

  @override
  String importFailed(String error) {
    return 'Échec de l\'importation : $error';
  }

  @override
  String get importConflictsTitle => 'Conflits d\'importation';

  @override
  String importConflictsMessage(int conflictCount) {
    return '$conflictCount paroles conflictuelles trouvées dans la sauvegarde (existent localement mais sont différentes). Veuillez choisir comment procéder :';
  }

  @override
  String get overwriteAll => 'Tout remplacer';

  @override
  String get skipAllConflicts => 'Ignorer les conflits';

  @override
  String get decideOneByOne => 'Décider un par un';

  @override
  String conflictResolutionTitle(int current, int total) {
    return 'Résoudre le conflit ($current/$total)';
  }

  @override
  String get conflictExistingLabel => 'Paroles existantes';

  @override
  String get conflictImportedLabel => 'Paroles importées';

  @override
  String conflictSourceLabel(String source) {
    return 'Source : $source';
  }

  @override
  String conflictTimeLabel(String time) {
    return 'Temps : $time';
  }

  @override
  String get overwriteThis => 'Remplacer';

  @override
  String get skipThis => 'Ignorer';

  @override
  String get overwriteRemaining => 'Remplacer tous les restants';

  @override
  String get skipRemaining => 'Ignorer tous les restants';

  @override
  String get invalidBackupFile => 'Fichier de sauvegarde invalide';

  @override
  String get exportLogs => 'Exporter les journaux';

  @override
  String get supportOnAfdian => 'Soutenez-nous sur Afdian';

  @override
  String get exportLogsSuccess => 'Journaux exportés avec succès';

  @override
  String get exportLogsFailed => 'Échec de l\'exportation des journaux';

  @override
  String get noLogFileFound => 'Aucun fichier journal trouvé';

  @override
  String get uiDisplayScale => 'Échelle d’affichage de l’interface';

  @override
  String get uiDisplayScaleDescription =>
      'Ajuster globalement la taille des composants et du texte de l’interface, adapté aux écrans embarqués';

  @override
  String get uiDisplayScaleDialogTitle => 'Échelle d’affichage / Mode véhicule';

  @override
  String uiDisplayScaleCurrent(int percent) {
    return 'Échelle actuelle : $percent%';
  }

  @override
  String get audioSettings => 'Paramètres audio';

  @override
  String get audioSettingsDescription =>
      'Gérer la sortie audio, l’égaliseur, le fondu et la normalisation du volume.';

  @override
  String get equalizerBandCount => 'Nombre de bandes de l’égaliseur';

  @override
  String get equalizerBandCountDescription =>
      'Configurer le nombre de bandes affichées dans l’égaliseur. Les modes à nombreuses bandes activeront le défilement horizontal fluide.';

  @override
  String bandsCountOption(int count) {
    return '$count bandes';
  }

  @override
  String get enableFadeEffect => 'Effet de fondu audio';

  @override
  String get enableFadeEffectDescription =>
      'Activer des transitions fluides en fondu et fondu enchaîné lors du changement de morceau, de la lecture et de la pause';

  @override
  String get buttonLayoutSettings => 'Disposition des boutons';

  @override
  String get playbackButtonLayoutTitle =>
      'Disposition des commandes de la page de lecture';

  @override
  String get playbackButtonLayoutDescription =>
      'Personnalisez l\'ordre et l\'affichage des boutons dans les rangées de 7 et 5 boutons';

  @override
  String get topButtonsRowTitle => 'Ordre de la rangée de 7 boutons';

  @override
  String get mainButtonsRowTitle =>
      'Boutons gauche et droit de la rangée de 5 boutons';

  @override
  String get mainControlsLeftButton => 'Bouton gauche';

  @override
  String get mainControlsRightButton => 'Bouton droit';

  @override
  String get lyricsHeaderRightButtonTitle =>
      'Bouton droit lorsque la barre de titre des paroles est réduite';

  @override
  String get resetButtonOrder => 'Rétablir la disposition par défaut';

  @override
  String get btnMore => 'Plus de menu';

  @override
  String get btnFavorite => 'Favori';

  @override
  String get btnPlaylistMode => 'Mode de lecture';

  @override
  String get btnShuffle => 'Lecture aléatoire';

  @override
  String get btnTagCompletion => 'Complétion des tags';

  @override
  String get btnSleepTimer => 'Minuteur de mise en veille';

  @override
  String get btnEqualizer => 'Égaliseur';

  @override
  String get btnVisualizer => 'Visualiseur';

  @override
  String get btnVolume => 'Volume';

  @override
  String get remoteControlAction => 'Contrôle à distance';

  @override
  String get remoteControlRequestTitle => 'Demande de contrôle à distance';

  @override
  String remoteControlRequestFrom(String name) {
    return 'L\'appareil \"$name\" demande à contrôler la lecture';
  }

  @override
  String get remotePinPairHint =>
      'Veuillez saisir le code PIN d\'appairage suivant sur l\'appareil de contrôle :';

  @override
  String get remotePinExpiresIn => 'Le code PIN expire dans :';

  @override
  String get allowDirectly => 'Autoriser directement';

  @override
  String get enterRemotePinTitle => 'Appairage d\'appareils';

  @override
  String enterRemotePinPrompt(String name) {
    return 'Saisissez le code PIN à 4 chiffres affiché sur « $name » :';
  }

  @override
  String get remotePinInvalid =>
      'Code PIN non valide ou expiré. Veuillez réessayer.';

  @override
  String remotePinCooldown(int seconds) {
    return 'Code PIN incorrect, réessayez dans $seconds s';
  }

  @override
  String remotePinAttemptsRemaining(int count) {
    return '($count tentatives restantes)';
  }

  @override
  String get remotePinTooManyAttempts =>
      'Trop de tentatives échouées. Session d\'appairage expirée.';

  @override
  String get remoteConnected => 'Connecté';

  @override
  String get remoteConnecting => 'Connexion en cours...';

  @override
  String get remoteDisconnect => 'Déconnecter';

  @override
  String get remoteConnectFailed => 'Échec de la connexion à distance';

  @override
  String controlledByRemoteDevices(String devices) {
    return 'Contrôlé par le ou les appareils distants suivants : $devices';
  }

  @override
  String get trustedDevicesTitle =>
      'Appareils de contrôle à distance de confiance';

  @override
  String get manageTrustedDevicesTitle =>
      'Gérer les appareils de contrôle à distance de confiance';

  @override
  String get removeTrustedDevice => 'Supprimer la confiance';

  @override
  String get noMusicPlaying => 'Aucune musique en cours de lecture';

  @override
  String get previousSong => 'Piste précédente';

  @override
  String get nextSong => 'Piste suivante';

  @override
  String get shufflePlayback => 'Lecture aléatoire';

  @override
  String get allowRemoteControlTitle => 'Autoriser le contrôle à distance';

  @override
  String get allowRemoteControlSubtitle =>
      'Permet aux autres appareils du réseau de contrôler la lecture après l\'appairage';

  @override
  String get onlyAllowTrustedRemoteControlTitle =>
      'Autoriser uniquement les appareils de confiance';

  @override
  String get onlyAllowTrustedRemoteControlSubtitle =>
      'Autoriser uniquement la connexion directe des appareils de confiance, en rejetant silencieusement les nouvelles demandes d\'association';

  @override
  String get onlyTrustedDevicesNoDevicesHint =>
      'Aucun appareil de confiance pour le moment. Veuillez d\'abord associer un appareil.';

  @override
  String get onlyTrustedRemoteDevicesAllowed =>
      'Cet hôte n\'autorise que le contrôle par des appareils de confiance';

  @override
  String get remoteControlDisabledOnHost =>
      'Le contrôle à distance est désactivé sur l\'appareil cible';

  @override
  String get trustThisDevice =>
      'Faire confiance à cet appareil et l\'autoriser automatiquement à l\'avenir';

  @override
  String get remoteRequestRejected =>
      'La demande de connexion a été refusée par l\'appareil cible.';

  @override
  String get turkishLanguage => 'Turc';

  @override
  String get nativeLanguageTr => 'Türkçe';

  @override
  String trustedDevicesCount(int count) {
    return '$count appareils de confiance';
  }

  @override
  String get noTrustedDevices => 'Aucun appareil de confiance';

  @override
  String get noTrustedDevicesHint =>
      'Les appareils apparaîtront ici après avoir coché « Faire confiance à cet appareil » lors de l\'association';

  @override
  String pairedAtFormat(String time) {
    return 'Associé le : $time';
  }

  @override
  String transferCancelled(String direction) {
    return '$direction annulée';
  }

  @override
  String get audioFiles => 'Fichiers audio';

  @override
  String get remotePairCancelledByClient =>
      'La demande de jumelage a été annulée par l\'appareil cible.';

  @override
  String get proFeatureAiLyricsTitle => 'Paroles mot à mot IA & Traduction';

  @override
  String get proFeatureAiLyricsDesc =>
      'Génération de paroles karaoké mot à mot par IA, synchronisation temporelle et traduction';

  @override
  String get proFeatureTagCompletionTitle => 'Autocomplétion des métadonnées';

  @override
  String get proFeatureTagCompletionDesc =>
      'Complétion automatique des tags et métadonnées d\'albums via MusicBrainz';

  @override
  String get proFeatureEqualizerTitle => 'Égaliseur multibande et vitesse (EQ)';

  @override
  String get proFeatureEqualizerDesc =>
      'Réglage de fréquence professionnel, vitesse de lecture 0.5x–5.0x, gain et styles personnalisés';

  @override
  String get proFeatureCustomThemeColorTitle =>
      'Thèmes à spectre complet et couleurs avancées';

  @override
  String get proFeatureCustomThemeColorDesc =>
      'Débloquez la palette de sélection de couleurs libre et les couleurs de thème prédéfinies premium exclusives';

  @override
  String get proFeatureFftVisualizerTitle => 'Spectre audio FFT en temps réel';

  @override
  String get proFeatureFftVisualizerDesc =>
      '6 styles de spectre (Barres classiques, Onde fluide, Chapeaux flottants, Halo radial, Matrice néon, Onde miroir) et mode ambiant plein écran';

  @override
  String get proFeatureWaveformBarTitle =>
      'Barre de progression à forme d\'onde';

  @override
  String get proFeatureWaveformBarDesc =>
      'Extraction de forme d\'onde en temps réel avec navigation interactive fluide';

  @override
  String get proFeatureLanSharingTitle =>
      'Synchronisation de playlists & paroles multi-appareils';

  @override
  String get proFeatureLanSharingDesc =>
      'Synchronisation ultra-rapide des playlists, paroles et morceaux sur le réseau local';

  @override
  String get proFeatureRemoteControlTitle =>
      'Contrôle à distance multi-appareils';

  @override
  String get proFeatureRemoteControlDesc =>
      'Connexion fluide et contrôle sans fil de la lecture entre appareils';

  @override
  String get proFeatureTranscoderTitle => 'Convertisseur audio par lot';

  @override
  String get proFeatureTranscoderDesc =>
      'Conversion rapide de formats sans perte et export par lot pour appareils portables';

  @override
  String get proFeatureCloudLibraryTitle => 'Médiathèque cloud';

  @override
  String get proFeatureCloudLibraryDesc =>
      'Diffusez et parcourez des serveurs multimédias distants via WebDAV, Navidrome, Jellyfin et SMB';

  @override
  String get proFeatureDynamicMeshBackgroundTitle =>
      'Arrière-plan maillage dynamique';

  @override
  String get proFeatureDynamicMeshBackgroundDesc =>
      'Animation de dégradé fluide basée sur les couleurs de la pochette avec vitesse réglable';

  @override
  String get proFeatureCustomImageBackgroundTitle =>
      'Fond de lecture personnalisé';

  @override
  String get proFeatureCustomImageBackgroundDesc =>
      'Importez vos propres photos et fonds d\'écran comme arrière-plan immersif';

  @override
  String get proFeatureBlendedArtworkBackgroundTitle =>
      'Pochette fusionnée immersive';

  @override
  String get proFeatureBlendedArtworkBackgroundDesc =>
      'Pochette bord à bord avec flou progressif et dégradé ambiant bicolore pour grands écrans';

  @override
  String get proFeatureWasapiExclusiveTitle =>
      'Mode exclusif WASAPI & Bit-Perfect';

  @override
  String get proFeatureWasapiExclusiveDesc =>
      'Contournez le mixeur Windows pour une sortie matérielle pure et bit-perfect';

  @override
  String get proCommunityUnlocked =>
      'Édition communautaire : toutes les fonctionnalités Pro débloquées à vie';

  @override
  String proTrialActive(int days) {
    return 'Période d\'essai gratuite active ($days jours restants)';
  }

  @override
  String get proTrialExpired =>
      'Période d\'essai terminée. Passez à Pro pour débloquer les fonctionnalités';

  @override
  String get proPermanentlyActivated =>
      'Toutes les fonctionnalités Pro sont activées de façon permanente';

  @override
  String proStatusTrialTitle(int days) {
    return 'Statut de licence : $days jours d\'essai gratuit actif';
  }

  @override
  String get proStatusTrialExpiredTitle =>
      'Statut de licence : Essai expiré (fonctionnalités limitées)';

  @override
  String get proStatusActivatedTitle => 'Statut de licence : Vynody Pro activé';

  @override
  String proSettingsTrialRemaining(int days) {
    return '$days jours d\'essai restants';
  }

  @override
  String get proSettingsUpgradePrompt =>
      'Mettre à niveau pour débloquer les paroles IA, le spectre FFT et les fonctionnalités Pro';

  @override
  String get proSettingsLifetimeNotice =>
      'Toutes les fonctionnalités Pro et futures mises à jour incluses';

  @override
  String proSettingsCardTrialSubtitle(int days) {
    return 'Encore $days jours · Paroles synchronisées par IA, synchronisation multi-appareils, etc.';
  }

  @override
  String get proSettingsCardExpiredSubtitle =>
      'Passez à Pro pour débloquer les paroles synchronisées par IA, la synchronisation multi-appareils, etc.';

  @override
  String get proSettingsCardActivatedSubtitle =>
      'Accès complet aux paroles synchronisées par IA, à la synchronisation multi-appareils, etc.';

  @override
  String get proSettingsUpgrade => 'Mettre à niveau';

  @override
  String get proSettingsView => 'Voir';

  @override
  String get connectingToStore => 'Connexion au store en cours...';

  @override
  String get buyFullVersionWindowsTrial =>
      'Acheter la version complète sur le Microsoft Store';

  @override
  String get buyFullVersionWindows =>
      'Acheter la version complète sur le Microsoft Store';

  @override
  String unlockProLifetimeWithPrice(String price) {
    return '$price Débloquer Pro à vie';
  }

  @override
  String get buyProTrialEarly => 'Acheter la licence Pro à vie';

  @override
  String get upgradeToProNow => 'Passer à Pro maintenant';

  @override
  String get iUnderstand => 'Compris';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get redeemCode => 'Utiliser un code';

  @override
  String get restoringPurchases => 'Restauration des achats en cours...';

  @override
  String get sharingProDescription =>
      'L\'interconnexion LAN est une fonctionnalité exclusive de Vynody Pro. Débloquez-la pour profiter du transfert ultra-rapide de morceaux, de la synchronisation de bibliothèque et du contrôle à distance sur votre réseau local.';

  @override
  String get sharingHighlightSpeedTitle => 'Transfert LAN ultra-rapide';

  @override
  String get sharingHighlightSpeedDesc =>
      'Transfert direct P2P de musique sans perte et de listes de lecture en Wi-Fi, sans compression ni conso de données.';

  @override
  String get sharingHighlightSyncTitle => 'Synchro de bibliothèque & paroles';

  @override
  String get sharingHighlightSyncDesc =>
      'Envoi en un clic des paroles et morceaux téléchargés pour synchroniser vos différents appareils.';

  @override
  String get sharingHighlightRemoteTitle => 'Contrôle à distance sans fil';

  @override
  String get sharingHighlightRemoteDesc =>
      'Connexion fluide entre smartphones, tablettes et PC pour contrôler la lecture, changer de piste et régler le volume.';

  @override
  String get sharingHighlightSecurityTitle => 'Chiffrement TLS de bout en bout';

  @override
  String get sharingHighlightSecurityDesc =>
      'Chiffrement complet TLS et appairage de confiance pour des transferts privés et sécurisés.';

  @override
  String get upgradeToProToUnlock => 'Passer à Vynody Pro';

  @override
  String get proOneTimePurchaseNotice =>
      'Achat unique, débloque à vie toutes les fonctionnalités Pro sur cette plateforme';

  @override
  String get proOneTimePurchaseNoticeApple =>
      'Achat unique, débloque à vie toutes les fonctionnalités Pro sur les plateformes Apple (iPhone / iPad / Mac)';

  @override
  String get proUniversalPurchaseNoticeApple =>
      'Un seul achat, utilisable sur iPhone, iPad et Mac';

  @override
  String get iapPurchaseSuccess =>
      'Achat de Vynody Pro réussi ! Merci pour votre soutien !';

  @override
  String get iapRestoreSuccess => 'Achats Vynody Pro restaurés avec succès !';

  @override
  String iapPurchaseCancelledOrFailed(String message) {
    return 'Achat non finalisé ou annulé : $message';
  }

  @override
  String get tabLanSharing => 'Partage LAN & Télécommande';

  @override
  String get tabCloudServers => 'Serveurs multimédias cloud';

  @override
  String get addRemoteServer => 'Ajouter un serveur multimédia';

  @override
  String get editRemoteServer => 'Modifier le serveur multimédia';

  @override
  String get serverName => 'Nom du serveur';

  @override
  String get serverNameAlreadyExists =>
      'Le nom du serveur existe déjà. Veuillez en choisir un autre.';

  @override
  String get serverType => 'Type de serveur';

  @override
  String get serverUrl => 'URL du serveur';

  @override
  String get serverUsername => 'Nom d\'utilisateur';

  @override
  String get serverPassword => 'Mot de passe / Jeton';

  @override
  String get customPath => 'Chemin personnalisé (optionnel)';

  @override
  String get maxBitRate => 'Débit binaire max de transcodage (kbps)';

  @override
  String get ignoreSsl => 'Ignorer les erreurs de certificat SSL';

  @override
  String get connectionSuccess => 'Connecté avec succès';

  @override
  String get connectionFailed => 'Échec de la connexion';

  @override
  String get noRemoteServers => 'Aucun serveur multimédia ajouté';

  @override
  String get noRemoteServersDesc =>
      'Ajoutez des serveurs Navidrome (Subsonic) ou WebDAV pour écouter votre musique hébergée';

  @override
  String get browseServer => 'Parcourir';

  @override
  String get manageServer => 'Gérer';

  @override
  String get deleteServerConfirm =>
      'Voulez-vous vraiment supprimer cette connexion au serveur ?';

  @override
  String get remoteSongCannotEditTags =>
      'Impossible de modifier les tags des morceaux distants';

  @override
  String get addToServerPlaylist => 'Ajouter à la playlist du serveur';

  @override
  String get addToLocalPlaylist => 'Ajouter à la playlist locale';

  @override
  String get serverPlaylists => 'Playlists du serveur';

  @override
  String get localPlaylists => 'Playlists locales';

  @override
  String get createNewServerPlaylist => 'Créer une playlist sur le serveur';

  @override
  String get downloadSong => 'Télécharger le morceau';

  @override
  String get downloadAlbum => 'Télécharger l\'album complet';

  @override
  String get downloadArtist => 'Télécharger tous les morceaux de l\'artiste';

  @override
  String downloadStarted(Object title) {
    return 'Téléchargement en cours : $title';
  }

  @override
  String downloadCompleted(Object title) {
    return 'Enregistré dans la bibliothèque locale : $title';
  }

  @override
  String downloadFailed(Object error) {
    return 'Échec du téléchargement : $error';
  }

  @override
  String get alreadyDownloaded =>
      'Ce morceau existe déjà dans la bibliothèque locale';

  @override
  String get starItem => 'Ajouter aux favoris du serveur';

  @override
  String get unstarItem => 'Retirer des favoris du serveur';

  @override
  String get starredSuccess => 'Ajouté aux favoris sur le serveur';

  @override
  String get unstarredSuccess => 'Retiré des favoris sur le serveur';

  @override
  String batchDownloadStarted(Object count) {
    return 'Téléchargement en arrière-plan de $count morceaux...';
  }

  @override
  String batchDownloadCompleted(Object count) {
    return '$count morceaux téléchargés dans la bibliothèque locale';
  }

  @override
  String get viewAlbum => 'Voir l\'album';

  @override
  String get viewArtist => 'Voir l\'artiste';

  @override
  String get downloadManager => 'Gestionnaire de téléchargements';

  @override
  String get downloadingTab => 'En cours';

  @override
  String get completedTab => 'Terminé';

  @override
  String get pauseAll => 'Tout mettre en pause';

  @override
  String get resumeAll => 'Tout reprendre';

  @override
  String get cancelAll => 'Tout annuler';

  @override
  String get clearCompleted => 'Effacer l\'historique';

  @override
  String get noActiveDownloads => 'Aucun téléchargement en cours';

  @override
  String get noCompletedDownloads => 'Aucun téléchargement terminé';

  @override
  String get viewDownloadProgress => 'Voir la progression';

  @override
  String get addedToDownloadQueue => 'Ajouté à la file de téléchargement';

  @override
  String batchAddedToDownloadQueue(Object count) {
    return '$count morceaux ajoutés à la file de téléchargement';
  }

  @override
  String get downloadFolder => 'Emplacement de téléchargement';

  @override
  String get downloadAllAudio =>
      'Télécharger tous les fichiers audio du dossier';

  @override
  String get starredSongs => 'Morceaux favoris';

  @override
  String get starredSongsDesc => 'Morceaux favoris sur le serveur Navidrome';

  @override
  String get starredArtists => 'Artistes favoris';

  @override
  String get starredAlbums => 'Albums favoris';

  @override
  String get shuffleAlbumOrder => 'Mélanger l\'ordre des albums';

  @override
  String get threeDView => 'Vue 3D';

  @override
  String receiveFailed(Object fileName) {
    return 'Échec de la réception de « $fileName »';
  }

  @override
  String get quickPresets => 'Préréglages rapides';

  @override
  String get presetStandard => '100% Standard';

  @override
  String get presetModerate => '125% Modéré';

  @override
  String get presetCarRecommended => '135% Recommandé pour voiture';

  @override
  String get presetLarge => '150% Grand';

  @override
  String get safFallbackScanningNotice =>
      '(Autorisation multimédia non accordée, analyse de secours SAF activée, cela peut être plus lent)';

  @override
  String get justNow => 'À l\'instant';

  @override
  String minutesAgo(Object minutes) {
    return 'Il y a $minutes min';
  }

  @override
  String todayTime(Object time) {
    return 'Aujourd\'hui $time';
  }

  @override
  String yesterdayTime(Object time) {
    return 'Hier $time';
  }

  @override
  String get playlists => 'Playlists';

  @override
  String get songs => 'Morceaux';

  @override
  String createdPlaylistSuccess(String name) {
    return 'Playlist créée : $name';
  }

  @override
  String get loadingAlbumTracks => 'Chargement des pistes de l\'album...';

  @override
  String get loadingArtistTracks => 'Chargement des pistes de l\'artiste...';

  @override
  String get downloadPrepLoadingTracks => 'Chargement des pistes';

  @override
  String get downloadPrepQueueingTracks => 'Ajout à la file de téléchargement';

  @override
  String trackLoadLoadedKnown(int loaded, int total) {
    return '$loaded sur $total chargées';
  }

  @override
  String trackLoadLoadedUnknown(int loaded) {
    return '$loaded chargées';
  }

  @override
  String trackLoadQueuedKnown(int loaded, int total) {
    return '$loaded sur $total ajoutées';
  }

  @override
  String trackLoadQueuedUnknown(int loaded) {
    return '$loaded ajoutées';
  }

  @override
  String get loadingFolderAudio => 'Chargement de l\'audio du dossier...';

  @override
  String get noAudioFilesInFolder => 'Aucun fichier audio dans ce dossier';

  @override
  String failedToLoadFolder(String error) {
    return 'Échec du chargement du dossier : $error';
  }

  @override
  String get starFailed => 'Échec de l\'ajout aux favoris';

  @override
  String playAlbumFailed(String error) {
    return 'Échec de la lecture de l\'album : $error';
  }

  @override
  String get sortAllAZ => 'Tous (A-Z)';

  @override
  String get sortRecentlyPlayed => 'Récemment écoutés';

  @override
  String get sortMostPlayed => 'Les plus écoutés';

  @override
  String get sortStarred => 'Favoris';

  @override
  String get sortRandom => 'Aléatoire';

  @override
  String get filterAlbums => 'Filtrer les albums...';

  @override
  String get filterSongs => 'Filtrer les morceaux...';

  @override
  String get noSongsOnServer => 'Aucun morceau trouvé sur le serveur';

  @override
  String get noMatchingSongs => 'Aucun morceau correspondant';

  @override
  String get searchInGenre => 'Rechercher des albums ou morceaux dans ce genre';

  @override
  String get noMatchingInGenre => 'Aucun album ni morceau correspondant';

  @override
  String get searchInArtist =>
      'Rechercher des albums ou morceaux de cet artiste';

  @override
  String get noMatchingInArtist => 'Aucun album ni morceau correspondant';

  @override
  String get searchInYear => 'Rechercher des albums ou morceaux de cette année';

  @override
  String get noMatchingInYear => 'Aucun album ni morceau correspondant';

  @override
  String errorLoadingSongs(String error) {
    return 'Erreur lors du chargement des morceaux : $error';
  }

  @override
  String get starredSongsOnly => 'Favoris';

  @override
  String get loadMore => 'Charger plus';

  @override
  String get filterArtists => 'Filtrer les artistes...';

  @override
  String get searchPlaylists => 'Rechercher des playlists...';

  @override
  String get searchRemoteHint => 'Rechercher des titres, albums, artistes...';

  @override
  String get searchLibraryHint =>
      'Rechercher des titres, albums, artistes, playlists...';

  @override
  String errorLoadingAlbums(String error) {
    return 'Erreur lors du chargement des albums : $error';
  }

  @override
  String get noAlbumsOnServer => 'Aucun album trouvé sur le serveur';

  @override
  String get noMatchingAlbums => 'Aucun album correspondant';

  @override
  String get playAlbum => 'Lire l\'album';

  @override
  String get shuffleAlbum => 'Lecture aléatoire de l\'album';

  @override
  String errorLoadingArtists(String error) {
    return 'Erreur lors du chargement des artistes : $error';
  }

  @override
  String get noArtistsFound => 'Aucun artiste trouvé';

  @override
  String get noMatchingArtists => 'Aucun artiste correspondant';

  @override
  String get noArtistSelected => 'Aucun artiste sélectionné';

  @override
  String errorLoadingPlaylists(String error) {
    return 'Erreur lors du chargement des playlists : $error';
  }

  @override
  String get noPlaylistsFound => 'Aucune playlist trouvée';

  @override
  String get noMatchingPlaylists => 'Aucune playlist correspondante';

  @override
  String get noPlaylistSelected => 'Aucune playlist sélectionnée';

  @override
  String get typeToSearch => 'Tapez quelque chose pour rechercher';

  @override
  String get albumNotFound => 'Détails de l\'album introuvables';

  @override
  String playingTracksCount(int count) {
    return 'Lecture de $count morceaux';
  }

  @override
  String get artistNotFound =>
      'Détails de l\'artiste introuvables sur le serveur';

  @override
  String get noTracksForArtist => 'Aucun morceau trouvé pour cet artiste';

  @override
  String get noAlbumsForArtist => 'Aucun album trouvé pour cet artiste';

  @override
  String get playlistNotFound =>
      'Détails de la playlist introuvables sur le serveur';

  @override
  String removedFromPlaylistSuccess(String title) {
    return '« $title » retiré de la playlist';
  }

  @override
  String get removeTrackFailed => 'Échec de la suppression du morceau';

  @override
  String get playlistDeleted => 'Playlist supprimée';

  @override
  String get deletePlaylistFailed => 'Échec de la suppression de la playlist';

  @override
  String byAuthor(String author) {
    return 'par $author';
  }

  @override
  String get downloadAllTracks => 'Tout télécharger';

  @override
  String get downloadFailedGeneric => 'Échec du téléchargement';

  @override
  String downloadPaused(String progress) {
    return 'En pause ($progress %)';
  }

  @override
  String get waitingInQueue => 'En file d\'attente...';

  @override
  String get downloadCancelled => 'Annulé';

  @override
  String get remoteServerDownloadsDisabled =>
      'Les téléchargements sont désactivés sur ce serveur';

  @override
  String get remoteDownloadNotAudioResponse =>
      'Le serveur a renvoyé une page d\'erreur au lieu d\'un fichier audio. Vérifiez la configuration du proxy inverse';

  @override
  String get remoteDownloadUnauthorized =>
      'Le serveur a refusé le téléchargement : authentification échouée ou téléchargement non autorisé';

  @override
  String get remoteDownloadTrackMissing =>
      'Ce morceau n\'est plus disponible sur le serveur. Il a peut-être été supprimé ou n\'est pas accessible';

  @override
  String fileNotFoundAtPath(String path) {
    return 'Fichier introuvable à $path';
  }

  @override
  String addedTracksToPlaylistSuccess(int count, String name) {
    return '$count morceau(x) ajouté(s) à « $name »';
  }

  @override
  String get addToPlaylistFailed => 'Échec de l\'ajout à la playlist';

  @override
  String errorAddingToPlaylist(String error) {
    return 'Erreur lors de l\'ajout à la playlist : $error';
  }

  @override
  String createdPlaylistWithTracksSuccess(String name, int count) {
    return 'Playlist « $name » créée avec $count morceau(x)';
  }

  @override
  String get createServerPlaylistFailed =>
      'Échec de la création de la playlist sur le serveur';

  @override
  String errorCreatingPlaylist(String error) {
    return 'Erreur lors de la création de la playlist : $error';
  }

  @override
  String get noServerPlaylistsFound => 'Aucune playlist de serveur trouvée';

  @override
  String get download => 'Télécharger';

  @override
  String get resume => 'Reprendre';

  @override
  String get remove => 'Supprimer';

  @override
  String get refresh => 'Actualiser';

  @override
  String get copyFilePath => 'Copier le chemin du fichier';

  @override
  String get openFolder => 'Ouvrir le dossier';

  @override
  String get copyFolderName => 'Copier le nom du dossier';

  @override
  String get copyFolderPath => 'Copier le chemin du dossier';

  @override
  String errorWithMessage(String error) {
    return 'Erreur : $error';
  }

  @override
  String get importPlaylist => 'Importer une liste de lecture';

  @override
  String get exportPlaylist => 'Exporter la liste de lecture';

  @override
  String get exportPlaylistAsM3u => 'Exporter en M3U';

  @override
  String importPlaylistSuccess(String name, int count) {
    return 'Liste de lecture \"$name\" importée avec succès ($count morceaux)';
  }

  @override
  String get exportPlaylistSuccess => 'Liste de lecture exportée avec succès';

  @override
  String importPlaylistFailed(String error) {
    return 'Échec de l\'importation de la liste: $error';
  }

  @override
  String exportPlaylistFailed(String error) {
    return 'Échec de l\'exportation de la liste: $error';
  }

  @override
  String get noSongsInPlaylist => 'Aucun morceau dans la liste de lecture';

  @override
  String get sendPlaylistsToDeviceAction => 'Envoyer des listes à l\'appareil';

  @override
  String get selectPlaylistsToSend => 'Sélectionner les listes à envoyer';

  @override
  String sendPlaylistsSuccess(int count) {
    return '$count liste(s) envoyée(s) avec succès';
  }

  @override
  String receivePlaylistsSuccess(int count) {
    return '$count liste(s) reçue(s) avec succès';
  }

  @override
  String sendPlaylistsFailed(String error) {
    return 'Échec de l\'envoi des listes : $error';
  }

  @override
  String syncingPlaylistsToDevice(String device) {
    return 'Envoi des listes à « $device »...';
  }

  @override
  String get incomingPlaylistImportTitle =>
      'Demande de partage de listes de lecture';

  @override
  String incomingPlaylistImportFrom(
    String senderName,
    int count,
    int songsCount,
  ) {
    return 'L\'appareil « $senderName » souhaite vous envoyer $count listes ($songsCount morceaux).';
  }

  @override
  String get noPlaylistsAvailable => 'Aucune liste disponible';

  @override
  String get playlistRequestRejected => 'La demande de listes a été refusée';

  @override
  String get windowsAudioOutputTitle => 'Mode de sortie audio (Windows)';

  @override
  String get windowsAudioOutputDescription =>
      'Sélectionnez le mode partagé ou le mode exclusif WASAPI (le mode exclusif contourne le mixeur audio Windows pour une sortie haute fidélité bit-perfect).';

  @override
  String get audioOutputModeShared => 'Mode partagé standard';

  @override
  String get audioOutputModeExclusive => 'Mode exclusif WASAPI (Bit-Perfect)';

  @override
  String get audioOutputDeviceTitle => 'Périphérique de sortie audio';

  @override
  String get audioOutputDeviceDefault =>
      'Périphérique audio par défaut du système';

  @override
  String get wasapiBitPerfectTitle =>
      'Ajustement automatique du taux d\'échantillonnage (Bit-Perfect)';

  @override
  String get wasapiBitPerfectDescription =>
      'Configure automatiquement le taux d\'échantillonnage matériel du DAC pour correspondre aux pistes sans rééchantillonnage.';

  @override
  String get wasapiReleaseOnPauseTitle =>
      'Libérer le périphérique lors de la pause';

  @override
  String get wasapiReleaseOnPauseDescription =>
      'Libère temporairement le point de sortie audio lors de la pause pour permettre à d\'autres applications de diffuser du son.';

  @override
  String get activeHardwareFormatTitle => 'Format matériel actif';

  @override
  String get activeHardwareFormatDescription =>
      'Taux d\'échantillonnage et profondeur de bits actifs du DAC';

  @override
  String get activeHardwareBitPerfectBadge => 'Bit-Perfect Direct';

  @override
  String get exclusiveModeTitle => 'Mode exclusif';

  @override
  String get exclusiveModeTooltip =>
      'Le mode exclusif WASAPI est actif (périphérique audio réservé exclusivement)';

  @override
  String get toggleWasapiExclusive => 'Basculer le mode exclusif WASAPI';

  @override
  String get toggleWasapiExclusiveDescription =>
      'Basculer rapidement entre la sortie audio exclusive WASAPI et la sortie partagée (Windows)';

  @override
  String get wasapiExclusiveShortcutTitle => 'Raccourci de basculement rapide';

  @override
  String get wasapiExclusiveShortcutDescription =>
      'Utilisez un raccourci pour basculer rapidement entre le mode exclusif et le mode partagé';

  @override
  String get wasapiExclusiveEnabledNotice => 'Mode exclusif WASAPI activé';

  @override
  String get audioSharedModeEnabledNotice => 'Passé en mode audio partagé';

  @override
  String get editShortcutTitle => 'Modifier le raccourci';

  @override
  String get nonRecommendedModelWarningTitle =>
      'Avis sur le modèle non recommandé';

  @override
  String nonRecommendedModelWarningMessage(
    String currentModel,
    String recommendedModel,
  ) {
    return 'Le modèle actuel de génération de paroles est \"$currentModel\", mais \"$recommendedModel\" est recommandé. Les modèles non recommandés peuvent produire des paroles inexactes ou des horodatages décalés. Souhaitez-vous passer au modèle recommandé ?';
  }

  @override
  String get switchAndGenerate => 'Passer au recommandé';

  @override
  String get continueGeneration => 'Continuer';

  @override
  String get abortGeneration => 'Abandonner';

  @override
  String get doNotShowAgain => 'Ne plus afficher';

  @override
  String get proxySettingsTitle => 'Proxy réseau';

  @override
  String get proxySettingsDescription =>
      'Configurer le serveur proxy pour les requêtes réseau, les pochettes et le streaming audio';

  @override
  String get proxyMode => 'Mode proxy';

  @override
  String get proxyModeSystem => 'Suivre le système';

  @override
  String get proxyModeSystemDesc =>
      'Détecter automatiquement les paramètres de proxy du système d\'exploitation';

  @override
  String get proxyModeDirect => 'Direct (aucun proxy)';

  @override
  String get proxyModeDirectDesc =>
      'Se connecter directement au réseau sans passer par un proxy';

  @override
  String get proxyModeCustom => 'Proxy personnalisé';

  @override
  String get proxyModeCustomDesc =>
      'Spécifier manuellement l\'adresse et le port du serveur proxy HTTP';

  @override
  String get proxyHost => 'Adresse du serveur proxy';

  @override
  String get proxyHostHint => 'ex. 127.0.0.1 ou proxy.example.com';

  @override
  String get proxyPort => 'Port du proxy';

  @override
  String get proxyPortHint => 'ex. 7890';

  @override
  String get proxyBypass => 'Ignorer le proxy pour (liste blanche)';

  @override
  String get proxyBypassHint =>
      'Séparé par une virgule ou un point-virgule, ex. localhost, 127.0.0.1, <local>';

  @override
  String get proxyTestConnection => 'Tester la connexion';

  @override
  String get proxyTestSuccess => 'Test de connexion au proxy réussi';

  @override
  String get proxyTestFailed => 'Échec du test de connexion au proxy';

  @override
  String get proxyHostPortInvalid =>
      'Veuillez entrer une adresse et un port de proxy valides';

  @override
  String get sortPlaylists => 'Trier les playlists';

  @override
  String get sortServerOrder => 'Ordre du serveur';

  @override
  String get sortRecentlyUpdated => 'Récemment mis à jour';

  @override
  String get sortRecentlyCreated => 'Récemment créé';

  @override
  String get sortCustom => 'Ordre personnalisé';

  @override
  String get addToMediaLibrary => 'Ajouter à la bibliothèque multimédia';

  @override
  String get removeFromMediaLibrary => 'Retirer de la bibliothèque multimédia';

  @override
  String get addedToMediaLibrary =>
      'Ajouté à la bibliothèque multimédia, analyse en arrière-plan...';

  @override
  String get removedFromMediaLibrary => 'Retiré de la bibliothèque multimédia';

  @override
  String get indexingRemoteFolders => 'Indexation des dossiers distants...';

  @override
  String get remoteMediaFolders => 'Dossiers réseau distants';

  @override
  String get remoteFolderAlreadyIndexed =>
      'Le dossier est déjà indexé dans la bibliothèque';

  @override
  String get remoteLibraryDisconnectConfirm =>
      'Se déconnecter de cette bibliothèque ? Une reconnexion sera nécessaire pour la rouvrir. La lecture n’est pas affectée.';

  @override
  String get remoteLibrary => 'Bibliothèque distante';

  @override
  String get remoteLibraryOverview => 'Aperçu';

  @override
  String get remoteLibraryBadge => 'Cloud';

  @override
  String get remoteLibraryTooltip =>
      'Depuis la bibliothèque multimédia distante';

  @override
  String get remoteSourceTitle => 'Source multimédia distante';

  @override
  String get remoteServer => 'Serveur';

  @override
  String get remoteChannel => 'Type de canal';

  @override
  String get remoteFolder => 'Dossier distant';

  @override
  String get remoteFilePath => 'Chemin distant';

  @override
  String get copyPath => 'Copier le chemin';

  @override
  String get pathCopied => 'Chemin copié dans le presse-papiers';

  @override
  String get viewInRemoteFolder => 'Afficher dans le dossier distant';

  @override
  String get remoteServerNotFound => 'Serveur multimédia associé introuvable';

  @override
  String get visualizerCapDropSpeed => 'Vitesse de chute des barres';

  @override
  String get desktopLyrics => 'Paroles sur le bureau';

  @override
  String get enableDesktopLyrics => 'Activer les paroles sur le bureau';

  @override
  String get enableDesktopLyricsDescription =>
      'Afficher des paroles flottantes translucides toujours au premier plan';

  @override
  String get desktopLyricsWaylandPinHint =>
      'En raison des restrictions de Wayland, l\'application ne peut pas maintenir la fenêtre au premier plan automatiquement. Appuyez sur Alt+Space pour ouvrir le menu de la fenêtre, ou activez « Toujours au premier plan » via le menu contextuel ou les paramètres système.';

  @override
  String get lockDesktopLyrics => 'Verrouiller la position des paroles';

  @override
  String get lockDesktopLyricsDescription =>
      'Verrouille la position de la fenêtre ; survolez pour afficher les commandes';

  @override
  String get desktopLyricsShowTranslation =>
      'Afficher la traduction / paroles sur deux lignes';

  @override
  String get desktopLyricsShowTranslationDescription =>
      'Si le morceau a une traduction, afficher les deux lignes simultanément';

  @override
  String get desktopLyricsShowBackground => 'Arrière-plan sombre permanent';

  @override
  String get desktopLyricsShowBackgroundDescription =>
      'Affiche un fond de capsule translucide pour améliorer la lisibilité sur les fonds clairs';

  @override
  String desktopLyricsFontSize(int size) {
    return 'Taille de police des paroles ($size px)';
  }

  @override
  String get noTranslationAiPrompt =>
      'Aucune traduction disponible pour ce morceau. Générer la traduction avec l\'IA ?';

  @override
  String get noKaraokeAiPrompt =>
      'Ce morceau n\'a pas de paroles mot à mot. Les convertir en karaoké mot à mot avec l\'IA ?';

  @override
  String get wordByWordLyricsEnabled => 'Paroles mot à mot activées';

  @override
  String get wordByWordLyricsDisabled => 'Paroles mot à mot désactivées';

  @override
  String get ignoreSslDescription =>
      'Pour les certificats SSL auto-signés ou internes';

  @override
  String get copyCoverFailed => 'Échec de la copie de la pochette';

  @override
  String get folderIsEmpty => 'Le dossier est vide';

  @override
  String get openDesktopLyrics => 'Ouvrir les paroles sur le bureau';

  @override
  String get closeDesktopLyrics => 'Fermer les paroles sur le bureau';

  @override
  String get unlockDesktopLyrics =>
      'Déverrouiller les paroles sur le bureau (activer le déplacement)';

  @override
  String get lockDesktopLyricsTray =>
      'Verrouiller les paroles sur le bureau (position fixe)';

  @override
  String get msStoreLaunchFailed =>
      'Échec du lancement du Microsoft Store. Veuillez rechercher et acheter dans le Store.';

  @override
  String get storeConnectFailed =>
      'Impossible de se connecter au magasin d\'applications. Veuillez vérifier le réseau et réessayer.';

  @override
  String get msStoreSyncSuccess =>
      'État de l\'achat et de la licence Microsoft Store synchronisé';

  @override
  String get allProFeaturesUnlocked =>
      'Aucun échange requis pour la version actuelle. Toutes les fonctionnalités Pro sont débloquées.';

  @override
  String get cannotConnectToMediaServer =>
      'Impossible de se connecter au serveur multimédia. Veuillez vérifier si le service est actif.';

  @override
  String get playQueue => 'File de lecture';

  @override
  String get clearPlaybackQueue => 'Vider la file de lecture';

  @override
  String get confirmClearPlaybackQueue =>
      'Voulez-vous vraiment effacer tous les morceaux de la file d\'attente ?';

  @override
  String get exitMultiSelect => 'Quitter la sélection multiple';

  @override
  String selectedItemsCount(Object count) {
    return '$count sélectionnés';
  }

  @override
  String removeFromQueueWithCount(Object count) {
    return 'Retirer de la file ($count morceaux)';
  }

  @override
  String get cancelSelection => 'Désélectionner';

  @override
  String get multiSelect => 'Sélection multiple';

  @override
  String get create => 'Créer';

  @override
  String get moreOptions => 'Plus d\'options';

  @override
  String get detachToStandaloneWindow =>
      'Détacher dans une fenêtre indépendante';

  @override
  String get closeDrawer => 'Fermer le volet';

  @override
  String get queueEmptyDragHint =>
      'Glissez des morceaux ici depuis la bibliothèque, les dossiers ou les listes';

  @override
  String get appendToQueueEnd => 'Ajouter à la fin de la file';

  @override
  String addedSongsToQueueEnd(Object count) {
    return '$count morceaux ajoutés à la fin de la file';
  }

  @override
  String playlistSongsCleared(Object name) {
    return '\"$name\" vidé';
  }

  @override
  String playlistDeletedWithName(Object name) {
    return 'Liste de lecture \"$name\" supprimée';
  }

  @override
  String get clearSongs => 'Effacer les morceaux';

  @override
  String get playlistEmptyDragHint =>
      'Glissez des morceaux depuis la bibliothèque\nou directement des fichiers audio locaux ici';

  @override
  String get standaloneQueueWindowTitle => 'File de lecture & Listes - Vynody';

  @override
  String get standaloneQueueManagerTitle => 'File de lecture - Vynody';

  @override
  String get dockBackToMainWindow => 'Rattacher à la fenêtre principale';

  @override
  String get unpin => 'Détacher du premier plan';

  @override
  String get playNow => 'Lire maintenant';

  @override
  String get standalonePlaylistDragHint =>
      'Glissez directement des fichiers audio locaux ici pour les ajouter';

  @override
  String get standaloneQueueDragHint =>
      'Glissez des morceaux ici depuis la bibliothèque, les dossiers ou l\'extérieur';

  @override
  String get closeStandaloneQueue => 'Fermer la file de lecture indépendante';

  @override
  String get collapsePlayQueue => 'Réduire la file de lecture';

  @override
  String get expandPlayQueue => 'Déployer la file de lecture';

  @override
  String get enableLyricsTranslation => 'Activer la traduction des paroles';

  @override
  String get disableLyricsTranslation => 'Désactiver la traduction des paroles';

  @override
  String get generateLyricsTranslation => 'Générer la traduction des paroles';

  @override
  String get enableWordByWordLyrics => 'Activer les paroles mot à mot';

  @override
  String get disableWordByWordLyrics => 'Désactiver les paroles mot à mot';

  @override
  String get generateWordByWordLyrics => 'Générer les paroles mot à mot';

  @override
  String get lyricsTranslationEnabled => 'Traduction des paroles activée';

  @override
  String get lyricsTranslationDisabled => 'Traduction des paroles désactivée';

  @override
  String get enableDescending => 'Activer l\'ordre décroissant';

  @override
  String get currentlyDescending => 'Actuellement trié par ordre décroissant';

  @override
  String get currentlyAscending => 'Actuellement trié par ordre croissant';

  @override
  String get librarySourceFilterTitle =>
      'Filtre des sources de la bibliothèque';

  @override
  String get librarySourceAll => 'Toute la musique';

  @override
  String get librarySourceAllDescription =>
      'Inclut la musique locale et tous les morceaux distants indexés';

  @override
  String get librarySourceLocalOnly => 'Appareil local uniquement';

  @override
  String get librarySourceLocalOnlyDescription =>
      'Affiche uniquement la musique stockée sur cet appareil';

  @override
  String get librarySourceIndexedRemote => 'Serveurs distants indexés';

  @override
  String get visualizerStyle => 'Style de spectre';

  @override
  String get visualizerStyleBars => 'Barres classiques';

  @override
  String get visualizerStyleSmoothWave => 'Onde fluide';

  @override
  String get visualizerStyleFloatingBars => 'Capsules flottantes';

  @override
  String get visualizerStyleRadial => 'Halo radial';

  @override
  String get visualizerStyleMatrix => 'Matrice néon';

  @override
  String get visualizerStyleMirroredWave => 'Onde miroir';

  @override
  String get replaceButton => 'Remplacer le bouton';

  @override
  String selectedArtistsWithTotalSongs(Object artistCount, Object songCount) {
    return '$artistCount artistes sélectionnés ($songCount morceaux)';
  }

  @override
  String get jellyfinAlbum => 'Album Jellyfin';

  @override
  String get navidromeAlbum => 'Album Navidrome';

  @override
  String get jellyfinArtist => 'Artiste Jellyfin';

  @override
  String get navidromeArtist => 'Artiste Navidrome';

  @override
  String get jellyfinPlaylist => 'Liste de lecture Jellyfin';

  @override
  String get navidromePlaylist => 'Liste de lecture Navidrome';

  @override
  String get unknownPlaylist => 'Liste de lecture inconnue';

  @override
  String get loadingServerPlaylists => 'Chargement des listes du serveur...';

  @override
  String get jellyfinMediaDeletionPermissionHint =>
      ' (Vérifiez si l\'utilisateur Jellyfin a la permission \"Autoriser la suppression de médias\")';

  @override
  String get trialResetDialogTitle => 'Période d\'essai réinitialisée';

  @override
  String trialResetDialogSubtitle(Object days) {
    return 'Essai Pro complet de $days jours restauré';
  }

  @override
  String trialResetDialogMessage(Object days) {
    return 'En raison de problèmes dans les versions précédentes, nous avons réinitialisé votre période d\'essai Pro de $days jours. Toutes les fonctionnalités premium sont à nouveau actives. Merci pour votre patience et votre soutien !';
  }

  @override
  String get trialResetDialogButton => 'Commencer';

  @override
  String get eqClippingWarning =>
      'Volume trop élevé. Réduisez le gain du préampli pour éviter la saturation.';

  @override
  String get eqAutoPreamp => 'Préampli auto';

  @override
  String get eqAutoPreampTooltip =>
      'Réduire automatiquement le gain du préampli pour éviter la saturation';

  @override
  String get lyricsTimelineTitle => 'Historique des paroles';

  @override
  String lyricsTimelineSubtitle(int count) {
    return 'Conserve jusqu\'à $count instantanés de modification récents pour comparer et restaurer à tout moment';
  }

  @override
  String get lyricsTimelineMaxHistoryLabel =>
      'Limite d\'historique des paroles';

  @override
  String get lyricsTimelineMaxHistoryDescription =>
      'Nombre maximal de versions d\'historique conservées par chanson (jusqu\'à 50)';

  @override
  String lyricsTimelineMaxHistoryCountOption(int count) {
    return '$count enregistrements';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionDefault(int count) {
    return '$count enregistrements (par défaut)';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionMax(int count) {
    return '$count enregistrements (max)';
  }

  @override
  String get restoreThisVersion => 'Restaurer cette version';

  @override
  String get noTimelineHistory => 'Aucun historique de modification';

  @override
  String get noTimelineHistoryHint =>
      'Les instantanés seront automatiquement enregistrés ici lorsque vous modifiez, ajustez le timing ou importez des paroles';

  @override
  String get currentVersion => 'Version actuelle';

  @override
  String get timelineActionManualEdit => 'Modification manuelle';

  @override
  String get timelineActionTimelineAdjust => 'Ajustement du timing';

  @override
  String get timelineActionOnlineMatch => 'Correspondance en ligne';

  @override
  String get timelineActionImportFile => 'Fichier importé';

  @override
  String get timelineActionAiGenerate => 'Généré par IA';

  @override
  String get timelineActionInitial => 'Paroles initiales';

  @override
  String get timelineActionRestore => 'Restauration';

  @override
  String get lyricsRestoredSuccess => 'Paroles restaurées avec succès';

  @override
  String get genres => 'Genres';

  @override
  String get viewGenreDetails => 'Voir les détails du genre';

  @override
  String get copyGenreName => 'Copier le nom du genre';

  @override
  String selectedGenresWithTotalSongs(Object genreCount, Object songCount) {
    return '$genreCount genres sélectionnés ($songCount morceaux)';
  }

  @override
  String get viewYearDetails => 'Voir les détails de l\'année';

  @override
  String get copyYearName => 'Copier l\'année';

  @override
  String get years => 'Années';

  @override
  String get unknownYear => 'Année inconnue';

  @override
  String selectedYearsWithTotalSongs(Object yearCount, Object songCount) {
    return '$yearCount années sélectionnées ($songCount morceaux)';
  }

  @override
  String get ratedSongs => 'Morceaux notés';

  @override
  String get thisWeekTop => 'Les plus écoutés cette semaine';

  @override
  String get thisWeekTopSubtitle =>
      'Titres les plus écoutés au cours des 7 derniers jours';

  @override
  String get thisWeekTopAlbumsSubtitle =>
      'Albums les plus écoutés au cours des 7 derniers jours';

  @override
  String get timeMachine => 'Machine à remonter le temps';

  @override
  String get timeMachineSubtitle => 'Redécouvrez vos anciens favoris';

  @override
  String get timeMachineSongsSubtitle =>
      'Redécouvrez vos anciens morceaux favoris';

  @override
  String get emptyTimeMachineSongs =>
      'Aucun ancien morceau favori à redécouvrir pour le moment';

  @override
  String get topRated => 'Les mieux notés';

  @override
  String get topRatedSubtitle => 'Votre collection 4-5 étoiles';

  @override
  String get emptyTimeMachine =>
      'Aucun ancien favori à redécouvrir pour le moment';

  @override
  String get emptyTopRated =>
      'Aucun morceau noté 4 à 5 étoiles pour l\'instant';

  @override
  String get emptyThisWeekTop => 'Aucun historique de lecture cette semaine';

  @override
  String get quickEntries => 'Accès rapide';

  @override
  String get viewAll => 'Tout afficher';

  @override
  String get ratedSongsSubtitle =>
      'Tous les morceaux notés de votre bibliothèque';

  @override
  String get emptyRatedSongs => 'Aucun morceau noté pour l\'instant';

  @override
  String get sortRating => 'Note';

  @override
  String get sortSongTitle => 'Titre du morceau';

  @override
  String get sortArtist => 'Artiste';

  @override
  String get sortByName => 'Nom';

  @override
  String get sortAlbumCount => 'Nombre d\'albums';

  @override
  String get allStars => 'Toutes les étoiles';

  @override
  String get homeTab => 'Bibliothèque';

  @override
  String get allPlaylists => 'Toutes les listes de lecture';

  @override
  String get viewPlaylistDetails => 'Afficher les détails de la playlist';

  @override
  String get lastFmSectionTitle => 'Last.fm';

  @override
  String get lastFmSectionDescription =>
      'Enregistrez vos écoutes sur votre compte Last.fm.';

  @override
  String get lastFmScrobblingEnabledTitle => 'Activer le scrobbling';

  @override
  String get lastFmScrobblingEnabledDescription =>
      'Les titres sont envoyés à Last.fm dès que le seuil d\'écoute est atteint.';

  @override
  String get lastFmScrobbleRemoteTitle => 'Inclure les bibliothèques distantes';

  @override
  String get lastFmScrobbleRemoteDescription =>
      'Envoie les titres de Subsonic, Jellyfin, WebDAV et SMB. Si votre serveur scrobble déjà vers Last.fm, les activer créera des doublons.';

  @override
  String get lastFmAccountTitle => 'Compte';

  @override
  String get lastFmNotConnected => 'Non connecté';

  @override
  String lastFmConnectedAs(Object username) {
    return 'Connecté en tant que $username';
  }

  @override
  String get lastFmConnect => 'Connecter Last.fm';

  @override
  String get lastFmCompleteAuthorization => 'J\'ai autorisé';

  @override
  String get lastFmDisconnect => 'Déconnecter';

  @override
  String get lastFmAuthorizationPending =>
      'La page d\'autorisation a été ouverte dans votre navigateur.';

  @override
  String get lastFmAuthorizationHint =>
      'Connectez-vous à Last.fm dans le navigateur et autorisez Vynody, puis revenez ici et appuyez sur « J\'ai autorisé ».';

  @override
  String get lastFmAuthorizationSuccess => 'Connecté à Last.fm.';

  @override
  String lastFmAuthorizationFailed(Object message) {
    return 'Échec de la connexion : $message';
  }

  @override
  String get lastFmOpenAuthorizationPage => 'Rouvrir la page d\'autorisation';

  @override
  String lastFmLastScrobble(Object time) {
    return 'Dernier envoi réussi : $time';
  }

  @override
  String get lastFmNeverScrobbled => 'Aucune écoute envoyée pour l\'instant';

  @override
  String lastFmPendingCount(Object count) {
    return '$count en attente d\'envoi';
  }

  @override
  String get lastFmCredentialsMissing =>
      'Cette version n\'inclut pas les identifiants Last.fm ; le scrobbling est donc indisponible.';

  @override
  String lanSyncLyricsReceived(int added, int updated, int skipped) {
    return 'Paroles synchronisées : $added ajoutées, $updated mises à jour, $skipped ignorées';
  }

  @override
  String lanSyncLyricsSent(int count) {
    return 'Paroles envoyées : $count titres';
  }

  @override
  String lanSyncLyricsSyncResult(
    int matched,
    int added,
    int updated,
    int skipped,
  ) {
    return 'Synchronisation terminée : $matched correspondances, $added ajoutées, $updated mises à jour, $skipped ignorées';
  }

  @override
  String lanSyncPlaylistsReceived(int playlists, int songs) {
    return '$playlists liste(s) reçue(s), $songs titre(s)';
  }

  @override
  String lanSyncPlaylistsReceivedPartial(
    int playlists,
    int songs,
    int missing,
  ) {
    return '$playlists liste(s) reçue(s), $songs titre(s), $missing sans correspondance';
  }

  @override
  String lanSyncPlaylistsSent(int playlists, int songs) {
    return '$playlists liste(s) envoyée(s), $songs titre(s)';
  }

  @override
  String lanSyncErrorStatus(int status) {
    return 'L\'autre appareil a renvoyé une erreur (HTTP $status)';
  }

  @override
  String get lanSyncErrorTimeout =>
      'Délai de connexion dépassé. Vérifiez que les deux appareils sont sur le même réseau.';

  @override
  String get lanSyncErrorNetwork => 'Impossible de se connecter à l\'appareil';

  @override
  String lanSyncPlaylistsAmbiguous(int count) {
    return '$count titre(s) avaient plusieurs candidats ; le plus probable a été retenu';
  }

  @override
  String get lanSyncErrorBusy =>
      'Une synchronisation avec cet appareil est déjà en cours';

  @override
  String get lanSyncErrorSessionExpired =>
      'La session de transfert a expiré. Réessayez.';

  @override
  String get lanSyncProgressPreparing =>
      'Préparation des éléments à synchroniser…';

  @override
  String get lanSyncProgressTransferring => 'Transfert en cours';

  @override
  String get lanSyncProgressImporting => 'Importation en cours';

  @override
  String get lanSyncProgressIngesting => 'Ajout à la bibliothèque…';

  @override
  String lanSyncProgressCount(int processed, int total) {
    return '$processed/$total';
  }

  @override
  String get lanSyncCancel => 'Annuler';

  @override
  String get lanSyncCancelling => 'Annulation…';

  @override
  String get lanSyncCancelled => 'Synchronisation annulée';

  @override
  String lanSyncSendingTo(String device) {
    return 'Envoi vers $device';
  }

  @override
  String lanSyncReceivingFrom(String device) {
    return 'Réception depuis $device';
  }

  @override
  String get lanSyncResultTitle => 'Synchronisation terminée';

  @override
  String get lanSyncResultPlaylists => 'Listes de lecture';

  @override
  String get lanSyncResultAdded => 'Ajoutés';

  @override
  String get lanSyncResultUpdated => 'Mis à jour';

  @override
  String get lanSyncResultSkipped => 'Ignorés';

  @override
  String get lanSyncResultMissing => 'Sans correspondance';

  @override
  String get lanSyncResultAmbiguous => 'Plusieurs correspondances';

  @override
  String lanSyncResultMoreSamples(int count) {
    return '$count de plus…';
  }

  @override
  String get lanSyncViewDetails => 'Voir les détails';

  @override
  String get lanSyncLastSync => 'Dernière synchronisation';

  @override
  String get lanSyncLastSyncNever =>
      'Cet appareil n\'a pas encore été synchronisé';

  @override
  String get animationsAndEffectsGroup => 'Animations et effets';

  @override
  String get playingIndicatorAnimation =>
      'Animation de l\'indicateur de lecture';

  @override
  String get playingIndicatorAnimationDescription =>
      'Désactivée : le morceau en cours affiche une icône statique pause ou lecture au lieu de l’égaliseur animé.';

  @override
  String get miniPlayerSpectrum => 'Spectre du mini lecteur';

  @override
  String get miniPlayerSpectrumDescription =>
      'Désactivé : le spectre FFT derrière le mini lecteur de la barre flottante est masqué.';

  @override
  String get blurEffect => 'Effets de verre dépoli et de flou';

  @override
  String get blurEffectDescription =>
      'Utilise le flou d\'arrière-plan sur le dock, les dialogues et les panneaux. Désactiver réduit la charge GPU et fluidifie l\'affichage.';

  @override
  String get lyricsBlurEffect => 'Effet de flou des paroles';

  @override
  String get lyricsBlurEffectDescription =>
      'Applique un flou gaussien aux lignes non actives en mode paroles.';

  @override
  String get searchResultsCurrentFolder => 'Dossier actuel et sous-dossiers';

  @override
  String get searchResultsGlobal => 'Résultats globaux';

  @override
  String get searchResultsFolders => 'Dossiers correspondants';

  @override
  String get searchResultsSongs => 'Chansons correspondantes';

  @override
  String get remoteSearchCachedTitle => 'Éléments en cache';

  @override
  String get remoteSearchDeepAction =>
      'Recherche approfondie sur le serveur distant';

  @override
  String get remoteSearchDeepSearching =>
      'Recherche approfondie dans le répertoire distant...';

  @override
  String get remoteSearchDeepStop => 'Arrêter la recherche';

  @override
  String get remoteSearchDeepCompleted => 'Recherche approfondie terminée';

  @override
  String get searchFolderHint => 'Rechercher des chansons ou des dossiers...';

  @override
  String get spatialAudio => 'Audio spatial';

  @override
  String get spatialAudioOff => 'Désactivé';

  @override
  String get spatialAudioConcertHall => 'Salle de concert';

  @override
  String get spatialAudioNaturalEcho => 'Écho léger';

  @override
  String get spatialAudioOffDescription =>
      'Son d\'origine sans réverbération spatiale';

  @override
  String get spatialAudioConcertHallDescription =>
      'Scène sonore ample et immersive d\'une salle de concert';

  @override
  String get spatialAudioNaturalEchoDescription =>
      'Écho subtil et naturel préservant les détails d\'origine';

  @override
  String get proFeatureUsbAudioExclusiveTitle => 'Mode exclusif USB DAC';

  @override
  String get proFeatureUsbAudioExclusiveDesc =>
      'Contourne le rééchantillonnage système d\'Android et envoie le flux PCM directement vers un DAC USB externe';

  @override
  String get androidUsbAudioTitle => 'Sortie audio USB';

  @override
  String get androidUsbAudioDescription =>
      'Contourne le mixeur audio Android et envoie directement le PCM vers un DAC USB externe. Les autres applications seront coupées pendant l\'activation.';

  @override
  String get androidUsbExclusiveModeTitle => 'Mode exclusif USB';

  @override
  String get androidUsbExclusiveModeDescription =>
      'Prend le contrôle exclusif du DAC USB connecté pour une sortie matérielle bit-perfect';

  @override
  String get androidUsbDeviceTitle => 'Périphérique audio USB';

  @override
  String get androidUsbNoDeviceDetected =>
      'Aucun périphérique audio USB détecté. Connectez un DAC USB puis actualisez.';

  @override
  String get androidUsbRefreshDevices => 'Actualiser les périphériques';

  @override
  String get androidUsbExclusiveDetachedNotice =>
      'Périphérique audio USB déconnecté. Sortie audio système rétablie.';

  @override
  String get androidUsbExclusiveBadgeTooltip =>
      'Mode exclusif USB actif (appuyez pour ouvrir les paramètres audio)';

  @override
  String get androidUsbExclusiveEffectsDisabledBanner =>
      'Le mode exclusif USB DAC (bit-perfect) est actif. Les effets sonores et la vitesse de lecture sont désactivés.';

  @override
  String get androidUsbExclusiveEffectsDisabledStatus =>
      'Indisponible en mode exclusif USB DAC';

  @override
  String get androidUsbExclusiveFadeDisabledHint =>
      'Les effets de fondu audio sont automatiquement désactivés en mode exclusif USB DAC';

  @override
  String get applyCoverToDirectorySongs =>
      'Appliquer la pochette à tous les titres du même dossier';

  @override
  String applyCoverToDirectoryEligibleHint(Object album, Object count) {
    return '$count pistes de ce dossier partagent « $album » ; seule la pochette sera mise à jour';
  }

  @override
  String get applyCoverToDirectoryExternalHint =>
      'Indisponible pour les titres ouverts externement ou hors bibliothèque';

  @override
  String get applyCoverToDirectorySingleTrackHint =>
      'Aucune autre piste dans le même dossier';

  @override
  String get applyCoverToDirectoryAlbumMismatchHint =>
      'Désactivé car les titres de ce dossier ont des noms d\'album différents ou vides';

  @override
  String tagCompletionSuccessWithDirectoryCover(Object count) {
    return 'Étiquettes complétées et enregistrées ; pochette appliquée à $count pistes du dossier';
  }

  @override
  String get smbShareLabel => 'Dossier partagé / Share (Optionnel)';

  @override
  String get smbShareHint =>
      'ex. music (laisser vide pour parcourir les partages)';

  @override
  String get smbDomainLabel => 'Groupe de travail / Domaine (Optionnel)';

  @override
  String get detectedSharesHint =>
      'Dossiers partagés détectés (appuyer pour remplir) :';

  @override
  String get noDirectoriesAddedTitle => 'Aucun dossier ajouté pour le moment';

  @override
  String get noDirectoriesAddedDesc =>
      'Vous n\'avez pas encore ajouté de dossier racine musical. Entrer dans l\'application et les ajouter plus tard ?';

  @override
  String get exploreAppFirst => 'Explorer d\'abord';

  @override
  String get selectFoldersToScan =>
      'Sélectionner les dossiers musicaux à analyser';

  @override
  String get noRootFoldersSelected => 'Aucun dossier racine sélectionné';

  @override
  String get tapAddFolderTip =>
      'Appuyez sur le bouton ci-dessous pour ajouter vos dossiers musicaux locaux';

  @override
  String get addFolder => 'Dossier local';

  @override
  String get saveAndScan => 'Enregistrer et analyser';

  @override
  String get filterBySource => 'Filtrer par source';

  @override
  String get collapsePlaybackTip =>
      'Glisser vers le bas ou appuyer pour réduire';

  @override
  String get collapsePlayback => 'Réduire la lecture';

  @override
  String get loadingPlaylistTracks => 'Chargement des pistes de la playlist...';

  @override
  String get loadingRemoteLibrary =>
      'Chargement de la bibliothèque distante...';

  @override
  String get noIndexedRemoteFolders => 'Aucun dossier distant indexé';

  @override
  String get noIndexedRemoteFoldersDesc =>
      'Faites un clic droit ou sélectionnez plusieurs dossiers dans le navigateur SMB / WebDAV pour les ajouter à la médiathèque.';

  @override
  String get miniMode => 'Mode mini';

  @override
  String errorLoadingServers(String error) {
    return 'Erreur lors du chargement des serveurs : $error';
  }

  @override
  String userLabel(String username) {
    return 'Utilisateur : $username';
  }

  @override
  String get anonymousUser => 'Anonyme';

  @override
  String get transcodeBitrateRaw => 'Brut (Sans transcodage)';

  @override
  String get transcodeBitrate320 => '320 kbps (Haute qualité)';

  @override
  String get transcodeBitrate192 => '192 kbps (Standard)';

  @override
  String get transcodeBitrate128 => '128 kbps (Faible bande passante)';

  @override
  String songsFoundCount(int count) {
    return 'Titres trouvés : $count';
  }

  @override
  String autoDetectedPath(String path) {
    return 'Chemin détecté automatiquement : $path';
  }

  @override
  String get directoryNotSelected => 'Non sélectionné';

  @override
  String errorWithDetails(String error) {
    return 'Erreur : $error';
  }

  @override
  String get renamePlaylistFailed =>
      'Échec du renommage de la liste de lecture';

  @override
  String get emptyParen => '(Vide)';

  @override
  String lyricsLinesCount(int count) {
    return '$count lignes';
  }

  @override
  String timelineOffsetMs(String offset) {
    return 'Décalage : ${offset}ms';
  }

  @override
  String get smbConnectedNoShares =>
      'Connexion réussie, mais aucun dossier partagé trouvé.';

  @override
  String smbConnectedFoundShares(int count) {
    return 'Connexion réussie ! $count dossier(s) partagé(s) trouvé(s).';
  }

  @override
  String get loudnessNormalizationGroup => 'Normalisation du volume sonore';

  @override
  String get loudnessNormalizationTitle => 'Normaliser le volume des pistes';

  @override
  String get loudnessNormalizationDescription =>
      'Équilibre automatiquement le volume sonore entre les pistes selon les normes ITU-R BS.1770 / ReplayGain.';

  @override
  String get loudnessNormalizationModeLabel => 'Mode de normalisation';

  @override
  String get loudnessModeTrack => 'Piste';

  @override
  String get loudnessModeAlbum => 'Album';

  @override
  String get loudnessTargetLufsLabel => 'Volume cible';

  @override
  String get loudnessClippingProtectionTitle =>
      'Protection contre l\'écrêtage (True Peak)';

  @override
  String get loudnessClippingProtectionDescription =>
      'Plafonne le gain positif à -1,0 dBTP selon le pic réel mesuré pour éviter toute distorsion.';

  @override
  String get loudnessMultithreadedAnalysisTitle => 'Analyse multithread';

  @override
  String get loudnessMultithreadedAnalysisDescription =>
      'Utilise automatiquement plusieurs threads de travail selon le nombre de cœurs CPU pour accélérer l\'analyse de sonie. Peut augmenter l\'utilisation du CPU et les E/S disque.';

  @override
  String get loudnessBackfillButton =>
      'Analyser les données de volume manquantes';

  @override
  String get loudnessBackfillStopButton => 'Arrêter l\'analyse';

  @override
  String get loudnessBackfillStopping => 'Arrêt en cours...';

  @override
  String loudnessBackfillProgress(int analyzed, int total) {
    return 'Données de volume prêtes : $analyzed / $total pistes locales';
  }

  @override
  String loudnessBackfillRunningDetail(String name, int completed) {
    return 'Analyse : $name ($completed terminées)';
  }

  @override
  String loudnessBackfillFailedSummary(int failed) {
    return '$failed pistes locales ont été ignorées en raison de fichiers manquants ou d\'erreurs de décodage';
  }

  @override
  String loudnessBackfillLastError(String error) {
    return 'Dernière erreur : $error';
  }

  @override
  String loudnessBackfillRetryFailedButton(int count) {
    return 'Réessayer les échecs ($count)';
  }

  @override
  String get serverTypeMediaLibrary => 'Médiathèque';

  @override
  String get serverTypeRemoteDirectory => 'Répertoire distant';

  @override
  String serverTypeMismatchWarning(String detectedType, String selectedType) {
    return 'Le serveur détecté est $detectedType, mais $selectedType est actuellement sélectionné.';
  }

  @override
  String switchToServerType(String type) {
    return 'Basculer vers $type';
  }

  @override
  String cueFilesSectionTitle(int count) {
    return 'Fichiers CUE ($count)';
  }

  @override
  String get cueParseAction => 'Analyser';

  @override
  String get cueDialogTitle => 'Analyse et découpage CUE';

  @override
  String get cueTextEncoding => 'Encodage du texte';

  @override
  String get cueEncodingAuto => 'Détection automatique';

  @override
  String cueDetectedEncodingHint(String encoding) {
    return 'Détecté : $encoding';
  }

  @override
  String get cueSourceAudio => 'Audio source';

  @override
  String get cueSourceAudioMissing => 'Fichier audio correspondant introuvable';

  @override
  String cueSourceAudioFallbackHint(String fileName) {
    return 'Associé par nom de fichier : $fileName';
  }

  @override
  String get cueSelectSourceAudio => 'Sélectionner un fichier audio';

  @override
  String cueTracksSelected(int selected, int total) {
    return '$selected / $total pistes sélectionnées';
  }

  @override
  String get cueSelectAllTracks => 'Tout sélectionner';

  @override
  String get cueDeselectAllTracks => 'Tout désélectionner';

  @override
  String get cueEditTrackTooltip => 'Modifier les infos de la piste';

  @override
  String get cueCreateAlbumSubfolder => 'Créer un sous-dossier d\'album';

  @override
  String get cueCopyCoverArt => 'Conserver la pochette d\'album';

  @override
  String get cueKeepOriginalHint =>
      'Le fichier CUE d\'origine et les fichiers audio source seront conservés intacts.';

  @override
  String get cueStartSplit => 'Démarrer le découpage';

  @override
  String cueSplittingProgress(int current, int total) {
    return 'Découpage $current/$total';
  }

  @override
  String cueSplitCompleted(int count) {
    return 'Découpage terminé : $count pistes exportées';
  }

  @override
  String cueSplitCompletedWithFailures(int success, int failed) {
    return '$success pistes exportées, $failed échec(s)';
  }

  @override
  String cueSplitCancelled(int count) {
    return 'Découpage annulé ($count exportée(s))';
  }

  @override
  String get cueNoTracksFound =>
      'Aucune piste audio valide trouvée dans ce fichier CUE';

  @override
  String get cueLoadFailed =>
      'Échec de la lecture ou de l\'analyse du fichier CUE';

  @override
  String get cueUnknownAlbum => 'Album inconnu';

  @override
  String get cueUnknownArtist => 'Artiste inconnu';

  @override
  String get autoCheckUpdatesTitle =>
      'Rechercher des mises à jour au démarrage';

  @override
  String get autoCheckUpdatesDescription =>
      'Vérifier discrètement les nouvelles versions sans interrompre la lecture';

  @override
  String get ignoreThisVersion => 'Ignorer cette version';

  @override
  String get viewUpdate => 'Voir';

  @override
  String updateAvailableToast(String version) {
    return 'Nouvelle version v$version disponible';
  }

  @override
  String updateAvailableBannerSubtitle(String currentVersion) {
    return 'Version actuelle v$currentVersion. Consultez la page des versions pour télécharger.';
  }

  @override
  String get includePrereleaseUpdatesTitle => 'Recevoir les mises à jour bêta';

  @override
  String get includePrereleaseUpdatesDescription =>
      'Découvrez en avant-première les prochaines fonctionnalités ; les préversions peuvent être moins stables.';

  @override
  String get enablePrereleaseDialogTitle =>
      'Activer le canal de mise à jour bêta';

  @override
  String get enablePrereleaseDialogContent =>
      'Les versions bêta contiennent des fonctionnalités et des modifications encore en cours de vérification et peuvent entraîner des problèmes inattendus. De plus, si une version bêta met à jour le schéma de la base de données locale, le retour direct à une version stable antérieure n\'est pas pris en charge. Souhaitez-vous activer les mises à jour bêta ?';

  @override
  String get enablePrereleaseConfirm => 'Activer';

  @override
  String get disablePrereleaseReturnToStableHint =>
      'Mises à jour bêta désactivées. Vous reviendrez automatiquement au canal stable lorsqu\'une version stable plus récente sera publiée.';

  @override
  String get betaReleaseBadge => 'Bêta';

  @override
  String betaUpdateAvailableToast(String version) {
    return 'Nouvelle version bêta v$version disponible';
  }

  @override
  String discNumberLabel(int number) {
    return 'Disque $number';
  }

  @override
  String discNumberLabelWithTotal(int number, int total) {
    return 'Disque $number/$total';
  }

  @override
  String get cloudBackupSectionTitle => 'Sauvegarde cloud';

  @override
  String get cloudBackupDescription =>
      'Sauvegardez vos paramètres, paroles et playlists dans votre propre dossier cloud.';

  @override
  String get cloudBackupStatusTitle => 'État de la sauvegarde';

  @override
  String get cloudBackupNoTargetTitle =>
      'Aucune cible de sauvegarde configurée';

  @override
  String get cloudBackupNoTargetSubtitle =>
      'Ajoutez une cible WebDAV ou SMB pour commencer la sauvegarde.';

  @override
  String cloudBackupLastBackup(String time, String target) {
    return 'Dernière sauvegarde : $time · $target';
  }

  @override
  String cloudBackupLastSummary(int settings, int lyrics, int playlists) {
    return '$settings paramètres · $lyrics paroles · $playlists playlists';
  }

  @override
  String get cloudBackupNeverBackedUp =>
      'Aucune sauvegarde sur la cible actuelle';

  @override
  String get cloudBackupBackupNow => 'Sauvegarder maintenant';

  @override
  String get cloudBackupAddTarget => 'Ajouter une cible de sauvegarde';

  @override
  String get cloudBackupScopeTitle => 'Contenu de la sauvegarde';

  @override
  String get cloudBackupScopeSettings => 'Paramètres';

  @override
  String get cloudBackupScopeSettingsDesc =>
      'Interface, lecture, audio et préférences IA des paroles ; exclut les clés API et les identifiants de compte';

  @override
  String get cloudBackupScopeLyrics => 'Paroles';

  @override
  String get cloudBackupScopeLyricsDesc =>
      'Cache des paroles et cache des traductions';

  @override
  String get cloudBackupScopePlaylists => 'Playlists';

  @override
  String get cloudBackupScopePlaylistsDesc =>
      'Toutes les playlists et les favoris ; les morceaux sont associés par métadonnées lors de la restauration';

  @override
  String cloudBackupSettingsCount(int count) {
    return '$count éléments';
  }

  @override
  String cloudBackupLyricsCount(int lyrics, int translations) {
    return '$lyrics paroles · $translations traductions';
  }

  @override
  String cloudBackupPlaylistsCount(int count) {
    return '$count playlists';
  }

  @override
  String get cloudBackupTargetsTitle => 'Cibles de sauvegarde';

  @override
  String get cloudBackupNoTargets =>
      'Aucune cible de sauvegarde pour le moment';

  @override
  String get cloudBackupActiveTag => 'Actuelle';

  @override
  String get cloudBackupTestConnection => 'Tester la connexion';

  @override
  String get cloudBackupEditTarget => 'Modifier';

  @override
  String get cloudBackupDeleteTarget => 'Supprimer';

  @override
  String get cloudBackupDeleteTargetConfirm =>
      'Supprimer cette cible de sauvegarde ? Les fichiers de sauvegarde déjà présents dans le cloud ne seront pas supprimés.';

  @override
  String get cloudBackupConnectionSuccess => 'Connexion réussie';

  @override
  String cloudBackupConnectionFailed(String error) {
    return 'Échec de la connexion : $error';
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
  String get cloudBackupComingSoon => 'Bientôt disponible';

  @override
  String get cloudBackupChooseType => 'Choisir un type de cible de sauvegarde';

  @override
  String get cloudBackupRestoreTitle => 'Restaurer depuis le cloud';

  @override
  String get cloudBackupRestoreDesc =>
      'Choisissez une sauvegarde, prévisualisez les changements et résolvez les conflits';

  @override
  String get cloudBackupHistoryTitle => 'Historique des sauvegardes';

  @override
  String get cloudBackupHistoryDesc =>
      'Consulter le résultat et la taille de la dernière sauvegarde';

  @override
  String get cloudBackupChooseBackup => 'Choisir la sauvegarde à restaurer';

  @override
  String get cloudBackupRestoreEmpty =>
      'Aucun fichier de sauvegarde dans le dossier cloud';

  @override
  String get cloudBackupPreviewTitle => 'Aperçu de la restauration';

  @override
  String cloudBackupPreviewSource(
    String device,
    String appVersion,
    String time,
  ) {
    return 'Source : $device · $appVersion · $time';
  }

  @override
  String cloudBackupPreviewSettings(int count) {
    return 'Paramètres : $count éléments seront écrits';
  }

  @override
  String cloudBackupPreviewLyrics(int added, int modified, int unchanged) {
    return 'Paroles : $added nouvelles, $modified modifiées, $unchanged inchangées';
  }

  @override
  String cloudBackupPreviewPlaylists(
    int count,
    int matched,
    int missing,
    int ambiguous,
  ) {
    return 'Playlists : $count ; $matched morceaux associés, $missing introuvables, $ambiguous ambigus';
  }

  @override
  String get cloudBackupPreviewNoScope =>
      'Cette sauvegarde ne contient aucune donnée restaurable';

  @override
  String get cloudBackupRestoreLyricsPolicy =>
      'Gestion des conflits de paroles';

  @override
  String get cloudBackupLyricsKeepLocal =>
      'Conserver les paroles locales existantes';

  @override
  String get cloudBackupLyricsPreferCloud =>
      'Remplacer les paroles locales par la sauvegarde';

  @override
  String get cloudBackupRestorePlaylistPolicy =>
      'Gestion des playlists homonymes';

  @override
  String get cloudBackupPlaylistMerge => 'Fusionner les morceaux';

  @override
  String get cloudBackupPlaylistOverwrite =>
      'Remplacer la playlist locale homonyme';

  @override
  String get cloudBackupPlaylistCopy => 'Enregistrer comme copie';

  @override
  String get cloudBackupRestoreConfirm => 'Lancer la restauration';

  @override
  String get cloudBackupCancel => 'Annuler';

  @override
  String get cloudBackupDone => 'Terminé';

  @override
  String get cloudBackupProgressBackup => 'Sauvegarde en cours…';

  @override
  String get cloudBackupProgressRestore => 'Restauration en cours…';

  @override
  String get cloudBackupProgressList => 'Lecture des sauvegardes cloud…';

  @override
  String get cloudBackupProgressDownload =>
      'Téléchargement et analyse de la sauvegarde…';

  @override
  String cloudBackupBackupSuccess(int settings, int lyrics, int playlists) {
    return 'Sauvegarde terminée : $settings paramètres, $lyrics paroles, $playlists playlists';
  }

  @override
  String cloudBackupBackupFailed(String error) {
    return 'Échec de la sauvegarde : $error';
  }

  @override
  String cloudBackupRestoreFailed(String error) {
    return 'Échec de la restauration : $error';
  }

  @override
  String get cloudBackupRestoreDoneTitle => 'Restauration terminée';

  @override
  String cloudBackupRestoreSettingsSummary(int count) {
    return '$count paramètres écrits';
  }

  @override
  String cloudBackupRestoreLyricsSummary(
    int added,
    int updated,
    int unchanged,
    int translations,
  ) {
    return 'Paroles : $added ajoutées, $updated mises à jour, $unchanged inchangées, $translations traductions écrites';
  }

  @override
  String cloudBackupRestorePlaylistsSummary(
    int created,
    int updated,
    int songsAdded,
    int missing,
    int ambiguous,
  ) {
    return 'Playlists : $created créées, $updated mises à jour, $songsAdded morceaux ajoutés, $missing introuvables, $ambiguous ambigus';
  }

  @override
  String get cloudBackupRestartNeeded =>
      'Certains paramètres prennent effet après le redémarrage de l’application.';

  @override
  String get cloudBackupMissingSamples => 'Morceaux non associés (exemple)';

  @override
  String get cloudBackupAmbiguousSamples => 'Morceaux ambigus (exemple)';

  @override
  String get cloudBackupNoScopeSelected =>
      'Sélectionnez au moins un contenu à sauvegarder';

  @override
  String get cloudBackupNoTargetSelected =>
      'Ajoutez et sélectionnez d’abord une cible de sauvegarde';

  @override
  String get cloudBackupTargetName => 'Nom';

  @override
  String get cloudBackupTargetUrl => 'Adresse du serveur';

  @override
  String get cloudBackupTargetUsername => 'Nom d’utilisateur';

  @override
  String get cloudBackupTargetPassword => 'Mot de passe';

  @override
  String get cloudBackupTargetShare => 'Nom du partage SMB';

  @override
  String get cloudBackupTargetRemoteDir => 'Répertoire distant';

  @override
  String get cloudBackupTargetIgnoreSsl =>
      'Ignorer les erreurs de certificat SSL';

  @override
  String get cloudBackupTargetTest => 'Tester la connexion';

  @override
  String get cloudBackupTargetSave => 'Sauvegarder';

  @override
  String get cloudBackupTargetRequired =>
      'Veuillez remplir les champs obligatoires';

  @override
  String get cloudBackupTargetSaved => 'Cible de sauvegarde enregistrée';

  @override
  String get cloudBackupTargetDeleted => 'Cible de sauvegarde supprimée';

  @override
  String cloudBackupTargetTestFailed(String error) {
    return 'Échec du test : $error';
  }

  @override
  String cloudBackupRemoteFileSize(String size, String time) {
    return '$size · $time';
  }

  @override
  String get updateNow => 'Mettre à jour';

  @override
  String get updateOnExit => 'Mettre à jour en quittant';

  @override
  String get updateRestartNow => 'Redémarrer et mettre à jour';

  @override
  String get updateScheduled =>
      'La mise à jour sera installée à la fermeture de Vynody. Réduire la fenêtre laisse l’application ouverte.';

  @override
  String get updateUnavailable =>
      'Mise à jour intégrée indisponible. Téléchargez cette version depuis GitHub Releases.';

  @override
  String get updateReady => 'Mise à jour téléchargée et vérifiée.';

  @override
  String get updateNotes => 'Notes de version';

  @override
  String get updateAttemptFailed =>
      'Échec de la mise à jour. Réessayez ou téléchargez-la depuis GitHub Releases.';

  @override
  String get cloudBackupRestoreSourceFallback => 'Appareil inconnu';

  @override
  String get cloudBackupAppVersionUnknown => 'Version inconnue';

  @override
  String get cloudBackupTargetEditTitle => 'Modifier la cible de sauvegarde';

  @override
  String get cloudBackupTargetAddTitle => 'Ajouter une cible de sauvegarde';

  @override
  String get cloudBackupNamePlaceholder => 'Ex. : NAS à la maison';

  @override
  String get cloudBackupUrlWebdavPlaceholder =>
      'Ex. : http://192.168.1.10:5244/dav';

  @override
  String get cloudBackupUrlSmbPlaceholder =>
      'Ex. : 192.168.1.10 ou smb://192.168.1.10';

  @override
  String get cloudBackupRemoteDirPlaceholder => 'Ex. : /VynodyBackups';

  @override
  String get cloudBackupRestoreSettings => 'Restaurer les paramètres';

  @override
  String get cloudBackupRestoreLyrics => 'Restaurer les paroles';

  @override
  String get cloudBackupRestorePlaylists => 'Restaurer les playlists';

  @override
  String get cloudBackupDesktopOnly =>
      'Actuellement disponible uniquement sur ordinateur';

  @override
  String get cloudBackupNotConfigured =>
      'Identifiants de l’application non configurés';

  @override
  String get cloudBackupOAuthHint =>
      'Appuyez sur « Tester la connexion » pour ouvrir le navigateur système et autoriser votre compte. Le jeton d’autorisation est stocké chiffré sur cet appareil. Vous pouvez aussi enregistrer maintenant et autoriser lors de la première sauvegarde ou restauration.';

  @override
  String get aiPaletteSettingsGroup => 'Suggestions de palette IA';

  @override
  String get aiPaletteModelTitle => 'Modèle de vision';

  @override
  String get aiPaletteNotConfiguredStatus => 'Non configuré';

  @override
  String get aiPaletteVisionModelHint =>
      'Sélectionnez un modèle multimodal compatible avec la reconnaissance d’images. Les identifiants du fournisseur de paroles IA peuvent être réutilisés.';

  @override
  String get aiPaletteConfigure => 'Configurer';

  @override
  String get aiPaletteMenuAction => 'Suggestions de palette IA';

  @override
  String get aiPaletteSuggestionTitle => 'Suggestions de palette IA';

  @override
  String get aiPaletteNoCover =>
      'Aucune pochette disponible pour ce titre afin de générer des suggestions de palette.';

  @override
  String get aiPaletteGenerating =>
      'Analyse de la pochette et création de palettes sombres et claires…';

  @override
  String get aiPaletteGenerateFailed =>
      'Échec de la génération des suggestions de palette';

  @override
  String get aiPalettePreviewHint =>
      'Sélectionnez une option pour la prévisualiser en direct derrière cette boîte de dialogue, puis choisissez « Appliquer la palette ».';

  @override
  String get aiPaletteMeshLabel => 'Dégradé en maillage (4 couleurs)';

  @override
  String get aiPaletteBlendedLandscapeLabel => 'Fusionnée · Paysage';

  @override
  String get aiPaletteBlendedPortraitLabel => 'Fusionnée · Portrait';

  @override
  String get aiPaletteApplyToSameAlbum =>
      'Appliquer aussi aux titres du même album';

  @override
  String get aiPaletteApplyScopeLabel => 'Appliquer à';

  @override
  String get aiPaletteScopeMesh => 'Maillage dynamique';

  @override
  String get aiPaletteScopeBlended => 'Pochette fusionnée';

  @override
  String get aiPaletteSchemePanelAction => 'Jeux de couleurs';

  @override
  String get aiPaletteSchemePanelTitle => 'Jeux de couleurs';

  @override
  String get aiPaletteSchemePanelHint =>
      'Choisissez indépendamment entre l’extraction algorithmique, votre palette personnalisée et les palettes IA enregistrées pour chaque mode d’arrière-plan.';

  @override
  String get paletteSchemePanelHintNoAi =>
      'Choisissez indépendamment entre l’extraction algorithmique et votre palette personnalisée pour chaque mode d’arrière-plan.';

  @override
  String get aiPaletteAlgorithmSchemeTitle => 'Palette algorithmique';

  @override
  String get aiPaletteAlgorithmSchemeDesc =>
      'Extraite automatiquement des tons et des bords de la pochette';

  @override
  String get aiPaletteAiSchemeTitle => 'Palette IA';

  @override
  String get aiPaletteNotGeneratedForMode =>
      'Aucune palette IA générée pour ce mode pour l’instant';

  @override
  String get aiPaletteGenerateNow => 'Générer maintenant';

  @override
  String get aiPaletteSchemeSwitchedSuccess => 'Jeu de couleurs mis à jour';

  @override
  String get aiPaletteToneDark => 'Sombre';

  @override
  String get aiPaletteToneBright => 'Clair';

  @override
  String get aiPaletteToneDarkGroup => 'Jeux sombres';

  @override
  String get aiPaletteToneBrightGroup => 'Jeux clairs';

  @override
  String get aiPalettePrimaryBadge => 'Principal';

  @override
  String get aiPaletteAlternativeBadge => 'Alternatif';

  @override
  String aiPaletteSchemeSwitchedAlbum(int count) {
    return 'Jeu de couleurs mis à jour pour $count titres de cet album';
  }

  @override
  String get aiPaletteRegenerate => 'Régénérer';

  @override
  String get aiPaletteApply => 'Appliquer la palette';

  @override
  String get aiPaletteOverwriteConfirmTitle => 'Palette IA existante';

  @override
  String get aiPaletteOverwriteConfirmMessage =>
      'Cette pochette dispose déjà de palettes IA enregistrées. Régénérer et appliquer une nouvelle palette remplacera les existantes ; annuler après l’aperçu conservera les palettes actuelles.';

  @override
  String get aiPaletteViewExistingAction => 'Voir les palettes enregistrées';

  @override
  String get aiPaletteContinueGenerateAction => 'Continuer la génération';

  @override
  String get aiPaletteAppliedSuccess => 'Palette IA sélectionnée appliquée';

  @override
  String aiPaletteAppliedToAlbum(int count) {
    return 'Palette IA sélectionnée appliquée à $count titres de cet album';
  }

  @override
  String get aiPaletteResetToDefault => 'Restaurer la palette par défaut';

  @override
  String get aiPaletteResetSuccess => 'Palette extraite par défaut restaurée';

  @override
  String get aiPaletteResetFailed =>
      'Impossible de restaurer la palette par défaut. Vérifiez l’accès à la pochette.';

  @override
  String get enableAiPaletteTitle => 'Activer les suggestions de palette IA';

  @override
  String get aiPaletteEnabledDescription =>
      'Fonctionnalité expérimentale. Une fois activée, la génération de palettes par IA apparaît dans les menus de lecture et le panneau des palettes. Le rendu esthétique varie selon le modèle de vision et le coût d’analyse d’image peut être plus élevé.';

  @override
  String get whatIsAiPaletteTitle =>
      'Qu’est-ce que les suggestions de palette IA ?';

  @override
  String get aiPaletteIntroDescription =>
      'Lorsque l’extraction automatique des couleurs ne suffit pas, cette fonctionnalité envoie la pochette et les couleurs échantillonnées sur ses bords à un modèle de vision pour proposer deux jeux contrastés — l’un sombre et immersif, l’autre clair et aérien — pour le maillage dynamique et la pochette fusionnée (paysage/portrait).';

  @override
  String get paletteCustomSchemeTitle => 'Palette personnalisée';

  @override
  String get paletteCustomSchemeDesc =>
      'Prélevez des couleurs sur la pochette ou saisissez des codes hexadécimaux';

  @override
  String get paletteCustomNotConfigured =>
      'Aucune palette personnalisée configurée pour ce mode';

  @override
  String get paletteCustomPickAction => 'Choisir des couleurs';

  @override
  String get paletteCustomEditAction => 'Modifier';

  @override
  String get paletteCustomEditorTitle => 'Sélecteur de couleurs manuel';

  @override
  String get paletteCustomCoverHint =>
      'Cliquez ou faites glisser sur la pochette pour prélever une couleur';

  @override
  String get paletteCustomNoCoverHint =>
      'Aucune pochette disponible. Saisissez un code hexadécimal ou utilisez la roue chromatique.';

  @override
  String get paletteCustomHexLabel => 'Couleur hexadécimale';

  @override
  String get paletteCustomHexInvalid =>
      'Saisissez un code hexadécimal à 6 chiffres, ex. #1E293B';

  @override
  String get paletteCustomColorWheel => 'Roue chromatique';

  @override
  String paletteCustomMeshSlot(int index) {
    return 'Couleur $index';
  }

  @override
  String get paletteCustomNearColor => 'Base proche';

  @override
  String get paletteCustomFarColor => 'Accent lointain';

  @override
  String get paletteCustomConfirm => 'Utiliser cette palette';

  @override
  String get syncMetadataToDeviceAction =>
      'Synchroniser les métadonnées vers cet appareil';

  @override
  String metadataSyncDialogTitle(String deviceName) {
    return 'Synchroniser les métadonnées vers $deviceName';
  }

  @override
  String get metadataSyncScopeLyrics => 'Paroles et traductions';

  @override
  String get metadataSyncScopePalettes => 'Palettes de pochette';

  @override
  String get metadataSyncScopeArtwork => 'Pochettes personnalisées';

  @override
  String get metadataSyncScopeVideoCover => 'Pochettes vidéo';

  @override
  String metadataSyncScopeSummary(int count, String size) {
    return '$count éléments · env. $size';
  }

  @override
  String metadataSyncScopeSummaryWithBlobs(int count, int blobs, String size) {
    return '$count éléments · $blobs fichiers · env. $size';
  }

  @override
  String get metadataSyncEmbeddedArtworkHint =>
      'inclut les originaux intégrés à extraire';

  @override
  String get metadataSyncEstimatedTotal => 'Taille estimée du transfert';

  @override
  String get metadataSyncEstimateFootnote =>
      'Les estimations représentent la limite supérieure locale. La taille réelle sera plus faible après correspondance, résolution des conflits et déduplication.';

  @override
  String get metadataSyncLegacyPeerHint =>
      'Cet appareil utilise un protocole de synchronisation plus ancien et ne peut pas recevoir les palettes, pochettes ni vidéos. Synchronisation limitée aux paroles.';

  @override
  String get metadataSyncStartAction => 'Démarrer la synchronisation';

  @override
  String get incomingMetadataSyncTitle =>
      'Synchronisation de métadonnées entrante';

  @override
  String incomingMetadataSyncFrom(String senderName, int count, String size) {
    return '$senderName souhaite synchroniser des métadonnées ($count éléments, env. jusqu’à $size)';
  }

  @override
  String metadataSyncConflictTitle(String deviceName, int count) {
    return '$count conflits avec $deviceName';
  }

  @override
  String get metadataSyncConflictHint =>
      'Choisissez une stratégie par catégorie ou dépliez la liste pour sélectionner les éléments un par un (les éléments cochés écrasent l’appareil cible). Les catégories sont indépendantes.';

  @override
  String metadataSyncConflictSelectedCount(int selected, int total) {
    return 'Écraser $selected/$total';
  }

  @override
  String get metadataSyncStrategySmart => 'Fusion intelligente';

  @override
  String get metadataSyncStrategyOverwriteAll => 'Tout écraser';

  @override
  String get metadataSyncStrategySkipAll => 'Tout ignorer';

  @override
  String get metadataSyncConflictSenderTime => 'Local';

  @override
  String get metadataSyncConflictLocalTime => 'Cible';

  @override
  String get metadataSyncConflictAbort => 'Abandonner';

  @override
  String get metadataSyncConflictContinue => 'Continuer';

  @override
  String lanSyncMetadataReceived(int added, int updated, int skipped) {
    return 'Métadonnées reçues : $added ajoutées, $updated mises à jour, $skipped ignorées';
  }

  @override
  String lanSyncMetadataSent(int added, int updated, int skipped) {
    return 'Métadonnées synchronisées : $added ajoutées, $updated mises à jour, $skipped ignorées';
  }

  @override
  String get lanSyncResultFailed => 'Échec';

  @override
  String lanSyncResultFailedCount(int count) {
    return '$count éléments ont échoué lors de la vérification ou du transfert';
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
    return 'Ajoutés $added · Mis à jour $updated · Ignorés $skipped · Introuvables $missing · Ambigus $ambiguous · Échecs $failed';
  }

  @override
  String get searchSettingsHint => 'Rechercher dans les paramètres';

  @override
  String get audioTransitionGroup => 'Transitions de lecture';

  @override
  String get windowsSectionDescription =>
      'Configurer les intégrations Windows telles que les associations de fichiers et les raccourcis du menu Démarrer.';

  @override
  String get windowsSystemIntegrationGroup => 'Intégration système';

  @override
  String get resetOnboardingConfirmTitle =>
      'Réinitialiser le guide de bienvenue';

  @override
  String get resetOnboardingConfirmContent =>
      'Effacer l’état du guide et revenir immédiatement à l’accueil pour le réafficher ?';

  @override
  String get onboardingAndGuideGroup => 'Guide et aide';

  @override
  String get storageSectionDescription =>
      'Gérer le cache de streaming audio distant et le cache local des formes d’onde.';

  @override
  String get preloadLyricsAction => 'Précharger les paroles';

  @override
  String get preloadLyricsShort => 'Paroles';

  @override
  String get preloadLyricsDialogTitle => 'Précharger les paroles';

  @override
  String get preloadingLyrics => 'Préchargement des paroles';

  @override
  String get lyricsPreheatLookupPhase => 'Recherche';

  @override
  String get lyricsPreheatLookupSource => 'Sources locales et en ligne';

  @override
  String get preloadLyricsUseAiFallback =>
      'Générer les paroles manquantes par IA';

  @override
  String get preloadLyricsGenerateTranslation =>
      'Générer également les traductions';

  @override
  String preloadLyricsSummaryTotal(int count) {
    return '$count pistes';
  }

  @override
  String preloadLyricsSummaryCached(int count) {
    return '$count en cache';
  }

  @override
  String preloadLyricsSummaryMissing(int count) {
    return '$count en attente';
  }

  @override
  String get preloadLyricsSkipHint =>
      'Les pistes disposant déjà de paroles ou de traductions seront ignorées automatiquement. Les tâches s’exécutent en arrière-plan et peuvent être annulées à tout moment.';

  @override
  String get preloadLyricsAppendQueueHint =>
      'Un préchargement est déjà en cours. Les nouvelles pistes seront ajoutées à la file d’attente.';

  @override
  String get preloadLyricsApiKeyMissingHint =>
      'Configurez d’abord la clé API du modèle dans les paramètres des paroles';

  @override
  String get preloadLyricsProRequiredHint =>
      'Passez à Pro pour activer les fonctionnalités d’IA';

  @override
  String get startPreloadLyrics => 'Lancer le préchargement';

  @override
  String preloadLyricsCompletedSummary(
    int fetched,
    int generated,
    int translated,
    int skipped,
    int failed,
  ) {
    return 'Préchargement terminé : $fetched récupérées, $generated générées par IA, $translated traduites, $skipped ignorées, $failed échouées.';
  }

  @override
  String preloadLyricsCancelledSummary(int processed, int total) {
    return 'Préchargement annulé ($processed / $total traitées).';
  }
}
