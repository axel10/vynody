// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get vinylMount => 'Colocar disco';

  @override
  String get vinylBooklet => 'Libreto de letras';

  @override
  String get vinylOpenBooklet => 'Abrir libreto';

  @override
  String get vinylLift => 'Levantar aguja';

  @override
  String get vinylDrop => 'Bajar aguja';

  @override
  String get vinylAuto => 'Giro automático';

  @override
  String get vinylEject => 'Retirar disco';

  @override
  String get vinylDeckHint =>
      'Arrastra la aguja, desliza el disco para darle la vuelta o toca el título para ver las pistas';

  @override
  String get vinylSideEnd => 'Fin de la cara';

  @override
  String get vinylFailed => 'Error al reproducir. Vuelve a bajar la aguja.';

  @override
  String get vinylPower => 'Encendido';

  @override
  String get vinylInspect => 'Ver vinilo';

  @override
  String get vinylUnwrap => 'Desenvolver';

  @override
  String get vinylExtract => 'Sacar disco';

  @override
  String get vinylReturn => 'Guardar disco';

  @override
  String get vinylFlip => 'Dar la vuelta';

  @override
  String get vinylSealedHint =>
      'Arrastra para girar o tira de la tira hacia abajo para abrir';

  @override
  String get vinylOpenHint =>
      'Arrastra para girar o desliza el disco hacia fuera';

  @override
  String get vinylSpinHint =>
      'Gira el disco o arrastra fuera de él para inclinarlo';

  @override
  String get appTitle => 'Vynody';

  @override
  String get alwaysOnTop => 'Siempre visible';

  @override
  String get backToRootDirectory => 'Volver al directorio raíz';

  @override
  String get systemMediaLibrary => 'Biblioteca multimedia del sistema';

  @override
  String get scanningDirectory => 'Escaneando directorio...';

  @override
  String filesDiscovered(Object count) {
    return 'Descubiertos $count';
  }

  @override
  String filesFullyProcessed(Object count) {
    return 'Procesados completamente $count';
  }

  @override
  String get directoryAddedSuccess => 'Directorio agregado exitosamente';

  @override
  String get directoryAddedNoMusic =>
      'Directorio agregado, pero no se encontraron archivos de audio reproducibles';

  @override
  String get selectDirectoryHint =>
      'El elemento seleccionado es un archivo. Seleccione una carpeta o toque «Abrir» en la esquina superior derecha';

  @override
  String get scanDirectory => 'Fuentes';

  @override
  String get sort => 'Ordenar';

  @override
  String get addRootDirectory => 'Agregar directorio raíz';

  @override
  String get addMediaSource => 'Agregar fuente multimedia';

  @override
  String get goBack => 'Volver';

  @override
  String get noMediaLibraryPermission =>
      'Sin permiso de acceso a la biblioteca multimedia';

  @override
  String get grantPermission => 'Conceder permiso';

  @override
  String get needPermissionToScan =>
      'Se necesita permiso para escanear música local';

  @override
  String get rebuildTagDatabase => 'Reconstruir base de datos de etiquetas';

  @override
  String get rebuildDatabase => 'Reconstruir base de datos';

  @override
  String get confirmRebuildDatabase =>
      '¿Estás seguro de que deseas actualizar toda la información de etiquetas de canciones? Esto puede tomar tiempo para recargar carátulas y metadatos.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get rebuildingDatabase =>
      'Reconstruyendo base de datos de etiquetas de canciones...';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortOnlyThisFolder => 'Solo esta carpeta';

  @override
  String get sortOrder => 'Orden de clasificación';

  @override
  String get title => 'Título';

  @override
  String get fileName => 'Nombre de archivo';

  @override
  String get trackNumber => 'Número de pista';

  @override
  String get ascending => 'Ascendente';

  @override
  String get descending => 'Descendente';

  @override
  String get sortOnlyThisFolderHint => 'Esta carpeta usa los ajustes de arriba';

  @override
  String get sortFollowsGlobalHint => 'Esta carpeta sigue el orden global';

  @override
  String get visualizerSettings => 'Configuración de la página de reproducción';

  @override
  String get algorithm => 'Espectro';

  @override
  String get appearance => 'Apariencia';

  @override
  String get spectrumAppearanceGroup => 'Apariencia del espectro';

  @override
  String get spectrumAdvancedOptions => 'Opciones avanzadas del espectro';

  @override
  String get resetAlgorithm => 'Restablecer algoritmo';

  @override
  String get resetAppearance => 'Restablecer apariencia';

  @override
  String get smoothing => 'Suavizado';

  @override
  String get gravity => 'Gravedad';

  @override
  String get logScale => 'Escala logarítmica';

  @override
  String get contrast => 'Contraste';

  @override
  String get normalization => 'Normalización';

  @override
  String get multiplier => 'Multiplicador';

  @override
  String get skipHighFrequency => 'Omitir alta frecuencia';

  @override
  String get frequencyGroups => 'Grupos de frecuencia';

  @override
  String get aggregationMode => 'Modo de agregación';

  @override
  String get opacity => 'Opacidad';

  @override
  String get enableGradient => 'Activar degradado';

  @override
  String get startColor => 'Color inicial';

  @override
  String get endColor => 'Color final';

  @override
  String get gradientRangeStop1 => 'Punto de parada 1 del degradado';

  @override
  String get gradientRangeStop2 => 'Punto de parada 2 del degradado';

  @override
  String get gradientRepeatMode => 'Modo de repetición del degradado';

  @override
  String get color => 'Color';

  @override
  String get followCoverColor => 'Seguir color de carátula';

  @override
  String get selectColor => 'Seleccionar color';

  @override
  String get volume => 'Volumen';

  @override
  String get clearQueue => 'Vaciar cola';

  @override
  String get confirmClearQueue =>
      '¿Estás seguro de que deseas vaciar la cola actual?';

  @override
  String get queueCleared => 'Cola vaciada';

  @override
  String get locateCurrentSong => 'Localizar canción actual';

  @override
  String get songNotInScannedFolders =>
      'La canción actual no está en los directorios escaneados';

  @override
  String get remoteAlbumUnavailable =>
      'No se pudo localizar el álbum de esta canción. Puede que se haya eliminado o que el servidor no esté disponible.';

  @override
  String get queue => 'Cola';

  @override
  String get queueEmpty => 'La cola está vacía';

  @override
  String selectedSongs(int count) {
    return '$count canciones seleccionadas';
  }

  @override
  String get unknownArtist => 'Artista desconocido';

  @override
  String deletedSongs(int count) {
    return '$count canciones eliminadas';
  }

  @override
  String get delete => 'Eliminar';

  @override
  String get createPlaylist => 'Crear lista de reproducción';

  @override
  String get playlistName => 'Nombre de la lista';

  @override
  String get enterPlaylistName => 'Ingresa el nombre de la lista';

  @override
  String get playlistNameExists => 'El nombre de la lista ya existe';

  @override
  String get renamePlaylist => 'Renombrar lista';

  @override
  String get deletePlaylist => 'Eliminar lista de reproducción';

  @override
  String confirmDeletePlaylist(String name) {
    return '¿Estás seguro de que deseas eliminar la lista \"$name\"?';
  }

  @override
  String get deletePlaylists => 'Eliminar listas de reproducción';

  @override
  String confirmDeletePlaylists(int count) {
    return '¿Seguro que deseas eliminar las $count listas seleccionadas?';
  }

  @override
  String playlistsDeleted(int count) {
    return '$count listas eliminadas';
  }

  @override
  String selectedPlaylistsCount(int count) {
    return '$count listas seleccionadas';
  }

  @override
  String get batchDelete => 'Eliminación por lotes';

  @override
  String get addToPlaylist => 'Agregar a lista de reproducción';

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get addToQueue => 'Agregar a la cola';

  @override
  String get addedToQueue => 'Agregado a la cola';

  @override
  String songCount(int count) {
    return '$count canciones';
  }

  @override
  String addedToPlaylist(int count, String playlist) {
    return 'Agregadas $count canciones a $playlist';
  }

  @override
  String get createNewList => 'Crear nueva lista';

  @override
  String createdPlaylist(String name, int count) {
    return 'Lista \"$name\" creada con $count canciones agregadas';
  }

  @override
  String get rename => 'Renombrar';

  @override
  String get playlist => 'Lista de reproducción';

  @override
  String get mostPlayed => 'Más reproducidas';

  @override
  String get recentlyPlayed => 'Reproducido recientemente';

  @override
  String get recentlyAdded => 'Agregadas recientemente';

  @override
  String get recentlyReleased => 'Lanzamientos recientes';

  @override
  String get albums => 'Álbumes';

  @override
  String get artists => 'Artistas';

  @override
  String get mostPlayedDescription =>
      'Ordenadas por reproducciones completadas';

  @override
  String get recentlyPlayedDescription =>
      'Ordenado por tiempo de reproducción, incluyendo archivos externos';

  @override
  String get recentlyAddedDescription =>
      'Ordenadas por fecha de ingreso a la biblioteca';

  @override
  String get allTime => 'Todo el tiempo';

  @override
  String get pastWeek => 'Última semana';

  @override
  String get pastMonth => 'Último mes';

  @override
  String get past90Days => 'Últimos 90 días';

  @override
  String get noPlayHistory => 'Aún no hay historial de reproducción';

  @override
  String get noPlayHistoryInRange =>
      'No hay historial de reproducción en este período';

  @override
  String get noRecentlyPlayedSongs => 'Sin historial de reproducción';

  @override
  String get noRecentlyPlayedInRange =>
      'Sin historial de reproducción en este rango de tiempo';

  @override
  String get noRecentlyAddedSongs => 'Aún no hay canciones en tu biblioteca';

  @override
  String get noRecentlyAddedInRange =>
      'No se agregaron canciones nuevas en este período';

  @override
  String get addedOn => 'Agregado el';

  @override
  String get externalSourceTag => 'Externo';

  @override
  String get lastPlayed => 'Última reproducción';

  @override
  String playCountLabel(int count) {
    return '$count reproducciones';
  }

  @override
  String get playAll => 'Reproducir todo';

  @override
  String get shufflePlay => 'Reproducción aleatoria';

  @override
  String get noAlbums => 'Aún no hay álbumes disponibles para mostrar';

  @override
  String get noArtists => 'Aún no hay artistas disponibles para mostrar';

  @override
  String get searchAlbums => 'Buscar álbumes o artistas';

  @override
  String get searchArtists => 'Buscar artistas';

  @override
  String get albumSort => 'Ordenar';

  @override
  String get sortArtistAsc => 'Artista A-Z';

  @override
  String get sortTitleAsc => 'Título de álbum A-Z';

  @override
  String get sortTrackCount => 'Cantidad de canciones';

  @override
  String get sortDuration => 'Duración total';

  @override
  String get sortRecentAdded => 'Agregados recientemente';

  @override
  String get sortAscending => 'Ascendente';

  @override
  String get sortDescending => 'Descendente';

  @override
  String get playNext => 'Reproducir siguiente';

  @override
  String get addToFavorites => 'Agregar a favoritos';

  @override
  String get removeFromFavorites => 'Eliminar de favoritos';

  @override
  String get addToLocalFavorites => 'Favoritos locales';

  @override
  String get addToCloudFavorites => 'Favoritos en la nube';

  @override
  String get batchAddedToCloudFavorites => 'Añadido a favoritos en la nube';

  @override
  String get batchAddedToLocalFavorites => 'Añadido a favoritos locales';

  @override
  String get viewAlbumDetails => 'Ver detalles del álbum';

  @override
  String get viewArtistDetails => 'Ver detalles del artista';

  @override
  String get openFileLocation => 'Abrir ubicación del archivo';

  @override
  String get copyAlbumTitle => 'Copiar título del álbum';

  @override
  String get copyArtistName => 'Copiar nombre del artista';

  @override
  String albumCount(int count) {
    return '$count álbumes';
  }

  @override
  String playlistCount(int count) {
    return '$count listas de reproducción';
  }

  @override
  String get emptyList => 'La lista está vacía';

  @override
  String get dragToAddMusic =>
      'Arrastra archivos o carpetas para agregar música';

  @override
  String get unknownAlbum => 'Álbum desconocido';

  @override
  String get managePlaylists => 'Gestionar listas de reproducción';

  @override
  String get createNewPlaylist => 'Crear nueva lista de reproducción';

  @override
  String get defaultList => 'Lista predeterminada';

  @override
  String get playbackMode => 'Modo de reproducción';

  @override
  String get playbackOptions => 'Opciones de reproducción';

  @override
  String get setVisualizerDisplay => 'Configurar visualización del espectro';

  @override
  String get noPlaybackContent => 'Sin contenido de reproducción actual';

  @override
  String get file => 'Archivo';

  @override
  String get play => 'Reproducir';

  @override
  String get list => 'Biblioteca';

  @override
  String get queueTab => 'Cola';

  @override
  String get more => 'Más';

  @override
  String get settings => 'Configuración';

  @override
  String get themeMode => 'Tema';

  @override
  String get themeModeSystem => 'Seguir sistema';

  @override
  String get themeModeLight => 'Claro';

  @override
  String get themeModeDark => 'Oscuro';

  @override
  String get iconStyle => 'Estilo de iconos';

  @override
  String get iconStyleDesktop => 'Escritorio';

  @override
  String get iconStyleMobile => 'Móvil';

  @override
  String get themeColor => 'Color del tema';

  @override
  String get customThemeColor => 'Color de tema personalizado';

  @override
  String get themeColorMikuTeal => 'Verde Miku';

  @override
  String get themeColorClassicBlue => 'Azul clásico';

  @override
  String get themeColorIrisPurple => 'Púrpura iris';

  @override
  String get themeColorViolet => 'Violeta';

  @override
  String get themeColorSakuraPink => 'Rosa sakura';

  @override
  String get themeColorCoralOrange => 'Naranja coral';

  @override
  String get themeColorAmberGold => 'Oro ámbar';

  @override
  String get themeColorForestGreen => 'Verde bosque';

  @override
  String get themeColorAuroraCyan => 'Cian aurora';

  @override
  String get themeColorCrimsonRed => 'Rojo carmesí';

  @override
  String get themeColorSlateGrey => 'Gris pizarra';

  @override
  String get immersiveTabBar => 'Barra de navegación inmersiva';

  @override
  String get immersiveTabBarDescription =>
      'Oculta la barra de navegación inferior en la página de reproducción para liberar espacio';

  @override
  String get collapseButtonsInLandscapeLyrics =>
      'Colapsar botones en modo letras horizontal';

  @override
  String get collapseButtonsInLandscapeLyricsDescription =>
      'Colapsa la fila de 7 botones, alinea el título a la izquierda y añade botones de acción a la derecha en modo letras horizontal';

  @override
  String get expandPortraitLyricsControlsOnScroll =>
      'Expandir controles al desplazar la letra en vertical';

  @override
  String get expandPortraitLyricsControlsOnScrollDescription =>
      'Expandir los controles y la barra de progreso al desplazarse por las letras en modo vertical';

  @override
  String get floatingDockScrollCollapse => 'Contraer el dock al desplazar';

  @override
  String get floatingDockScrollCollapseDescription =>
      'Contrae el dock flotante a un mini reproductor de una sola línea al desplazarte hacia abajo y lo vuelve a expandir al desplazarte hacia arriba o al llegar al principio o al final de la lista. Si se desactiva, el dock permanece siempre completamente expandido.';

  @override
  String get sampleStride => 'Paso de muestreo';

  @override
  String get sampleStrideDescription =>
      'Valores más grandes escanean más rápido pero con menor precisión de forma de onda (predeterminado: 4)';

  @override
  String get waveformSegments => 'Segmentos de forma de onda';

  @override
  String get waveformSegmentsDescription =>
      'Número de barras de forma de onda a mostrar (predeterminado: 80)';

  @override
  String get showDeveloperOptions => 'Mostrar opciones de desarrollador';

  @override
  String get playbackBackground => 'Fondo de reproducción';

  @override
  String get playbackRadialGradient => 'Degradado radial oscuro central';

  @override
  String get blurIntensity => 'Intensidad de desenfoque';

  @override
  String get blurredArtwork => 'Carátula borrosa (predeterminado)';

  @override
  String get dynamicMesh => 'Malla dinámica';

  @override
  String get dynamicMeshV2 => 'Malla dinámica v2';

  @override
  String get meshFlowEdgeStyle => 'Estilo de borde de malla';

  @override
  String get meshFlowEdgeStyleRandom => 'Alternar al azar';

  @override
  String get meshFlowEdgeStyleSoft => 'Suave y difuso';

  @override
  String get meshFlowEdgeStyleSharp => 'Nítido y prismático';

  @override
  String get solidColor => 'Color sólido';

  @override
  String get customImage => 'Imagen personalizada';

  @override
  String get blendedArtwork => 'Portada fusionada';

  @override
  String get blendedArtworkRequirementHint =>
      'Activo en ventanas apaisadas amplias en escritorio o en pantalla completa sin dividir en dispositivos móviles panorámicos. En otros tamaños revierte automáticamente a la portada difuminada.';

  @override
  String get presetColors => 'Colores preestablecidos';

  @override
  String get customColor => 'Color personalizado';

  @override
  String get uploadImage => 'Seleccionar imagen';

  @override
  String get normalOpacity => 'Opacidad de capa oscura normal';

  @override
  String get autoDarkLayer => 'Capa oscura automática';

  @override
  String get autoDarkLayerDesc =>
      'Ajusta automáticamente la capa oscura según la luminosidad del fondo';

  @override
  String get lyricsOpacity => 'Opacidad de capa oscura de letras';

  @override
  String get chooseImageError => 'Error al seleccionar imagen';

  @override
  String get noImageSelected => 'Ninguna imagen seleccionada';

  @override
  String get unknown => 'Desconocido';

  @override
  String get playlistModeSingle => 'Una canción';

  @override
  String get playlistModeSingleLoop => 'Una canción en bucle';

  @override
  String get playlistModeQueue => 'Lista de reproducción';

  @override
  String get playlistModeQueueLoop => 'Lista en bucle';

  @override
  String get playlistModeAutoQueueLoop => 'Lista automática en bucle';

  @override
  String get visualizer => 'Visualizador';

  @override
  String get previous => 'Anterior';

  @override
  String get next => 'Siguiente';

  @override
  String get pause => 'Pausa';

  @override
  String get autoMode => 'Modo automático';

  @override
  String get advancedOptions => 'Opciones avanzadas';

  @override
  String get spectrumQuantity => 'Cantidad de espectro';

  @override
  String get speed => 'Velocidad';

  @override
  String get quantityHigh => 'Alta';

  @override
  String get quantityMedium => 'Media';

  @override
  String get quantityLow => 'Baja';

  @override
  String get speedFast => 'Rápida';

  @override
  String get speedMedium => 'Media';

  @override
  String get speedSlow => 'Lenta';

  @override
  String get portraitFrequencyGroups => 'Cantidad de espectro vertical';

  @override
  String get landscapeFrequencyGroups => 'Cantidad de espectro horizontal';

  @override
  String get portraitGap => 'Espaciado vertical del espectro';

  @override
  String get landscapeGap => 'Espaciado horizontal del espectro';

  @override
  String get enableWaveformProgressBar =>
      'Activar barra de progreso de forma de onda';

  @override
  String get enableWaveformProgressBarDescription =>
      'Usar la forma de onda completa de la canción en lugar del control deslizante estándar';

  @override
  String get playbackElementsGroup => 'Elementos de interfaz';

  @override
  String get progressBarStyle => 'Estilo de barra de progreso';

  @override
  String get progressBarStyleDescription =>
      'Selecciona el estilo de visualización de la barra de progreso';

  @override
  String get progressBarStyleStandard => 'Control deslizante estándar';

  @override
  String get progressBarStyleFullWaveform => 'Forma de onda completa';

  @override
  String get progressBarStyleScrollingWaveform => 'Forma de onda desplazable';

  @override
  String get showPlaybackAudioInfo => 'Mostrar información de audio';

  @override
  String get showPlaybackAudioInfoDescription =>
      'Mostrar formato de audio, frecuencia de muestreo y tasa de bits debajo de los controles de reproducción';

  @override
  String get showSongRating => 'Mostrar valoración de la canción';

  @override
  String get showSongRatingDescription =>
      'Mostrar la valoración de cinco estrellas en la esquina inferior izquierda de la portada';

  @override
  String get playbackCoverDisplayMode => 'Modo de visualización de carátula';

  @override
  String get playbackCoverDisplayModeDescription =>
      'Elige cómo se ajustan las carátulas que no son 1:1 en el carrusel';

  @override
  String get playbackCoverDisplayModeContain => 'Mostrar completa';

  @override
  String get playbackCoverDisplayModeCover => 'Recorte centrado';

  @override
  String get topDragHandleSectionTitle => 'Barra indicadora superior';

  @override
  String get showPlaybackTopDragHandle => 'Mostrar barra superior de arrastre';

  @override
  String get showPlaybackTopDragHandleDescription =>
      'Mostrar el indicador de deslizamiento hacia abajo en la parte superior de la página de reproducción';

  @override
  String get playbackStatusBarMode => 'Barra de estado en reproducción';

  @override
  String get playbackStatusBarModeDescription =>
      'Elige cómo se comporta la barra de estado superior móvil en la página de reproducción';

  @override
  String get playbackStatusBarLandscapeOnly => 'Ocultar solo en horizontal';

  @override
  String get playbackStatusBarAlwaysHide => 'Ocultar siempre';

  @override
  String get playbackStatusBarAlwaysShow => 'Mostrar siempre';

  @override
  String get waveformLongPressSeekSpeed =>
      'Velocidad de avance con pulsación larga';

  @override
  String get waveformLongPressSeekSpeedDescription =>
      'Velocidad de reproducción al mantener pulsada la barra de onda (×)';

  @override
  String get enableWaveformLongPressSeek =>
      'Activar avance con pulsación larga en onda';

  @override
  String get enableWaveformLongPressSeekDescription =>
      'Mantén pulsada la barra de onda para avanzar rápido';

  @override
  String get clearWaveformCache => 'Borrar caché de forma de onda';

  @override
  String get clearWaveformCacheDescription =>
      'Borrar los datos de forma de onda en caché de la base de datos y recalcular';

  @override
  String get waveformCacheCleared => 'Caché de forma de onda borrada';

  @override
  String get storageAndCache => 'Almacenamiento y caché';

  @override
  String get remoteAudioCache => 'Caché de audio remoto';

  @override
  String get remoteAudioCacheDescription =>
      'Caché local para streaming y precarga de Navidrome y WebDAV';

  @override
  String get remoteCacheLimit => 'Límite de caché remoto';

  @override
  String get remotePrefetchCount => 'Pistas remotas a precargar';

  @override
  String get remotePrefetchCountDescription =>
      'Descarga con anticipación las próximas pistas remotas en la cola para una reproducción fluida';

  @override
  String get clearRemoteCache => 'Borrar caché remoto';

  @override
  String get remoteCacheCleared => 'Caché de audio remoto borrada';

  @override
  String get unlimited => 'Ilimitado';

  @override
  String get off => 'Desactivado';

  @override
  String get randomMode => 'Modo aleatorio';

  @override
  String get randomHistory => 'Historial aleatorio';

  @override
  String get randomRange => 'Rango aleatorio';

  @override
  String get randomMethod => 'Método aleatorio';

  @override
  String get currentQueue => 'Cola actual';

  @override
  String get globalRange => 'Global (incluye todas las listas)';

  @override
  String get completeRandom => 'Completamente aleatorio';

  @override
  String get shuffleRandom => 'Aleatorio con barajar';

  @override
  String get randomQueue => 'Cola aleatoria';

  @override
  String get notSelected => 'Ninguna música seleccionada';

  @override
  String get saveTagsToFile => 'Guardar etiquetas en archivo';

  @override
  String get saveCurrentTagsToFile =>
      'Guardar etiquetas de la canción actual en archivo';

  @override
  String get saveQueueTagsToFile =>
      'Guardar todas las etiquetas de la cola en archivo';

  @override
  String get tagsSaved => 'Etiquetas guardadas exitosamente';

  @override
  String tagsSavedCount(Object count) {
    return 'Etiquetas guardadas ($count canciones)';
  }

  @override
  String get tagsSaveFailed => 'Error al guardar etiquetas';

  @override
  String tagsSaveFailedCount(Object count) {
    return 'Error al guardar $count canciones';
  }

  @override
  String unsupportedFormat(Object count) {
    return '$count canciones tienen un formato que no admite escribir etiquetas';
  }

  @override
  String get unsupportedFormatSingle =>
      'Este formato no admite escribir etiquetas';

  @override
  String get savingTags => 'Guardando etiquetas...';

  @override
  String get noModifiedTagsToSave =>
      'No hay etiquetas modificadas para guardar';

  @override
  String get clearPlaylist => 'Vaciar lista';

  @override
  String confirmClearPlaylist(String name) {
    return '¿Seguro que quieres vaciar todas las canciones de la lista \"$name\"?';
  }

  @override
  String get copyTitle => 'Copiar título';

  @override
  String get transcodeAction => 'Transcodificar';

  @override
  String get transcodeSectionTitle => 'Transcodificación de audio';

  @override
  String get transcodeSectionDescription =>
      'Configurar el formato de salida predeterminado y la calidad preestablecida.';

  @override
  String get transcodeDefaultFormat => 'Formato de salida predeterminado';

  @override
  String get transcodeDefaultQuality => 'Calidad preestablecida predeterminada';

  @override
  String get transcodeTitle => 'Transcodificación de audio';

  @override
  String transcodeSongCount(int count) {
    return '$count canciones';
  }

  @override
  String transcodeCompletedCount(int count) {
    return 'Transcodificadas $count tareas completadas';
  }

  @override
  String transcodeCompletedWithFailures(int success, int total, int failed) {
    return 'Transcodificadas $success/$total tareas, $failed fallaron';
  }

  @override
  String get transcodeFailedGeneric => 'Transcodificación fallida';

  @override
  String get transcodePreparing => 'Preparando transcodificación...';

  @override
  String transcodeProgress(int current, int total) {
    return 'Transcodificando $current/$total';
  }

  @override
  String get transcoding => 'Transcodificando...';

  @override
  String get startTranscode => 'Iniciar transcodificación';

  @override
  String transcodeEngine(Object engine) {
    return 'Motor: $engine';
  }

  @override
  String get transcodeUsingSystemFfmpeg =>
      'Usando ffmpeg del PATH del sistema.';

  @override
  String transcodeUsingCustomFfmpeg(Object path) {
    return 'Usando ffmpeg personalizado: $path';
  }

  @override
  String get transcodeFormat => 'Formato de salida';

  @override
  String get transcodeQualityPreset => 'Calidad preestablecida';

  @override
  String get transcodeQualityLow => 'Baja';

  @override
  String get transcodeQualityMedium => 'Media';

  @override
  String get transcodeQualityHigh => 'Alta';

  @override
  String get transcodeQualityExtreme => 'Máxima';

  @override
  String get transcodeLosslessPresetHint =>
      'Este formato sin pérdida no usa niveles de calidad ni modo de control de bitrate.';

  @override
  String get transcodeAdvancedOptions => 'Opciones avanzadas';

  @override
  String get transcodeAdvancedCustomized =>
      'Los parámetros avanzados han sido modificados manualmente';

  @override
  String get transcodeAdvancedFollowingPreset =>
      'Los parámetros avanzados siguen la configuración actual';

  @override
  String get transcodeLosslessAdvancedHint =>
      'Este formato sin pérdida solo conserva las opciones avanzadas relacionadas con la fuente.';

  @override
  String get transcodeBitRateInvalid => 'Ingresa un bitrate válido';

  @override
  String get transcodeBitRate => 'Bitrate';

  @override
  String get transcodeBitRateMode => 'Modo de control de bitrate';

  @override
  String get transcodeEncodingEngine => 'Motor de codificación';

  @override
  String get transcodeSystemEncoder => 'Media3 (sistema)';

  @override
  String get transcodeFfmpegRustEncoder => 'FFmpeg (Rust)';

  @override
  String get transcodeAacEncoder => 'Codificador AAC';

  @override
  String get transcodeSampleRate => 'Frecuencia de muestreo';

  @override
  String get transcodeChannels => 'Canales';

  @override
  String get transcodeResetToPreset => 'Restablecer a la configuración actual';

  @override
  String get transcodeResetLosslessOptions =>
      'Restablecer opciones sin pérdida';

  @override
  String get transcodeOutputDirectory => 'Directorio de salida';

  @override
  String get transcodeOutputPreview => 'Vista previa';

  @override
  String get transcodeChooseDirectory => 'Seleccionar directorio';

  @override
  String get transcodeUseSourceDirectory => 'Usar directorio de origen';

  @override
  String get transcodeKeepSource => 'Conservar archivo fuente';

  @override
  String get transcodeMono => 'Mono';

  @override
  String get transcodeStereo => 'Estéreo';

  @override
  String get openFolderLocation => 'Abrir ubicación de la carpeta';

  @override
  String get songTagsSavedToSourceFileAndApp =>
      'Etiquetas de la canción guardadas en el archivo fuente y la app';

  @override
  String get songTagsSavedToApp =>
      'Etiquetas de la canción guardadas en la app';

  @override
  String get durationZero => '0:00';

  @override
  String get generateLyrics => 'Generar letra';

  @override
  String get generateTimeline => 'Generar línea de tiempo';

  @override
  String get convertToKaraoke => 'Convertir a letra palabra por palabra';

  @override
  String get queueGenerateLyrics => 'Poner en cola de generación';

  @override
  String get pauseAutoScroll => 'Pausar desplazamiento automático';

  @override
  String get resumeAutoScroll => 'Reanudar desplazamiento automático';

  @override
  String get returnToCurrentLine => 'Volver a la línea actual';

  @override
  String get translateLyrics => 'Traducir letras';

  @override
  String get switchTranslationLanguage => 'Cambiar el idioma de traducción';

  @override
  String get translateToOtherLanguage => 'Traducir a otro idioma…';

  @override
  String get translationFollowGlobalSetting => 'Seguir la configuración global';

  @override
  String get clearLyricsCache => 'Limpiar caché de letras actual';

  @override
  String get clearTranslationCache => 'Limpiar caché de traducción actual';

  @override
  String get requery => 'Reconsultar';

  @override
  String get sleepTimerTitle => 'Temporizador de sueño';

  @override
  String get sleepTimerDescription =>
      'Elige una cuenta regresiva. Al terminar, la reproducción se pausará.';

  @override
  String get sleepTimerRunningTitle => 'Temporizador de sueño activo';

  @override
  String get sleepTimerRunningDescription =>
      'La reproducción se pausará automáticamente cuando termine la cuenta regresiva.';

  @override
  String get sleepTimerStopAfterCurrentSong =>
      'Detener después de la última canción';

  @override
  String get remainingTime => 'Tiempo restante';

  @override
  String get startCountdown => 'Iniciar cuenta regresiva';

  @override
  String get end => 'Fin';

  @override
  String get equalizer => 'Ecualizador';

  @override
  String get equalizerEnabledStatus => 'Ajuste de alta fidelidad activado';

  @override
  String get equalizerDisabledStatus => 'Desactivado';

  @override
  String get eqPresetFlat => 'Plano';

  @override
  String get eqPresetPop => 'Pop';

  @override
  String get eqPresetRock => 'Rock';

  @override
  String get eqPresetVocal => 'Voz';

  @override
  String get eqPresetBassBoost => 'Refuerzo de graves';

  @override
  String get eqPresetElectronic => 'Electrónica';

  @override
  String get eqPresetJazz => 'Jazz';

  @override
  String get eqPresetClassical => 'Clásica';

  @override
  String get eqPresetAcoustic => 'Acústico';

  @override
  String get eqPresetDance => 'Dance';

  @override
  String get eqPresetHifi => 'Hi-Fi';

  @override
  String get eqPresets => 'Ajustes predefinidos de EQ';

  @override
  String get customPresets => 'Ajustes personalizados';

  @override
  String get builtInPresets => 'Ajustes integrados';

  @override
  String get saveAsPreset => 'Guardar como ajuste predefinido';

  @override
  String get saveCurrentAsPreset =>
      'Guardar ajuste actual como nuevo ajuste predefinido';

  @override
  String get enterPresetName => 'Introduce el nombre del ajuste';

  @override
  String get presetName => 'Nombre del ajuste';

  @override
  String get presetNameAlreadyExists => 'El nombre del ajuste ya existe';

  @override
  String get presetNameCannotBeEmpty =>
      'El nombre del ajuste no puede estar vacío';

  @override
  String get presetSaved => 'Ajuste guardado';

  @override
  String get updatePreset => 'Actualizar ajuste';

  @override
  String get presetUpdated => 'Ajuste actualizado';

  @override
  String get renamePreset => 'Renombrar ajuste';

  @override
  String get presetRenamed => 'Ajuste renombrado';

  @override
  String get saveAsNewPreset => 'Guardar como nuevo ajuste';

  @override
  String get updateWithCurrentSettings => 'Sobrescribir con ajustes actuales';

  @override
  String get modified => 'Modificado';

  @override
  String get deletePreset => 'Eliminar ajuste';

  @override
  String get deletePresetConfirm =>
      '¿Seguro que deseas eliminar este ajuste predefinido?';

  @override
  String get custom => 'Personalizado';

  @override
  String get noCustomPresets => 'Aún no hay ajustes personalizados';

  @override
  String get savePresetPrompt =>
      'Guardar ganancias de bandas de EQ actuales, refuerzo de graves y ganancia de previo';

  @override
  String get effects => 'Efectos';

  @override
  String get playbackSpeed => 'Velocidad de reproducción';

  @override
  String get playbackSpeedLimit5x => 'Límite de velocidad 5x';

  @override
  String get normal => 'Normal';

  @override
  String get bassBoost => 'Refuerzo de graves';

  @override
  String get preampGain => 'Ganancia de previo';

  @override
  String get reset => 'Restablecer';

  @override
  String get close => 'Cerrar';

  @override
  String get timelineAdjustmentTitle => 'Ajustar línea de tiempo manualmente';

  @override
  String get timelineAdjustmentDescription =>
      'Arrastrar a la derecha retrasa las letras, arrastrar a la izquierda las adelanta.';

  @override
  String timelineOffsetEarlier(Object seconds) {
    return '${seconds}s adelantado';
  }

  @override
  String timelineOffsetLater(Object seconds) {
    return '${seconds}s retrasado';
  }

  @override
  String get timelineOffsetCurrent => 'Desplazamiento actual: 0.0 s';

  @override
  String get timelineMaxRangeLabel => 'Rango máx. (s)';

  @override
  String get timelineApplyToLyrics => 'Guardar en la letra';

  @override
  String get timelineAppliedToLyrics =>
      'Desplazamiento guardado en la letra y restablecido a 0';

  @override
  String get enterAcoustidApiKeyTitle => 'Ingresar clave API de AcoustID';

  @override
  String get acoustidApiKeyDescription =>
      'Se usa para identificación por huella de audio. Si se deja vacío, se restaurará la clave integrada.';

  @override
  String get acoustidApiKeyHint => 'Pega tu clave API de AcoustID';

  @override
  String get apiKey => 'Clave API';

  @override
  String get save => 'Guardar';

  @override
  String get enterLyricsTitle => 'Ingresar letras';

  @override
  String get lyricsInputHint =>
      'Pega o escribe letras aquí. Se admite texto multilínea.';

  @override
  String get enterGoogleAiStudioApiKeyTitle =>
      'Ingresar clave API de Google AI Studio';

  @override
  String get googleAiStudioApiKeyDescription =>
      'Se usa para generación de letras, generación de línea de tiempo y traducción en Google AI Studio.';

  @override
  String get pasteGoogleAiStudioApiKey => 'Pegar clave API de Google AI Studio';

  @override
  String get enterOpenRouterApiKeyTitle => 'Ingresar clave API de OpenRouter';

  @override
  String get openRouterApiKeyDescription =>
      'Se usa para generación de letras, línea de tiempo y traducción de letras en OpenRouter.';

  @override
  String get pasteOpenRouterApiKey => 'Pegar clave API de OpenRouter';

  @override
  String get enterGeminiApiKeyTitle => 'Ingresar clave API de Gemini';

  @override
  String get geminiApiKeyDescription => 'Se usa para traducción de letras.';

  @override
  String get pasteGeminiApiKey => 'Pegar clave API de Gemini';

  @override
  String get testConnection => 'Probar conexión';

  @override
  String get enterApiKey => 'Por favor, ingresa una clave API.';

  @override
  String get testingConnection => 'Probando conexión...';

  @override
  String get getKey => 'Obtener clave';

  @override
  String get editTagsAction => 'Editar etiquetas';

  @override
  String get editSongTagsTitle => 'Editar etiquetas de la canción';

  @override
  String get changeArtwork => 'Cambiar carátula';

  @override
  String get chooseFromPhotos => 'Elegir de Fotos';

  @override
  String get chooseFromFiles => 'Elegir de Archivos';

  @override
  String get clearArtwork => 'Limpiar carátula';

  @override
  String get exportArtwork => 'Exportar carátula';

  @override
  String get exportArtworkSuccess => 'Carátula exportada correctamente';

  @override
  String get exportArtworkFailed => 'Error al exportar carátula';

  @override
  String get importArtwork => 'Importar portada';

  @override
  String get importArtworkSuccess => 'Portada importada correctamente';

  @override
  String get importArtworkFailed => 'Error al importar la portada';

  @override
  String get editSongTagsDescription =>
      'Los cambios se escriben en el archivo de origen; si el formato no se puede escribir, se guardan solo en la app.';

  @override
  String get artistLabel => 'Artista';

  @override
  String get albumArtistLabel => 'Artista del álbum';

  @override
  String get albumLabel => 'Álbum';

  @override
  String get trackNumberLabel => 'Número de pista';

  @override
  String get trackNumberMustBeInteger =>
      'El número de pista debe ser un entero';

  @override
  String get genreLabel => 'Género';

  @override
  String get yearLabel => 'Año';

  @override
  String get yearMustBeInteger => 'El año debe ser un entero';

  @override
  String get genresSeparatorHint => 'Separa varios géneros con comas';

  @override
  String get leaveBlankKeepsCurrentValue =>
      'Dejar en blanco para limpiar este campo';

  @override
  String get currentFileFormatCannotWriteBack =>
      'El formato de archivo actual no permite escribir en el archivo fuente. Solo se puede guardar en la app.';

  @override
  String get leaveBlankDoesNotClearOriginalValue =>
      'Consejo: dejar un campo en blanco limpiará su valor.';

  @override
  String get saveToApp => 'Guardar en la app';

  @override
  String get saveToSourceFileAndApp => 'Guardar en archivo fuente y app';

  @override
  String get saveToSourceFileFailed =>
      'Error al guardar en el archivo fuente. Asegúrate de que el formato admita escritura y el archivo no esté en uso.';

  @override
  String get fileOccupiedByOtherApp =>
      'El archivo está siendo usado por otra app, no se puede escribir';

  @override
  String get saveFailed => 'Error al guardar. Intenta de nuevo más tarde.';

  @override
  String get batchEditSongTagsTitle => 'Edición por lotes de etiquetas';

  @override
  String get batchEditSongTagsDescription =>
      'Los cambios se escriben en los archivos de origen; si un formato no se puede escribir, se guardan solo en la app. Los campos con <keep> conservan sus valores originales.';

  @override
  String get keepFieldHint =>
      'Consejo: los campos con <keep> conservarán sus valores originales.';

  @override
  String get multipleArtworkKeep => 'Mantener portadas individuales';

  @override
  String tagSavePartiallyWritten(int written, int appOnly) {
    return '$written escritas en los archivos de origen, $appOnly guardadas solo en la app';
  }

  @override
  String batchSongTagsSavedToApp(int count) {
    return 'Etiquetas guardadas para $count canciones en la app';
  }

  @override
  String batchSongTagsSavedToSourceFileAndApp(int count) {
    return 'Etiquetas guardadas para $count canciones en archivos de origen y app';
  }

  @override
  String apiKeySaved(Object provider) {
    return 'Clave API de $provider guardada';
  }

  @override
  String get apiKeySavedAcoustid => 'Clave API de AcoustID guardada';

  @override
  String get generalSectionTitle => 'Interfaz y comportamiento';

  @override
  String get generalSectionDescription =>
      'Configura la apariencia, las interacciones de reproducción y el comportamiento del sistema de ventanas.';

  @override
  String get uiAppearanceGroup => 'Apariencia y pantalla';

  @override
  String get playbackBehaviorGroup => 'Reproducción e interacción';

  @override
  String get systemWindowBehaviorGroup => 'Comportamiento de ventana y sistema';

  @override
  String get interfaceLanguage => 'Idioma de interfaz';

  @override
  String get interfaceLanguageDescription =>
      'Selecciona el idioma de visualización de la aplicación.';

  @override
  String get scanSectionTitle => 'Escaneo';

  @override
  String get scanSectionDescription =>
      'Estas opciones controlan cómo el escaneo de la biblioteca procesa los archivos de audio.';

  @override
  String get skipShortAudioDuringScan =>
      'Omitir audio corto durante el escaneo';

  @override
  String get skipShortAudioDuringScanDescription =>
      'El audio más corto que el umbral no se agregará a la biblioteca.';

  @override
  String get shortAudioScanThreshold => 'Umbral de audio corto';

  @override
  String get shortAudioScanThresholdDescription =>
      'Los archivos más cortos que esta duración serán omitidos.';

  @override
  String shortAudioScanThresholdValue(Object seconds) {
    return '$seconds s';
  }

  @override
  String get shortcutSettingsTitle => 'Atajos personalizados';

  @override
  String get shortcutSettingsDescription =>
      'Haz clic para volver a asignar y guardar atajos para las acciones del reproductor.';

  @override
  String get shortcutPhysicalKeyboardHint =>
      'Los atajos están diseñados para teclados físicos externos (por ejemplo, Bluetooth o Magic Keyboard).';

  @override
  String get edit => 'Editar';

  @override
  String get done => 'Listo';

  @override
  String get lyricsSectionTitle => 'Letras';

  @override
  String get lyricsSectionDescription =>
      'Configura la visualización, las letras de escritorio, el almacenamiento, las copias de seguridad y los servicios de IA de letras.';

  @override
  String get lyricsTranslationTargetLanguageLabel =>
      'Idioma de destino de traducción';

  @override
  String get lyricsTranslationTargetLanguageDescription =>
      'Por defecto sigue el idioma del sistema, o elige uno manualmente.';

  @override
  String get lyricsSaveMethodLabel => 'Ubicación de guardado de letras';

  @override
  String get lyricsSaveMethodDescription =>
      'Selecciona dónde se guardan las letras al escribir en el archivo.';

  @override
  String get lyricsSaveMethodOriginal => 'Como fuente';

  @override
  String get lyricsSaveMethodEmbedded => 'Incrustado';

  @override
  String get lyricsSaveMethodLrcFile => 'Archivo LRC';

  @override
  String get lyricsStyleLabel => 'Estilo de panel de letras';

  @override
  String get lyricsStyleDescription =>
      'Elija el estilo de visualización para el panel de letras.';

  @override
  String get lyricsStyleTraditional => 'Tradicional';

  @override
  String get lyricsStyleApple => 'Enfoque línea por línea';

  @override
  String get lyricsLatinFontLabel => 'Fuente de letras (latina)';

  @override
  String get lyricsLatinFontDescription =>
      'Establecer la fuente para caracteres latinos, números y símbolos en las letras.';

  @override
  String get lyricsCjkFontLabel => 'Fuente de letras (china/CJK)';

  @override
  String get lyricsCjkFontDescription =>
      'Establecer la fuente para caracteres chinos/CJK en las letras.';

  @override
  String get customFontOption => 'Fuente personalizada...';

  @override
  String get customFontDialogTitle => 'Ingresar nombre de la fuente';

  @override
  String get customFontDialogHint => 'p. ej. LXGW WenKai, Inter, Fira Code';

  @override
  String get selectLyricsFont => 'Seleccionar fuente de letras';

  @override
  String get systemFonts => 'Fuentes del sistema';

  @override
  String get recommendedFonts => 'Recomendadas';

  @override
  String get cjkFonts => 'Fuentes CJK';

  @override
  String get latinFonts => 'Fuentes latinas';

  @override
  String get allFonts => 'Todas las fuentes';

  @override
  String get searchFontHint => 'Buscar nombre de fuente...';

  @override
  String get lyricsFontPreview => 'Vista previa de la fuente';

  @override
  String get defaultFontOption => 'Predeterminado (sistema)';

  @override
  String get importFontFile => 'Importar archivo de fuente';

  @override
  String get importedFonts => 'Fuentes importadas';

  @override
  String get noImportedFontsHint =>
      'No hay fuentes importadas. Toque abajo para importar archivos .ttf / .otf.';

  @override
  String deleteFontConfirm(String name) {
    return '¿Está seguro de que desea eliminar la fuente \"$name\"?';
  }

  @override
  String get fontImportSuccess => 'Fuente importada con éxito';

  @override
  String get fontImportFailed => 'Error al importar la fuente';

  @override
  String get resumeLyricsSync => 'Reanudar sincronización';

  @override
  String get followSystemLanguage => 'Seguir sistema';

  @override
  String get autoSwitchLyricsProvider =>
      'Cambio automático de proveedor de letras';

  @override
  String get autoSwitchLyricsProviderEnabledDesc =>
      'Primero se solicita a Google AI Studio. Si falla, cambia automáticamente a OpenRouter.';

  @override
  String get autoSwitchLyricsProviderDisabledDesc =>
      'Necesitas claves API de Google AI Studio y OpenRouter para activar el cambio automático.';

  @override
  String get lyricsAiProviderTitle => 'Proveedor de IA para letras';

  @override
  String get lyricsAiProviderDescription =>
      'Esto solo afecta la generación de letras y línea de tiempo. La traducción siempre usa Google AI Studio.';

  @override
  String get googleAiStudioApiKeySaved =>
      'Clave API de Google AI Studio guardada';

  @override
  String get googleAiStudioApiKeyMissing =>
      'No hay clave API de Google AI Studio guardada. La generación de letras y línea de tiempo te lo notificarán.';

  @override
  String get openRouterApiKeySaved => 'Clave API de OpenRouter guardada';

  @override
  String get openRouterApiKeyMissing =>
      'No hay clave API de OpenRouter guardada. La generación de letras y línea de tiempo te lo notificarán.';

  @override
  String get apiKeySavedStatus => 'Guardada';

  @override
  String get apiKeyMissingStatus => 'Sin completar';

  @override
  String get platformApiKeysSectionTitle => 'Claves API de plataforma';

  @override
  String get fill => 'Completar';

  @override
  String get modify => 'Modificar';

  @override
  String get geminiModelsSectionTitle => 'Seleccionar modelo';

  @override
  String get geminiModelsSectionDescription =>
      'Estos modelos se usan para generación de letras, línea de tiempo y traducción en Google AI Studio.';

  @override
  String get primaryModelLabel => 'Modelo principal';

  @override
  String get backupModelLabel => 'Modelo de respaldo';

  @override
  String get translationModelLabel => 'Modelo de traducción';

  @override
  String get fetching => 'Obteniendo...';

  @override
  String get fetchModelList => 'Obtener lista de modelos';

  @override
  String get restoreDefault => 'Restaurar predeterminado';

  @override
  String get acoustidSectionTitle => 'Identificación por huella de audio';

  @override
  String get acoustidApiKeyTitle => 'Clave API de AcoustID';

  @override
  String get acoustidApiKeyHelp =>
      'AcoustID se usa para identificación por huella de audio. Recomendamos usar tu propia clave API.';

  @override
  String get acoustidApiKeySaved => 'Clave API de AcoustID guardada';

  @override
  String get acoustidApiKeyDefault =>
      'Actualmente se usa la clave integrada. Recomendamos solicitar tu propia clave.';

  @override
  String get applyForApiKey =>
      'Solicitar clave API: https://acoustid.org/new-application';

  @override
  String get queueTabBarFavoriteAdded => 'Agregado a favoritos';

  @override
  String get queueTabBarFavoriteRemoved => 'Eliminado de favoritos';

  @override
  String get tagCompletion => 'Complemento de etiquetas';

  @override
  String get tagCompletionDescription =>
      'Coincidir etiquetas con resultados de AcoustID y MusicBrainz';

  @override
  String get goToSettings => 'Ir a ajustes';

  @override
  String get searchReleaseTitles => 'Buscar títulos de lanzamiento';

  @override
  String get closeSearch => 'Cerrar búsqueda';

  @override
  String get refreshResults => 'Actualizar resultados';

  @override
  String get filterMusicBrainzReleaseTitle =>
      'Filtrar títulos de lanzamiento de MusicBrainz';

  @override
  String get clearSearch => 'Limpiar búsqueda';

  @override
  String get localTitle => 'Título local';

  @override
  String get queryConditions => 'Condiciones de consulta';

  @override
  String get musicBrainzLoading => 'Consultando MusicBrainz';

  @override
  String get musicBrainzLoadingWithResults =>
      'Los resultados existentes se mantendrán en el panel';

  @override
  String get musicBrainzLoadingHint => 'Por favor espera';

  @override
  String get musicBrainzQueryFailed => 'Error en consulta a MusicBrainz';

  @override
  String get musicBrainzNetworkErrorHint =>
      'La solicitud a MusicBrainz falló, generalmente por conexión de red inestable, tiempo de espera o rechazo del servidor. Puedes intentar de nuevo más tarde.';

  @override
  String get musicBrainzFilteredEmptyHint =>
      'No hay títulos de lanzamiento que contengan esta palabra clave bajo los filtros actuales.';

  @override
  String get musicBrainzEmptyHint =>
      'MusicBrainz no devolvió resultados utilizables. Puedes intentar relajar los filtros de título, artista o álbum.';

  @override
  String get musicBrainzEmptyMoreCompleteHint =>
      'Puedes intentar de nuevo más tarde, o confirmar que la información del título/artista sea más completa.';

  @override
  String get retry => 'Reintentar';

  @override
  String get noMatchingRelease => 'No se encontró un lanzamiento coincidente';

  @override
  String get noMatchingResults => 'No se encontraron resultados coincidentes';

  @override
  String get networkConnectionFailed => 'Conexión de red fallida';

  @override
  String get searchAgain => 'Buscar de nuevo';

  @override
  String get acoustidRecognitionRecords =>
      'Registros de reconocimiento de AcoustID';

  @override
  String get musicBrainzRecordings => 'Grabaciones de MusicBrainz';

  @override
  String get noExpandableReleaseGroups =>
      'No hay grupos de lanzamiento expandibles';

  @override
  String get noExpandableReleases => 'No hay lanzamientos expandibles';

  @override
  String get noMatchingResultHint =>
      'Puedes intentar de nuevo más tarde, o confirmar que la información del título/artista sea más completa.';

  @override
  String releaseCountLabel(int count) {
    return '$count versiones de lanzamiento';
  }

  @override
  String recordingCountLabel(int count) {
    return '$count grabaciones';
  }

  @override
  String trackCountShort(int count) {
    return '$count pistas';
  }

  @override
  String scoreLabel(int score) {
    return 'Puntuación $score';
  }

  @override
  String matchScoreLabel(int score) {
    return 'Coincidencia $score%';
  }

  @override
  String get editQueryCondition => 'Editar condición de consulta';

  @override
  String get enterNewQueryText => 'Ingresa nuevo texto de consulta';

  @override
  String get durationLabel => 'Duración';

  @override
  String get customShortcuts => 'Atajos personalizados';

  @override
  String get pressShortcutCombo => 'Presiona la combinación de teclas';

  @override
  String get clickToRecord => 'Haz clic para configurar';

  @override
  String get searchingLyrics => 'Buscando letras';

  @override
  String get noLyrics => 'Sin letras aún';

  @override
  String get providerLabel => 'Proveedor';

  @override
  String get modelLabel => 'Modelo';

  @override
  String get unspecified => 'No especificado';

  @override
  String targetTimeLabel(String duration) {
    return 'Tiempo objetivo $duration';
  }

  @override
  String get songDeletedSkipped => 'Canción eliminada, saltada';

  @override
  String get songDeleted => 'Canción eliminada';

  @override
  String get songCorruptedSkipped => 'Canción dañada, saltada';

  @override
  String get songCorrupted => 'Canción dañada';

  @override
  String get lyricsTaskUploading => 'Subiendo';

  @override
  String get lyricsTaskWaiting => 'Esperando';

  @override
  String get lyricsTaskRequesting => 'Solicitando';

  @override
  String get lyricsTaskGenerating => 'Generando';

  @override
  String get lyricsTaskRetrying => 'Reintentando';

  @override
  String get lyricsTaskProcessing => 'Procesando';

  @override
  String get unknownModel => 'Modelo desconocido';

  @override
  String selectedFolders(int count) {
    return '$count carpetas seleccionadas';
  }

  @override
  String foldersDeleted(int count) {
    return '$count carpetas eliminadas';
  }

  @override
  String get persistentAccessDenied =>
      'No se pudo guardar el acceso a esa carpeta. Por favor, selecciónala de nuevo.';

  @override
  String get folderAddFailed => 'Error al agregar la carpeta';

  @override
  String get sleepTimer => 'Temporizador de sueño';

  @override
  String sleepTimerRemaining(Object duration) {
    return 'Temporizador de sueño $duration';
  }

  @override
  String get unknownArtistOrAlbum => 'Desconocido';

  @override
  String get pressAgainToExit =>
      'Presiona de nuevo para salir de la aplicación';

  @override
  String get tagCompletionSuccessWithCover =>
      'Etiquetas completadas y guardadas, carátula descargada al directorio temporal';

  @override
  String get tagCompletionSuccess => 'Etiquetas completadas y guardadas';

  @override
  String get selectOnlineLyrics => 'Seleccionar letras en línea';

  @override
  String get increaseLyricsFont => 'Aumentar tamaño de letra';

  @override
  String get decreaseLyricsFont => 'Reducir tamaño de letra';

  @override
  String get restoreDefaultSize => 'Restaurar tamaño predeterminado';

  @override
  String get adjustLyricsFont => 'Ajustar tamaño de texto';

  @override
  String get searchingOnlineLyrics => 'Buscando letras en línea';

  @override
  String get onlineLyricsResults => 'Resultados de letras en línea';

  @override
  String get untitledLyrics => 'Letras sin título';

  @override
  String get hasTimeline => 'Con línea de tiempo';

  @override
  String get viewLyricsDetails => 'Ver detalles de letras';

  @override
  String get lyricsDetails => 'Detalles de letras';

  @override
  String get lyricsContent => 'Contenido de letras';

  @override
  String get noLyricsContent => 'Sin contenido de letras';

  @override
  String get queryContentLabel => 'Contenido';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get remoteCollectionDropFailed =>
      'No se pudieron cargar las pistas del servidor remoto. Revisa la red o el estado del servidor.';

  @override
  String dropAddedSongs(int addedCount) {
    return 'Agregadas $addedCount canciones';
  }

  @override
  String dropAddedSongsWithExisting(int addedCount, int existingCount) {
    return 'Agregadas $addedCount canciones, $existingCount ya existían';
  }

  @override
  String get copyCover => 'Copiar carátula al portapapeles';

  @override
  String get copyCoverSuccess =>
      'Carátula copiada al portapapeles exitosamente';

  @override
  String get searchLyricsPlaceholder =>
      'Ingresa el nombre de la canción, artista o letra para buscar';

  @override
  String get share => 'Compartir';

  @override
  String get windowsSettingsTitle => 'Configuración de Windows';

  @override
  String get fileAssociationTitle => 'Asociación de apertura de archivos';

  @override
  String get fileAssociationDescription =>
      'Asociar formatos de música comunes (mp3, flac, wav, etc.) con esta app para abrir con doble clic.';

  @override
  String get associateButton => 'Asociar';

  @override
  String get disassociateButton => 'Cancelar asociación';

  @override
  String get associationSuccess =>
      '¡Asociación exitosa! Si el doble clic no funciona, selecciona Vynody en Aplicaciones predeterminadas de Windows.';

  @override
  String get disassociationSuccess =>
      'Asociación de archivos eliminada exitosamente.';

  @override
  String associationFailed(Object error) {
    return 'Error al asociar: $error';
  }

  @override
  String get onboardingTitle => 'Bienvenido a Vynody';

  @override
  String get onboardingSubtitle =>
      'Solo unos simples pasos para comenzar tu viaje musical.';

  @override
  String onboardingProTrialBadge(int days) {
    return 'Prueba gratuita completa de $days días activada';
  }

  @override
  String get onboardingProPurchasedBadge => 'Vynody Pro activado';

  @override
  String get onboardingProExpiredBadge =>
      'Prueba Pro finalizada · Reproducción básica gratis para siempre';

  @override
  String get onboardingStepFileAssociation => 'Asociar tipos de archivo';

  @override
  String get onboardingFileAssociationDesc =>
      'Asocia formatos de música comunes (mp3, flac, wav, etc.) con Vynody para reproducir al hacer doble clic.';

  @override
  String get onboardingFileAssociationTip =>
      'Después de asociar, el sistema puede mostrar un menú de selección. Asegúrate de elegir \'Vynody\' y seleccionar \'Usar siempre\'.';

  @override
  String get onboardingStepRootDirectory => 'Añadir directorio de música';

  @override
  String get onboardingRootDirectoryDesc =>
      'Selecciona la carpeta donde están tus archivos de música. Vynody escaneará y creará tu biblioteca automáticamente.';

  @override
  String get onboardingAndroidPermissionTip =>
      'Nota: En Android, la importación y escaneo de música local requiere conceder permiso de acceso a la biblioteca multimedia. Al pulsar [Seleccionar carpeta] se solicitará el permiso, por favor permítalo.';

  @override
  String get onboardingSelectDirectory => 'Seleccionar carpeta';

  @override
  String get onboardingStepProgressBarStyle => 'Estilo de barra de progreso';

  @override
  String get onboardingProgressBarStyleDesc =>
      'Elige tu estilo de barra de progreso preferido para la reproducción de escritorio.';

  @override
  String get onboardingProgressBarStyleFullWaveformDesc =>
      'Ideal para pantalla panorámica. Vista general de la pista con búsqueda al pasar el ratón.';

  @override
  String get onboardingProgressBarStyleScrollingWaveformDesc =>
      'Inmersión dinámica. La forma de onda se desplaza suavemente durante la reproducción.';

  @override
  String get onboardingProgressBarStyleStandardDesc =>
      'Control deslizante minimalista clásico.';

  @override
  String get onboardingRecommendedTag => 'Recomendado';

  @override
  String get onboardingSuccessTitle => '¡Todo listo!';

  @override
  String get onboardingSuccessDesc =>
      'Biblioteca agregada exitosamente. ¡Disfruta de la música!';

  @override
  String get onboardingStartButton => 'Entrar a Vynody';

  @override
  String get onboardingSkip => 'Configurar después';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingBack => 'Anterior';

  @override
  String get resetOnboarding => 'Restablecer guía de inicio';

  @override
  String get resetOnboardingDesc =>
      'Limpia el estado de la guía de inicio y vuelve de inmediato al inicio para mostrarla de nuevo.';

  @override
  String get songProperties => 'Propiedades de la canción';

  @override
  String get failedToLoadDetails => 'No se pudieron cargar los detalles';

  @override
  String get remoteAudioNotCachedHint =>
      'Esta pista está en la nube y no está en caché local. Transmítela o descárgala para ver las propiedades de audio completas.';

  @override
  String get noPropertiesAvailable =>
      'No hay propiedades detalladas disponibles';

  @override
  String get detailFilePath => 'Ruta del archivo';

  @override
  String get detailFormat => 'Formato';

  @override
  String get detailCodec => 'Códec';

  @override
  String get detailDuration => 'Duración';

  @override
  String get detailFileSize => 'Tamaño del archivo';

  @override
  String get detailBitrate => 'Bitrate';

  @override
  String get detailSampleRate => 'Frecuencia de muestreo';

  @override
  String get detailChannels => 'Canales';

  @override
  String get detailBitDepth => 'Profundidad de bits';

  @override
  String get detailMono => 'Mono';

  @override
  String get detailStereo => 'Estéreo';

  @override
  String detailChannelsCount(int count) {
    return '$count canales';
  }

  @override
  String get localNetworkPermissionDeniedTitle =>
      'Acceso a red local restringido';

  @override
  String get localNetworkPermissionDeniedMessage =>
      'No se detectó una dirección IP de red local disponible, o se denegó el permiso de red local.\n\nSigue estos pasos:\n1. Asegúrate de que el dispositivo esté conectado a Wi-Fi o red local.\n2. Asegúrate de permitir el acceso a la red local en Configuración > Privacidad y seguridad > Red local, activando Vynody.';

  @override
  String get localNetworkPermissionWindowsMessage =>
      'No se detectó una dirección IP de red local disponible.\n\nSigue estos pasos:\n1. Conéctate a una red local (Wi-Fi o Ethernet).\n2. Si sigue apareciendo el error, revisa el Firewall de Windows para permitir Vynody.';

  @override
  String get openSettingsButton => 'Ir a configuración';

  @override
  String get closeButton => 'Cerrar';

  @override
  String get copyTranslationResults => 'Copiar resultados de traducción';

  @override
  String get copyTranslation => 'Copiar traducción';

  @override
  String get copyTranslationWithTimestamps =>
      'Copiar traducción con marcas de tiempo';

  @override
  String get writeLyricsToFile => 'Escribir letras en archivo';

  @override
  String get selectLyricSource => 'Seleccionar origen de letras';

  @override
  String get regenerateLyrics => 'Regenerar letras';

  @override
  String get regenerateLyricsConfirmation =>
      'Se borrarán las letras actuales y se regenerarán. ¿Continuar?';

  @override
  String get regenerateTimeline => 'Regenerar línea de tiempo';

  @override
  String get regenerateTimelineConfirmation =>
      'Se borrará la línea de tiempo actual y se regenerará. ¿Continuar?';

  @override
  String get convertToKaraokeConfirmation =>
      'Se convertirá la letra actual a palabra por palabra y se regenerará la línea de tiempo. ¿Continuar?';

  @override
  String get retranslateLyrics => 'Retraducir letras';

  @override
  String get retranslateLyricsConfirmation =>
      'Se volverá a traducir el idioma actual. La traducción existente se mantiene hasta que lleguen las nuevas líneas. ¿Continuar?';

  @override
  String get translationCopiedToClipboard =>
      'Resultados de traducción copiados al portapapeles';

  @override
  String get writingLyrics => 'Escribiendo letras...';

  @override
  String get lyricsWrittenToFile =>
      'Letras escritas en el archivo exitosamente';

  @override
  String get writeLyricsFailed => 'Error al escribir letras';

  @override
  String get externalLrcFile => 'Archivo LRC externo con el mismo nombre';

  @override
  String get embeddedLyrics => 'Letras incrustadas en audio';

  @override
  String get manuallyAdjustedLyrics => 'Letras ajustadas manualmente';

  @override
  String get lrclibOnlineLyrics => 'Letras en línea de LrcLib';

  @override
  String get aiGeneratedLyrics => 'Letras generadas por IA';

  @override
  String get matchScore => 'Coincidencia';

  @override
  String get untitledRelease => 'Lanzamiento sin título';

  @override
  String get localSongFileNotFoundForGeneration =>
      'El archivo de la canción local no existe. No se pueden generar letras.';

  @override
  String get localSongFileNotFoundForTimeline =>
      'El archivo de la canción local no existe. No se puede generar línea de tiempo.';

  @override
  String get noLyricsForTimelineGeneration =>
      'No hay letras disponibles para generar línea de tiempo.';

  @override
  String get karaokeRequiresSyncedLyrics =>
      'Solo las letras sincronizadas con marcas de tiempo se pueden convertir a palabra por palabra. Las letras de texto sin formato no son compatibles.';

  @override
  String get noLyricsAvailableForTranslation =>
      'No hay letras disponibles para traducir.';

  @override
  String get noCurrentSongAvailable => 'No hay una canción actual disponible.';

  @override
  String get invalidTargetLanguage => 'Idioma de destino no válido.';

  @override
  String get songAlreadyQueuedForTranslation =>
      'La canción actual ya está en cola para traducción o traduciéndose.';

  @override
  String get songAlreadyQueuedForGeneration =>
      'La canción actual ya está en cola para generación o generándose.';

  @override
  String get songNoLongerExistsForTranslation =>
      'La canción actual ya no existe. No se pueden traducir las letras.';

  @override
  String get generationFailed => 'Generación fallida.';

  @override
  String get generatingLyrics => 'Generando letras';

  @override
  String get generatingTimeline => 'Generando línea de tiempo';

  @override
  String get convertingToKaraoke => 'Convirtiendo a letra palabra por palabra';

  @override
  String get regeneratingLyrics => 'Regenerando letras';

  @override
  String get translatingLyrics => 'Traduciendo letras';

  @override
  String get transcodingSongFile => 'Transcodificando archivo de canción';

  @override
  String get uploadingSongFile => 'Subiendo archivo de canción';

  @override
  String get fileUploadedWaitingForReadiness =>
      'Archivo subido, esperando que esté listo';

  @override
  String get waitingForFileReadiness => 'Esperando que el archivo esté listo';

  @override
  String get requestingModelResponse => 'Solicitando respuesta del modelo';

  @override
  String retryingTaskKindGeneration(Object taskKind) {
    return 'Reintentando generación de $taskKind';
  }

  @override
  String get retrying => 'Reintentando';

  @override
  String get processing => 'Procesando';

  @override
  String get timeline => 'línea de tiempo';

  @override
  String get lyrics => 'letras';

  @override
  String lyricGenerationError(Object error) {
    return 'Error al generar letras: $error';
  }

  @override
  String timelineGenerationError(Object error) {
    return 'Error al generar línea de tiempo: $error';
  }

  @override
  String get unknownGenerationError => 'Error desconocido al generar letras.';

  @override
  String get unknownTimelineGenerationError =>
      'Error desconocido al generar línea de tiempo.';

  @override
  String get unknownTranslationError => 'Error desconocido al traducir letras.';

  @override
  String get unknownError => 'Error desconocido';

  @override
  String get modelRefusedToGenerateLyrics =>
      'El modelo se negó a generar letras.';

  @override
  String get modelRefusedToGenerateTimeline =>
      'El modelo se negó a generar la línea de tiempo.';

  @override
  String get doubaoPreUploadTranscodingFailed =>
      'Error de transcodificación de audio antes de la subida a Doubao.';

  @override
  String get doubaoTempTranscodeNotInTempDir =>
      'El archivo de transcodificación temporal de Doubao no se generó en el directorio temporal.';

  @override
  String get doubaoEmptyStreamingResponse =>
      'Doubao devolvió una respuesta de flujo vacía.';

  @override
  String get doubaoEmptyResponse => 'Doubao devolvió una respuesta vacía.';

  @override
  String get geminiEmptyStreamingResponse =>
      'Gemini devolvió una respuesta de flujo vacía.';

  @override
  String get geminiEmptyResponse => 'Gemini devolvió una respuesta vacía.';

  @override
  String get openRouterEmptyStreamingResponse =>
      'OpenRouter devolvió una respuesta de flujo vacía.';

  @override
  String get openRouterEmptyResponse =>
      'OpenRouter devolvió una respuesta vacía.';

  @override
  String get deepseekEmptyStreamingResponse =>
      'DeepSeek devolvió una respuesta de flujo vacía.';

  @override
  String get deepseekEmptyResponse => 'DeepSeek devolvió una respuesta vacía.';

  @override
  String get customProviderEmptyStreamingResponse =>
      'El proveedor personalizado devolvió una respuesta de flujo vacía.';

  @override
  String get customProviderEmptyResponse =>
      'El proveedor personalizado devolvió una respuesta vacía.';

  @override
  String get fileUploadFailed => 'Error al subir archivo. Intenta de nuevo.';

  @override
  String get uploadedFileNotReady =>
      'El archivo subido no pudo estar listo. Intenta de nuevo más tarde.';

  @override
  String get audioTranscodingFailed => 'Error de transcodificación de audio.';

  @override
  String get tempTranscodeNotInTempDir =>
      'El archivo de transcodificación temporal no se generó en el directorio temporal.';

  @override
  String get networkRequestFailedCheckProxy =>
      'Error de solicitud de red. Verifica tu conexión y configuración de proxy.';

  @override
  String get quotaExhaustedToday =>
      'La cuota de hoy se ha agotado. Espera a que se restablezca mañana.';

  @override
  String get googleAiHeavyLoad =>
      'Google AI está bajo gran carga y temporalmente no disponible.';

  @override
  String lyricsGenerationFailedWithError(Object error) {
    return 'Error al generar letras: $error';
  }

  @override
  String missingApiKeyForAction(Object action, Object providerName) {
    return 'No se encontró clave API de $providerName. No se puede $action.';
  }

  @override
  String locationNotSupportedForModel(String modelName) {
    return 'La ubicación no es compatible con $modelName';
  }

  @override
  String get apiKeyInvalidCheckKey =>
      'Clave API no válida. Por favor, comprueba la validez de la clave.';

  @override
  String get aiBadRequestError =>
      'Parámetros de solicitud no válidos o función no compatible con el modelo (400).';

  @override
  String get aiAccessForbiddenError =>
      'Acceso denegado o este modelo no está disponible en tu región (403).';

  @override
  String get aiNotFoundError =>
      'Modelo o punto de conexión no encontrado. Revisa el nombre del modelo y la Base URL (404).';

  @override
  String get aiRateLimitError =>
      'Límite de solicitudes alcanzado o cuota agotada. Inténtalo más tarde o cambia de proveedor (429).';

  @override
  String aiServerError(int statusCode) {
    return 'El servicio está temporalmente ocupado o no disponible. Inténtalo más tarde ($statusCode).';
  }

  @override
  String get googleServerFlaky =>
      'Google está teniendo problemas. Intenta de nuevo y podría funcionar.';

  @override
  String get translateLyricsAction => 'traducir letras';

  @override
  String get generateLyricsAction => 'generar letras';

  @override
  String get generateTimelineAction => 'generar línea de tiempo';

  @override
  String get convertToKaraokeAction => 'convertir a letra palabra por palabra';

  @override
  String get deepseekOnlyTranslation =>
      'DeepSeek solo admite traducción de letras.';

  @override
  String get customProviderOnlyTranslation =>
      'El proveedor personalizado solo admite traducción de letras.';

  @override
  String get customProviderNoBaseUrl =>
      'No se configuró la URL base del proveedor personalizado.';

  @override
  String get pleaseEnterApiKey => 'Por favor, ingresa una clave API.';

  @override
  String get connectionSuccessVerificationPassed =>
      'Conexión exitosa, verificación aprobada.';

  @override
  String connectionSuccessDetectedModels(Object count) {
    return 'Conexión exitosa, detectados $count modelos.';
  }

  @override
  String testFailedWithStatus(Object message, Object statusCode) {
    return 'Prueba fallida ($statusCode): $message';
  }

  @override
  String get testFailedCheckNetworkOrApiKey =>
      'Prueba fallida. Verifica tu red o clave API.';

  @override
  String testFailedStatusCheckApiKey(Object statusCode) {
    return 'Prueba fallida ($statusCode). Verifica si la clave API es válida.';
  }

  @override
  String get enterGoogleAiStudioApiKeyFirst =>
      'Primero ingresa una clave API de Google AI Studio.';

  @override
  String get enterDoubaoApiKeyFirst =>
      'Primero ingresa una clave API de Doubao.';

  @override
  String get enterDeepseekApiKeyFirst =>
      'Primero ingresa una clave API de DeepSeek.';

  @override
  String get enterCustomApiKeyAndBaseUrl =>
      'Primero ingresa la clave API personalizada y la URL base.';

  @override
  String fetchedCountModels(Object count) {
    return 'Obtenidos $count modelos.';
  }

  @override
  String requestFailedWithStatus(Object message, Object statusCode) {
    return 'Solicitud fallida ($statusCode): $message';
  }

  @override
  String get requestFailedCheckNetwork => 'Solicitud fallida. Verifica tu red.';

  @override
  String requestFailedStatus(Object statusCode) {
    return 'Solicitud fallida ($statusCode).';
  }

  @override
  String get doubao => 'Doubao';

  @override
  String get noModelSelected => 'Ningún modelo seleccionado';

  @override
  String get acoustidRequestFailed => 'Solicitud a AcoustID fallida';

  @override
  String acoustidRequestReturnedStatus(Object statusCode) {
    return 'La solicitud a AcoustID devolvió $statusCode. Solicita tu propia clave API de AcoustID e ingrésala en configuración.';
  }

  @override
  String get writeTagDatabaseFailed =>
      'Error al escribir en la base de datos de etiquetas';

  @override
  String get playPause => 'Reproducir / Pausar';

  @override
  String get nextTrack => 'Siguiente';

  @override
  String get previousTrack => 'Anterior';

  @override
  String get volumeUp => 'Subir volumen';

  @override
  String get volumeDown => 'Bajar volumen';

  @override
  String get toggleMute => 'Activar/desactivar silencio';

  @override
  String get seekForward5s => 'Avanzar 5 segundos';

  @override
  String get seekBackward5s => 'Retroceder 5 segundos';

  @override
  String get toggleFullScreen => 'Activar/desactivar pantalla completa';

  @override
  String get playPauseDescription =>
      'Controla el estado de reproducción actual.';

  @override
  String get nextDescription => 'Cambia a la siguiente canción.';

  @override
  String get previousDescription => 'Cambia a la canción anterior.';

  @override
  String get volumeUpDescription => 'Aumenta el volumen un 5% cada vez.';

  @override
  String get volumeDownDescription => 'Reduce el volumen un 5% cada vez.';

  @override
  String get toggleMuteDescription => 'Activa o desactiva el silencio.';

  @override
  String get seekForward5sDescription => 'Avanza 5 segundos.';

  @override
  String get seekBackward5sDescription => 'Retrocede 5 segundos.';

  @override
  String get toggleFullScreenDescription =>
      'Alterna entre modo ventana y pantalla completa.';

  @override
  String get unknownKey => 'Tecla desconocida';

  @override
  String get removeFromQueue => 'Eliminar de la cola';

  @override
  String get removeFromPlaylist => 'Eliminar de la lista de reproducción';

  @override
  String get alreadyLatestVersion => 'Ya tienes la versión más reciente.';

  @override
  String get updateAvailable => 'Nueva versión disponible';

  @override
  String newVersionAvailable(Object version) {
    return 'Nueva versión v$version disponible. Ve a la página de GitHub Release para descargar.';
  }

  @override
  String get openRelease => 'Ir a Release';

  @override
  String get checkUpdateFailedNetwork =>
      'Error al buscar actualizaciones. Puede ser un problema de red o límite de GitHub.';

  @override
  String get tags => 'Etiquetas';

  @override
  String get about => 'Acerca de';

  @override
  String get rebuildIndex => 'Reconstruir índice';

  @override
  String get rebuildIndexDescription =>
      'Borrar todos los registros de canciones (excepto fuentes externas) y reescanear todos los directorios raíz.';

  @override
  String get rebuildIndexConfirmation =>
      '¿Confirmas que deseas borrar todos los registros de canciones y reescanear todos los directorios raíz? Esta operación tomará tiempo.';

  @override
  String get rebuildIndexStarted => 'Reconstrucción de índice iniciada';

  @override
  String get rebuild => 'Reconstruir';

  @override
  String get advanced => 'Avanzado';

  @override
  String get advancedOptionsDescription =>
      'Opciones más orientadas a depuración y control de comportamiento.';

  @override
  String get showDeveloperOptionsDescription =>
      'Muestra más opciones avanzadas para depuración.';

  @override
  String get onboardingReset =>
      'Guía de inicio restablecida. Se aplicará al reiniciar.';

  @override
  String get tagsSectionDescription =>
      'Configuración sobre metadatos de archivos de audio y autocompletado.';

  @override
  String get autoSaveToSourceFile => 'Guardado automático en archivo fuente';

  @override
  String get autoSaveToSourceFileDescription =>
      'Al completar o actualizar etiquetas de canciones, se escribe automáticamente en el archivo de audio físico.';

  @override
  String get aboutSectionDescription =>
      'Información de versión, enlaces del proyecto y materiales relacionados.';

  @override
  String get checkForUpdates => 'Verificar actualizaciones';

  @override
  String get storeUpdateNotice =>
      'Las actualizaciones de esta aplicación son administradas por Microsoft Store. Puede buscar la versión más reciente en Microsoft Store.';

  @override
  String get openMicrosoftStore => 'Ir a Microsoft Store';

  @override
  String get appStoreUpdateNotice =>
      'Las actualizaciones de esta app las gestiona App Store. Puedes consultar o descargar la última versión en App Store.';

  @override
  String get openAppStore => 'Ir a App Store';

  @override
  String get lyricsGenerationModel => 'Modelo de generación de letras';

  @override
  String get lyricsGenerationModelDescription =>
      'Para que la IA genere letras a partir de la canción y genere/corrija la línea de tiempo de letras existentes.';

  @override
  String get lyricsKaraokeModel => 'Modelo de letras karaoke';

  @override
  String get lyricsKaraokeModelDescription =>
      'Modelo de alineación de audio de alta precisión para convertir letras en una línea de tiempo de karaoke palabra por palabra.';

  @override
  String get lyricsTranslationModel => 'Modelo de traducción de letras';

  @override
  String get lyricsTranslationModelDescription =>
      'Para traducir letras al idioma de destino.';

  @override
  String get onlyForLyricTranslation => 'Solo para traducción de letras';

  @override
  String get fillApiKeyFirstEnablesModels =>
      'Primero completa al menos una clave API para habilitar la selección de modelos.';

  @override
  String get customApiProvider => 'Proveedor de API personalizado';

  @override
  String get customLyricsProcessingApi =>
      'API personalizada de procesamiento de letras';

  @override
  String get clearedGoogleAiStudioApiKey =>
      'Clave API de Google AI Studio borrada';

  @override
  String get clearedOpenRouterApiKey => 'Clave API de OpenRouter borrada';

  @override
  String get clearedDoubaoApiKey => 'Clave API de Doubao borrada';

  @override
  String get clearedDeepseekApiKey => 'Clave API de DeepSeek borrada';

  @override
  String get clearedCustomProviderConfig =>
      'Configuración de proveedor personalizado borrada';

  @override
  String get savedDoubaoApiKey => 'Clave API de Doubao guardada';

  @override
  String get savedDeepseekApiKey => 'Clave API de DeepSeek guardada';

  @override
  String get savedCustomProviderConfig =>
      'Configuración de proveedor personalizado guardada';

  @override
  String get addCustomProvider => 'Añadir proveedor';

  @override
  String get deleteCustomProviderTitle => 'Eliminar proveedor personalizado';

  @override
  String deleteCustomProviderConfirm(String name) {
    return '¿Seguro que deseas eliminar el proveedor personalizado \"$name\"?';
  }

  @override
  String get deletedCustomProviderConfig => 'Proveedor personalizado eliminado';

  @override
  String get customProviderNameOptionalHint =>
      'Opcional; usa el nombre de dominio por defecto';

  @override
  String get noCustomProvidersYet =>
      'Aún no hay proveedores personalizados. Pulsa Añadir en la parte superior derecha.';

  @override
  String get enterBaseUrlAndApiKey =>
      'Introduce tanto la URL base como la clave API.';

  @override
  String get advancedSettings => 'Configuración avanzada';

  @override
  String get apiProtocol => 'Protocolo de API';

  @override
  String get protocolAutoDetect => 'Detección automática';

  @override
  String get protocolOpenAiCompatible => 'Compatible con OpenAI';

  @override
  String get protocolGeminiNative => 'Gemini nativo';

  @override
  String get openAiAudioFormat => 'Formato de carga de audio de OpenAI';

  @override
  String get openAiAudioFormatFile =>
      'Campo file (Recomendado, mayor compatibilidad)';

  @override
  String get openAiAudioFormatInputAudio => 'Campo input_audio (Estándar)';

  @override
  String get geminiAudioUploadMode => 'Modo de carga de audio de Gemini';

  @override
  String get geminiAudioUploadInline =>
      'Base64 en línea (Compatible con proxy)';

  @override
  String get geminiAudioUploadFilesApi =>
      'Files API (Recomendado oficialmente)';

  @override
  String get noMatchingFoldersOrSongs =>
      'No se encontraron carpetas o canciones que coincidan';

  @override
  String get searching => 'Buscando...';

  @override
  String get listView => 'Vista de lista';

  @override
  String get gridView => 'Vista de cuadrícula';

  @override
  String get zoomTierMinimal => 'Mínimo';

  @override
  String get zoomTierCompact => 'Compacto';

  @override
  String get zoomTierStandard => 'Estándar';

  @override
  String get zoomTierLargeList => 'Grande';

  @override
  String get zoomTierSmallGrid => 'Pequeño';

  @override
  String get zoomTierMediumGrid => 'Mediano';

  @override
  String get zoomTierLargeGrid => 'Grande';

  @override
  String zoomTierShortcutHint(String modifier) {
    return '$modifier + rueda o pellizco para ajustar los niveles';
  }

  @override
  String get hybridView => 'Vista híbrida';

  @override
  String get masterDetailView => 'Vista maestro-detalle';

  @override
  String get hybridViewSettings => 'Ajustes de vista híbrida';

  @override
  String get hybridViewFolderItemLabel => 'Elementos de carpeta';

  @override
  String get hybridViewSongItemLabel => 'Elementos de canción';

  @override
  String songsCountFormat(Object count) {
    return '$count canciones';
  }

  @override
  String get searchInFolderAndSubfolders =>
      'Buscar en el directorio actual y subdirectorios...';

  @override
  String get shuffle => 'Aleatorio';

  @override
  String get search => 'Buscar';

  @override
  String get selectFolders => 'Seleccionar directorios';

  @override
  String get removeDirectory => 'Eliminar directorio';

  @override
  String removeRootDirectoryConfirmation(Object name) {
    return '¿Estás seguro de que deseas eliminar el directorio raíz \"$name\"? Esta operación no eliminará los archivos físicos del disco.';
  }

  @override
  String get deselectAll => 'Deseleccionar todo';

  @override
  String get favorites => 'Favoritos';

  @override
  String get aggregationPeak => 'Pico';

  @override
  String get aggregationMean => 'Media';

  @override
  String get aggregationRms => 'RMS';

  @override
  String get filesToTranscode => 'Archivos para transcodificar';

  @override
  String get chooseAndroidOutputDirectoryFirst =>
      'Primero selecciona un directorio de salida de Android.';

  @override
  String currentSongProgressPercent(Object percent) {
    return 'Canción actual $percent%';
  }

  @override
  String overallProgressPercent(Object percent) {
    return 'General $percent%';
  }

  @override
  String get pleaseChooseOutputDirectory =>
      'Primero selecciona un directorio de salida.';

  @override
  String selectedArtistsCount(Object count) {
    return '$count artistas seleccionados';
  }

  @override
  String selectedAlbumsCount(Object count) {
    return '$count álbumes seleccionados';
  }

  @override
  String get simplifiedChinese => 'Chino simplificado';

  @override
  String get traditionalChinese => 'Chino tradicional';

  @override
  String get chineseLanguage => 'Chino';

  @override
  String get englishLanguage => 'Inglés';

  @override
  String get japaneseLanguage => 'Japonés';

  @override
  String get koreanLanguage => 'Coreano';

  @override
  String get frenchLanguage => 'Francés';

  @override
  String get germanLanguage => 'Alemán';

  @override
  String get spanishLanguage => 'Español';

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
  String get portugueseLanguage => 'Portugués';

  @override
  String get russianLanguage => 'Ruso';

  @override
  String get systemLanguage => 'Idioma del sistema';

  @override
  String get targetLanguage => 'Idioma de destino';

  @override
  String get whatAreAiLyrics => '¿Qué son las letras con IA?';

  @override
  String get whatIsAiLyricTranslation =>
      '¿Qué es la traducción de letras con IA?';

  @override
  String get aiLyricsIntroGeneration =>
      'La IA puede generar letras basadas en la canción y alinearlas automáticamente con la línea de tiempo.';

  @override
  String get aiLyricsIntroTranslation =>
      'La IA puede traducir las letras a tu idioma preferido para facilitar la comprensión.';

  @override
  String get whyNeedApiKey => '¿Por qué necesito una clave API?';

  @override
  String get apiKeyExplanation =>
      'La clave API es tu credencial de acceso al proveedor de IA. La app la usa para solicitar generación de letras, ajuste de línea de tiempo o traducción.';

  @override
  String get apiKeyLocalOnly =>
      'La clave API solo se guarda en tu dispositivo local y nunca se envía a los servidores de Vynody.';

  @override
  String get chooseAnAiProvider => 'Elige un proveedor de IA:';

  @override
  String get googleProviderPros =>
      'Canal oficial de Google, modelos Gemini potentes y cuotas gratuitas generosas.';

  @override
  String get googleProviderCons =>
      'La conexión directa desde China continental está restringida y requiere una VPN/proxy estable. El tráfico alto puede causar errores 429; cambia a otro proveedor si esto ocurre.';

  @override
  String get openRouterProviderPros =>
      'Plataforma agregadora de modelos del extranjero, con acceso a múltiples modelos y algunos gratuitos.';

  @override
  String get openRouterProviderCons =>
      'Las recargas tienen comisiones y el sitio web solo está en inglés.';

  @override
  String get doubaoProviderPros =>
      'De ByteDance, acceso rápido desde China, buenos resultados en chino. Nuevos usuarios tienen 500k tokens gratis por modelo.';

  @override
  String get doubaoProviderCons =>
      'El registro es relativamente complicado y requiere verificación de identidad.';

  @override
  String get deepseekProviderPros =>
      'Buena comprensión de chino, precio económico, ideal para traducción de letras.';

  @override
  String get deepseekProviderCons =>
      'Solo admite entrada de texto. Para generar letras o ajustar línea de tiempo, se necesita otro proveedor.';

  @override
  String get highlights => 'Características';

  @override
  String get notes => 'Notas';

  @override
  String enterProviderApiKey(Object provider) {
    return 'Ingresa tu clave API de $provider:';
  }

  @override
  String get pasteYourApiKey => 'Pega tu clave API aquí';

  @override
  String get getApiKey => 'Obtener clave API';

  @override
  String get testConnectionButton => 'Probar conexión';

  @override
  String get enableAiLyricGeneration => 'Activar generación de letras con IA';

  @override
  String get enableAiLyricTranslation => 'Activar traducción de letras con IA';

  @override
  String get notNow => 'Ahora no';

  @override
  String get startSetup => 'Comenzar configuración';

  @override
  String get chooseAiProvider => 'Elegir proveedor de IA';

  @override
  String get backStep => 'Anterior';

  @override
  String get continueAction => 'Continuar';

  @override
  String get nextStep => 'Siguiente';

  @override
  String get configureApiKey => 'Configurar clave API';

  @override
  String get saveAndFinish => 'Guardar y finalizar';

  @override
  String get testing => 'Probando...';

  @override
  String get noteTitle => 'Nota';

  @override
  String get deepseekTextInputOnlyNote =>
      'DeepSeek solo admite entrada de texto. Para generar letras o ajustar línea de tiempo, se necesita otro proveedor.';

  @override
  String retryAttemptOfMax(Object attempt, Object maxRetry) {
    return 'Intento $attempt de $maxRetry';
  }

  @override
  String generatingTaskKind(Object taskKind) {
    return 'Generando $taskKind';
  }

  @override
  String connectionTestException(Object error) {
    return 'Error de prueba de conexión: $error';
  }

  @override
  String get testingConnectionProgress => 'Probando conexión...';

  @override
  String get clear => 'Limpiar';

  @override
  String get enterDoubaoApiKey => 'Ingresar clave API de Doubao';

  @override
  String get doubaoApiKeyDescription =>
      'Ingresa tu clave API de Volcano/Doubao para generación y traducción de letras.';

  @override
  String get enterDeepseekApiKey => 'Ingresar clave API de DeepSeek';

  @override
  String get deepseekApiKeyDescription =>
      'Ingresa tu clave API de DeepSeek solo para traducción de letras.';

  @override
  String get pleaseEnterApiKeyHint => 'Por favor, ingresa la clave API';

  @override
  String get platform => 'Plataforma';

  @override
  String get showRecommendedOnly => 'Mostrar solo modelos recomendados';

  @override
  String get noAvailableChannels => 'No hay canales disponibles';

  @override
  String get noMatchingModels => 'No se encontraron modelos coincidentes';

  @override
  String get leaveEmpty => 'Dejar vacío';

  @override
  String get leaveEmptyFallbackDescription =>
      'Selecciona esto para no establecer un modelo de respaldo.';

  @override
  String get modelSearchHint => 'Ingresa nombre o ID del modelo';

  @override
  String sendFilesFailed(Object error) {
    return 'Error al enviar archivos: $error';
  }

  @override
  String get scanningFolderMusic =>
      'Escaneando la carpeta en busca de archivos de música...';

  @override
  String scanFolderFailed(Object error) {
    return 'Error al escanear la carpeta: $error';
  }

  @override
  String get noMusicFilesFound =>
      'No se encontraron archivos de música compatibles en esta carpeta';

  @override
  String sendFolderFailed(Object error) {
    return 'Error al enviar la carpeta: $error';
  }

  @override
  String get lanSharingStartFailed =>
      'Error al iniciar el uso compartido en LAN. Verifica que los permisos de red local estén habilitados.';

  @override
  String syncingLyricsToDevice(Object deviceName) {
    return 'Sincronizando letras con $deviceName...';
  }

  @override
  String syncLyricsSuccess(Object matched, Object overwritten, Object skipped) {
    return 'Sincronización exitosa: $matched coincidieron, $overwritten actualizadas, $skipped omitidas';
  }

  @override
  String syncLyricsFailed(Object error) {
    return 'Error al sincronizar letras: $error';
  }

  @override
  String syncingLyricsFromDevice(Object deviceName) {
    return 'Recibiendo letras de $deviceName...';
  }

  @override
  String get transferInProgressDoNotLeave =>
      'Transferencia en curso. No salgas de la página de uso compartido.';

  @override
  String get lanSharingTitle => 'Conexión LAN';

  @override
  String get lanSharingEnabledStatus => 'Uso compartido en LAN activado';

  @override
  String get lanSharingDisabledStatus => 'Uso compartido en LAN desactivado';

  @override
  String lanSharingRunningStatus(Object ip, Object port) {
    return 'IP local: $ip (Puerto: $port)';
  }

  @override
  String get lanSharingDefaultOffHint =>
      'Desactivado por defecto. Al activarlo se solicitará permiso de LAN.';

  @override
  String get receiveDirectoryNotSetWarning =>
      'No se ha establecido un directorio de recepción. Se recomienda configurarlo.';

  @override
  String get receiveDirectoryNoWritePermission =>
      'El directorio actual no tiene permisos de escritura. Por favor, cámbielo.';

  @override
  String get restoreDefaultDirectory => 'Restaurar directorio predeterminado';

  @override
  String get chooseOtherDirectory => 'Elegir otro directorio';

  @override
  String get receiveDirectoryRestoredDefault =>
      'Se ha restaurado el directorio de recepción predeterminado';

  @override
  String receiveDirectoryUpdated(Object path) {
    return 'Directorio de recepción actualizado a: $path';
  }

  @override
  String get receiveDirectoryTitle => 'Directorio de recepción de archivos';

  @override
  String get linkCopiedToClipboard => 'Enlace copiado al portapapeles';

  @override
  String get nearbyDevices => 'Dispositivos cercanos';

  @override
  String get searchingDevices => 'Buscando otros dispositivos en la LAN...';

  @override
  String get startSharingToFindDevices =>
      'Activa el uso compartido para comenzar a buscar dispositivos';

  @override
  String get deviceOnline => 'En línea';

  @override
  String get deviceOffline => 'Desconectado';

  @override
  String get sendMusicFiles => 'Enviar archivos de música';

  @override
  String get sendFolder => 'Enviar carpeta';

  @override
  String get syncLyricsToDeviceAction =>
      'Sincronizar letras a este dispositivo';

  @override
  String loadDevicesError(Object error) {
    return 'Error al cargar dispositivos: $error';
  }

  @override
  String incomingFilesFormat(Object name1, Object name2, Object count) {
    return '$name1, $name2 y otros $count archivos';
  }

  @override
  String get incomingTransferRequestTitle =>
      'Solicitud de transferencia de archivos entrante';

  @override
  String incomingTransferFrom(Object senderName) {
    return 'Solicitud de \"$senderName\":';
  }

  @override
  String fileSizeMb(Object sizeMb) {
    return 'Tamaño del archivo: $sizeMb MB';
  }

  @override
  String get receiveFileHint =>
      'Los archivos recibidos se guardarán automáticamente en la carpeta de música local y se agregarán a la biblioteca.';

  @override
  String get reject => 'Rechazar';

  @override
  String get accept => 'Aceptar';

  @override
  String get incomingLyricsImportTitle => 'Solicitud de importación de letras';

  @override
  String incomingLyricsImportFrom(Object senderName, Object count) {
    return 'El dispositivo \"$senderName\" solicitó importar letras para $count canciones.';
  }

  @override
  String get lyricsRequestRejected =>
      'El dispositivo remoto rechazó la solicitud de sincronización de letras.';

  @override
  String sendCompleted(Object fileName) {
    return '\"$fileName\" enviado';
  }

  @override
  String receiveCompleted(int count) {
    return '$count canciones recibidas exitosamente';
  }

  @override
  String transferCancelledWithReason(Object direction, Object reason) {
    return '$direction cancelada ($reason)';
  }

  @override
  String transferFailedFormat(Object direction, Object fileName) {
    return '$direction \"$fileName\" falló';
  }

  @override
  String sendingToDevice(Object deviceName) {
    return 'Enviando a $deviceName';
  }

  @override
  String receivingFromDevice(Object deviceName) {
    return 'Recibiendo de $deviceName';
  }

  @override
  String progressFormat(Object percent) {
    return 'Progreso: $percent%';
  }

  @override
  String get currentlyTransferring => 'Transfiriendo actualmente';

  @override
  String get fileConflictTitle => 'Conflicto de archivos';

  @override
  String get fileConflictMessage =>
      'El dispositivo de destino ya tiene un archivo con el mismo nombre:';

  @override
  String get fileConflictChooseAction => 'Selecciona la acción a realizar:';

  @override
  String get skipAction => 'Saltar';

  @override
  String get overwriteAction => 'Sobrescribir';

  @override
  String get skipAllAction => 'Saltar todo';

  @override
  String get overwriteAllAction => 'Sobrescribir todo';

  @override
  String get sendDirection => 'Enviar';

  @override
  String get receiveDirection => 'Recibir';

  @override
  String get fileAssociationEnabled => 'Asociación activada';

  @override
  String get fileAssociationDisabled => 'Asociación desactivada';

  @override
  String get windowsAutoRepairShortcut =>
      'Reparar acceso directo del menú Inicio automáticamente';

  @override
  String get windowsAutoRepairShortcutDescription =>
      'Verificar y crear el acceso directo del menú Inicio en cada inicio para mostrar el nombre e icono correctos del control multimedia';

  @override
  String get confirmDisableShortcutRepair => '¿Deshabilitar esta función?';

  @override
  String get confirmDisableShortcutRepairContent =>
      'Sin el acceso directo del menú Inicio, los controles multimedia de Windows pueden mostrar la app como \"Desconocida\" y sin icono. ¿Está seguro de que desea deshabilitar esto?';

  @override
  String get confirmDisable => 'Deshabilitar';

  @override
  String get enableSystemTray => 'Habilitar bandeja del sistema';

  @override
  String get enableSystemTrayDescription =>
      'Mostrar icono en la bandeja del sistema para control rápido de reproducción';

  @override
  String get closeToTray => 'Minimizar a la bandeja al cerrar';

  @override
  String get closeToTrayDescription =>
      'Mantener la reproducción en segundo plano al cerrar la ventana principal sin salir de la aplicación';

  @override
  String get closeWindowActionTitle => 'Al cerrar la ventana';

  @override
  String get closeWindowActionDescription =>
      'Elegir qué hacer al hacer clic en el botón de cerrar la ventana principal';

  @override
  String get closeWindowActionAsk => 'Preguntar siempre';

  @override
  String get closeWindowActionMinimize => 'Minimizar a la bandeja del sistema';

  @override
  String get closeWindowActionExit => 'Salir de la aplicación';

  @override
  String get closeWindowActionRemember =>
      'Recordar mi elección y no volver a preguntar';

  @override
  String get closeWindowActionTrayDisabledTip =>
      '(Debe habilitar la bandeja del sistema primero)';

  @override
  String get closeWindowDialogTitle => 'Confirmación de cierre';

  @override
  String get closeWindowDialogContent =>
      'Por favor seleccione la acción al hacer clic en el botón cerrar:';

  @override
  String get googleAiStudioApiKey => 'Google AI Studio API Key';

  @override
  String get openRouterApiKey => 'OpenRouter API Key';

  @override
  String get doubaoApiKey => 'Doubao API Key';

  @override
  String get deepseekApiKey => 'DeepSeek API Key';

  @override
  String get unexpectedResponseFormat => 'Formato de respuesta inesperado.';

  @override
  String get baseUrl => 'Base URL';

  @override
  String get openaiCompatibleEndpoint =>
      'Punto de conexión de API compatible con OpenAI';

  @override
  String onboardingAddedDirectoriesCount(Object count) {
    return 'Directorios añadidos ($count):';
  }

  @override
  String get gnomeDisksOpenFailed =>
      'No se pudo abrir la Utilidad de Discos automáticamente. Abra \"Discos\" manualmente desde el menú de aplicaciones.';

  @override
  String get gnomeDisksNotInstalled =>
      'gnome-disks no está instalado. Abra la utilidad de discos de su sistema para configurar.';

  @override
  String get linuxMountGuideTitle => 'Configurar montaje automático de disco';

  @override
  String get linuxMountGuideDescription =>
      'Por defecto, Linux no monta automáticamente las particiones externas. Si no configura el montaje al inicio, la ruta de las particiones externas puede cambiar tras cada reinicio, impidiendo que el reproductor acceda al directorio de música. Para evitarlo, configure la partición que contiene su música para que se monte automáticamente al inicio.';

  @override
  String get linuxMountGuideWarning =>
      'Advertencia: Si su música se encuentra en una partición de disco externa o interna que requiere montaje, DEBE configurarla para \"montarse automáticamente al inicio del sistema\". De lo contrario, es posible que no se encuentre el directorio de música después de reiniciar o que se le solicite ingresar una contraseña para acceder a él.';

  @override
  String get linuxMountGuideStep1 =>
      '1. Abra la utilidad \"Discos\" del sistema';

  @override
  String get linuxMountGuideStep2 =>
      '2. Seleccione la partición de música, haga clic en el icono de engranaje ⚙️ (Opciones adicionales de partición)';

  @override
  String get linuxMountGuideStep3 =>
      '3. Seleccione \"Editar opciones de montaje\", desactive \"Valores predeterminados de sesión de usuario\" y marque \"Montar al inicio del sistema\"';

  @override
  String get linuxMountGuideOpenButton =>
      'Abrir Administrador de discos (Disks)';

  @override
  String get unmute => 'Activar sonido';

  @override
  String get mute => 'Silenciar';

  @override
  String get disableSystemTray => 'Deshabilitar bandeja del sistema';

  @override
  String get restoreWindow => 'Restaurar ventana';

  @override
  String get hideWindow => 'Ocultar ventana';

  @override
  String get onboardingAndroidBatteryTitle =>
      'Protección de reproducción en segundo plano';

  @override
  String get onboardingAndroidBatteryDescription =>
      'Debido a las estrictas políticas de optimización de batería de Android, para evitar que la reproducción de música se detenga en segundo plano, recomendamos configurar la restricción de batería de Vynody a «Sin restricciones» (Unrestricted).';

  @override
  String get onboardingAndroidBatteryStep1 =>
      '1. Toque el botón «Ir a Ajustes» a continuación.';

  @override
  String get onboardingAndroidBatteryStep2 =>
      '2. Permita omitir las optimizaciones de batería en el cuadro de diálogo del sistema o vaya a los ajustes de batería.';

  @override
  String get onboardingAndroidBatteryStep3 =>
      '3. Si es redirigido a los ajustes, seleccione «Sin restricciones».';

  @override
  String get onboardingAndroidBatteryButton => 'Ir a Ajustes';

  @override
  String get onboardingAndroidBatteryStatusOptimized =>
      'Estado: Restringido (la reproducción puede detenerse en segundo plano)';

  @override
  String get onboardingAndroidBatteryStatusUnrestricted =>
      'Estado: Sin restricciones (recomendado, reproducción protegida)';

  @override
  String get onboardingAndroidMediaTitle => 'Acceder a la biblioteca de música';

  @override
  String get onboardingAndroidMediaDescription =>
      'Una vez concedido el permiso, Vynody podrá leer directamente toda la música de la biblioteca del sistema sin seleccionar carpetas manualmente. También puede importar carpetas manualmente sin conceder el permiso.';

  @override
  String get onboardingAndroidMediaStep1 =>
      '1. Listo para usar: Muestra instantáneamente toda la música de tu teléfono';

  @override
  String get onboardingAndroidMediaStep2 =>
      '2. Detección automática: La música nueva aparece automáticamente en la biblioteca';

  @override
  String get onboardingAndroidMediaStep3 =>
      '3. Privacidad garantizada: Solo lee archivos de audio locales y no sube automáticamente tu biblioteca (excepto al usar servicios en la nube como letras IA)';

  @override
  String get onboardingAndroidMediaButton =>
      'Conceder acceso a la biblioteca de música';

  @override
  String get onboardingAndroidMediaStatusGranted =>
      'Estado: Concedido (Recomendado)';

  @override
  String get onboardingAndroidMediaStatusNotGranted =>
      'Estado: No concedido (puede importar carpetas manualmente más tarde)';

  @override
  String get exitApp => 'Salir';

  @override
  String get openPlaybackOnDirectorySongTap =>
      'Ir a la página de reproducción al tocar una canción';

  @override
  String get openPlaybackOnDirectorySongTapDescription =>
      'Abre automáticamente la página de reproducción al tocar una canción en la vista de carpetas.';

  @override
  String get defaultToLyricsModeOnPlaybackOpen =>
      'Modo de letras por defecto en la página de reproducción';

  @override
  String get defaultToLyricsModeOnPlaybackOpenDescription =>
      'Muestra automáticamente el modo de letras al abrir la página de reproducción.';

  @override
  String get rewindToStartOnPrevious => 'Volver al inicio con anterior';

  @override
  String get rewindToStartOnPreviousDescription =>
      'Si la reproducción supera los 3 segundos, hacer clic en anterior vuelve al inicio en lugar de cambiar de pista';

  @override
  String get tapCoverToEnterLyricsMode =>
      'Toca la portada para entrar en modo letras';

  @override
  String get longPressLyricsPanelToOpenMenu =>
      'Mantén presionado el panel de letras para abrir el menú';

  @override
  String get gotIt => 'Entendido';

  @override
  String get doubleSpeedPlayingSwipeUpToLock =>
      'Avance rápido... Desliza hacia arriba para bloquear';

  @override
  String get doubleSpeedLockedSwipeDownToUnlock =>
      'Avance rápido bloqueado. Mantén presionado y desliza hacia abajo para desbloquear';

  @override
  String get doubleSpeedUnlocked => 'Avance rápido desbloqueado';

  @override
  String get lyricsImportExportHeader => 'Importar y exportar';

  @override
  String get exportAction => 'Exportar';

  @override
  String get importAction => 'Importar';

  @override
  String get exportLyricsLabel => 'Exportar copia de letras';

  @override
  String get exportLyricsDescription =>
      'Exportar todas las letras en caché y ajustadas a un archivo JSON';

  @override
  String get importLyricsLabel => 'Importar copia de letras';

  @override
  String get importLyricsDescription =>
      'Importar caché de letras desde un archivo JSON exportado';

  @override
  String get importLyrics => 'Importar letra';

  @override
  String get importLyricsSuccess => 'Letra importada correctamente';

  @override
  String get importLyricsFailed => 'Error al importar la letra';

  @override
  String get emptyLyricsFile => 'El archivo de letra está vacío';

  @override
  String exportSuccess(int count) {
    return '$count letras exportadas exitosamente.';
  }

  @override
  String exportFailed(String error) {
    return 'Error al exportar: $error';
  }

  @override
  String importSuccess(int count) {
    return '¡Importación completa! $count letras importadas exitosamente.';
  }

  @override
  String importFailed(String error) {
    return 'Error al importar: $error';
  }

  @override
  String get importConflictsTitle => 'Conflictos de importación';

  @override
  String importConflictsMessage(int conflictCount) {
    return 'Se encontraron $conflictCount letras conflictivas en la copia de seguridad (existen localmente pero son diferentes). Selecciona cómo proceder:';
  }

  @override
  String get overwriteAll => 'Sobrescribir todo';

  @override
  String get skipAllConflicts => 'Omitir conflictos';

  @override
  String get decideOneByOne => 'Decidir uno por uno';

  @override
  String conflictResolutionTitle(int current, int total) {
    return 'Resolver conflicto ($current/$total)';
  }

  @override
  String get conflictExistingLabel => 'Letras existentes';

  @override
  String get conflictImportedLabel => 'Letras importadas';

  @override
  String conflictSourceLabel(String source) {
    return 'Origen: $source';
  }

  @override
  String conflictTimeLabel(String time) {
    return 'Tiempo: $time';
  }

  @override
  String get overwriteThis => 'Sobrescribir';

  @override
  String get skipThis => 'Omitir';

  @override
  String get overwriteRemaining => 'Sobrescribir restantes';

  @override
  String get skipRemaining => 'Omitir restantes';

  @override
  String get invalidBackupFile => 'Archivo de respaldo no válido';

  @override
  String get exportLogs => 'Exportar registros';

  @override
  String get supportOnAfdian => 'Apóyanos en Afdian';

  @override
  String get exportLogsSuccess => 'Registros exportados con éxito';

  @override
  String get exportLogsFailed => 'Error al exportar registros';

  @override
  String get noLogFileFound => 'No se encontró el archivo de registro';

  @override
  String get uiDisplayScale => 'Escala de la interfaz';

  @override
  String get uiDisplayScaleDescription =>
      'Ajustar globalmente el tamaño de los elementos y texto de la interfaz, adaptado a pantallas de vehículos';

  @override
  String get uiDisplayScaleDialogTitle => 'Escala de interfaz / Modo vehículo';

  @override
  String uiDisplayScaleCurrent(int percent) {
    return 'Escala actual: $percent%';
  }

  @override
  String get audioSettings => 'Ajustes de audio';

  @override
  String get audioSettingsDescription =>
      'Administra la salida de audio, el ecualizador, el fundido y la normalización de volumen.';

  @override
  String get equalizerBandCount => 'Cantidad de bandas del ecualizador';

  @override
  String get equalizerBandCountDescription =>
      'Configurar la cantidad de bandas mostradas en el ecualizador. Los modos con muchas bandas activarán desplazamiento horizontal suave.';

  @override
  String bandsCountOption(int count) {
    return '$count bandas';
  }

  @override
  String get enableFadeEffect => 'Efecto de desvanecimiento de audio';

  @override
  String get enableFadeEffectDescription =>
      'Activar transiciones suaves de desvanecimiento y fundido cruzado al cambiar de canción, reproducir y pausar';

  @override
  String get buttonLayoutSettings => 'Diseño de botones';

  @override
  String get playbackButtonLayoutTitle =>
      'Diseño de controles de la página de reproducción';

  @override
  String get playbackButtonLayoutDescription =>
      'Personaliza el orden y la visualización de los botones en las filas de 7 y 5 botones';

  @override
  String get topButtonsRowTitle => 'Orden de la fila de 7 botones';

  @override
  String get mainButtonsRowTitle =>
      'Botones izquierdo y derecho de la fila de 5 botones';

  @override
  String get mainControlsLeftButton => 'Botón izquierdo';

  @override
  String get mainControlsRightButton => 'Botón derecho';

  @override
  String get lyricsHeaderRightButtonTitle =>
      'Botón derecho cuando la barra de título de letras está contraída';

  @override
  String get resetButtonOrder => 'Restablecer diseño predeterminado';

  @override
  String get btnMore => 'Menú más';

  @override
  String get btnFavorite => 'Favorito';

  @override
  String get btnPlaylistMode => 'Modo de reproducción';

  @override
  String get btnShuffle => 'Reproducción aleatoria';

  @override
  String get btnTagCompletion => 'Completado de etiquetas';

  @override
  String get btnSleepTimer => 'Temporizador';

  @override
  String get btnEqualizer => 'Ecualizador';

  @override
  String get btnVisualizer => 'Visualizador';

  @override
  String get btnVolume => 'Volumen';

  @override
  String get remoteControlAction => 'Control remoto';

  @override
  String get remoteControlRequestTitle => 'Solicitud de control remoto';

  @override
  String remoteControlRequestFrom(String name) {
    return 'El dispositivo \"$name\" solicita controlar la reproducción';
  }

  @override
  String get remotePinPairHint =>
      'Introduce el siguiente código PIN de emparejamiento en el dispositivo de control:';

  @override
  String get remotePinExpiresIn => 'El PIN expira en:';

  @override
  String get allowDirectly => 'Permitir directamente';

  @override
  String get enterRemotePinTitle => 'Emparejamiento de dispositivos';

  @override
  String enterRemotePinPrompt(String name) {
    return 'Introduce el código PIN de 4 dígitos que se muestra en \"$name\":';
  }

  @override
  String get remotePinInvalid =>
      'PIN no válido o caducado. Inténtalo de nuevo.';

  @override
  String remotePinCooldown(int seconds) {
    return 'PIN incorrecto, reintentar en $seconds s';
  }

  @override
  String remotePinAttemptsRemaining(int count) {
    return '($count intentos restantes)';
  }

  @override
  String get remotePinTooManyAttempts =>
      'Demasiados intentos fallidos. Sesión de emparejamiento expirada.';

  @override
  String get remoteConnected => 'Conectado';

  @override
  String get remoteConnecting => 'Conectando...';

  @override
  String get remoteDisconnect => 'Desconectar';

  @override
  String get remoteConnectFailed => 'Error al conectar de forma remota';

  @override
  String controlledByRemoteDevices(String devices) {
    return 'Controlado por los siguientes dispositivos remotos: $devices';
  }

  @override
  String get trustedDevicesTitle => 'Dispositivos remotos de confianza';

  @override
  String get manageTrustedDevicesTitle =>
      'Gestionar dispositivos remotos de confianza';

  @override
  String get removeTrustedDevice => 'Eliminar confianza';

  @override
  String get noMusicPlaying => 'No hay música reproduciéndose';

  @override
  String get previousSong => 'Canción anterior';

  @override
  String get nextSong => 'Siguiente canción';

  @override
  String get shufflePlayback => 'Reproducción aleatoria';

  @override
  String get allowRemoteControlTitle => 'Permitir control remoto';

  @override
  String get allowRemoteControlSubtitle =>
      'Permitir que otros dispositivos LAN controlen la reproducción tras el emparejamiento';

  @override
  String get onlyAllowTrustedRemoteControlTitle =>
      'Solo permitir dispositivos de confianza';

  @override
  String get onlyAllowTrustedRemoteControlSubtitle =>
      'Solo permitir la conexión directa de dispositivos de confianza, rechazando silenciosamente nuevas solicitudes de vinculación';

  @override
  String get onlyTrustedDevicesNoDevicesHint =>
      'Aún no hay dispositivos de confianza. Vincula un dispositivo primero.';

  @override
  String get onlyTrustedRemoteDevicesAllowed =>
      'El host solo permite el control desde dispositivos de confianza';

  @override
  String get remoteControlDisabledOnHost =>
      'El control remoto está desactivado en el dispositivo de destino';

  @override
  String get trustThisDevice =>
      'Confiar en este dispositivo y permitirlo automáticamente en el futuro';

  @override
  String get remoteRequestRejected =>
      'La solicitud de conexión fue rechazada por el dispositivo de destino.';

  @override
  String get turkishLanguage => 'Turco';

  @override
  String get nativeLanguageTr => 'Türkçe';

  @override
  String trustedDevicesCount(int count) {
    return '$count dispositivos de confianza';
  }

  @override
  String get noTrustedDevices => 'No hay dispositivos de confianza';

  @override
  String get noTrustedDevicesHint =>
      'Los dispositivos aparecerán aquí tras marcar «Confiar en este dispositivo» al vincular';

  @override
  String pairedAtFormat(String time) {
    return 'Vinculado el: $time';
  }

  @override
  String transferCancelled(String direction) {
    return '$direction cancelada';
  }

  @override
  String get audioFiles => 'Archivos de audio';

  @override
  String get remotePairCancelledByClient =>
      'La solicitud de vinculación fue cancelada por el dispositivo de destino.';

  @override
  String get proFeatureAiLyricsTitle =>
      'Letras IA palabra por palabra & Traducción';

  @override
  String get proFeatureAiLyricsDesc =>
      'Generación de letras de karaoke palabra por palabra con IA, alineación y traducción';

  @override
  String get proFeatureTagCompletionTitle => 'Autocompletado de metadatos';

  @override
  String get proFeatureTagCompletionDesc =>
      'Completado automático de etiquetas y metadatos de álbumes mediante MusicBrainz';

  @override
  String get proFeatureEqualizerTitle =>
      'Ecualizador multibanda y velocidad (EQ)';

  @override
  String get proFeatureEqualizerDesc =>
      'Ajuste de frecuencia profesional, velocidad de reproducción 0.5x–5.0x, ganancia y estilos personalizados';

  @override
  String get proFeatureCustomThemeColorTitle =>
      'Temas de espectro completo y colores avanzados';

  @override
  String get proFeatureCustomThemeColorDesc =>
      'Desbloquea la paleta de selección de color libre y colores de tema preestablecidos premium exclusivos';

  @override
  String get proFeatureFftVisualizerTitle =>
      'Espectro de audio FFT en tiempo real';

  @override
  String get proFeatureFftVisualizerDesc =>
      '6 estilos de espectro (Barras clásicas, Onda suave, Tapas flotantes, Halo radial, Matriz de neón, Onda espejada) y modo ambiente a pantalla completa';

  @override
  String get proFeatureWaveformBarTitle => 'Barra de progreso de forma de onda';

  @override
  String get proFeatureWaveformBarDesc =>
      'Extracción de forma de onda en tiempo real con navegación interactiva fluida';

  @override
  String get proFeatureLanSharingTitle =>
      'Sincronización de listas y letras entre dispositivos';

  @override
  String get proFeatureLanSharingDesc =>
      'Sincronización ultrarrápida de listas de reproducción, letras y archivos en red local';

  @override
  String get proFeatureRemoteControlTitle => 'Control remoto multidispositivo';

  @override
  String get proFeatureRemoteControlDesc =>
      'Conexión fluida y control de reproducción inalámbrico entre dispositivos';

  @override
  String get proFeatureTranscoderTitle => 'Conversor de audio por lotes';

  @override
  String get proFeatureTranscoderDesc =>
      'Conversión rápida de formatos sin pérdida y exportación por lotes para portátiles';

  @override
  String get proFeatureCloudLibraryTitle => 'Biblioteca multimedia en la nube';

  @override
  String get proFeatureCloudLibraryDesc =>
      'Transmita y explore servidores multimedia remotos a través de WebDAV, Navidrome, Jellyfin y SMB';

  @override
  String get proFeatureDynamicMeshBackgroundTitle => 'Fondo de malla dinámico';

  @override
  String get proFeatureDynamicMeshBackgroundDesc =>
      'Animación de degradado fluido generado a partir de la carátula con velocidad personalizable';

  @override
  String get proFeatureCustomImageBackgroundTitle =>
      'Fondo de reproducción personalizado';

  @override
  String get proFeatureCustomImageBackgroundDesc =>
      'Importe sus imágenes y fotos favoritas como fondo inmersivo de reproducción';

  @override
  String get proFeatureBlendedArtworkBackgroundTitle =>
      'Portada fusionada inmersiva';

  @override
  String get proFeatureBlendedArtworkBackgroundDesc =>
      'Portada a sangre con desenfoque suave en los bordes y degradado ambiental bicolor para pantallas panorámicas';

  @override
  String get proFeatureWasapiExclusiveTitle =>
      'Modo exclusivo WASAPI y Bit-Perfect';

  @override
  String get proFeatureWasapiExclusiveDesc =>
      'Omite el mezclador de Windows para una salida de audio directa y perfecta';

  @override
  String get proCommunityUnlocked =>
      'Edición comunitaria: todas las funciones Pro desbloqueadas permanentemente';

  @override
  String proTrialActive(int days) {
    return 'Prueba gratuita activa (quedan $days días)';
  }

  @override
  String get proTrialExpired =>
      'Prueba gratuita finalizada. Actualice a Pro para desbloquear';

  @override
  String get proPermanentlyActivated =>
      'Todas las funciones Pro activadas permanentemente';

  @override
  String proStatusTrialTitle(int days) {
    return 'Estado de licencia: prueba gratuita de $days días activa';
  }

  @override
  String get proStatusTrialExpiredTitle =>
      'Estado de licencia: prueba finalizada (funciones limitadas)';

  @override
  String get proStatusActivatedTitle =>
      'Estado de licencia: Vynody Pro activado';

  @override
  String proSettingsTrialRemaining(int days) {
    return 'Quedan $days días de prueba';
  }

  @override
  String get proSettingsUpgradePrompt =>
      'Actualice para desbloquear letras IA, espectro FFT y funciones Pro';

  @override
  String get proSettingsLifetimeNotice =>
      'Incluye todas las funciones Pro y futuras actualizaciones';

  @override
  String proSettingsCardTrialSubtitle(int days) {
    return 'Quedan $days días · Disfruta de letras sincronizadas con IA, sincronización entre dispositivos y más';
  }

  @override
  String get proSettingsCardExpiredSubtitle =>
      'Mejora a Pro para desbloquear letras sincronizadas con IA, sincronización entre dispositivos y más';

  @override
  String get proSettingsCardActivatedSubtitle =>
      'Acceso completo a letras sincronizadas con IA, sincronización entre dispositivos y más';

  @override
  String get proSettingsUpgrade => 'Actualizar';

  @override
  String get proSettingsView => 'Ver';

  @override
  String get connectingToStore => 'Conectando con la tienda...';

  @override
  String get buyFullVersionWindowsTrial =>
      'Comprar versión completa en Microsoft Store';

  @override
  String get buyFullVersionWindows =>
      'Comprar versión completa en Microsoft Store';

  @override
  String unlockProLifetimeWithPrice(String price) {
    return '$price Desbloqueo permanente de Pro';
  }

  @override
  String get buyProTrialEarly => 'Comprar licencia Pro permanente';

  @override
  String get upgradeToProNow => 'Actualizar a Pro ahora';

  @override
  String get iUnderstand => 'Entendido';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get redeemCode => 'Canjear código';

  @override
  String get restoringPurchases => 'Restaurando compras...';

  @override
  String get sharingProDescription =>
      'La interconexión LAN es una función exclusiva de Vynody Pro. Desbloquéela para disfrutar de transferencia ultrarrápida, sincronización de biblioteca y control remoto inalámbrico en red local.';

  @override
  String get sharingHighlightSpeedTitle => 'Transferencia LAN ultrarrápida';

  @override
  String get sharingHighlightSpeedDesc =>
      'Transferencia directa P2P de música sin pérdida y listas por Wi-Fi sin consumo de datos ni compresión.';

  @override
  String get sharingHighlightSyncTitle =>
      'Sincronización de biblioteca y letras';

  @override
  String get sharingHighlightSyncDesc =>
      'Envío con un clic de letras y canciones descargadas para mantener sincronizados sus dispositivos.';

  @override
  String get sharingHighlightRemoteTitle => 'Control remoto inalámbrico';

  @override
  String get sharingHighlightRemoteDesc =>
      'Conexión multidispositivo para controlar reproducción, cambiar de pista y ajustar volumen sin cables.';

  @override
  String get sharingHighlightSecurityTitle =>
      'Cifrado TLS de extremo a extremo';

  @override
  String get sharingHighlightSecurityDesc =>
      'Cifrado completo mediante certificados TLS y emparejamiento seguro de dispositivos.';

  @override
  String get upgradeToProToUnlock => 'Actualizar a Vynody Pro';

  @override
  String get proOneTimePurchaseNotice =>
      'Compra única, desbloquea permanentemente todas las funciones Pro en esta plataforma';

  @override
  String get proOneTimePurchaseNoticeApple =>
      'Compra única, desbloquea permanentemente todas las funciones Pro en plataformas Apple (iPhone / iPad / Mac)';

  @override
  String get proUniversalPurchaseNoticeApple =>
      'Una sola compra, compatible con iPhone, iPad y Mac';

  @override
  String get iapPurchaseSuccess =>
      '¡Vynody Pro comprado con éxito! ¡Gracias por su apoyo!';

  @override
  String get iapRestoreSuccess =>
      '¡Compras de Vynody Pro restauradas con éxito!';

  @override
  String iapPurchaseCancelledOrFailed(String message) {
    return 'Compra no completada o cancelada: $message';
  }

  @override
  String get tabLanSharing => 'Transferencia LAN y Control';

  @override
  String get tabCloudServers => 'Servidores de medios en la nube';

  @override
  String get addRemoteServer => 'Añadir servidor de medios';

  @override
  String get editRemoteServer => 'Editar servidor de medios';

  @override
  String get serverName => 'Nombre del servidor';

  @override
  String get serverNameAlreadyExists =>
      'El nombre del servidor ya existe. Por favor elija otro.';

  @override
  String get serverType => 'Tipo de servidor';

  @override
  String get serverUrl => 'URL del servidor';

  @override
  String get serverUsername => 'Usuario';

  @override
  String get serverPassword => 'Password / Token';

  @override
  String get customPath => 'Ruta personalizada (opcional)';

  @override
  String get maxBitRate => 'Tasa de bits máxima de transcodificación (kbps)';

  @override
  String get ignoreSsl => 'Ignorar errores de certificado SSL';

  @override
  String get connectionSuccess => 'Conectado exitosamente';

  @override
  String get connectionFailed => 'Error de conexión';

  @override
  String get noRemoteServers => 'No hay servidores de medios añadidos';

  @override
  String get noRemoteServersDesc =>
      'Añade servidores Navidrome (Subsonic) o WebDAV para transmitir tu música privada';

  @override
  String get browseServer => 'Explorar';

  @override
  String get manageServer => 'Gestionar';

  @override
  String get deleteServerConfirm =>
      '¿Estás seguro de que deseas eliminar esta conexión de servidor?';

  @override
  String get remoteSongCannotEditTags =>
      'No se pueden modificar las etiquetas de canciones remotas';

  @override
  String get addToServerPlaylist =>
      'Añadir a la lista de reproducción del servidor';

  @override
  String get addToLocalPlaylist => 'Añadir a la lista de reproducción local';

  @override
  String get serverPlaylists => 'Listas de reproducción del servidor';

  @override
  String get localPlaylists => 'Listas de reproducción locales';

  @override
  String get createNewServerPlaylist =>
      'Crear lista de reproducción en el servidor';

  @override
  String get downloadSong => 'Descargar canción';

  @override
  String get downloadAlbum => 'Descargar álbum completo';

  @override
  String get downloadArtist => 'Descargar todas las canciones del artista';

  @override
  String downloadStarted(Object title) {
    return 'Descargando: $title';
  }

  @override
  String downloadCompleted(Object title) {
    return 'Guardado en la biblioteca local: $title';
  }

  @override
  String downloadFailed(Object error) {
    return 'Error de descarga: $error';
  }

  @override
  String get alreadyDownloaded =>
      'Esta canción ya existe en la biblioteca local';

  @override
  String get starItem => 'Marcar como favorito en el servidor';

  @override
  String get unstarItem => 'Desmarcar de favoritos en el servidor';

  @override
  String get starredSuccess => 'Añadido a favoritos en el servidor';

  @override
  String get unstarredSuccess => 'Eliminado de favoritos en el servidor';

  @override
  String batchDownloadStarted(Object count) {
    return 'Descargando $count canciones en segundo plano...';
  }

  @override
  String batchDownloadCompleted(Object count) {
    return '$count canciones descargadas en la biblioteca local';
  }

  @override
  String get viewAlbum => 'Ver álbum';

  @override
  String get viewArtist => 'Ver artista';

  @override
  String get downloadManager => 'Gestor de descargas';

  @override
  String get downloadingTab => 'Descargando';

  @override
  String get completedTab => 'Completado';

  @override
  String get pauseAll => 'Pausar todo';

  @override
  String get resumeAll => 'Reanudar todo';

  @override
  String get cancelAll => 'Cancelar todo';

  @override
  String get clearCompleted => 'Borrar historial';

  @override
  String get noActiveDownloads => 'No hay descargas activas';

  @override
  String get noCompletedDownloads => 'No hay descargas completadas';

  @override
  String get viewDownloadProgress => 'Ver progreso';

  @override
  String get addedToDownloadQueue => 'Añadido a la cola de descarga';

  @override
  String batchAddedToDownloadQueue(Object count) {
    return '$count canciones añadidas a la cola de descarga';
  }

  @override
  String get downloadFolder => 'Ubicación de descarga';

  @override
  String get downloadAllAudio => 'Descargar todo el audio de la carpeta';

  @override
  String get starredSongs => 'Canciones favoritas';

  @override
  String get starredSongsDesc => 'Canciones favoritas en el servidor Navidrome';

  @override
  String get starredArtists => 'Artistas favoritos';

  @override
  String get starredAlbums => 'Álbumes favoritos';

  @override
  String get shuffleAlbumOrder => 'Mezclar orden de álbumes';

  @override
  String get threeDView => 'Vista 3D';

  @override
  String receiveFailed(Object fileName) {
    return 'Error al recibir «$fileName»';
  }

  @override
  String get quickPresets => 'Ajustes rápidos';

  @override
  String get presetStandard => '100% Estándar';

  @override
  String get presetModerate => '125% Moderado';

  @override
  String get presetCarRecommended => '135% Recomendado para coche';

  @override
  String get presetLarge => '150% Grande';

  @override
  String get safFallbackScanningNotice =>
      '(Permiso de medios no concedido, escaneo SAF activado, puede ser más lento)';

  @override
  String get justNow => 'Justo ahora';

  @override
  String minutesAgo(Object minutes) {
    return 'Hace $minutes min';
  }

  @override
  String todayTime(Object time) {
    return 'Hoy $time';
  }

  @override
  String yesterdayTime(Object time) {
    return 'Ayer $time';
  }

  @override
  String get playlists => 'Listas de reproducción';

  @override
  String get songs => 'Canciones';

  @override
  String createdPlaylistSuccess(String name) {
    return 'Lista de reproducción creada: $name';
  }

  @override
  String get loadingAlbumTracks => 'Cargando pistas del álbum...';

  @override
  String get loadingArtistTracks => 'Cargando pistas del artista...';

  @override
  String get downloadPrepLoadingTracks => 'Cargando pistas';

  @override
  String get downloadPrepQueueingTracks => 'Añadiendo a la cola de descargas';

  @override
  String trackLoadLoadedKnown(int loaded, int total) {
    return '$loaded de $total cargadas';
  }

  @override
  String trackLoadLoadedUnknown(int loaded) {
    return '$loaded cargadas';
  }

  @override
  String trackLoadQueuedKnown(int loaded, int total) {
    return '$loaded de $total en cola';
  }

  @override
  String trackLoadQueuedUnknown(int loaded) {
    return '$loaded en cola';
  }

  @override
  String get loadingFolderAudio => 'Cargando audio de la carpeta...';

  @override
  String get noAudioFilesInFolder => 'No hay archivos de audio en esta carpeta';

  @override
  String failedToLoadFolder(String error) {
    return 'Error al cargar la carpeta: $error';
  }

  @override
  String get starFailed => 'Error al marcar como favorito';

  @override
  String playAlbumFailed(String error) {
    return 'Error al reproducir el álbum: $error';
  }

  @override
  String get sortAllAZ => 'Todos (A-Z)';

  @override
  String get sortRecentlyPlayed => 'Reproducido recientemente';

  @override
  String get sortMostPlayed => 'Más reproducidos';

  @override
  String get sortStarred => 'Favoritos';

  @override
  String get sortRandom => 'Aleatorio';

  @override
  String get filterAlbums => 'Filtrar álbumes...';

  @override
  String get filterSongs => 'Filtrar canciones...';

  @override
  String get noSongsOnServer => 'No se encontraron canciones en el servidor';

  @override
  String get noMatchingSongs => 'No hay canciones coincidentes';

  @override
  String get searchInGenre => 'Buscar álbumes o canciones en este género';

  @override
  String get noMatchingInGenre => 'No hay álbumes ni canciones coincidentes';

  @override
  String get searchInArtist => 'Buscar álbumes o canciones de este artista';

  @override
  String get noMatchingInArtist => 'No hay álbumes ni canciones coincidentes';

  @override
  String get searchInYear => 'Buscar álbumes o canciones de este año';

  @override
  String get noMatchingInYear => 'No hay álbumes ni canciones coincidentes';

  @override
  String errorLoadingSongs(String error) {
    return 'Error al cargar canciones: $error';
  }

  @override
  String get starredSongsOnly => 'Favoritos';

  @override
  String get loadMore => 'Cargar más';

  @override
  String get filterArtists => 'Filtrar artistas...';

  @override
  String get searchPlaylists => 'Buscar listas de reproducción...';

  @override
  String get searchRemoteHint => 'Buscar canciones, álbumes, artistas...';

  @override
  String get searchLibraryHint =>
      'Buscar canciones, álbumes, artistas, listas de reproducción...';

  @override
  String errorLoadingAlbums(String error) {
    return 'Error al cargar álbumes: $error';
  }

  @override
  String get noAlbumsOnServer => 'No se encontraron álbumes en el servidor';

  @override
  String get noMatchingAlbums => 'No hay álbumes coincidentes';

  @override
  String get playAlbum => 'Reproducir álbum';

  @override
  String get shuffleAlbum => 'Reproducir álbum aleatoriamente';

  @override
  String errorLoadingArtists(String error) {
    return 'Error al cargar artistas: $error';
  }

  @override
  String get noArtistsFound => 'No se encontraron artistas';

  @override
  String get noMatchingArtists => 'No hay artistas coincidentes';

  @override
  String get noArtistSelected => 'Ningún artista seleccionado';

  @override
  String errorLoadingPlaylists(String error) {
    return 'Error al cargar listas de reproducción: $error';
  }

  @override
  String get noPlaylistsFound => 'No se encontraron listas de reproducción';

  @override
  String get noMatchingPlaylists =>
      'No hay listas de reproducción coincidentes';

  @override
  String get noPlaylistSelected => 'Ninguna lista de reproducción seleccionada';

  @override
  String get typeToSearch => 'Escriba algo para buscar';

  @override
  String get albumNotFound => 'No se encontraron detalles del álbum';

  @override
  String playingTracksCount(int count) {
    return 'Reproduciendo $count pistas';
  }

  @override
  String get artistNotFound =>
      'No se encontraron detalles del artista en el servidor';

  @override
  String get noTracksForArtist => 'No se encontraron pistas para este artista';

  @override
  String get noAlbumsForArtist => 'No se encontraron álbumes para este artista';

  @override
  String get playlistNotFound =>
      'No se encontraron detalles de la lista en el servidor';

  @override
  String removedFromPlaylistSuccess(String title) {
    return '«$title» eliminado de la lista de reproducción';
  }

  @override
  String get removeTrackFailed => 'Error al eliminar la pista';

  @override
  String get playlistDeleted => 'Lista de reproducción eliminada';

  @override
  String get deletePlaylistFailed =>
      'Error al eliminar la lista de reproducción';

  @override
  String byAuthor(String author) {
    return 'por $author';
  }

  @override
  String get downloadAllTracks => 'Descargar todo';

  @override
  String get downloadFailedGeneric => 'Descarga fallida';

  @override
  String downloadPaused(String progress) {
    return 'En pausa ($progress%)';
  }

  @override
  String get waitingInQueue => 'En cola de espera...';

  @override
  String get downloadCancelled => 'Cancelado';

  @override
  String get remoteServerDownloadsDisabled =>
      'Las descargas están deshabilitadas en este servidor';

  @override
  String get remoteDownloadNotAudioResponse =>
      'El servidor devolvió una página de error en lugar de audio. Revisa la configuración del proxy inverso';

  @override
  String get remoteDownloadUnauthorized =>
      'El servidor rechazó la descarga: fallo de autenticación o sin permiso de descarga';

  @override
  String get remoteDownloadTrackMissing =>
      'Esta pista ya no está en el servidor. Puede haberse eliminado o no ser accesible';

  @override
  String fileNotFoundAtPath(String path) {
    return 'Archivo no encontrado en $path';
  }

  @override
  String addedTracksToPlaylistSuccess(int count, String name) {
    return 'Se han añadido $count pista(s) a «$name»';
  }

  @override
  String get addToPlaylistFailed =>
      'Error al añadir a la lista de reproducción';

  @override
  String errorAddingToPlaylist(String error) {
    return 'Error al añadir a la lista de reproducción: $error';
  }

  @override
  String createdPlaylistWithTracksSuccess(String name, int count) {
    return 'Lista de reproducción «$name» creada con $count pista(s)';
  }

  @override
  String get createServerPlaylistFailed =>
      'Error al crear la lista de reproducción en el servidor';

  @override
  String errorCreatingPlaylist(String error) {
    return 'Error al crear la lista de reproducción: $error';
  }

  @override
  String get noServerPlaylistsFound =>
      'No se encontraron listas de reproducción del servidor';

  @override
  String get download => 'Descargar';

  @override
  String get resume => 'Reanudar';

  @override
  String get remove => 'Eliminar';

  @override
  String get refresh => 'Actualizar';

  @override
  String get copyFilePath => 'Copiar ruta del archivo';

  @override
  String get openFolder => 'Abrir carpeta';

  @override
  String get copyFolderName => 'Copiar nombre de carpeta';

  @override
  String get copyFolderPath => 'Copiar ruta de carpeta';

  @override
  String errorWithMessage(String error) {
    return 'Error: $error';
  }

  @override
  String get importPlaylist => 'Importar lista de reproducción';

  @override
  String get exportPlaylist => 'Exportar lista de reproducción';

  @override
  String get exportPlaylistAsM3u => 'Exportar como M3U';

  @override
  String importPlaylistSuccess(String name, int count) {
    return 'Lista \"$name\" importada con éxito ($count canciones)';
  }

  @override
  String get exportPlaylistSuccess => 'Lista de reproducción exportada';

  @override
  String importPlaylistFailed(String error) {
    return 'Error al importar lista: $error';
  }

  @override
  String exportPlaylistFailed(String error) {
    return 'Error al exportar lista: $error';
  }

  @override
  String get noSongsInPlaylist => 'No hay canciones en la lista';

  @override
  String get sendPlaylistsToDeviceAction => 'Enviar listas al dispositivo';

  @override
  String get selectPlaylistsToSend => 'Seleccionar listas para enviar';

  @override
  String sendPlaylistsSuccess(int count) {
    return '$count lista(s) enviada(s) con éxito';
  }

  @override
  String receivePlaylistsSuccess(int count) {
    return '$count lista(s) recibida(s) con éxito';
  }

  @override
  String sendPlaylistsFailed(String error) {
    return 'Error al enviar listas: $error';
  }

  @override
  String syncingPlaylistsToDevice(String device) {
    return 'Enviando listas a «$device»...';
  }

  @override
  String get incomingPlaylistImportTitle =>
      'Solicitud de listas de reproducción';

  @override
  String incomingPlaylistImportFrom(
    String senderName,
    int count,
    int songsCount,
  ) {
    return 'El dispositivo «$senderName» desea enviarle $count listas ($songsCount canciones).';
  }

  @override
  String get noPlaylistsAvailable => 'No hay listas disponibles';

  @override
  String get playlistRequestRejected => 'La solicitud de listas fue rechazada';

  @override
  String get windowsAudioOutputTitle => 'Modo de salida de audio (Windows)';

  @override
  String get windowsAudioOutputDescription =>
      'Seleccione el modo Compartido o el modo Exclusivo WASAPI (el modo exclusivo omite el mezclador de audio de Windows para una salida Bit-Perfect de alta fidelidad).';

  @override
  String get audioOutputModeShared => 'Modo compartido estándar';

  @override
  String get audioOutputModeExclusive => 'Modo exclusivo WASAPI (Bit-Perfect)';

  @override
  String get audioOutputDeviceTitle => 'Dispositivo de salida de audio';

  @override
  String get audioOutputDeviceDefault =>
      'Dispositivo de audio predeterminado del sistema';

  @override
  String get wasapiBitPerfectTitle =>
      'Ajustar frecuencia de muestreo automáticamente (Bit-Perfect)';

  @override
  String get wasapiBitPerfectDescription =>
      'Configura automáticamente la frecuencia de muestreo del DAC para que coincida con la pista de audio sin remuestreo.';

  @override
  String get wasapiReleaseOnPauseTitle => 'Liberar dispositivo al pausar';

  @override
  String get wasapiReleaseOnPauseDescription =>
      'Libera temporalmente el punto de conexión de audio al pausar para que otras aplicaciones puedan reproducir audio.';

  @override
  String get activeHardwareFormatTitle => 'Formato de hardware activo';

  @override
  String get activeHardwareFormatDescription =>
      'Frecuencia de muestreo y profundidad de bits activas del DAC';

  @override
  String get activeHardwareBitPerfectBadge => 'Bit-Perfect Directo';

  @override
  String get exclusiveModeTitle => 'Modo exclusivo';

  @override
  String get exclusiveModeTooltip =>
      'El modo exclusivo WASAPI está activo (el dispositivo de audio está reservado exclusivamente)';

  @override
  String get toggleWasapiExclusive => 'Alternar modo exclusivo WASAPI';

  @override
  String get toggleWasapiExclusiveDescription =>
      'Alternar rápidamente entre la salida de audio exclusiva WASAPI y compartida (Windows)';

  @override
  String get wasapiExclusiveShortcutTitle => 'Acceso directo de cambio rápido';

  @override
  String get wasapiExclusiveShortcutDescription =>
      'Use el atajo para alternar rápidamente entre el modo exclusivo y compartido';

  @override
  String get wasapiExclusiveEnabledNotice => 'Modo exclusivo WASAPI activado';

  @override
  String get audioSharedModeEnabledNotice =>
      'Cambiado al modo de audio compartido';

  @override
  String get editShortcutTitle => 'Editar atajo';

  @override
  String get nonRecommendedModelWarningTitle =>
      'Aviso de modelo no recomendado';

  @override
  String nonRecommendedModelWarningMessage(
    String currentModel,
    String recommendedModel,
  ) {
    return 'El modelo actual de generación de letras es \"$currentModel\", pero se recomienda \"$recommendedModel\". Los modelos no recomendados pueden generar letras inexactas o desalineadas. ¿Desea cambiar al modelo recomendado?';
  }

  @override
  String get switchAndGenerate => 'Cambiar al recomendado';

  @override
  String get continueGeneration => 'Continuar';

  @override
  String get abortGeneration => 'Cancelar';

  @override
  String get doNotShowAgain => 'No volver a mostrar';

  @override
  String get proxySettingsTitle => 'Proxy de red';

  @override
  String get proxySettingsDescription =>
      'Configurar el servidor proxy para solicitudes de red, portadas y streaming de audio';

  @override
  String get proxyMode => 'Modo de proxy';

  @override
  String get proxyModeSystem => 'Seguir sistema';

  @override
  String get proxyModeSystemDesc =>
      'Detectar automáticamente la configuración de proxy del sistema operativo';

  @override
  String get proxyModeDirect => 'Directo (sin proxy)';

  @override
  String get proxyModeDirectDesc =>
      'Conectar directamente a la red sin usar ningún proxy';

  @override
  String get proxyModeCustom => 'Proxy personalizado';

  @override
  String get proxyModeCustomDesc =>
      'Especificar manualmente la dirección y el puerto del servidor proxy HTTP';

  @override
  String get proxyHost => 'Dirección del servidor proxy';

  @override
  String get proxyHostHint => 'p. ej. 127.0.0.1 o proxy.example.com';

  @override
  String get proxyPort => 'Puerto del proxy';

  @override
  String get proxyPortHint => 'p. ej. 7890';

  @override
  String get proxyBypass => 'Omitir proxy para (lista blanca)';

  @override
  String get proxyBypassHint =>
      'Separado por comas o punto y coma, p. ej. localhost, 127.0.0.1, <local>';

  @override
  String get proxyTestConnection => 'Probar conexión';

  @override
  String get proxyTestSuccess => 'Prueba de conexión con proxy exitosa';

  @override
  String get proxyTestFailed => 'Error en la prueba de conexión con proxy';

  @override
  String get proxyHostPortInvalid =>
      'Ingresa una dirección de proxy y un puerto válidos';

  @override
  String get sortPlaylists => 'Ordenar listas de reproducción';

  @override
  String get sortServerOrder => 'Orden del servidor';

  @override
  String get sortRecentlyUpdated => 'Recientemente actualizado';

  @override
  String get sortRecentlyCreated => 'Creado recientemente';

  @override
  String get sortCustom => 'Orden personalizado';

  @override
  String get addToMediaLibrary => 'Añadir a la biblioteca multimedia';

  @override
  String get removeFromMediaLibrary => 'Eliminar de la biblioteca multimedia';

  @override
  String get addedToMediaLibrary =>
      'Añadido a la biblioteca multimedia, escaneando en segundo plano...';

  @override
  String get removedFromMediaLibrary => 'Eliminado de la biblioteca multimedia';

  @override
  String get indexingRemoteFolders => 'Indexando carpetas remotas...';

  @override
  String get remoteMediaFolders => 'Carpetas de red remotas';

  @override
  String get remoteFolderAlreadyIndexed =>
      'La carpeta ya está indexada en la biblioteca';

  @override
  String get remoteLibraryDisconnectConfirm =>
      '¿Desconectar de esta biblioteca? Tendrás que volver a conectarte para abrirla. La reproducción no se ve afectada.';

  @override
  String get remoteLibrary => 'Biblioteca remota';

  @override
  String get remoteLibraryOverview => 'Resumen';

  @override
  String get remoteLibraryBadge => 'Nube';

  @override
  String get remoteLibraryTooltip => 'De biblioteca multimedia remota';

  @override
  String get remoteSourceTitle => 'Fuente de medios remota';

  @override
  String get remoteServer => 'Servidor';

  @override
  String get remoteChannel => 'Tipo de canal';

  @override
  String get remoteFolder => 'Carpeta remota';

  @override
  String get remoteFilePath => 'Ruta remota';

  @override
  String get copyPath => 'Copiar ruta';

  @override
  String get pathCopied => 'Ruta copiada al portapapeles';

  @override
  String get viewInRemoteFolder => 'Ver en carpeta remota';

  @override
  String get remoteServerNotFound =>
      'Servidor de medios asociado no encontrado';

  @override
  String get visualizerCapDropSpeed => 'Velocidad de caída de tapas';

  @override
  String get desktopLyrics => 'Letras de escritorio';

  @override
  String get enableDesktopLyrics => 'Habilitar letras de escritorio';

  @override
  String get enableDesktopLyricsDescription =>
      'Mostrar letras flotantes translúcidas siempre en primer plano';

  @override
  String get desktopLyricsWaylandPinHint =>
      'Debido a las restricciones de Wayland, la aplicación no puede fijar la ventana siempre encima automáticamente. Pulse Alt+Space para abrir el menú de la ventana o use el menú contextual o los ajustes del sistema para activar «Siempre encima».';

  @override
  String get lockDesktopLyrics => 'Bloquear posición de letras';

  @override
  String get lockDesktopLyricsDescription =>
      'Fija la posición de la ventana e impide moverla; pasa el cursor para controles';

  @override
  String get desktopLyricsShowTranslation =>
      'Mostrar traducción / letras de dos líneas';

  @override
  String get desktopLyricsShowTranslationDescription =>
      'Si la canción tiene traducción, muestra ambas líneas en las letras de escritorio';

  @override
  String get desktopLyricsShowBackground => 'Fondo oscuro persistente';

  @override
  String get desktopLyricsShowBackgroundDescription =>
      'Muestra un fondo translúcido tipo cápsula para mejorar la legibilidad sobre fondos claros';

  @override
  String desktopLyricsFontSize(int size) {
    return 'Tamaño de fuente de letras ($size px)';
  }

  @override
  String get noTranslationAiPrompt =>
      'La canción actual no tiene traducción. ¿Generar traducción con IA?';

  @override
  String get noKaraokeAiPrompt =>
      'La canción actual no tiene letras palabra por palabra. ¿Convertir a letras sincronizadas/karaoke con IA?';

  @override
  String get wordByWordLyricsEnabled => 'Letras palabra por palabra activadas';

  @override
  String get wordByWordLyricsDisabled =>
      'Letras palabra por palabra desactivadas';

  @override
  String get ignoreSslDescription =>
      'Para certificados SSL autofirmados o internos';

  @override
  String get copyCoverFailed => 'Error al copiar la portada';

  @override
  String get folderIsEmpty => 'La carpeta está vacía';

  @override
  String get openDesktopLyrics => 'Abrir letras de escritorio';

  @override
  String get closeDesktopLyrics => 'Cerrar letras de escritorio';

  @override
  String get unlockDesktopLyrics =>
      'Desbloquear letras de escritorio (habilitar arrastre)';

  @override
  String get lockDesktopLyricsTray =>
      'Bloquear letras de escritorio (posición fija)';

  @override
  String get msStoreLaunchFailed =>
      'No se pudo abrir Microsoft Store. Busque y compre en la tienda.';

  @override
  String get storeConnectFailed =>
      'No se puede conectar a la tienda de aplicaciones. Compruebe la conexión e inténtelo de nuevo.';

  @override
  String get msStoreSyncSuccess =>
      'Estado de compra y licencia de Microsoft Store sincronizado';

  @override
  String get allProFeaturesUnlocked =>
      'No es necesario canjear en la versión actual. Todas las funciones Pro están desbloqueadas.';

  @override
  String get cannotConnectToMediaServer =>
      'No se puede conectar al servidor de medios. Compruebe si el servicio está activo.';

  @override
  String get playQueue => 'Cola de reproducción';

  @override
  String get clearPlaybackQueue => 'Vaciar cola de reproducción';

  @override
  String get confirmClearPlaybackQueue =>
      '¿Seguro que quieres vaciar todas las canciones de la cola?';

  @override
  String get exitMultiSelect => 'Salir de selección múltiple';

  @override
  String selectedItemsCount(Object count) {
    return '$count seleccionados';
  }

  @override
  String removeFromQueueWithCount(Object count) {
    return 'Eliminar de la cola ($count canciones)';
  }

  @override
  String get cancelSelection => 'Deseleccionar';

  @override
  String get multiSelect => 'Selección múltiple';

  @override
  String get create => 'Crear';

  @override
  String get moreOptions => 'Más opciones';

  @override
  String get detachToStandaloneWindow => 'Separar en ventana independiente';

  @override
  String get closeDrawer => 'Cerrar panel';

  @override
  String get queueEmptyDragHint =>
      'Arrastra canciones aquí desde la biblioteca, carpetas o listas';

  @override
  String get appendToQueueEnd => 'Añadir al final de la cola';

  @override
  String addedSongsToQueueEnd(Object count) {
    return '$count canciones añadidas al final de la cola';
  }

  @override
  String playlistSongsCleared(Object name) {
    return '\"$name\" vaciada';
  }

  @override
  String playlistDeletedWithName(Object name) {
    return 'Lista \"$name\" eliminada';
  }

  @override
  String get clearSongs => 'Vaciar canciones';

  @override
  String get playlistEmptyDragHint =>
      'Arrastra canciones de la biblioteca\no arrastra archivos de audio locales directamente aquí';

  @override
  String get standaloneQueueWindowTitle =>
      'Cola de reproducción y listas - Vynody';

  @override
  String get standaloneQueueManagerTitle => 'Cola de reproducción - Vynody';

  @override
  String get dockBackToMainWindow => 'Acoplar a la ventana principal';

  @override
  String get unpin => 'Desanclar de primer plano';

  @override
  String get playNow => 'Reproducir ahora';

  @override
  String get standalonePlaylistDragHint =>
      'Arrastra archivos locales directamente aquí para añadirlos';

  @override
  String get standaloneQueueDragHint =>
      'Arrastra canciones aquí desde la biblioteca, carpetas o fuentes externas';

  @override
  String get closeStandaloneQueue => 'Cerrar cola independiente';

  @override
  String get collapsePlayQueue => 'Plegar cola de reproducción';

  @override
  String get expandPlayQueue => 'Desplegar cola de reproducción';

  @override
  String get enableLyricsTranslation => 'Activar traducción de letras';

  @override
  String get disableLyricsTranslation => 'Desactivar traducción de letras';

  @override
  String get generateLyricsTranslation => 'Generar traducción de letras';

  @override
  String get enableWordByWordLyrics => 'Activar letras palabra por palabra';

  @override
  String get disableWordByWordLyrics => 'Desactivar letras palabra por palabra';

  @override
  String get generateWordByWordLyrics => 'Generar letras palabra por palabra';

  @override
  String get lyricsTranslationEnabled => 'Traducción de letras activada';

  @override
  String get lyricsTranslationDisabled => 'Traducción de letras desactivada';

  @override
  String get enableDescending => 'Activar orden descendente';

  @override
  String get currentlyDescending => 'Ordenado descendentemente actualmente';

  @override
  String get currentlyAscending => 'Ordenado ascendentemente actualmente';

  @override
  String get librarySourceFilterTitle => 'Filtro de fuentes de biblioteca';

  @override
  String get librarySourceAll => 'Toda la música';

  @override
  String get librarySourceAllDescription =>
      'Incluye música local y toda la música remota indexada';

  @override
  String get librarySourceLocalOnly => 'Solo dispositivo local';

  @override
  String get librarySourceLocalOnlyDescription =>
      'Solo muestra música almacenada en este dispositivo';

  @override
  String get librarySourceIndexedRemote => 'Servidores remotos indexados';

  @override
  String get visualizerStyle => 'Estilo del espectro';

  @override
  String get visualizerStyleBars => 'Barras clásicas';

  @override
  String get visualizerStyleSmoothWave => 'Onda suave';

  @override
  String get visualizerStyleFloatingBars => 'Barras flotantes';

  @override
  String get visualizerStyleRadial => 'Halo radial';

  @override
  String get visualizerStyleMatrix => 'Matriz de neón';

  @override
  String get visualizerStyleMirroredWave => 'Onda espejada';

  @override
  String get replaceButton => 'Reemplazar botón';

  @override
  String selectedArtistsWithTotalSongs(Object artistCount, Object songCount) {
    return '$artistCount artistas seleccionados ($songCount canciones)';
  }

  @override
  String get jellyfinAlbum => 'Álbum de Jellyfin';

  @override
  String get navidromeAlbum => 'Álbum de Navidrome';

  @override
  String get jellyfinArtist => 'Artista de Jellyfin';

  @override
  String get navidromeArtist => 'Artista de Navidrome';

  @override
  String get jellyfinPlaylist => 'Lista de Jellyfin';

  @override
  String get navidromePlaylist => 'Lista de Navidrome';

  @override
  String get unknownPlaylist => 'Lista desconocida';

  @override
  String get loadingServerPlaylists => 'Cargando listas del servidor...';

  @override
  String get jellyfinMediaDeletionPermissionHint =>
      ' (Comprueba si el usuario de Jellyfin tiene el permiso \"Permitir eliminar medios\")';

  @override
  String get trialResetDialogTitle => 'Periodo de prueba restablecido';

  @override
  String trialResetDialogSubtitle(Object days) {
    return 'Prueba Pro completa de $days días restaurada';
  }

  @override
  String trialResetDialogMessage(Object days) {
    return 'Debido a problemas en versiones anteriores, hemos restablecido su periodo de prueba Pro de $days días. Todas las funciones prémium están activas nuevamente. ¡Gracias por su comprensión y apoyo!';
  }

  @override
  String get trialResetDialogButton => 'Empezar';

  @override
  String get eqClippingWarning =>
      'Volumen demasiado alto. Reduce la ganancia de previo para evitar distorsión.';

  @override
  String get eqAutoPreamp => 'Preamp auto';

  @override
  String get eqAutoPreampTooltip =>
      'Reduce automáticamente la ganancia de previo para evitar distorsión';

  @override
  String get lyricsTimelineTitle => 'Línea de tiempo de letras';

  @override
  String lyricsTimelineSubtitle(int count) {
    return 'Conserva hasta $count instantáneas de modificaciones recientes para comparar y restaurar en cualquier momento';
  }

  @override
  String get lyricsTimelineMaxHistoryLabel => 'Límite del historial de letras';

  @override
  String get lyricsTimelineMaxHistoryDescription =>
      'Número máximo de versiones del historial guardadas por canción (hasta 50)';

  @override
  String lyricsTimelineMaxHistoryCountOption(int count) {
    return '$count registros';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionDefault(int count) {
    return '$count registros (predeterminado)';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionMax(int count) {
    return '$count registros (máximo)';
  }

  @override
  String get restoreThisVersion => 'Restaurar esta versión';

  @override
  String get noTimelineHistory => 'Sin historial de modificaciones';

  @override
  String get noTimelineHistoryHint =>
      'Las instantáneas se guardarán automáticamente aquí cuando edites, ajustes la línea de tiempo o importes letras';

  @override
  String get currentVersion => 'Versión actual';

  @override
  String get timelineActionManualEdit => 'Edición manual';

  @override
  String get timelineActionTimelineAdjust => 'Ajuste de tiempo';

  @override
  String get timelineActionOnlineMatch => 'Coincidencia en línea';

  @override
  String get timelineActionImportFile => 'Archivo importado';

  @override
  String get timelineActionAiGenerate => 'Generado por IA';

  @override
  String get timelineActionInitial => 'Letra inicial';

  @override
  String get timelineActionRestore => 'Reversión';

  @override
  String get lyricsRestoredSuccess => 'Letra restaurada con éxito';

  @override
  String get genres => 'Géneros';

  @override
  String get viewGenreDetails => 'Ver detalles del género';

  @override
  String get copyGenreName => 'Copiar nombre del género';

  @override
  String selectedGenresWithTotalSongs(Object genreCount, Object songCount) {
    return '$genreCount géneros seleccionados ($songCount canciones)';
  }

  @override
  String get viewYearDetails => 'Ver detalles del año';

  @override
  String get copyYearName => 'Copiar año';

  @override
  String get years => 'Años';

  @override
  String get unknownYear => 'Año desconocido';

  @override
  String selectedYearsWithTotalSongs(Object yearCount, Object songCount) {
    return '$yearCount años seleccionados ($songCount canciones)';
  }

  @override
  String get ratedSongs => 'Calificadas';

  @override
  String get thisWeekTop => 'Lo más escuchado esta semana';

  @override
  String get thisWeekTopSubtitle =>
      'Las canciones más reproducidas en los últimos 7 días';

  @override
  String get thisWeekTopAlbumsSubtitle =>
      'Los álbumes más reproducidos en los últimos 7 días';

  @override
  String get timeMachine => 'Máquina del tiempo';

  @override
  String get timeMachineSubtitle => 'Redescubre tus antiguos favoritos';

  @override
  String get timeMachineSongsSubtitle =>
      'Redescubre tus canciones favoritas del pasado';

  @override
  String get emptyTimeMachineSongs =>
      'Aún no hay canciones favoritas pasadas para redescubrir';

  @override
  String get topRated => 'Mejor valoradas';

  @override
  String get topRatedSubtitle => 'Tu colección de 4 a 5 estrellas';

  @override
  String get emptyTimeMachine =>
      'Aún no hay favoritos pasados para redescubrir';

  @override
  String get emptyTopRated => 'No hay canciones de 4 a 5 estrellas todavía';

  @override
  String get emptyThisWeekTop => 'No hay historial de reproducción esta semana';

  @override
  String get quickEntries => 'Acceso rápido';

  @override
  String get viewAll => 'Ver todo';

  @override
  String get ratedSongsSubtitle =>
      'Todas las canciones calificadas en tu biblioteca';

  @override
  String get emptyRatedSongs => 'No hay canciones calificadas todavía';

  @override
  String get sortRating => 'Calificación';

  @override
  String get sortSongTitle => 'Título de la canción';

  @override
  String get sortArtist => 'Artista';

  @override
  String get sortByName => 'Nombre';

  @override
  String get sortAlbumCount => 'Número de álbumes';

  @override
  String get allStars => 'Todas las estrellas';

  @override
  String get homeTab => 'Biblioteca';

  @override
  String get allPlaylists => 'Todas las listas de reproducción';

  @override
  String get viewPlaylistDetails => 'Ver detalles de la lista de reproducción';

  @override
  String get lastFmSectionTitle => 'Last.fm';

  @override
  String get lastFmSectionDescription =>
      'Registra lo que estás escuchando en tu cuenta de Last.fm.';

  @override
  String get lastFmScrobblingEnabledTitle => 'Activar scrobbling';

  @override
  String get lastFmScrobblingEnabledDescription =>
      'Las pistas se registran en Last.fm cuando superan el umbral de escucha.';

  @override
  String get lastFmScrobbleRemoteTitle => 'Incluir bibliotecas remotas';

  @override
  String get lastFmScrobbleRemoteDescription =>
      'Registra pistas de Subsonic, Jellyfin, WebDAV y SMB. Si tu servidor ya envía a Last.fm, activar esto duplicará los registros.';

  @override
  String get lastFmAccountTitle => 'Cuenta';

  @override
  String get lastFmNotConnected => 'Sin conectar';

  @override
  String lastFmConnectedAs(Object username) {
    return 'Conectado como $username';
  }

  @override
  String get lastFmConnect => 'Conectar Last.fm';

  @override
  String get lastFmCompleteAuthorization => 'Ya he autorizado';

  @override
  String get lastFmDisconnect => 'Desconectar';

  @override
  String get lastFmAuthorizationPending =>
      'Se ha abierto la página de autorización en el navegador.';

  @override
  String get lastFmAuthorizationHint =>
      'Inicia sesión en Last.fm en el navegador y autoriza a Vynody; luego vuelve y pulsa \"Ya he autorizado\".';

  @override
  String get lastFmAuthorizationSuccess => 'Conectado a Last.fm.';

  @override
  String lastFmAuthorizationFailed(Object message) {
    return 'Error de conexión: $message';
  }

  @override
  String get lastFmOpenAuthorizationPage => 'Reabrir página de autorización';

  @override
  String lastFmLastScrobble(Object time) {
    return 'Último envío correcto: $time';
  }

  @override
  String get lastFmNeverScrobbled => 'Todavía no se ha enviado ningún registro';

  @override
  String lastFmPendingCount(Object count) {
    return '$count pendientes de envío';
  }

  @override
  String get lastFmCredentialsMissing =>
      'Esta compilación no incluye las credenciales de Last.fm, por lo que el scrobbling no está disponible.';

  @override
  String lanSyncLyricsReceived(int added, int updated, int skipped) {
    return 'Letras sincronizadas: $added añadidas, $updated actualizadas, $skipped omitidas';
  }

  @override
  String lanSyncLyricsSent(int count) {
    return 'Letras enviadas: $count canciones';
  }

  @override
  String lanSyncLyricsSyncResult(
    int matched,
    int added,
    int updated,
    int skipped,
  ) {
    return 'Sincronización completada: $matched coincidentes, $added añadidas, $updated actualizadas, $skipped omitidas';
  }

  @override
  String lanSyncPlaylistsReceived(int playlists, int songs) {
    return 'Se recibieron $playlists lista(s), $songs canción(es)';
  }

  @override
  String lanSyncPlaylistsReceivedPartial(
    int playlists,
    int songs,
    int missing,
  ) {
    return 'Se recibieron $playlists lista(s), $songs canción(es), $missing sin coincidencia';
  }

  @override
  String lanSyncPlaylistsSent(int playlists, int songs) {
    return 'Se enviaron $playlists lista(s), $songs canción(es)';
  }

  @override
  String lanSyncErrorStatus(int status) {
    return 'El otro dispositivo devolvió un error (HTTP $status)';
  }

  @override
  String get lanSyncErrorTimeout =>
      'Se agotó el tiempo de conexión. Comprueba que ambos dispositivos estén en la misma red.';

  @override
  String get lanSyncErrorNetwork => 'No se pudo conectar al dispositivo';

  @override
  String lanSyncPlaylistsAmbiguous(int count) {
    return '$count canción(es) tenían varios candidatos; se usó la más probable';
  }

  @override
  String get lanSyncErrorBusy =>
      'Ya hay una sincronización en curso con este dispositivo';

  @override
  String get lanSyncErrorSessionExpired =>
      'La sesión de transferencia caducó. Inténtalo de nuevo.';

  @override
  String get lanSyncProgressPreparing =>
      'Preparando lo que se va a sincronizar…';

  @override
  String get lanSyncProgressTransferring => 'Transfiriendo';

  @override
  String get lanSyncProgressImporting => 'Importando';

  @override
  String get lanSyncProgressIngesting => 'Añadiendo a la biblioteca…';

  @override
  String lanSyncProgressCount(int processed, int total) {
    return '$processed/$total';
  }

  @override
  String get lanSyncCancel => 'Cancelar';

  @override
  String get lanSyncCancelling => 'Cancelando…';

  @override
  String get lanSyncCancelled => 'Sincronización cancelada';

  @override
  String lanSyncSendingTo(String device) {
    return 'Enviando a $device';
  }

  @override
  String lanSyncReceivingFrom(String device) {
    return 'Recibiendo de $device';
  }

  @override
  String get lanSyncResultTitle => 'Sincronización completada';

  @override
  String get lanSyncResultPlaylists => 'Listas';

  @override
  String get lanSyncResultAdded => 'Añadidas';

  @override
  String get lanSyncResultUpdated => 'Actualizadas';

  @override
  String get lanSyncResultSkipped => 'Omitidas';

  @override
  String get lanSyncResultMissing => 'Sin coincidencia';

  @override
  String get lanSyncResultAmbiguous => 'Varias coincidencias';

  @override
  String lanSyncResultMoreSamples(int count) {
    return '$count más…';
  }

  @override
  String get lanSyncViewDetails => 'Ver detalles';

  @override
  String get lanSyncLastSync => 'Última sincronización';

  @override
  String get lanSyncLastSyncNever =>
      'Este dispositivo aún no se ha sincronizado';

  @override
  String get animationsAndEffectsGroup => 'Animaciones y efectos';

  @override
  String get playingIndicatorAnimation =>
      'Animación del indicador de reproducción';

  @override
  String get playingIndicatorAnimationDescription =>
      'Al desactivarla, la canción actual muestra un icono estático de pausa o reproducción en lugar del ecualizador animado.';

  @override
  String get miniPlayerSpectrum => 'Espectro del mini reproductor';

  @override
  String get miniPlayerSpectrumDescription =>
      'Al desactivarlo, se oculta el espectro FFT detrás del mini reproductor de la barra flotante.';

  @override
  String get blurEffect => 'Efectos de desenfoque y cristal esmerilado';

  @override
  String get blurEffectDescription =>
      'Usa desenfoque tipo cristal en el dock, diálogos y paneles flotantes. Desactivarlo reduce la carga de GPU y mejora la fluidez.';

  @override
  String get lyricsBlurEffect => 'Efecto de desenfoque de letras';

  @override
  String get lyricsBlurEffectDescription =>
      'Aplica desenfoque gaussiano a las líneas no enfocadas en el modo de letras.';

  @override
  String get searchResultsCurrentFolder => 'Carpeta actual y subcarpetas';

  @override
  String get searchResultsGlobal => 'Resultados globales';

  @override
  String get searchResultsFolders => 'Carpetas coincidentes';

  @override
  String get searchResultsSongs => 'Canciones coincidentes';

  @override
  String get remoteSearchCachedTitle => 'Elementos en caché';

  @override
  String get remoteSearchDeepAction =>
      'Búsqueda profunda en el servidor remoto';

  @override
  String get remoteSearchDeepSearching =>
      'Buscando en profundidad en el directorio remoto...';

  @override
  String get remoteSearchDeepStop => 'Detener búsqueda';

  @override
  String get remoteSearchDeepCompleted => 'Búsqueda profunda completada';

  @override
  String get searchFolderHint => 'Buscar canciones o carpetas...';

  @override
  String get spatialAudio => 'Audio espacial';

  @override
  String get spatialAudioOff => 'Desactivado';

  @override
  String get spatialAudioConcertHall => 'Sala de conciertos';

  @override
  String get spatialAudioNaturalEcho => 'Eco suave';

  @override
  String get spatialAudioOffDescription =>
      'Sonido original sin reverberación espacial';

  @override
  String get spatialAudioConcertHallDescription =>
      'Escenario sonoro amplio e inmersivo de sala de conciertos';

  @override
  String get spatialAudioNaturalEchoDescription =>
      'Eco sutil y natural que conserva los detalles originales';

  @override
  String get proFeatureUsbAudioExclusiveTitle => 'Modo exclusivo USB DAC';

  @override
  String get proFeatureUsbAudioExclusiveDesc =>
      'Omite el remuestreo del sistema Android y envía audio PCM directamente a DAC USB externos';

  @override
  String get androidUsbAudioTitle => 'Salida de audio USB';

  @override
  String get androidUsbAudioDescription =>
      'Omite el mezclador de Android y transmite PCM directamente a un DAC USB externo. Otras aplicaciones se silenciarán mientras esté activo.';

  @override
  String get androidUsbExclusiveModeTitle => 'Modo exclusivo USB';

  @override
  String get androidUsbExclusiveModeDescription =>
      'Toma el control exclusivo del DAC USB conectado para una salida bit-perfect';

  @override
  String get androidUsbDeviceTitle => 'Dispositivo de audio USB';

  @override
  String get androidUsbNoDeviceDetected =>
      'No se detectó ningún dispositivo de audio USB. Conecte un DAC USB y actualice.';

  @override
  String get androidUsbRefreshDevices => 'Actualizar dispositivos';

  @override
  String get androidUsbExclusiveDetachedNotice =>
      'Dispositivo de audio USB desconectado. Se restauró la salida del sistema.';

  @override
  String get androidUsbExclusiveBadgeTooltip =>
      'Modo exclusivo USB activo (toca para abrir ajustes de audio)';

  @override
  String get androidUsbExclusiveEffectsDisabledBanner =>
      'El modo exclusivo USB DAC (bit-perfect) está activo. Los efectos de sonido y la velocidad de reproducción están desactivados.';

  @override
  String get androidUsbExclusiveEffectsDisabledStatus =>
      'No disponible en modo exclusivo USB DAC';

  @override
  String get androidUsbExclusiveFadeDisabledHint =>
      'Los efectos de fundido de audio se desactivan automáticamente en el modo exclusivo USB DAC';

  @override
  String get applyCoverToDirectorySongs =>
      'Aplicar carátula a todas las canciones de la misma carpeta';

  @override
  String applyCoverToDirectoryEligibleHint(Object album, Object count) {
    return '$count pistas en esta carpeta comparten \"$album\"; solo se actualizará la carátula';
  }

  @override
  String get applyCoverToDirectoryExternalHint =>
      'No disponible para pistas abiertas externamente o fuera de la biblioteca';

  @override
  String get applyCoverToDirectorySingleTrackHint =>
      'No hay otras pistas en la misma carpeta';

  @override
  String get applyCoverToDirectoryAlbumMismatchHint =>
      'Deshabilitado porque las pistas de esta carpeta tienen nombres de álbum distintos o vacíos';

  @override
  String tagCompletionSuccessWithDirectoryCover(Object count) {
    return 'Etiquetas completadas y guardadas; carátula aplicada a $count pistas de la carpeta';
  }

  @override
  String get smbShareLabel => 'Carpeta compartida / Share (Opcional)';

  @override
  String get smbShareHint => 'ej. music (dejar vacío para explorar recursos)';

  @override
  String get smbDomainLabel => 'Grupo de trabajo / Dominio (Opcional)';

  @override
  String get detectedSharesHint =>
      'Carpetas compartidas detectadas (toca para rellenar):';

  @override
  String get noDirectoriesAddedTitle => 'Aún no se han añadido carpetas';

  @override
  String get noDirectoriesAddedDesc =>
      'Aún no has añadido ninguna carpeta raíz de música. ¿Entrar en la aplicación y añadirlas más tarde?';

  @override
  String get exploreAppFirst => 'Explorar primero';

  @override
  String get selectFoldersToScan =>
      'Seleccionar carpetas de música para escanear';

  @override
  String get noRootFoldersSelected => 'No hay carpetas raíz seleccionadas';

  @override
  String get tapAddFolderTip =>
      'Toca el botón de abajo para añadir tus carpetas de música locales';

  @override
  String get addFolder => 'Carpeta local';

  @override
  String get saveAndScan => 'Guardar y escanear';

  @override
  String get filterBySource => 'Filtrar por origen';

  @override
  String get collapsePlaybackTip => 'Desliza hacia abajo o toca para contraer';

  @override
  String get collapsePlayback => 'Contraer reproducción';

  @override
  String get loadingPlaylistTracks => 'Cargando pistas de la lista...';

  @override
  String get loadingRemoteLibrary => 'Cargando biblioteca remota...';

  @override
  String get noIndexedRemoteFolders => 'No hay carpetas remotas indexadas';

  @override
  String get noIndexedRemoteFoldersDesc =>
      'Haz clic derecho o selecciona varios directorios en el explorador SMB / WebDAV para añadirlos a la biblioteca.';

  @override
  String get miniMode => 'Modo mini';

  @override
  String errorLoadingServers(String error) {
    return 'Error al cargar los servidores: $error';
  }

  @override
  String userLabel(String username) {
    return 'Usuario: $username';
  }

  @override
  String get anonymousUser => 'Anónimo';

  @override
  String get transcodeBitrateRaw => 'Original (Sin transcodificación)';

  @override
  String get transcodeBitrate320 => '320 kbps (Alta calidad)';

  @override
  String get transcodeBitrate192 => '192 kbps (Estándar)';

  @override
  String get transcodeBitrate128 => '128 kbps (Bajo ancho de banda)';

  @override
  String songsFoundCount(int count) {
    return 'Canciones encontradas: $count';
  }

  @override
  String autoDetectedPath(String path) {
    return 'Ruta detectada automáticamente: $path';
  }

  @override
  String get directoryNotSelected => 'No seleccionado';

  @override
  String errorWithDetails(String error) {
    return 'Error: $error';
  }

  @override
  String get renamePlaylistFailed => 'No se pudo cambiar el nombre de la lista';

  @override
  String get emptyParen => '(Vacío)';

  @override
  String lyricsLinesCount(int count) {
    return '$count líneas';
  }

  @override
  String timelineOffsetMs(String offset) {
    return 'Desfase: ${offset}ms';
  }

  @override
  String get smbConnectedNoShares =>
      'Conexión exitosa, pero no se encontraron carpetas compartidas.';

  @override
  String smbConnectedFoundShares(int count) {
    return '¡Conexión exitosa! Se encontraron $count carpeta(s) compartida(s).';
  }

  @override
  String get loudnessNormalizationGroup => 'Normalización de sonoridad';

  @override
  String get loudnessNormalizationTitle => 'Normalizar volumen de pistas';

  @override
  String get loudnessNormalizationDescription =>
      'Equilibra automáticamente el volumen de reproducción entre pistas según los estándares ITU-R BS.1770 / ReplayGain.';

  @override
  String get loudnessNormalizationModeLabel => 'Modo de normalización';

  @override
  String get loudnessModeTrack => 'Pista';

  @override
  String get loudnessModeAlbum => 'Álbum';

  @override
  String get loudnessTargetLufsLabel => 'Sonoridad objetivo';

  @override
  String get loudnessClippingProtectionTitle =>
      'Protección contra recorte (True Peak)';

  @override
  String get loudnessClippingProtectionDescription =>
      'Limita la ganancia positiva a -1.0 dBTP según el pico verdadero medido para evitar distorsiones.';

  @override
  String get loudnessMultithreadedAnalysisTitle => 'Análisis multihilo';

  @override
  String get loudnessMultithreadedAnalysisDescription =>
      'Utiliza automáticamente múltiples hilos de trabajo según los núcleos de la CPU para acelerar el análisis de sonoridad. Puede aumentar el uso de CPU y la E/S de disco.';

  @override
  String get loudnessBackfillButton => 'Analizar datos de sonoridad faltantes';

  @override
  String get loudnessBackfillStopButton => 'Detener análisis';

  @override
  String get loudnessBackfillStopping => 'Deteniendo...';

  @override
  String loudnessBackfillProgress(int analyzed, int total) {
    return 'Datos de sonoridad listos: $analyzed / $total pistas locales';
  }

  @override
  String loudnessBackfillRunningDetail(String name, int completed) {
    return 'Analizando: $name ($completed completadas)';
  }

  @override
  String loudnessBackfillFailedSummary(int failed) {
    return 'Se omitieron $failed pistas locales por archivos faltantes o errores de decodificación';
  }

  @override
  String loudnessBackfillLastError(String error) {
    return 'Último error: $error';
  }

  @override
  String loudnessBackfillRetryFailedButton(int count) {
    return 'Reintentar fallidas ($count)';
  }

  @override
  String get serverTypeMediaLibrary => 'Biblioteca multimedia';

  @override
  String get serverTypeRemoteDirectory => 'Directorio remoto';

  @override
  String serverTypeMismatchWarning(String detectedType, String selectedType) {
    return 'El servidor detectado es $detectedType, pero actualmente está seleccionado $selectedType.';
  }

  @override
  String switchToServerType(String type) {
    return 'Cambiar a $type';
  }

  @override
  String cueFilesSectionTitle(int count) {
    return 'Hojas CUE ($count)';
  }

  @override
  String get cueParseAction => 'Analizar';

  @override
  String get cueDialogTitle => 'Analizar y dividir CUE';

  @override
  String get cueTextEncoding => 'Codificación de texto';

  @override
  String get cueEncodingAuto => 'Detección automática';

  @override
  String cueDetectedEncodingHint(String encoding) {
    return 'Detectado: $encoding';
  }

  @override
  String get cueSourceAudio => 'Audio de origen';

  @override
  String get cueSourceAudioMissing =>
      'No se encontró el archivo de audio correspondiente';

  @override
  String cueSourceAudioFallbackHint(String fileName) {
    return 'Coincidencia por nombre base: $fileName';
  }

  @override
  String get cueSelectSourceAudio => 'Seleccionar archivo de audio';

  @override
  String cueTracksSelected(int selected, int total) {
    return '$selected / $total pistas seleccionadas';
  }

  @override
  String get cueSelectAllTracks => 'Seleccionar todo';

  @override
  String get cueDeselectAllTracks => 'Deseleccionar todo';

  @override
  String get cueEditTrackTooltip => 'Editar información de la pista';

  @override
  String get cueCreateAlbumSubfolder => 'Crear subcarpeta del álbum';

  @override
  String get cueCopyCoverArt => 'Heredar carátula del álbum';

  @override
  String get cueKeepOriginalHint =>
      'La hoja CUE original y los archivos de audio de origen se conservarán intactos.';

  @override
  String get cueStartSplit => 'Iniciar división';

  @override
  String cueSplittingProgress(int current, int total) {
    return 'Dividiendo $current/$total';
  }

  @override
  String cueSplitCompleted(int count) {
    return 'División completada: $count pistas exportadas';
  }

  @override
  String cueSplitCompletedWithFailures(int success, int failed) {
    return '$success pistas exportadas, $failed con error';
  }

  @override
  String cueSplitCancelled(int count) {
    return 'División cancelada ($count exportadas)';
  }

  @override
  String get cueNoTracksFound =>
      'No se encontraron pistas de audio válidas en esta hoja CUE';

  @override
  String get cueLoadFailed => 'Error al leer o analizar el archivo CUE';

  @override
  String get cueUnknownAlbum => 'Álbum desconocido';

  @override
  String get cueUnknownArtist => 'Artista desconocido';

  @override
  String get autoCheckUpdatesTitle => 'Buscar actualizaciones al iniciar';

  @override
  String get autoCheckUpdatesDescription =>
      'Comprueba silenciosamente nuevas versiones sin interrumpir la reproducción';

  @override
  String get ignoreThisVersion => 'Ignorar esta versión';

  @override
  String get viewUpdate => 'Ver';

  @override
  String updateAvailableToast(String version) {
    return 'Nueva versión v$version disponible';
  }

  @override
  String updateAvailableBannerSubtitle(String currentVersion) {
    return 'Versión actual v$currentVersion. Visita la página de lanzamientos para descargar.';
  }

  @override
  String get includePrereleaseUpdatesTitle => 'Recibir actualizaciones beta';

  @override
  String get includePrereleaseUpdatesDescription =>
      'Accede anticipadamente a próximas funciones; las versiones preliminares pueden ser menos estables.';

  @override
  String get enablePrereleaseDialogTitle =>
      'Activar canal de actualizaciones beta';

  @override
  String get enablePrereleaseDialogContent =>
      'Las versiones beta contienen funciones y cambios aún en verificación y pueden presentar problemas inesperados. Además, si una versión beta actualiza el esquema de la base de datos local, no se admite volver directamente a una versión estable anterior. ¿Deseas activar las actualizaciones beta?';

  @override
  String get enablePrereleaseConfirm => 'Activar';

  @override
  String get disablePrereleaseReturnToStableHint =>
      'Actualizaciones beta desactivadas. Volverás automáticamente al canal estable cuando se publique una versión estable más reciente.';

  @override
  String get betaReleaseBadge => 'Beta';

  @override
  String betaUpdateAvailableToast(String version) {
    return 'Nueva versión beta v$version disponible';
  }

  @override
  String discNumberLabel(int number) {
    return 'Disco $number';
  }

  @override
  String discNumberLabelWithTotal(int number, int total) {
    return 'Disco $number/$total';
  }

  @override
  String get cloudBackupSectionTitle => 'Copia de seguridad en la nube';

  @override
  String get cloudBackupDescription =>
      'Respalda tus ajustes, letras y listas de reproducción en tu propia carpeta de la nube.';

  @override
  String get cloudBackupStatusTitle => 'Estado de la copia de seguridad';

  @override
  String get cloudBackupNoTargetTitle =>
      'No hay ningún destino de respaldo configurado';

  @override
  String get cloudBackupNoTargetSubtitle =>
      'Añade un destino WebDAV o SMB para empezar a respaldar.';

  @override
  String cloudBackupLastBackup(String time, String target) {
    return 'Último respaldo: $time · $target';
  }

  @override
  String cloudBackupLastSummary(int settings, int lyrics, int playlists) {
    return '$settings ajustes · $lyrics letras · $playlists listas de reproducción';
  }

  @override
  String get cloudBackupNeverBackedUp =>
      'Aún no hay respaldo para el destino actual';

  @override
  String get cloudBackupBackupNow => 'Respaldar ahora';

  @override
  String get cloudBackupAddTarget => 'Añadir destino de respaldo';

  @override
  String get cloudBackupScopeTitle => 'Contenido del respaldo';

  @override
  String get cloudBackupScopeSettings => 'Ajustes';

  @override
  String get cloudBackupScopeSettingsDesc =>
      'Interfaz, reproducción, audio y preferencias de IA de letras; excluye claves de API y contraseñas de cuentas';

  @override
  String get cloudBackupScopeLyrics => 'Letras';

  @override
  String get cloudBackupScopeLyricsDesc =>
      'Caché de letras y caché de traducciones';

  @override
  String get cloudBackupScopePlaylists => 'Listas de reproducción';

  @override
  String get cloudBackupScopePlaylistsDesc =>
      'Todas las listas de reproducción y favoritos; las canciones se emparejan por metadatos al restaurar';

  @override
  String cloudBackupSettingsCount(int count) {
    return '$count elementos';
  }

  @override
  String cloudBackupLyricsCount(int lyrics, int translations) {
    return '$lyrics letras · $translations traducciones';
  }

  @override
  String cloudBackupPlaylistsCount(int count) {
    return '$count listas de reproducción';
  }

  @override
  String get cloudBackupTargetsTitle => 'Destinos de respaldo';

  @override
  String get cloudBackupNoTargets => 'Aún no hay destinos de respaldo';

  @override
  String get cloudBackupActiveTag => 'Actual';

  @override
  String get cloudBackupTestConnection => 'Probar conexión';

  @override
  String get cloudBackupEditTarget => 'Editar';

  @override
  String get cloudBackupDeleteTarget => 'Eliminar';

  @override
  String get cloudBackupDeleteTargetConfirm =>
      '¿Eliminar este destino de respaldo? Los archivos de respaldo existentes en la nube no se eliminarán.';

  @override
  String get cloudBackupConnectionSuccess => 'Conexión correcta';

  @override
  String cloudBackupConnectionFailed(String error) {
    return 'Error de conexión: $error';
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
  String get cloudBackupComingSoon => 'Próximamente';

  @override
  String get cloudBackupChooseType => 'Elige el tipo de destino de respaldo';

  @override
  String get cloudBackupRestoreTitle => 'Restaurar desde la nube';

  @override
  String get cloudBackupRestoreDesc =>
      'Elige un respaldo, previsualiza los cambios y resuelve los conflictos';

  @override
  String get cloudBackupHistoryTitle => 'Historial de respaldos';

  @override
  String get cloudBackupHistoryDesc =>
      'Consulta el resultado y el tamaño del último respaldo';

  @override
  String get cloudBackupChooseBackup =>
      'Elige el respaldo que deseas restaurar';

  @override
  String get cloudBackupRestoreEmpty =>
      'Aún no hay archivos de respaldo en la carpeta de la nube';

  @override
  String get cloudBackupPreviewTitle => 'Vista previa de la restauración';

  @override
  String cloudBackupPreviewSource(
    String device,
    String appVersion,
    String time,
  ) {
    return 'Origen: $device · $appVersion · $time';
  }

  @override
  String cloudBackupPreviewSettings(int count) {
    return 'Ajustes: se escribirán $count elementos';
  }

  @override
  String cloudBackupPreviewLyrics(int added, int modified, int unchanged) {
    return 'Letras: $added nuevas, $modified modificadas, $unchanged sin cambios';
  }

  @override
  String cloudBackupPreviewPlaylists(
    int count,
    int matched,
    int missing,
    int ambiguous,
  ) {
    return 'Listas de reproducción: $count; $matched canciones emparejadas, $missing no encontradas, $ambiguous ambiguas';
  }

  @override
  String get cloudBackupPreviewNoScope =>
      'Este respaldo no contiene datos restaurables';

  @override
  String get cloudBackupRestoreLyricsPolicy =>
      'Gestión de conflictos de letras';

  @override
  String get cloudBackupLyricsKeepLocal =>
      'Conservar las letras locales existentes';

  @override
  String get cloudBackupLyricsPreferCloud =>
      'Sobrescribir las letras locales con el respaldo';

  @override
  String get cloudBackupRestorePlaylistPolicy =>
      'Gestión de listas de reproducción con el mismo nombre';

  @override
  String get cloudBackupPlaylistMerge => 'Combinar canciones';

  @override
  String get cloudBackupPlaylistOverwrite =>
      'Reemplazar la lista de reproducción local del mismo nombre';

  @override
  String get cloudBackupPlaylistCopy => 'Guardar como copia';

  @override
  String get cloudBackupRestoreConfirm => 'Iniciar restauración';

  @override
  String get cloudBackupCancel => 'Cancelar';

  @override
  String get cloudBackupDone => 'Listo';

  @override
  String get cloudBackupProgressBackup => 'Respaldando…';

  @override
  String get cloudBackupProgressRestore => 'Restaurando…';

  @override
  String get cloudBackupProgressList => 'Leyendo respaldos de la nube…';

  @override
  String get cloudBackupProgressDownload =>
      'Descargando y analizando el respaldo…';

  @override
  String cloudBackupBackupSuccess(int settings, int lyrics, int playlists) {
    return 'Respaldo completado: $settings ajustes, $lyrics letras, $playlists listas de reproducción';
  }

  @override
  String cloudBackupBackupFailed(String error) {
    return 'Error en el respaldo: $error';
  }

  @override
  String cloudBackupRestoreFailed(String error) {
    return 'Error en la restauración: $error';
  }

  @override
  String get cloudBackupRestoreDoneTitle => 'Restauración completada';

  @override
  String cloudBackupRestoreSettingsSummary(int count) {
    return '$count ajustes escritos';
  }

  @override
  String cloudBackupRestoreLyricsSummary(
    int added,
    int updated,
    int unchanged,
    int translations,
  ) {
    return 'Letras: $added añadidas, $updated actualizadas, $unchanged sin cambios, $translations traducciones escritas';
  }

  @override
  String cloudBackupRestorePlaylistsSummary(
    int created,
    int updated,
    int songsAdded,
    int missing,
    int ambiguous,
  ) {
    return 'Listas de reproducción: $created creadas, $updated actualizadas, $songsAdded canciones añadidas, $missing no encontradas, $ambiguous ambiguas';
  }

  @override
  String get cloudBackupRestartNeeded =>
      'Algunos ajustes surten efecto después de reiniciar la aplicación.';

  @override
  String get cloudBackupMissingSamples => 'Canciones no emparejadas (ejemplo)';

  @override
  String get cloudBackupAmbiguousSamples => 'Canciones ambiguas (ejemplo)';

  @override
  String get cloudBackupNoScopeSelected =>
      'Selecciona al menos un contenido para respaldar';

  @override
  String get cloudBackupNoTargetSelected =>
      'Añade y selecciona primero un destino de respaldo';

  @override
  String get cloudBackupTargetName => 'Nombre';

  @override
  String get cloudBackupTargetUrl => 'Dirección del servidor';

  @override
  String get cloudBackupTargetUsername => 'Nombre de usuario';

  @override
  String get cloudBackupTargetPassword => 'Contraseña';

  @override
  String get cloudBackupTargetShare => 'Nombre del recurso compartido SMB';

  @override
  String get cloudBackupTargetRemoteDir => 'Directorio remoto';

  @override
  String get cloudBackupTargetIgnoreSsl => 'Ignorar errores de certificado SSL';

  @override
  String get cloudBackupTargetTest => 'Probar conexión';

  @override
  String get cloudBackupTargetSave => 'Guardar';

  @override
  String get cloudBackupTargetRequired => 'Completa los campos obligatorios';

  @override
  String get cloudBackupTargetSaved => 'Destino de respaldo guardado';

  @override
  String get cloudBackupTargetDeleted => 'Destino de respaldo eliminado';

  @override
  String cloudBackupTargetTestFailed(String error) {
    return 'Error en la prueba: $error';
  }

  @override
  String cloudBackupRemoteFileSize(String size, String time) {
    return '$size · $time';
  }

  @override
  String get updateNow => 'Actualizar ahora';

  @override
  String get updateOnExit => 'Actualizar al salir';

  @override
  String get updateRestartNow => 'Reiniciar y actualizar ahora';

  @override
  String get updateScheduled =>
      'La actualización se instalará al salir de Vynody. Minimizar a la bandeja mantiene la aplicación abierta.';

  @override
  String get updateUnavailable =>
      'La actualización desde la aplicación no está disponible. Descarga esta versión desde GitHub Releases.';

  @override
  String get updateReady => 'Actualización descargada y verificada.';

  @override
  String get updateNotes => 'Notas de la versión';

  @override
  String get updateAttemptFailed =>
      'Error al actualizar. Inténtalo de nuevo o descarga la actualización desde GitHub Releases.';

  @override
  String get cloudBackupRestoreSourceFallback => 'Dispositivo desconocido';

  @override
  String get cloudBackupAppVersionUnknown => 'Versión desconocida';

  @override
  String get cloudBackupTargetEditTitle => 'Editar destino de respaldo';

  @override
  String get cloudBackupTargetAddTitle => 'Añadir destino de respaldo';

  @override
  String get cloudBackupNamePlaceholder => 'p. ej. NAS de casa';

  @override
  String get cloudBackupUrlWebdavPlaceholder =>
      'p. ej. http://192.168.1.10:5244/dav';

  @override
  String get cloudBackupUrlSmbPlaceholder =>
      'p. ej. 192.168.1.10 o smb://192.168.1.10';

  @override
  String get cloudBackupRemoteDirPlaceholder => 'p. ej. /VynodyBackups';

  @override
  String get cloudBackupRestoreSettings => 'Restaurar ajustes';

  @override
  String get cloudBackupRestoreLyrics => 'Restaurar letras';

  @override
  String get cloudBackupRestorePlaylists => 'Restaurar listas de reproducción';

  @override
  String get cloudBackupDesktopOnly =>
      'Por ahora solo disponible en escritorio';

  @override
  String get cloudBackupNotConfigured =>
      'Credenciales de la aplicación sin configurar';

  @override
  String get cloudBackupOAuthHint =>
      'Pulsa «Probar conexión» para abrir el navegador del sistema y autorizar tu cuenta. El token de autorización se guarda cifrado en este dispositivo. También puedes guardar ahora y autorizar en el primer respaldo o restauración.';

  @override
  String get aiPaletteSettingsGroup => 'Sugerencias de paleta con IA';

  @override
  String get aiPaletteModelTitle => 'Modelo de visión';

  @override
  String get aiPaletteNotConfiguredStatus => 'Sin configurar';

  @override
  String get aiPaletteVisionModelHint =>
      'Selecciona un modelo multimodal con comprensión de imágenes. Puedes reutilizar las credenciales existentes del proveedor de letras con IA.';

  @override
  String get aiPaletteConfigure => 'Configurar';

  @override
  String get aiPaletteMenuAction => 'Sugerencias de paleta IA';

  @override
  String get aiPaletteSuggestionTitle => 'Sugerencias de paleta IA';

  @override
  String get aiPaletteNoCover =>
      'No hay portada disponible para esta pista para generar sugerencias de paleta.';

  @override
  String get aiPaletteGenerating =>
      'Analizando la portada y componiendo opciones de paleta oscuras y claras…';

  @override
  String get aiPaletteGenerateFailed =>
      'Error al generar sugerencias de paleta';

  @override
  String get aiPalettePreviewHint =>
      'Selecciona una opción para previsualizarla en vivo detrás de este cuadro y pulsa «Aplicar paleta» para guardar.';

  @override
  String get aiPaletteMeshLabel => 'Degradado de malla (4 colores)';

  @override
  String get aiPaletteBlendedLandscapeLabel => 'Fusionada · Horizontal';

  @override
  String get aiPaletteBlendedPortraitLabel => 'Fusionada · Vertical';

  @override
  String get aiPaletteApplyToSameAlbum =>
      'Aplicar también a las pistas del mismo álbum';

  @override
  String get aiPaletteApplyScopeLabel => 'Aplicar a';

  @override
  String get aiPaletteScopeMesh => 'Malla dinámica';

  @override
  String get aiPaletteScopeBlended => 'Portada fusionada';

  @override
  String get aiPaletteSchemePanelAction => 'Esquemas de color';

  @override
  String get aiPaletteSchemePanelTitle => 'Esquemas de color';

  @override
  String get aiPaletteSchemePanelHint =>
      'Elige de forma independiente entre extracción algorítmica, tu paleta personalizada y las paletas de IA guardadas para cada modo de fondo.';

  @override
  String get paletteSchemePanelHintNoAi =>
      'Elige de forma independiente entre la extracción algorítmica y tu paleta personalizada para cada modo de fondo.';

  @override
  String get aiPaletteAlgorithmSchemeTitle => 'Paleta algorítmica';

  @override
  String get aiPaletteAlgorithmSchemeDesc =>
      'Extraída automáticamente de los tonos y bordes de la portada';

  @override
  String get aiPaletteAiSchemeTitle => 'Paleta IA';

  @override
  String get aiPaletteNotGeneratedForMode =>
      'Aún no se ha generado una paleta IA para este modo';

  @override
  String get aiPaletteGenerateNow => 'Generar ahora';

  @override
  String get aiPaletteSchemeSwitchedSuccess => 'Esquema de color actualizado';

  @override
  String get aiPaletteToneDark => 'Oscuro';

  @override
  String get aiPaletteToneBright => 'Claro';

  @override
  String get aiPaletteToneDarkGroup => 'Esquemas oscuros';

  @override
  String get aiPaletteToneBrightGroup => 'Esquemas claros';

  @override
  String get aiPalettePrimaryBadge => 'Principal';

  @override
  String get aiPaletteAlternativeBadge => 'Alternativa';

  @override
  String aiPaletteSchemeSwitchedAlbum(int count) {
    return 'Esquema de color actualizado para $count pistas de este álbum';
  }

  @override
  String get aiPaletteRegenerate => 'Regenerar';

  @override
  String get aiPaletteApply => 'Aplicar paleta';

  @override
  String get aiPaletteOverwriteConfirmTitle => 'Paleta IA existente';

  @override
  String get aiPaletteOverwriteConfirmMessage =>
      'Esta portada ya tiene esquemas de paleta IA guardados. Regenerar y aplicar una nueva paleta sobrescribirá los existentes; cancelar tras la vista previa conservará los actuales.';

  @override
  String get aiPaletteViewExistingAction => 'Ver esquemas guardados';

  @override
  String get aiPaletteContinueGenerateAction => 'Continuar generando';

  @override
  String get aiPaletteAppliedSuccess => 'Se aplicó la paleta IA seleccionada';

  @override
  String aiPaletteAppliedToAlbum(int count) {
    return 'Se aplicó la paleta IA seleccionada a $count pistas de este álbum';
  }

  @override
  String get aiPaletteResetToDefault => 'Restaurar paleta predeterminada';

  @override
  String get aiPaletteResetSuccess =>
      'Se restauró la paleta extraída predeterminada';

  @override
  String get aiPaletteResetFailed =>
      'No se pudo restaurar la paleta predeterminada. Comprueba el acceso a la portada.';

  @override
  String get enableAiPaletteTitle => 'Activar sugerencias de paleta IA';

  @override
  String get aiPaletteEnabledDescription =>
      'Experimental. Al activarlo, se muestra la generación de paletas con IA en los menús de reproducción y en el panel de esquemas de color. La calidad estética varía según el modelo de visión y el costo de análisis de imágenes puede ser mayor.';

  @override
  String get whatIsAiPaletteTitle => '¿Qué son las sugerencias de paleta IA?';

  @override
  String get aiPaletteIntroDescription =>
      'Cuando la extracción automática de color no basta, esta función envía la portada y los colores de borde muestreados a un modelo de visión para proponer dos esquemas contrastados —uno oscuro e inmersivo y otro claro y luminoso— para el fondo de malla y la portada fusionada en horizontal y vertical.';

  @override
  String get paletteCustomSchemeTitle => 'Paleta personalizada';

  @override
  String get paletteCustomSchemeDesc =>
      'Toma colores de la portada o introduce códigos hexadecimales';

  @override
  String get paletteCustomNotConfigured =>
      'No hay paleta personalizada configurada para este modo';

  @override
  String get paletteCustomPickAction => 'Elegir colores';

  @override
  String get paletteCustomEditAction => 'Editar';

  @override
  String get paletteCustomEditorTitle => 'Selector de color manual';

  @override
  String get paletteCustomCoverHint =>
      'Haz clic o arrastra sobre la portada para muestrear un color';

  @override
  String get paletteCustomNoCoverHint =>
      'No hay portada disponible. Introduce un código hexadecimal o usa la rueda de color.';

  @override
  String get paletteCustomHexLabel => 'Color hexadecimal';

  @override
  String get paletteCustomHexInvalid =>
      'Introduce un código hexadecimal de 6 dígitos, p. ej. #1E293B';

  @override
  String get paletteCustomColorWheel => 'Rueda de color';

  @override
  String paletteCustomMeshSlot(int index) {
    return 'Color $index';
  }

  @override
  String get paletteCustomNearColor => 'Base cercana';

  @override
  String get paletteCustomFarColor => 'Acento lejano';

  @override
  String get paletteCustomConfirm => 'Usar paleta';

  @override
  String get syncMetadataToDeviceAction =>
      'Sincronizar metadatos con este dispositivo';

  @override
  String metadataSyncDialogTitle(String deviceName) {
    return 'Sincronizar metadatos con $deviceName';
  }

  @override
  String get metadataSyncScopeLyrics => 'Letras y traducciones';

  @override
  String get metadataSyncScopePalettes => 'Paletas de portada';

  @override
  String get metadataSyncScopeArtwork => 'Portadas personalizadas';

  @override
  String get metadataSyncScopeVideoCover => 'Portadas en vídeo';

  @override
  String metadataSyncScopeSummary(int count, String size) {
    return '$count elementos · aprox. $size';
  }

  @override
  String metadataSyncScopeSummaryWithBlobs(int count, int blobs, String size) {
    return '$count elementos · $blobs archivos · aprox. $size';
  }

  @override
  String get metadataSyncEmbeddedArtworkHint =>
      'incluye originales incrustados por extraer';

  @override
  String get metadataSyncEstimatedTotal => 'Tamaño estimado de transferencia';

  @override
  String get metadataSyncEstimateFootnote =>
      'Las estimaciones representan el límite superior local. El tamaño real será menor tras la coincidencia, resolución de conflictos y deduplicación.';

  @override
  String get metadataSyncLegacyPeerHint =>
      'Este dispositivo usa un protocolo de sincronización antiguo y no admite paletas, portadas ni vídeos. Se limitó a solo letras.';

  @override
  String get metadataSyncStartAction => 'Iniciar sincronización';

  @override
  String get incomingMetadataSyncTitle =>
      'Sincronización de metadatos entrante';

  @override
  String incomingMetadataSyncFrom(String senderName, int count, String size) {
    return '$senderName quiere sincronizar metadatos ($count elementos, aprox. hasta $size)';
  }

  @override
  String metadataSyncConflictTitle(String deviceName, int count) {
    return '$count conflictos con $deviceName';
  }

  @override
  String get metadataSyncConflictHint =>
      'Elige una estrategia por categoría o despliega para seleccionar elementos individuales (los marcados sobrescriben al dispositivo de destino). Las categorías son independientes.';

  @override
  String metadataSyncConflictSelectedCount(int selected, int total) {
    return 'Sobrescribir $selected/$total';
  }

  @override
  String get metadataSyncStrategySmart => 'Fusión inteligente';

  @override
  String get metadataSyncStrategyOverwriteAll => 'Sobrescribir todo';

  @override
  String get metadataSyncStrategySkipAll => 'Omitir todo';

  @override
  String get metadataSyncConflictSenderTime => 'Local';

  @override
  String get metadataSyncConflictLocalTime => 'Destino';

  @override
  String get metadataSyncConflictAbort => 'Abortar sincronización';

  @override
  String get metadataSyncConflictContinue => 'Continuar sincronización';

  @override
  String lanSyncMetadataReceived(int added, int updated, int skipped) {
    return 'Metadatos recibidos: $added añadidos, $updated actualizados, $skipped omitidos';
  }

  @override
  String lanSyncMetadataSent(int added, int updated, int skipped) {
    return 'Metadatos sincronizados: $added añadidos, $updated actualizados, $skipped omitidos';
  }

  @override
  String get lanSyncResultFailed => 'Fallido';

  @override
  String lanSyncResultFailedCount(int count) {
    return '$count elementos fallaron en la verificación o transferencia';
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
    return 'Añadidos $added · Actualizados $updated · Omitidos $skipped · Sin coincidencia $missing · Ambiguos $ambiguous · Fallidos $failed';
  }

  @override
  String get searchSettingsHint => 'Buscar ajustes';

  @override
  String get audioTransitionGroup => 'Transiciones de reproducción';

  @override
  String get windowsSectionDescription =>
      'Configura integraciones de Windows como asociaciones de archivos y accesos directos del menú Inicio.';

  @override
  String get windowsSystemIntegrationGroup => 'Integración del sistema';

  @override
  String get resetOnboardingConfirmTitle => 'Restablecer guía de inicio';

  @override
  String get resetOnboardingConfirmContent =>
      '¿Limpiar el estado de la guía y volver de inmediato al inicio para mostrarla de nuevo?';

  @override
  String get onboardingAndGuideGroup => 'Guía y ayuda';

  @override
  String get storageSectionDescription =>
      'Administra la caché de streaming de audio remoto y la caché local de formas de onda.';

  @override
  String get preloadLyricsAction => 'Precargar letras';

  @override
  String get preloadLyricsShort => 'Letras';

  @override
  String get preloadLyricsDialogTitle => 'Precargar letras';

  @override
  String get preloadingLyrics => 'Precargando letras';

  @override
  String get lyricsPreheatLookupPhase => 'Buscando';

  @override
  String get lyricsPreheatLookupSource => 'Fuentes locales y en línea';

  @override
  String get preloadLyricsUseAiFallback => 'Generar letras faltantes con IA';

  @override
  String get preloadLyricsGenerateTranslation => 'Generar traducciones también';

  @override
  String preloadLyricsSummaryTotal(int count) {
    return '$count pistas';
  }

  @override
  String preloadLyricsSummaryCached(int count) {
    return '$count en caché';
  }

  @override
  String preloadLyricsSummaryMissing(int count) {
    return '$count pendientes';
  }

  @override
  String get preloadLyricsSkipHint =>
      'Las pistas con letras o traducciones en caché se omitirán automáticamente. Las tareas se ejecutan en segundo plano y se pueden cancelar en cualquier momento.';

  @override
  String get preloadLyricsAppendQueueHint =>
      'Ya hay una tarea de precarga en curso. Las nuevas pistas se añadirán a la cola.';

  @override
  String get preloadLyricsApiKeyMissingHint =>
      'Configura primero la clave API del modelo en los ajustes de letras';

  @override
  String get preloadLyricsProRequiredHint =>
      'Actualiza a Pro para usar funciones de IA';

  @override
  String get startPreloadLyrics => 'Iniciar precarga';

  @override
  String preloadLyricsCompletedSummary(
    int fetched,
    int generated,
    int translated,
    int skipped,
    int failed,
  ) {
    return 'Precarga completada: $fetched obtenidas, $generated generadas por IA, $translated traducidas, $skipped omitidas, $failed fallidas.';
  }

  @override
  String preloadLyricsCancelledSummary(int processed, int total) {
    return 'Precarga cancelada ($processed / $total procesadas).';
  }
}
