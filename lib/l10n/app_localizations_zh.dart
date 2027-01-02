// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get vinylMount => '放上唱机';

  @override
  String get vinylBooklet => '歌词册';

  @override
  String get vinylOpenBooklet => '翻开歌词册';

  @override
  String get vinylLift => '抬针';

  @override
  String get vinylDrop => '落针';

  @override
  String get vinylAuto => '自动翻面';

  @override
  String get vinylEject => '取下唱片';

  @override
  String get vinylDeckHint => '拖动唱头选曲，横划唱片翻面，点曲名查看曲目';

  @override
  String get vinylSideEnd => '本面已播放完毕';

  @override
  String get vinylFailed => '播放失败，请重新落针';

  @override
  String get vinylPower => '转盘电源';

  @override
  String get vinylInspect => '查看黑胶唱片';

  @override
  String get vinylUnwrap => '拆开封膜';

  @override
  String get vinylExtract => '抽出唱片';

  @override
  String get vinylReturn => '收回唱片';

  @override
  String get vinylFlip => '翻面';

  @override
  String get vinylSealedHint => '拖动封套旋转，向下拉动右侧封条拆封';

  @override
  String get vinylOpenHint => '拖动封套旋转，向外抽出唱片';

  @override
  String get vinylSpinHint => '拨动唱片使其旋转，拖动空白处调整视角';

  @override
  String get appTitle => 'Vynody';

  @override
  String get alwaysOnTop => '置顶';

  @override
  String get backToRootDirectory => '回到根目录';

  @override
  String get systemMediaLibrary => '系统媒体库';

  @override
  String get scanningDirectory => '正在扫描目录...';

  @override
  String filesDiscovered(Object count) {
    return '已发现 $count ';
  }

  @override
  String filesFullyProcessed(Object count) {
    return '完整处理 $count ';
  }

  @override
  String get directoryAddedSuccess => '目录添加成功';

  @override
  String get directoryAddedNoMusic => '目录已添加，但未发现可播放音频文件';

  @override
  String get selectDirectoryHint => '所选项目为单曲文件，请选择文件夹或点击右上角「打开」';

  @override
  String get scanDirectory => '媒体源';

  @override
  String get sort => '排序';

  @override
  String get addRootDirectory => '添加根目录';

  @override
  String get addMediaSource => '添加媒体源';

  @override
  String get goBack => '返回上一层';

  @override
  String get noMediaLibraryPermission => '未获得媒体库访问权限';

  @override
  String get grantPermission => '给予权限';

  @override
  String get needPermissionToScan => '需授予权限以扫描本地音乐';

  @override
  String get rebuildTagDatabase => '重建标签数据库';

  @override
  String get rebuildDatabase => '重建数据库';

  @override
  String get confirmRebuildDatabase =>
      '确定要手动刷新所有歌曲的标签信息吗？这可能需要一些时间来重新加载封面和元数据。';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确定';

  @override
  String get rebuildingDatabase => '正在重建歌曲标签数据库...';

  @override
  String get sortBy => '排序方式';

  @override
  String get sortOnlyThisFolder => '仅此目录';

  @override
  String get sortOrder => '排序顺序';

  @override
  String get title => '标题';

  @override
  String get fileName => '文件名';

  @override
  String get trackNumber => '轨道号';

  @override
  String get ascending => '升序';

  @override
  String get descending => '降序';

  @override
  String get sortOnlyThisFolderHint => '此目录单独使用上面的排序设置';

  @override
  String get sortFollowsGlobalHint => '此目录跟随全局排序设置';

  @override
  String get visualizerSettings => '播放页设置';

  @override
  String get algorithm => '频谱';

  @override
  String get appearance => '外观';

  @override
  String get spectrumAppearanceGroup => '频谱外观';

  @override
  String get spectrumAdvancedOptions => '频谱高级选项';

  @override
  String get resetAlgorithm => '重置算法';

  @override
  String get resetAppearance => '重置外观';

  @override
  String get smoothing => '平滑系数 (Smoothing)';

  @override
  String get gravity => '重力系数 (Gravity)';

  @override
  String get logScale => '对数缩放 (Log Scale)';

  @override
  String get contrast => '对比度 (Contrast)';

  @override
  String get normalization => '归一化 (Normalization)';

  @override
  String get multiplier => '增益 (Multiplier)';

  @override
  String get skipHighFrequency => '跳过高频';

  @override
  String get frequencyGroups => '频率分组 (Frequency Groups)';

  @override
  String get aggregationMode => '聚合模式 (Aggregation Mode)';

  @override
  String get opacity => '透明度 (Opacity)';

  @override
  String get enableGradient => '启用渐变色';

  @override
  String get startColor => '起始颜色';

  @override
  String get endColor => '结束颜色';

  @override
  String get gradientRangeStop1 => '渐变范围 Stop 1';

  @override
  String get gradientRangeStop2 => '渐变范围 Stop 2';

  @override
  String get gradientRepeatMode => '渐变重复模式 (TileMode)';

  @override
  String get color => '颜色';

  @override
  String get followCoverColor => '跟随封面变色';

  @override
  String get selectColor => '选择颜色';

  @override
  String get volume => '音量';

  @override
  String get clearQueue => '清空队列';

  @override
  String get confirmClearQueue => '确定要清空当前队列吗？';

  @override
  String get queueCleared => '队列已清空';

  @override
  String get locateCurrentSong => '定位当前播放';

  @override
  String get songNotInScannedFolders => '当前歌曲不在扫描的目录中';

  @override
  String get remoteAlbumUnavailable => '无法定位到该歌曲的专辑，可能已被移除或服务器不可用';

  @override
  String get queue => '队列';

  @override
  String get queueEmpty => '队列为空';

  @override
  String selectedSongs(int count) {
    return '已选择 $count 首';
  }

  @override
  String get unknownArtist => '未知艺术家';

  @override
  String deletedSongs(int count) {
    return '已删除 $count 首歌曲';
  }

  @override
  String get delete => '删除';

  @override
  String get createPlaylist => '创建播放列表';

  @override
  String get playlistName => '播放列表名称';

  @override
  String get enterPlaylistName => '请输入播放列表名称';

  @override
  String get playlistNameExists => '播放列表名称已存在';

  @override
  String get renamePlaylist => '重命名播放列表';

  @override
  String get deletePlaylist => '删除播放列表';

  @override
  String confirmDeletePlaylist(String name) {
    return '确定要删除播放列表\"$name\"吗？';
  }

  @override
  String get deletePlaylists => '删除播放列表';

  @override
  String confirmDeletePlaylists(int count) {
    return '确定要删除选中的 $count 个播放列表吗？';
  }

  @override
  String playlistsDeleted(int count) {
    return '已删除 $count 个播放列表';
  }

  @override
  String selectedPlaylistsCount(int count) {
    return '已选择 $count 个播放列表';
  }

  @override
  String get batchDelete => '批量删除';

  @override
  String get addToPlaylist => '添加到播放列表';

  @override
  String get selectAll => '全选';

  @override
  String get addToQueue => '添加到队列';

  @override
  String get addedToQueue => '已添加到队列';

  @override
  String songCount(int count) {
    return '$count 首歌曲';
  }

  @override
  String addedToPlaylist(int count, String playlist) {
    return '已添加 $count 首歌曲到$playlist';
  }

  @override
  String get createNewList => '新建列表';

  @override
  String createdPlaylist(String name, int count) {
    return '已创建播放列表\"$name\"并添加 $count 首歌曲';
  }

  @override
  String get rename => '重命名';

  @override
  String get playlist => '播放列表';

  @override
  String get mostPlayed => '最多播放';

  @override
  String get recentlyPlayed => '最近播放';

  @override
  String get recentlyAdded => '最近添加';

  @override
  String get recentlyReleased => '最新发布';

  @override
  String get albums => '专辑';

  @override
  String get artists => '艺术家';

  @override
  String get mostPlayedDescription => '按有效播放次数排序';

  @override
  String get recentlyPlayedDescription => '按最近播放时间排序，包含未入库文件';

  @override
  String get recentlyAddedDescription => '按进入媒体库的时间排序';

  @override
  String get allTime => '全部时间';

  @override
  String get pastWeek => '过去一周';

  @override
  String get pastMonth => '过去一个月';

  @override
  String get past90Days => '过去三个月';

  @override
  String get noPlayHistory => '还没有播放记录';

  @override
  String get noPlayHistoryInRange => '这个时间范围内还没有播放记录';

  @override
  String get noRecentlyPlayedSongs => '暂无播放历史记录';

  @override
  String get noRecentlyPlayedInRange => '这个时间范围内暂无播放历史';

  @override
  String get noRecentlyAddedSongs => '媒体库中还没有歌曲';

  @override
  String get noRecentlyAddedInRange => '这个时间范围内没有新添加的歌曲';

  @override
  String get addedOn => '添加时间';

  @override
  String get externalSourceTag => '外部';

  @override
  String get lastPlayed => '最近播放';

  @override
  String playCountLabel(int count) {
    return '$count 次';
  }

  @override
  String get playAll => '播放全部';

  @override
  String get shufflePlay => '随机播放';

  @override
  String get noAlbums => '还没有可显示的专辑';

  @override
  String get noArtists => '还没有可显示的艺术家';

  @override
  String get searchAlbums => '搜索专辑或艺术家';

  @override
  String get searchArtists => '搜索艺术家';

  @override
  String get albumSort => '排序';

  @override
  String get sortArtistAsc => '艺术家 A-Z';

  @override
  String get sortTitleAsc => '专辑名 A-Z';

  @override
  String get sortTrackCount => '歌曲数量';

  @override
  String get sortDuration => '总时长';

  @override
  String get sortRecentAdded => '最近添加';

  @override
  String get sortAscending => '升序';

  @override
  String get sortDescending => '降序';

  @override
  String get playNext => '下一首播放';

  @override
  String get addToFavorites => '加入收藏';

  @override
  String get removeFromFavorites => '取消收藏';

  @override
  String get addToLocalFavorites => '本地收藏';

  @override
  String get addToCloudFavorites => '云端收藏';

  @override
  String get batchAddedToCloudFavorites => '已加入云端收藏';

  @override
  String get batchAddedToLocalFavorites => '已加入本地收藏';

  @override
  String get viewAlbumDetails => '查看专辑详情';

  @override
  String get viewArtistDetails => '查看艺术家详情';

  @override
  String get openFileLocation => '打开文件所在位置';

  @override
  String get copyAlbumTitle => '复制专辑名';

  @override
  String get copyArtistName => '复制艺术家名';

  @override
  String albumCount(int count) {
    return '$count 张专辑';
  }

  @override
  String playlistCount(int count) {
    return '$count 个播放列表';
  }

  @override
  String get emptyList => '列表为空';

  @override
  String get dragToAddMusic => '拖入文件或文件夹以添加音乐';

  @override
  String get unknownAlbum => '未知专辑';

  @override
  String get managePlaylists => '管理播放列表';

  @override
  String get createNewPlaylist => '创建新播放列表';

  @override
  String get defaultList => '默认列表';

  @override
  String get playbackMode => '播放模式';

  @override
  String get playbackOptions => '播放选项';

  @override
  String get setVisualizerDisplay => '设置频谱显示';

  @override
  String get noPlaybackContent => '当前没有播放内容';

  @override
  String get file => '文件';

  @override
  String get play => '播放';

  @override
  String get list => '媒体库';

  @override
  String get queueTab => '队列';

  @override
  String get more => '更多';

  @override
  String get settings => '设置';

  @override
  String get themeMode => '主题';

  @override
  String get themeModeSystem => '跟随系统';

  @override
  String get themeModeLight => '亮色';

  @override
  String get themeModeDark => '暗色';

  @override
  String get iconStyle => '图标风格';

  @override
  String get iconStyleDesktop => '桌面版';

  @override
  String get iconStyleMobile => '移动端';

  @override
  String get themeColor => '主题色';

  @override
  String get customThemeColor => '自定义主题色';

  @override
  String get themeColorMikuTeal => '初音绿';

  @override
  String get themeColorClassicBlue => '经典蓝';

  @override
  String get themeColorIrisPurple => '鸢尾紫';

  @override
  String get themeColorViolet => '罗兰紫';

  @override
  String get themeColorSakuraPink => '樱花粉';

  @override
  String get themeColorCoralOrange => '珊瑚橙';

  @override
  String get themeColorAmberGold => '琥珀黄';

  @override
  String get themeColorForestGreen => '森林绿';

  @override
  String get themeColorAuroraCyan => '极光青';

  @override
  String get themeColorCrimsonRed => '热情红';

  @override
  String get themeColorSlateGrey => '典雅灰';

  @override
  String get immersiveTabBar => '沉浸式导航栏';

  @override
  String get immersiveTabBarDescription => '进入播放页时隐藏底部导航栏，释放底部空间';

  @override
  String get collapseButtonsInLandscapeLyrics => '进入横屏歌词模式后收起按钮';

  @override
  String get collapseButtonsInLandscapeLyricsDescription =>
      '进入横屏歌词模式时收起扩展操作栏，标题左对齐并在右侧保留常用快捷按钮';

  @override
  String get expandPortraitLyricsControlsOnScroll => '竖屏歌词滚动展开播放控件';

  @override
  String get expandPortraitLyricsControlsOnScrollDescription =>
      '在竖屏歌词模式下滚动歌词时自动展开底部播放控件与进度条';

  @override
  String get floatingDockScrollCollapse => '悬浮栏随滚动收起';

  @override
  String get floatingDockScrollCollapseDescription =>
      '向下滚动列表时自动收拢悬浮栏，仅保留单行迷你播放器；向上滚动或回到列表顶部、底部时自动展开。关闭后悬浮栏不再收起，始终保持完整展开。';

  @override
  String get sampleStride => '采样步长';

  @override
  String get sampleStrideDescription => '值越大扫描越快但波形精度越低 (默认: 4)';

  @override
  String get waveformSegments => '波形分段';

  @override
  String get waveformSegmentsDescription => '要显示的波形柱数量 (默认: 80)';

  @override
  String get showDeveloperOptions => '显示开发人员选项';

  @override
  String get playbackBackground => '播放页背景';

  @override
  String get playbackRadialGradient => '中心暗色渐变';

  @override
  String get blurIntensity => '模糊强度';

  @override
  String get blurredArtwork => '模糊封面 (默认)';

  @override
  String get dynamicMesh => '动态流变';

  @override
  String get dynamicMeshV2 => '动态流变 v2';

  @override
  String get meshFlowEdgeStyle => '流变边缘风格';

  @override
  String get meshFlowEdgeStyleRandom => '随机交替';

  @override
  String get meshFlowEdgeStyleSoft => '柔和弥散';

  @override
  String get meshFlowEdgeStyleSharp => '棱角光刃';

  @override
  String get solidColor => '纯色';

  @override
  String get customImage => '自定义图片';

  @override
  String get blendedArtwork => '融合封面';

  @override
  String get blendedArtworkRequirementHint =>
      '在桌面端横置宽屏窗口或移动端全屏非分屏的宽比例屏幕上生效，其余窗口形态下自动回退为模糊封面。';

  @override
  String get presetColors => '预设颜色';

  @override
  String get customColor => '自定义颜色';

  @override
  String get uploadImage => '选择图片';

  @override
  String get normalOpacity => '常规暗色层不透明度';

  @override
  String get autoDarkLayer => '自适应暗色层';

  @override
  String get autoDarkLayerDesc => '根据背景色彩亮度自动调节暗色层，深暗画面自动去除遮罩';

  @override
  String get lyricsOpacity => '歌词暗色层不透明度';

  @override
  String get chooseImageError => '选择图片失败';

  @override
  String get noImageSelected => '未选择图片';

  @override
  String get unknown => '未知';

  @override
  String get playlistModeSingle => '单曲播放';

  @override
  String get playlistModeSingleLoop => '单曲循环';

  @override
  String get playlistModeQueue => '播放列表';

  @override
  String get playlistModeQueueLoop => '列表循环';

  @override
  String get playlistModeAutoQueueLoop => '自动列表循环';

  @override
  String get visualizer => '可视化';

  @override
  String get previous => '上一首';

  @override
  String get next => '下一首';

  @override
  String get pause => '暂停';

  @override
  String get autoMode => '自动模式';

  @override
  String get advancedOptions => '高级选项';

  @override
  String get spectrumQuantity => '频谱数量';

  @override
  String get speed => '速度';

  @override
  String get quantityHigh => '多';

  @override
  String get quantityMedium => '中';

  @override
  String get quantityLow => '少';

  @override
  String get speedFast => '快';

  @override
  String get speedMedium => '中';

  @override
  String get speedSlow => '慢';

  @override
  String get portraitFrequencyGroups => '竖屏频谱数量';

  @override
  String get landscapeFrequencyGroups => '横屏频谱数量';

  @override
  String get portraitGap => '竖屏频谱间距';

  @override
  String get landscapeGap => '横屏频谱间距';

  @override
  String get enableWaveformProgressBar => '启用波形进度条';

  @override
  String get enableWaveformProgressBarDescription => '使用整首歌的波形图代替标准滑块';

  @override
  String get playbackElementsGroup => '界面元素';

  @override
  String get progressBarStyle => '进度条样式';

  @override
  String get progressBarStyleDescription => '选择播放进度条的显示样式';

  @override
  String get progressBarStyleStandard => '标准滑块';

  @override
  String get progressBarStyleFullWaveform => '全景静态波形';

  @override
  String get progressBarStyleScrollingWaveform => '居中滚动波形';

  @override
  String get showPlaybackAudioInfo => '显示音频规格信息';

  @override
  String get showPlaybackAudioInfoDescription => '在播放控制下方显示音频格式、采样率和比特率等详细信息';

  @override
  String get showSongRating => '显示歌曲评分';

  @override
  String get showSongRatingDescription => '在播放页封面左下角显示五星评分组件';

  @override
  String get playbackCoverDisplayMode => '封面展示模式';

  @override
  String get playbackCoverDisplayModeDescription => '选择非 1:1 比例封面在轮播区域的适配方式';

  @override
  String get playbackCoverDisplayModeContain => '完整展示';

  @override
  String get playbackCoverDisplayModeCover => '居中裁剪';

  @override
  String get topDragHandleSectionTitle => '顶部指示条';

  @override
  String get showPlaybackTopDragHandle => '显示顶部拖拽横条';

  @override
  String get showPlaybackTopDragHandleDescription => '在播放页顶部显示下拉收起指示条';

  @override
  String get playbackStatusBarMode => '播放页状态栏';

  @override
  String get playbackStatusBarModeDescription => '控制进入播放页时移动端顶部状态栏的显示方式';

  @override
  String get playbackStatusBarLandscapeOnly => '仅横屏隐藏';

  @override
  String get playbackStatusBarAlwaysHide => '始终隐藏';

  @override
  String get playbackStatusBarAlwaysShow => '始终显示';

  @override
  String get waveformLongPressSeekSpeed => '长按波形快进速度';

  @override
  String get waveformLongPressSeekSpeedDescription => '长按滚动波形进度条时快进的播放速度（×）';

  @override
  String get enableWaveformLongPressSeek => '启用长按波形快进';

  @override
  String get enableWaveformLongPressSeekDescription => '长按滚动波形进度条启用快进播放';

  @override
  String get clearWaveformCache => '清除全曲波形缓存';

  @override
  String get clearWaveformCacheDescription => '清空数据库中已缓存的歌曲波形数据并重新提取';

  @override
  String get waveformCacheCleared => '已清除全曲波形缓存';

  @override
  String get storageAndCache => '存储与缓存';

  @override
  String get remoteAudioCache => '远程音频缓存';

  @override
  String get remoteAudioCacheDescription => 'Navidrome 与 WebDAV 在线播放及预取的本地歌曲缓存';

  @override
  String get remoteCacheLimit => '远程缓存容量上限';

  @override
  String get remotePrefetchCount => '远程歌曲预加载数量';

  @override
  String get remotePrefetchCountDescription => '在后台预先下载播放队列中的后续远程歌曲，实现切歌秒开';

  @override
  String get clearRemoteCache => '清除远程音频缓存';

  @override
  String get remoteCacheCleared => '远程音频缓存已清除';

  @override
  String get unlimited => '无限制';

  @override
  String get off => '关闭';

  @override
  String get randomMode => '随机模式';

  @override
  String get randomHistory => '随机历史';

  @override
  String get randomRange => '随机范围';

  @override
  String get randomMethod => '随机方式';

  @override
  String get currentQueue => '当前队列';

  @override
  String get globalRange => '全局 (包含所有列表歌曲)';

  @override
  String get completeRandom => '完全随机';

  @override
  String get shuffleRandom => '洗牌随机';

  @override
  String get randomQueue => '随机队列';

  @override
  String get notSelected => '未选择音乐';

  @override
  String get saveTagsToFile => '保存标签到文件';

  @override
  String get saveCurrentTagsToFile => '保存当前歌曲标签到文件';

  @override
  String get saveQueueTagsToFile => '保存队列中所有标签到文件';

  @override
  String get tagsSaved => '标签保存成功';

  @override
  String tagsSavedCount(Object count) {
    return '标签已保存 ($count 首)';
  }

  @override
  String get tagsSaveFailed => '保存标签失败';

  @override
  String tagsSaveFailedCount(Object count) {
    return '$count 首保存失败';
  }

  @override
  String unsupportedFormat(Object count) {
    return '$count 首歌曲的格式不支持写入标签';
  }

  @override
  String get unsupportedFormatSingle => '此格式不支持写入标签';

  @override
  String get savingTags => '正在保存标签...';

  @override
  String get noModifiedTagsToSave => '没有需要保存的已修改标签';

  @override
  String get clearPlaylist => '清空列表';

  @override
  String confirmClearPlaylist(String name) {
    return '确定要清空播放列表\"$name\"中的所有歌曲吗？';
  }

  @override
  String get copyTitle => '复制标题';

  @override
  String get transcodeAction => '转码';

  @override
  String get transcodeSectionTitle => '音频转码';

  @override
  String get transcodeSectionDescription => '设置默认输出格式和质量预设。';

  @override
  String get transcodeDefaultFormat => '默认输出格式';

  @override
  String get transcodeDefaultQuality => '默认质量预设';

  @override
  String get transcodeTitle => '音频转码';

  @override
  String transcodeSongCount(int count) {
    return '$count 首歌曲';
  }

  @override
  String transcodeCompletedCount(int count) {
    return '已完成 $count 个转码任务';
  }

  @override
  String transcodeCompletedWithFailures(int success, int total, int failed) {
    return '已完成 $success/$total 个转码任务，失败 $failed 个';
  }

  @override
  String get transcodeFailedGeneric => '转码失败';

  @override
  String get transcodePreparing => '正在准备转码...';

  @override
  String transcodeProgress(int current, int total) {
    return '正在转码 $current/$total';
  }

  @override
  String get transcoding => '转码中...';

  @override
  String get startTranscode => '开始转码';

  @override
  String transcodeEngine(Object engine) {
    return '引擎：$engine';
  }

  @override
  String get transcodeUsingSystemFfmpeg => '使用系统 PATH 中的 ffmpeg。';

  @override
  String transcodeUsingCustomFfmpeg(Object path) {
    return '使用自定义 ffmpeg：$path';
  }

  @override
  String get transcodeFormat => '输出格式';

  @override
  String get transcodeQualityPreset => '质量预设';

  @override
  String get transcodeQualityLow => '低';

  @override
  String get transcodeQualityMedium => '中';

  @override
  String get transcodeQualityHigh => '高';

  @override
  String get transcodeQualityExtreme => '最高';

  @override
  String get transcodeLosslessPresetHint => '当前无损格式不使用质量档位和码率控制模式。';

  @override
  String get transcodeAdvancedOptions => '高级选项';

  @override
  String get transcodeAdvancedCustomized => '高级参数已被手动修改';

  @override
  String get transcodeAdvancedFollowingPreset => '高级参数跟随当前预设';

  @override
  String get transcodeLosslessAdvancedHint => '当前无损格式仅保留与源文件相关的高级选项。';

  @override
  String get transcodeBitRateInvalid => '请输入有效的比特率';

  @override
  String get transcodeBitRate => '比特率';

  @override
  String get transcodeBitRateMode => '码率控制模式';

  @override
  String get transcodeEncodingEngine => '编码引擎';

  @override
  String get transcodeSystemEncoder => 'Media3 (系统)';

  @override
  String get transcodeFfmpegRustEncoder => 'FFmpeg (Rust)';

  @override
  String get transcodeAacEncoder => 'AAC 编码器';

  @override
  String get transcodeSampleRate => '采样率';

  @override
  String get transcodeChannels => '声道';

  @override
  String get transcodeResetToPreset => '重置为当前预设';

  @override
  String get transcodeResetLosslessOptions => '重置无损选项';

  @override
  String get transcodeOutputDirectory => '输出目录';

  @override
  String get transcodeOutputPreview => '预览';

  @override
  String get transcodeChooseDirectory => '选择目录';

  @override
  String get transcodeUseSourceDirectory => '使用源文件目录';

  @override
  String get transcodeKeepSource => '保持源文件';

  @override
  String get transcodeMono => '单声道';

  @override
  String get transcodeStereo => '双声道';

  @override
  String get openFolderLocation => '打开文件夹所在位置';

  @override
  String get songTagsSavedToSourceFileAndApp => '歌曲标签已保存到源文件和 App';

  @override
  String get songTagsSavedToApp => '歌曲标签已保存到 App';

  @override
  String get durationZero => '0:00';

  @override
  String get generateLyrics => '生成歌词';

  @override
  String get generateTimeline => '生成时间轴';

  @override
  String get convertToKaraoke => '转换为逐字歌词';

  @override
  String get queueGenerateLyrics => '排队生成';

  @override
  String get pauseAutoScroll => '暂停自动滚动';

  @override
  String get resumeAutoScroll => '恢复自动滚动';

  @override
  String get returnToCurrentLine => '回到当前行';

  @override
  String get translateLyrics => '翻译歌词';

  @override
  String get switchTranslationLanguage => '切换翻译语言';

  @override
  String get translateToOtherLanguage => '翻译成其他语言…';

  @override
  String get translationFollowGlobalSetting => '跟随全局设置';

  @override
  String get clearLyricsCache => '清除当前歌词缓存';

  @override
  String get clearTranslationCache => '清除当前翻译缓存';

  @override
  String get requery => '重新查询';

  @override
  String get sleepTimerTitle => '睡眠定时器';

  @override
  String get sleepTimerDescription => '选择倒计时，时间到后会暂停播放。';

  @override
  String get sleepTimerRunningTitle => '睡眠定时器运行中';

  @override
  String get sleepTimerRunningDescription => '倒计时结束后会自动暂停当前播放。';

  @override
  String get sleepTimerStopAfterCurrentSong => '播放完最后一首歌曲后停止';

  @override
  String get remainingTime => '剩余时间';

  @override
  String get startCountdown => '开始倒计时';

  @override
  String get end => '结束';

  @override
  String get equalizer => '均衡器';

  @override
  String get equalizerEnabledStatus => '已启用高保真调节';

  @override
  String get equalizerDisabledStatus => '已禁用';

  @override
  String get eqPresetFlat => '原声平直';

  @override
  String get eqPresetPop => '流行';

  @override
  String get eqPresetRock => '摇滚';

  @override
  String get eqPresetVocal => '清亮人声';

  @override
  String get eqPresetBassBoost => '重低音';

  @override
  String get eqPresetElectronic => '电子';

  @override
  String get eqPresetJazz => '爵士';

  @override
  String get eqPresetClassical => '古典';

  @override
  String get eqPresetAcoustic => '柔和原声';

  @override
  String get eqPresetDance => '舞曲';

  @override
  String get eqPresetHifi => 'Hi-Fi';

  @override
  String get eqPresets => '均衡器预设';

  @override
  String get customPresets => '自定义预设';

  @override
  String get builtInPresets => '官方预设';

  @override
  String get saveAsPreset => '保存为预设';

  @override
  String get saveCurrentAsPreset => '保存当前效果为新预设';

  @override
  String get enterPresetName => '请输入预设名称';

  @override
  String get presetName => '预设名称';

  @override
  String get presetNameAlreadyExists => '预设名称已存在';

  @override
  String get presetNameCannotBeEmpty => '预设名称不能为空';

  @override
  String get presetSaved => '预设已保存';

  @override
  String get updatePreset => '更新预设';

  @override
  String get presetUpdated => '预设已更新';

  @override
  String get renamePreset => '重命名预设';

  @override
  String get presetRenamed => '预设已重命名';

  @override
  String get saveAsNewPreset => '另存为新预设';

  @override
  String get updateWithCurrentSettings => '用当前效果覆盖';

  @override
  String get modified => '已修改';

  @override
  String get deletePreset => '删除预设';

  @override
  String get deletePresetConfirm => '确定要删除该预设吗？';

  @override
  String get custom => '自定义';

  @override
  String get noCustomPresets => '暂无自定义预设';

  @override
  String get savePresetPrompt => '保存当前调节的 EQ 频段增益、低音增强和前置增益';

  @override
  String get effects => '音效';

  @override
  String get playbackSpeed => '播放速度';

  @override
  String get playbackSpeedLimit5x => '5倍速上限';

  @override
  String get normal => '正常';

  @override
  String get bassBoost => '低音增强';

  @override
  String get preampGain => '前置增益';

  @override
  String get reset => '重置';

  @override
  String get close => '关闭';

  @override
  String get timelineAdjustmentTitle => '手动调整时间轴';

  @override
  String get timelineAdjustmentDescription => '向右拖动会让歌词整体延后，向左拖动会让歌词整体提前。';

  @override
  String timelineOffsetEarlier(Object seconds) {
    return '提前 $seconds 秒';
  }

  @override
  String timelineOffsetLater(Object seconds) {
    return '延后 $seconds 秒';
  }

  @override
  String get timelineOffsetCurrent => '当前偏移：0.0 秒';

  @override
  String get timelineMaxRangeLabel => '最大范围（秒）';

  @override
  String get timelineApplyToLyrics => '保存到歌词';

  @override
  String get timelineAppliedToLyrics => '已将偏移写入歌词并重置为 0';

  @override
  String get enterAcoustidApiKeyTitle => '填写 AcoustID API Key';

  @override
  String get acoustidApiKeyDescription => '用于音频指纹识别。留空后会恢复使用应用内置的默认 key。';

  @override
  String get acoustidApiKeyHint => '粘贴你的 AcoustID API Key';

  @override
  String get apiKey => 'API Key';

  @override
  String get save => '保存';

  @override
  String get enterLyricsTitle => '填写歌词';

  @override
  String get lyricsInputHint => '在这里粘贴或输入歌词，支持多行文本';

  @override
  String get enterGoogleAiStudioApiKeyTitle => '填写 Google AI Studio API Key';

  @override
  String get googleAiStudioApiKeyDescription =>
      '用于 Google AI Studio 的歌词生成、时间轴生成和翻译。';

  @override
  String get pasteGoogleAiStudioApiKey => '粘贴 Google AI Studio API Key';

  @override
  String get enterOpenRouterApiKeyTitle => '填写 OpenRouter API Key';

  @override
  String get openRouterApiKeyDescription => '用于 OpenRouter 歌词生成、时间轴生成和歌词翻译。';

  @override
  String get pasteOpenRouterApiKey => '粘贴 OpenRouter API Key';

  @override
  String get enterGeminiApiKeyTitle => '填写 Gemini API Key';

  @override
  String get geminiApiKeyDescription => '用于歌词翻译。';

  @override
  String get pasteGeminiApiKey => '粘贴 Gemini API Key';

  @override
  String get testConnection => '测试连接';

  @override
  String get enterApiKey => '请输入 API key。';

  @override
  String get testingConnection => '正在测试连接...';

  @override
  String get getKey => '获取key';

  @override
  String get editTagsAction => '编辑标签';

  @override
  String get editSongTagsTitle => '编辑歌曲标签';

  @override
  String get changeArtwork => '更换封面';

  @override
  String get chooseFromPhotos => '从相册选择';

  @override
  String get chooseFromFiles => '从文件选择';

  @override
  String get clearArtwork => '清除封面';

  @override
  String get exportArtwork => '导出封面';

  @override
  String get exportArtworkSuccess => '封面已成功导出';

  @override
  String get exportArtworkFailed => '导出封面失败';

  @override
  String get importArtwork => '导入封面';

  @override
  String get importArtworkSuccess => '封面已成功导入';

  @override
  String get importArtworkFailed => '导入封面失败';

  @override
  String get editSongTagsDescription => '修改后会写回源文件；当前格式无法写入时自动保存到 App。';

  @override
  String get artistLabel => '艺术家';

  @override
  String get albumArtistLabel => '专辑艺术家';

  @override
  String get albumLabel => '专辑';

  @override
  String get trackNumberLabel => '曲目号';

  @override
  String get trackNumberMustBeInteger => '曲目号必须是整数';

  @override
  String get genreLabel => '流派';

  @override
  String get yearLabel => '年份';

  @override
  String get yearMustBeInteger => '年份必须是整数';

  @override
  String get genresSeparatorHint => '多个流派用逗号分隔';

  @override
  String get leaveBlankKeepsCurrentValue => '留空则清空该项';

  @override
  String get currentFileFormatCannotWriteBack => '当前文件格式不支持写回源文件，只能保存到 App。';

  @override
  String get leaveBlankDoesNotClearOriginalValue => '提示：留空会清空对应标签的值。';

  @override
  String get saveToApp => '保存到 App';

  @override
  String get saveToSourceFileAndApp => '保存到源文件和 App';

  @override
  String get saveToSourceFileFailed => '保存到源文件失败，请确认文件格式支持写入且文件未被占用';

  @override
  String get fileOccupiedByOtherApp => '文件被其他 App 占用，无法写入';

  @override
  String get saveFailed => '保存失败，请稍后重试';

  @override
  String get batchEditSongTagsTitle => '批量编辑歌曲标签';

  @override
  String get batchEditSongTagsDescription =>
      '修改后会写回源文件；当前格式无法写入时自动保存到 App。值为 <keep> 的字段将保持原值。';

  @override
  String get keepFieldHint => '提示：值为 <keep> 的属性将保留每首歌曲的原值';

  @override
  String get multipleArtworkKeep => '保留各歌曲原封面';

  @override
  String tagSavePartiallyWritten(int written, int appOnly) {
    return '已将 $written 首写回源文件，$appOnly 首仅保存到 App';
  }

  @override
  String batchSongTagsSavedToApp(int count) {
    return '已将 $count 首歌曲标签保存到 App';
  }

  @override
  String batchSongTagsSavedToSourceFileAndApp(int count) {
    return '已将 $count 首歌曲标签保存到源文件和 App';
  }

  @override
  String apiKeySaved(Object provider) {
    return '$provider API Key 已保存';
  }

  @override
  String get apiKeySavedAcoustid => 'AcoustID API Key 已保存';

  @override
  String get generalSectionTitle => '界面与行为';

  @override
  String get generalSectionDescription => '配置软件的界面外观、播放交互以及窗口与系统行为。';

  @override
  String get uiAppearanceGroup => '外观与显示';

  @override
  String get playbackBehaviorGroup => '播放与交互行为';

  @override
  String get systemWindowBehaviorGroup => '窗口与系统行为';

  @override
  String get interfaceLanguage => '界面语言';

  @override
  String get interfaceLanguageDescription => '选择软件的界面显示语言。';

  @override
  String get scanSectionTitle => '扫描';

  @override
  String get scanSectionDescription => '这些选项会控制媒体库扫描如何处理音频文件。';

  @override
  String get skipShortAudioDuringScan => '扫描时跳过短音频';

  @override
  String get skipShortAudioDuringScanDescription => '短于阈值的音频不会加入媒体库。';

  @override
  String get shortAudioScanThreshold => '短音频阈值';

  @override
  String get shortAudioScanThresholdDescription => '短于该时长的文件会被跳过。';

  @override
  String shortAudioScanThresholdValue(Object seconds) {
    return '$seconds 秒';
  }

  @override
  String get shortcutSettingsTitle => '自定义快捷键';

  @override
  String get shortcutSettingsDescription => '点击后可以为播放器操作重新录制快捷键并保存。';

  @override
  String get shortcutPhysicalKeyboardHint => '快捷键适用于外接物理键盘（如蓝牙键盘、妙控键盘）。';

  @override
  String get edit => '编辑';

  @override
  String get done => '完成';

  @override
  String get lyricsSectionTitle => '歌词';

  @override
  String get lyricsSectionDescription => '配置歌词显示、桌面歌词、保存方式、备份及 AI 歌词服务。';

  @override
  String get lyricsTranslationTargetLanguageLabel => '翻译目标语言';

  @override
  String get lyricsTranslationTargetLanguageDescription => '默认跟随系统语言，也可以单独指定。';

  @override
  String get lyricsSaveMethodLabel => '歌词保存位置';

  @override
  String get lyricsSaveMethodDescription => '选择将歌词写入文件时的保存位置。';

  @override
  String get lyricsSaveMethodOriginal => '原处';

  @override
  String get lyricsSaveMethodEmbedded => '内嵌';

  @override
  String get lyricsSaveMethodLrcFile => 'LRC 文件';

  @override
  String get lyricsStyleLabel => '歌词面板样式';

  @override
  String get lyricsStyleDescription => '选择歌词面板的展示和交互样式。';

  @override
  String get lyricsStyleTraditional => '传统滚动';

  @override
  String get lyricsStyleApple => '逐行聚焦';

  @override
  String get lyricsLatinFontLabel => '歌词英文字体';

  @override
  String get lyricsLatinFontDescription => '设置歌词中西文字符及数字的展示字体。';

  @override
  String get lyricsCjkFontLabel => '歌词中文字体';

  @override
  String get lyricsCjkFontDescription => '设置歌词中中文字符的展示字体。';

  @override
  String get customFontOption => '自定义字体...';

  @override
  String get customFontDialogTitle => '输入字体名称';

  @override
  String get customFontDialogHint => '例如: 霞鹜文楷 / Inter / Fira Code';

  @override
  String get selectLyricsFont => '选择歌词字体';

  @override
  String get systemFonts => '系统字体';

  @override
  String get recommendedFonts => '推荐预设';

  @override
  String get cjkFonts => '中文字体';

  @override
  String get latinFonts => '西文字体';

  @override
  String get allFonts => '全部字体';

  @override
  String get searchFontHint => '搜索字体名称或别名...';

  @override
  String get lyricsFontPreview => '字体效果预览';

  @override
  String get defaultFontOption => '默认（跟随系统）';

  @override
  String get importFontFile => '导入字体文件';

  @override
  String get importedFonts => '已导入字体';

  @override
  String get noImportedFontsHint => '暂无导入字体，点击下方按钮导入本地 .ttf / .otf 字体文件';

  @override
  String deleteFontConfirm(String name) {
    return '确定删除字体 \"$name\" 吗？';
  }

  @override
  String get fontImportSuccess => '字体导入成功';

  @override
  String get fontImportFailed => '字体导入失败';

  @override
  String get resumeLyricsSync => '恢复歌词同步';

  @override
  String get followSystemLanguage => '跟随系统';

  @override
  String get autoSwitchLyricsProvider => '自动切换歌词供应商';

  @override
  String get autoSwitchLyricsProviderEnabledDesc =>
      '开启后会先请求 Google AI Studio；主模型和备用模型都因 429 或 5xx 失败时，再自动切到 OpenRouter 继续请求。';

  @override
  String get autoSwitchLyricsProviderDisabledDesc =>
      '请先同时填写 Google AI Studio 和 OpenRouter 的 API Key，才可以开启自动切换。';

  @override
  String get lyricsAiProviderTitle => '歌词生成 AI 提供方';

  @override
  String get lyricsAiProviderDescription =>
      '这里只影响歌词生成和时间轴生成。翻译始终走 Google AI Studio。';

  @override
  String get googleAiStudioApiKeySaved => 'Google AI Studio API Key 已保存';

  @override
  String get googleAiStudioApiKeyMissing =>
      '当前未保存 Google AI Studio key，歌词生成和时间轴生成会先弹窗提示。';

  @override
  String get openRouterApiKeySaved => 'OpenRouter API Key 已保存';

  @override
  String get openRouterApiKeyMissing =>
      '当前未保存 OpenRouter key，歌词生成和时间轴生成会先弹窗提示。';

  @override
  String get apiKeySavedStatus => '已保存';

  @override
  String get apiKeyMissingStatus => '未填写';

  @override
  String get platformApiKeysSectionTitle => '平台 API Key';

  @override
  String get fill => '填写';

  @override
  String get modify => '修改';

  @override
  String get geminiModelsSectionTitle => '选择模型';

  @override
  String get geminiModelsSectionDescription =>
      '这些模型会用于 Google AI Studio 的歌词生成、时间轴生成以及歌词翻译。';

  @override
  String get primaryModelLabel => '主模型';

  @override
  String get backupModelLabel => '备用模型';

  @override
  String get translationModelLabel => '翻译模型';

  @override
  String get fetching => '获取中...';

  @override
  String get fetchModelList => '获取模型列表';

  @override
  String get restoreDefault => '恢复默认';

  @override
  String get acoustidSectionTitle => '听歌识曲';

  @override
  String get acoustidApiKeyTitle => 'AcoustID API Key';

  @override
  String get acoustidApiKeyHelp => 'AcoustID 用于听歌识曲，建议使用你自己的 API Key。';

  @override
  String get acoustidApiKeySaved => 'AcoustID API Key 已保存';

  @override
  String get acoustidApiKeyDefault =>
      '当前使用应用内置的默认 API Key，建议申请你自己的 API Key 后替换。';

  @override
  String get applyForApiKey =>
      '申请 API key: https://acoustid.org/new-application';

  @override
  String get queueTabBarFavoriteAdded => '已加入收藏';

  @override
  String get queueTabBarFavoriteRemoved => '已取消收藏';

  @override
  String get tagCompletion => '歌曲标签补全';

  @override
  String get tagCompletionDescription => '根据 AcoustID 和 MusicBrainz 结果匹配标签';

  @override
  String get goToSettings => '去设置';

  @override
  String get searchReleaseTitles => '搜索 release 标题';

  @override
  String get closeSearch => '关闭搜索';

  @override
  String get refreshResults => '刷新结果';

  @override
  String get filterMusicBrainzReleaseTitle => '过滤 MusicBrainz release 标题';

  @override
  String get clearSearch => '清空搜索';

  @override
  String get localTitle => '本地标题';

  @override
  String get queryConditions => '查询条件';

  @override
  String get musicBrainzLoading => '正在查询 MusicBrainz';

  @override
  String get musicBrainzLoadingWithResults => '现有结果会先保留在面板里';

  @override
  String get musicBrainzLoadingHint => '请稍候';

  @override
  String get musicBrainzQueryFailed => 'MusicBrainz 查询失败';

  @override
  String get musicBrainzNetworkErrorHint =>
      'MusicBrainz 请求失败，通常是网络连接不稳定、超时或被服务端拒绝。可以稍后重试。';

  @override
  String get musicBrainzFilteredEmptyHint => '当前过滤条件下没有包含该关键词的 release 标题。';

  @override
  String get musicBrainzEmptyHint =>
      'MusicBrainz 没有返回可用结果。可以放宽标题、艺人或专辑条件后再试一次。';

  @override
  String get musicBrainzEmptyMoreCompleteHint => '可以稍后重试，或者确认当前歌曲标题/艺人信息是否更完整。';

  @override
  String get retry => '重试';

  @override
  String get noMatchingRelease => '没有找到匹配的 release';

  @override
  String get noMatchingResults => '未找到匹配结果';

  @override
  String get networkConnectionFailed => '网络连接失败';

  @override
  String get searchAgain => '重新搜索';

  @override
  String get acoustidRecognitionRecords => 'AcoustID 识别记录';

  @override
  String get musicBrainzRecordings => 'MusicBrainz 录音';

  @override
  String get noExpandableReleaseGroups => '没有可展开的发行版分组';

  @override
  String get noExpandableReleases => '没有可展开的发行版';

  @override
  String get noMatchingResultHint => '可以稍后重试，或者确认当前歌曲标题/艺人信息是否更完整。';

  @override
  String releaseCountLabel(int count) {
    return '$count 个发行版';
  }

  @override
  String recordingCountLabel(int count) {
    return '$count 条录音';
  }

  @override
  String trackCountShort(int count) {
    return '$count 首';
  }

  @override
  String scoreLabel(int score) {
    return '评分 $score';
  }

  @override
  String matchScoreLabel(int score) {
    return '匹配度 $score%';
  }

  @override
  String get editQueryCondition => '编辑查询条件';

  @override
  String get enterNewQueryText => '输入新的查询文字';

  @override
  String get durationLabel => '时长';

  @override
  String get customShortcuts => '自定义快捷键';

  @override
  String get pressShortcutCombo => '请按下组合键';

  @override
  String get clickToRecord => '点击录制';

  @override
  String get searchingLyrics => '正在查找歌词';

  @override
  String get noLyrics => '暂无歌词';

  @override
  String get providerLabel => '提供商';

  @override
  String get modelLabel => '模型';

  @override
  String get unspecified => '未指定';

  @override
  String targetTimeLabel(String duration) {
    return '目标时间 $duration';
  }

  @override
  String get songDeletedSkipped => '歌曲已删除，已跳过';

  @override
  String get songDeleted => '歌曲已删除';

  @override
  String get songCorruptedSkipped => '歌曲损坏，已跳过';

  @override
  String get songCorrupted => '歌曲已损坏';

  @override
  String get lyricsTaskUploading => '上传中';

  @override
  String get lyricsTaskWaiting => '等待就绪';

  @override
  String get lyricsTaskRequesting => '请求中';

  @override
  String get lyricsTaskGenerating => '生成中';

  @override
  String get lyricsTaskRetrying => '重试中';

  @override
  String get lyricsTaskProcessing => '正在处理';

  @override
  String get unknownModel => '未知模型';

  @override
  String selectedFolders(int count) {
    return '已选中 $count 个目录';
  }

  @override
  String foldersDeleted(int count) {
    return '已删除 $count 个目录';
  }

  @override
  String get persistentAccessDenied => '无法保存该目录的访问权限，请重新选择一次';

  @override
  String get folderAddFailed => '目录添加失败';

  @override
  String get sleepTimer => '睡眠定时器';

  @override
  String sleepTimerRemaining(Object duration) {
    return '睡眠定时器 $duration';
  }

  @override
  String get unknownArtistOrAlbum => '未知';

  @override
  String get pressAgainToExit => '再按一次退出应用';

  @override
  String get tagCompletionSuccessWithCover => '标签已补全并保存，封面已下载到临时目录';

  @override
  String get tagCompletionSuccess => '标签已补全并保存';

  @override
  String get selectOnlineLyrics => '选择在线歌词';

  @override
  String get increaseLyricsFont => '增大歌词文字';

  @override
  String get decreaseLyricsFont => '减小歌词文字';

  @override
  String get restoreDefaultSize => '恢复默认大小';

  @override
  String get adjustLyricsFont => '调整文字大小';

  @override
  String get searchingOnlineLyrics => '正在查询在线歌词';

  @override
  String get onlineLyricsResults => '在线歌词结果';

  @override
  String get untitledLyrics => '未命名歌词';

  @override
  String get hasTimeline => '带时间轴';

  @override
  String get viewLyricsDetails => '查看歌词详情';

  @override
  String get lyricsDetails => '歌词详情';

  @override
  String get lyricsContent => '歌词内容';

  @override
  String get noLyricsContent => '无歌词内容';

  @override
  String get queryContentLabel => '内容';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get remoteCollectionDropFailed => '无法读取远程专辑曲目，请检查网络或服务器状态';

  @override
  String dropAddedSongs(int addedCount) {
    return '已添加 $addedCount 首歌曲';
  }

  @override
  String dropAddedSongsWithExisting(int addedCount, int existingCount) {
    return '已添加 $addedCount 首歌曲，$existingCount 首已存在';
  }

  @override
  String get copyCover => '复制封面到剪贴板';

  @override
  String get copyCoverSuccess => '已成功复制封面';

  @override
  String get searchLyricsPlaceholder => '输入歌名、歌手或歌词进行搜索';

  @override
  String get share => '互联';

  @override
  String get windowsSettingsTitle => 'Windows 专属设置';

  @override
  String get fileAssociationTitle => '文件打开方式关联';

  @override
  String get fileAssociationDescription =>
      '将常见的音乐格式（mp3, flac, wav 等）关联到此应用，支持双击直接打开播放。';

  @override
  String get associateButton => '一键关联';

  @override
  String get disassociateButton => '取消关联';

  @override
  String get associationSuccess =>
      '关联成功！若双击文件未生效，请在 Windows 系统设置的「默认应用」中选择 Vynody。';

  @override
  String get disassociationSuccess => '已成功清除文件关联。';

  @override
  String associationFailed(Object error) {
    return '关联失败：$error';
  }

  @override
  String get onboardingTitle => '欢迎使用 Vynody';

  @override
  String get onboardingSubtitle => '只需几个简单步骤，即可开启你的音乐之旅。';

  @override
  String onboardingProTrialBadge(int days) {
    return '已为您开启 $days 天全功能免费体验';
  }

  @override
  String get onboardingProPurchasedBadge => '已激活 Vynody Pro 专业版';

  @override
  String get onboardingProExpiredBadge => 'Pro 试用已结束 · 基础播放永久免费';

  @override
  String get onboardingStepFileAssociation => '关联文件打开方式';

  @override
  String get onboardingFileAssociationDesc =>
      '将常见的音乐格式（mp3, flac, wav 等）与 Vynody 关联，在文件管理器中双击即可直接播放。';

  @override
  String get onboardingFileAssociationTip =>
      '关联后，系统可能会弹出选择默认打开程序的对话框。请务必在列表中选择「Vynody」并设为始终使用。';

  @override
  String get onboardingStepRootDirectory => '添加音乐根目录';

  @override
  String get onboardingRootDirectoryDesc =>
      '选择存储音乐文件的文件夹。Vynody 会自动扫描并建立你的本地音乐库。';

  @override
  String get onboardingAndroidPermissionTip =>
      '注意：Android 系统在导入与扫描本地歌曲时需要授予媒体库访问权限。点击【选择文件夹】时将触发权限请求，请予以允许。';

  @override
  String get onboardingSelectDirectory => '选择文件夹';

  @override
  String get onboardingStepProgressBarStyle => '选择进度条样式';

  @override
  String get onboardingProgressBarStyleDesc => '为桌面端宽屏体验选择心仪的播放进度条展示形式。';

  @override
  String get onboardingProgressBarStyleFullWaveformDesc =>
      '宽屏首选，全曲节奏一览无余，支持鼠标悬停与精准跳段';

  @override
  String get onboardingProgressBarStyleScrollingWaveformDesc =>
      '沉浸律动，波形随音乐播放实时平移滚动';

  @override
  String get onboardingProgressBarStyleStandardDesc => '传统纤细滑块，低调极简';

  @override
  String get onboardingRecommendedTag => '推荐';

  @override
  String get onboardingSuccessTitle => '一切准备就绪！';

  @override
  String get onboardingSuccessDesc => '已成功添加媒体库。让我们开始享受音乐吧！';

  @override
  String get onboardingStartButton => '进入 Vynody';

  @override
  String get onboardingSkip => '稍后设置';

  @override
  String get onboardingNext => '下一步';

  @override
  String get onboardingBack => '上一步';

  @override
  String get resetOnboarding => '重置新手引导';

  @override
  String get resetOnboardingDesc => '清除首次启动引导状态，并立即返回首页重新展示新手引导。';

  @override
  String get songProperties => '歌曲属性';

  @override
  String get failedToLoadDetails => '无法获取详细信息';

  @override
  String get remoteAudioNotCachedHint => '此歌曲位于云端且未完全缓存，播放或下载后可解析完整声学参数。';

  @override
  String get noPropertiesAvailable => '暂无歌曲详细属性';

  @override
  String get detailFilePath => '文件路径';

  @override
  String get detailFormat => '格式';

  @override
  String get detailCodec => '编码';

  @override
  String get detailDuration => '时长';

  @override
  String get detailFileSize => '文件大小';

  @override
  String get detailBitrate => '比特率';

  @override
  String get detailSampleRate => '采样率';

  @override
  String get detailChannels => '声道数';

  @override
  String get detailBitDepth => '采样深度';

  @override
  String get detailMono => '单声道 (Mono)';

  @override
  String get detailStereo => '立体声 (Stereo)';

  @override
  String detailChannelsCount(int count) {
    return '$count 声道';
  }

  @override
  String get localNetworkPermissionDeniedTitle => '局域网访问受限';

  @override
  String get localNetworkPermissionDeniedMessage =>
      '未检测到可用的局域网 IP 地址，或局域网访问权限被拒绝。\n\n请按照以下步骤操作：\n1. 确保您的设备已连接到 Wi-Fi 或局域网。\n2. 确保在系统设置中允许本应用访问局域网：\n   - iOS/macOS: 请前往系统的「设置 > 隐私与安全性 > 局域网」，开启「Vynody」的开关。\n   - Windows: 请确保已连接到网络，并检查 Windows 防火墙设置是否允许「Vynody」通过。';

  @override
  String get localNetworkPermissionWindowsMessage =>
      '未检测到可用的局域网 IP 地址。\n\n请按照以下步骤操作：\n1. 确保您的设备已连接到局域网（Wi-Fi 或以太网）。\n2. 如果已连接但仍提示此错误，请检查 Windows 防火墙设置，确保允许「Vynody」通过防火墙访问网络。';

  @override
  String get openSettingsButton => '前往设置';

  @override
  String get closeButton => '关闭';

  @override
  String get copyTranslationResults => '复制翻译结果';

  @override
  String get copyTranslation => '复制译文';

  @override
  String get copyTranslationWithTimestamps => '复制带时间戳译文';

  @override
  String get writeLyricsToFile => '将歌词写入文件';

  @override
  String get selectLyricSource => '选择歌词来源';

  @override
  String get regenerateLyrics => '重新生成歌词';

  @override
  String get regenerateLyricsConfirmation => '将清空当前歌词并重新生成，是否继续？';

  @override
  String get regenerateTimeline => '重新生成时间轴';

  @override
  String get regenerateTimelineConfirmation => '将清空当前时间轴并重新生成，是否继续？';

  @override
  String get convertToKaraokeConfirmation => '将当前歌词转换为逐字歌词并重新生成时间轴，是否继续？';

  @override
  String get retranslateLyrics => '重新翻译歌词';

  @override
  String get retranslateLyricsConfirmation =>
      '将重新翻译当前语言的译文，原有译文会保留到新结果产出，是否继续？';

  @override
  String get translationCopiedToClipboard => '已复制翻译结果到剪贴板';

  @override
  String get writingLyrics => '正在写入歌词...';

  @override
  String get lyricsWrittenToFile => '歌词写入文件成功';

  @override
  String get writeLyricsFailed => '写入歌词失败';

  @override
  String get externalLrcFile => '同名外置LRC文件';

  @override
  String get embeddedLyrics => '音频内嵌歌词';

  @override
  String get manuallyAdjustedLyrics => '手动修改的歌词';

  @override
  String get lrclibOnlineLyrics => 'LrcLib在线歌词';

  @override
  String get aiGeneratedLyrics => 'AI生成的歌词';

  @override
  String get matchScore => '匹配度';

  @override
  String get untitledRelease => '未命名发行版';

  @override
  String get localSongFileNotFoundForGeneration => '本地歌曲文件不存在，无法生成歌词。';

  @override
  String get localSongFileNotFoundForTimeline => '本地歌曲文件不存在，无法生成时间轴。';

  @override
  String get noLyricsForTimelineGeneration => '没有可用歌词，无法生成时间轴。';

  @override
  String get karaokeRequiresSyncedLyrics => '仅支持包含时间轴的同步歌词转换为逐字歌词，纯文本歌词无法转换。';

  @override
  String get noLyricsAvailableForTranslation => '没有可用于翻译的歌词。';

  @override
  String get noCurrentSongAvailable => '没有可用的当前歌曲。';

  @override
  String get invalidTargetLanguage => '目标语言无效。';

  @override
  String get songAlreadyQueuedForTranslation => '当前歌曲的歌词任务已在排队或翻译中。';

  @override
  String get songAlreadyQueuedForGeneration => '当前歌曲的歌词任务已在排队或生成中。';

  @override
  String get songNoLongerExistsForTranslation => '当前歌曲已不存在，无法翻译歌词。';

  @override
  String get generationFailed => '生成失败。';

  @override
  String get generatingLyrics => '正在生成歌词';

  @override
  String get generatingTimeline => '正在生成时间轴';

  @override
  String get convertingToKaraoke => '正在转换为逐字歌词';

  @override
  String get regeneratingLyrics => '正在重新生成歌词';

  @override
  String get translatingLyrics => '正在翻译歌词';

  @override
  String get transcodingSongFile => '正在转码歌曲文件';

  @override
  String get uploadingSongFile => '正在上传歌曲文件';

  @override
  String get fileUploadedWaitingForReadiness => '文件已上传，正在等待文件就绪';

  @override
  String get waitingForFileReadiness => '正在等待文件就绪';

  @override
  String get requestingModelResponse => '正在请求模型响应';

  @override
  String retryingTaskKindGeneration(Object taskKind) {
    return '正在重试生成$taskKind';
  }

  @override
  String get retrying => '正在重试';

  @override
  String get processing => '正在处理';

  @override
  String get timeline => '时间轴';

  @override
  String get lyrics => '歌词';

  @override
  String lyricGenerationError(Object error) {
    return '生成歌词时发生错误：$error';
  }

  @override
  String timelineGenerationError(Object error) {
    return '生成时间轴时发生错误：$error';
  }

  @override
  String get unknownGenerationError => '生成歌词时发生未知错误。';

  @override
  String get unknownTimelineGenerationError => '生成时间轴时发生未知错误。';

  @override
  String get unknownTranslationError => '翻译歌词时发生未知错误。';

  @override
  String get unknownError => '未知错误';

  @override
  String get modelRefusedToGenerateLyrics => '模型拒绝生成歌词。';

  @override
  String get modelRefusedToGenerateTimeline => '模型拒绝生成时间轴。';

  @override
  String get doubaoPreUploadTranscodingFailed => '豆包上传前音频转码失败。';

  @override
  String get doubaoTempTranscodeNotInTempDir => '豆包临时转码文件未生成在临时目录。';

  @override
  String get doubaoEmptyStreamingResponse => '豆包返回了空流响应。';

  @override
  String get doubaoEmptyResponse => '豆包返回了空响应。';

  @override
  String get geminiEmptyStreamingResponse => 'Gemini 返回了空流响应。';

  @override
  String get geminiEmptyResponse => 'Gemini 返回了空响应。';

  @override
  String get openRouterEmptyStreamingResponse => 'OpenRouter 返回了空流响应。';

  @override
  String get openRouterEmptyResponse => 'OpenRouter 返回了空响应。';

  @override
  String get deepseekEmptyStreamingResponse => 'DeepSeek 返回了空流响应。';

  @override
  String get deepseekEmptyResponse => 'DeepSeek 返回了空响应。';

  @override
  String get customProviderEmptyStreamingResponse => '自定义供应商返回了空流响应。';

  @override
  String get customProviderEmptyResponse => '自定义供应商返回了空响应。';

  @override
  String get fileUploadFailed => '文件上传失败，请重试。';

  @override
  String get uploadedFileNotReady => '上传后的文件未能就绪，请稍后重试。';

  @override
  String get audioTranscodingFailed => '音频转码失败。';

  @override
  String get tempTranscodeNotInTempDir => '临时转码文件未生成在临时目录。';

  @override
  String get networkRequestFailedCheckProxy => '网络请求失败，请检查网络以及代理状态。';

  @override
  String get quotaExhaustedToday => '今天额度已用完，请等待明天额度恢复再试';

  @override
  String get googleAiHeavyLoad => '谷歌AI服务遭遇大量请求，暂时不可用';

  @override
  String lyricsGenerationFailedWithError(Object error) {
    return '生成歌词失败：$error';
  }

  @override
  String missingApiKeyForAction(Object action, Object providerName) {
    return '未找到 $providerName API Key，无法$action。';
  }

  @override
  String locationNotSupportedForModel(String modelName) {
    return '所在位置不支持 $modelName';
  }

  @override
  String get apiKeyInvalidCheckKey => 'API Key 无效，请检查 Key 的有效性';

  @override
  String get aiBadRequestError => '请求参数有误或当前模型不支持此功能（400）';

  @override
  String get aiAccessForbiddenError => '无权访问该模型或当前地区暂不支持（403）';

  @override
  String get aiNotFoundError => '未找到对应的模型或接口地址，请检查模型名称与 Base URL（404）';

  @override
  String get aiRateLimitError => '请求过于频繁或额度已耗尽，请稍后重试或切换其他渠道（429）';

  @override
  String aiServerError(int statusCode) {
    return '服务端暂时繁忙或发生异常，请稍后重试或切换其他模型（$statusCode）';
  }

  @override
  String get googleServerFlaky => 'Google服务器开小差了，重试一下或许会成功哦';

  @override
  String get translateLyricsAction => '翻译歌词';

  @override
  String get generateLyricsAction => '生成歌词';

  @override
  String get generateTimelineAction => '生成时间轴';

  @override
  String get convertToKaraokeAction => '转换为逐字歌词';

  @override
  String get deepseekOnlyTranslation => 'DeepSeek 仅支持歌词翻译。';

  @override
  String get customProviderOnlyTranslation => '自定义供应商仅支持歌词翻译。';

  @override
  String get customProviderNoBaseUrl => '未配置自定义供应商的 Base URL。';

  @override
  String get pleaseEnterApiKey => '请输入 API key。';

  @override
  String get connectionSuccessVerificationPassed => '连接成功，已通过验证。';

  @override
  String connectionSuccessDetectedModels(Object count) {
    return '连接成功，检测到 $count 个模型。';
  }

  @override
  String testFailedWithStatus(Object message, Object statusCode) {
    return '测试失败（$statusCode）：$message';
  }

  @override
  String get testFailedCheckNetworkOrApiKey => '测试失败，请检查网络或 API key。';

  @override
  String testFailedStatusCheckApiKey(Object statusCode) {
    return '测试失败（$statusCode），请检查 API key 是否有效。';
  }

  @override
  String get enterGoogleAiStudioApiKeyFirst => '请先填写 Google AI Studio API Key。';

  @override
  String get enterDoubaoApiKeyFirst => '请先填写豆包 API Key。';

  @override
  String get enterDeepseekApiKeyFirst => '请先填写 DeepSeek API Key。';

  @override
  String get enterCustomApiKeyAndBaseUrl => '请先填写自定义 API Key 和 Base URL。';

  @override
  String fetchedCountModels(Object count) {
    return '已获取 $count 个模型。';
  }

  @override
  String requestFailedWithStatus(Object message, Object statusCode) {
    return '请求失败（$statusCode）：$message';
  }

  @override
  String get requestFailedCheckNetwork => '请求失败，请检查网络。';

  @override
  String requestFailedStatus(Object statusCode) {
    return '请求失败（$statusCode）。';
  }

  @override
  String get doubao => '豆包';

  @override
  String get noModelSelected => '未选择模型';

  @override
  String get acoustidRequestFailed => 'AcoustID 请求失败';

  @override
  String acoustidRequestReturnedStatus(Object statusCode) {
    return 'AcoustID 请求返回 $statusCode。请申请你自己的 AcoustID API key 并填入设置页。';
  }

  @override
  String get writeTagDatabaseFailed => '写入标签数据库失败';

  @override
  String get playPause => '播放 / 暂停';

  @override
  String get nextTrack => '下一首';

  @override
  String get previousTrack => '上一首';

  @override
  String get volumeUp => '音量增加';

  @override
  String get volumeDown => '音量减少';

  @override
  String get toggleMute => '静音切换';

  @override
  String get seekForward5s => '快进 5 秒';

  @override
  String get seekBackward5s => '后退 5 秒';

  @override
  String get toggleFullScreen => '切换全屏';

  @override
  String get playPauseDescription => '控制当前播放状态。';

  @override
  String get nextDescription => '切换到下一首歌曲。';

  @override
  String get previousDescription => '切换到上一首歌曲。';

  @override
  String get volumeUpDescription => '每次增加 5% 音量。';

  @override
  String get volumeDownDescription => '每次减少 5% 音量。';

  @override
  String get toggleMuteDescription => '切换静音。';

  @override
  String get seekForward5sDescription => '向前快进 5 秒。';

  @override
  String get seekBackward5sDescription => '向后快退 5 秒。';

  @override
  String get toggleFullScreenDescription => '在窗口模式和全屏模式之间切换。';

  @override
  String get unknownKey => '未知按键';

  @override
  String get removeFromQueue => '从队列中移除';

  @override
  String get removeFromPlaylist => '从歌单中移除';

  @override
  String get alreadyLatestVersion => '当前已经是最新版本。';

  @override
  String get updateAvailable => '发现新版本';

  @override
  String newVersionAvailable(Object version) {
    return '检测到新版本 v$version，前往 GitHub Release 页面下载更新。';
  }

  @override
  String get openRelease => '前往 Release';

  @override
  String get checkUpdateFailedNetwork => '检查更新失败，可能是网络问题或 GitHub 限流。';

  @override
  String get tags => '标签';

  @override
  String get about => '关于';

  @override
  String get rebuildIndex => '重建索引';

  @override
  String get rebuildIndexDescription => '清空除外部来源以外的所有歌曲记录并重新扫描所有根目录。';

  @override
  String get rebuildIndexConfirmation =>
      '确认清空除外部来源以外的所有歌曲记录并重新扫描所有根目录吗？此操作需要一些时间。';

  @override
  String get rebuildIndexStarted => '重建索引已启动';

  @override
  String get rebuild => '重建';

  @override
  String get advanced => '高级';

  @override
  String get advancedOptionsDescription => '更偏调试和行为控制的选项。';

  @override
  String get showDeveloperOptionsDescription => '显示更多偏调试用途的高级项。';

  @override
  String get onboardingReset => '已重置新手引导状态，下次启动时生效。';

  @override
  String get tagsSectionDescription => '关于音频文件元数据和自动补全的配置。';

  @override
  String get autoSaveToSourceFile => '自动写入源文件';

  @override
  String get autoSaveToSourceFileDescription => '补全或更新歌曲标签时，默认同步写入物理音频文件。';

  @override
  String get aboutSectionDescription => '版本信息、项目链接和相关资料。';

  @override
  String get checkForUpdates => '检查更新';

  @override
  String get storeUpdateNotice =>
      '当前应用由 Microsoft Store 托管更新。您可以前往 Microsoft Store 查看或获取最新版本。';

  @override
  String get openMicrosoftStore => '前往 Microsoft Store';

  @override
  String get appStoreUpdateNotice =>
      '当前应用由 App Store 托管更新。您可以前往 App Store 查看或获取最新版本。';

  @override
  String get openAppStore => '前往 App Store';

  @override
  String get lyricsGenerationModel => '歌词生成模型';

  @override
  String get lyricsGenerationModelDescription =>
      '用于 AI 听歌生成歌词，以及给现有歌词生成/修正时间轴。';

  @override
  String get lyricsKaraokeModel => '逐字歌词模型';

  @override
  String get lyricsKaraokeModelDescription => '用于将歌词转换为逐字卡拉 OK 时间轴的高精度音频对齐模型。';

  @override
  String get lyricsTranslationModel => '歌词翻译模型';

  @override
  String get lyricsTranslationModelDescription => '用于把歌词翻译到目标语言。';

  @override
  String get onlyForLyricTranslation => '仅用于歌词翻译';

  @override
  String get fillApiKeyFirstEnablesModels => '请先填写至少一个 API Key，模型选择才会启用。';

  @override
  String get customApiProvider => '自定义 API 供应商';

  @override
  String get customLyricsProcessingApi => '自定义歌词处理 API';

  @override
  String get clearedGoogleAiStudioApiKey => '已清空 Google AI Studio API Key';

  @override
  String get clearedOpenRouterApiKey => '已清空 OpenRouter API Key';

  @override
  String get clearedDoubaoApiKey => '已清空豆包 API Key';

  @override
  String get clearedDeepseekApiKey => '已清空 DeepSeek API Key';

  @override
  String get clearedCustomProviderConfig => '已清空自定义供应商配置';

  @override
  String get savedDoubaoApiKey => '已保存豆包 API Key';

  @override
  String get savedDeepseekApiKey => '已保存 DeepSeek API Key';

  @override
  String get savedCustomProviderConfig => '已保存自定义供应商配置';

  @override
  String get addCustomProvider => '添加渠道';

  @override
  String get deleteCustomProviderTitle => '删除自定义渠道';

  @override
  String deleteCustomProviderConfirm(String name) {
    return '确定要删除自定义渠道 \"$name\" 吗？';
  }

  @override
  String get deletedCustomProviderConfig => '已删除自定义渠道';

  @override
  String get customProviderNameOptionalHint => '选填，留空则使用域名';

  @override
  String get noCustomProvidersYet => '尚未添加自定义渠道，可点击右上角添加。';

  @override
  String get enterBaseUrlAndApiKey => '请填写 Base URL 和 API Key。';

  @override
  String get advancedSettings => '高级设置';

  @override
  String get apiProtocol => '接口协议';

  @override
  String get protocolAutoDetect => '自动检测';

  @override
  String get protocolOpenAiCompatible => 'OpenAI 兼容';

  @override
  String get protocolGeminiNative => 'Gemini 原生';

  @override
  String get openAiAudioFormat => 'OpenAI 音频上传格式';

  @override
  String get openAiAudioFormatFile => 'file 字段（推荐，兼容性更好）';

  @override
  String get openAiAudioFormatInputAudio => 'input_audio 字段（标准）';

  @override
  String get geminiAudioUploadMode => 'Gemini 音频上传方式';

  @override
  String get geminiAudioUploadInline => '内联 Base64（兼容中转站）';

  @override
  String get geminiAudioUploadFilesApi => 'Files API（官方推荐）';

  @override
  String get noMatchingFoldersOrSongs => '未找到匹配的文件夹或歌曲';

  @override
  String get searching => '正在搜索...';

  @override
  String get listView => '列表视图';

  @override
  String get gridView => '网格视图';

  @override
  String get zoomTierMinimal => '极简';

  @override
  String get zoomTierCompact => '紧凑';

  @override
  String get zoomTierStandard => '标准';

  @override
  String get zoomTierLargeList => '大图';

  @override
  String get zoomTierSmallGrid => '小';

  @override
  String get zoomTierMediumGrid => '中';

  @override
  String get zoomTierLargeGrid => '大';

  @override
  String zoomTierShortcutHint(String modifier) {
    return '$modifier + 滚轮，或双指捏合，可逐档调节';
  }

  @override
  String get hybridView => '混合视图';

  @override
  String get masterDetailView => '主从视图';

  @override
  String get hybridViewSettings => '混合视图设置';

  @override
  String get hybridViewFolderItemLabel => '目录条目视图';

  @override
  String get hybridViewSongItemLabel => '歌曲条目视图';

  @override
  String songsCountFormat(Object count) {
    return '$count 首歌曲';
  }

  @override
  String get searchInFolderAndSubfolders => '在当前目录及子目录下搜索...';

  @override
  String get shuffle => '随机播放';

  @override
  String get search => '搜索';

  @override
  String get selectFolders => '选择目录';

  @override
  String get removeDirectory => '移除目录';

  @override
  String removeRootDirectoryConfirmation(Object name) {
    return '确定要移除根目录 \"$name\" 吗？此操作不会删除磁盘上的物理文件。';
  }

  @override
  String get deselectAll => '取消全选';

  @override
  String get favorites => '收藏';

  @override
  String get aggregationPeak => '峰值';

  @override
  String get aggregationMean => '平均值';

  @override
  String get aggregationRms => '均方根';

  @override
  String get filesToTranscode => '待转码文件';

  @override
  String get chooseAndroidOutputDirectoryFirst => '请先选择一个 Android 输出目录。';

  @override
  String currentSongProgressPercent(Object percent) {
    return '当前歌曲 $percent%';
  }

  @override
  String overallProgressPercent(Object percent) {
    return '总体 $percent%';
  }

  @override
  String get pleaseChooseOutputDirectory => '请先选择一个输出目录。';

  @override
  String selectedArtistsCount(Object count) {
    return '已选择 $count 位艺术家';
  }

  @override
  String selectedAlbumsCount(Object count) {
    return '已选择 $count 张专辑';
  }

  @override
  String get simplifiedChinese => '简体中文';

  @override
  String get traditionalChinese => '繁体中文';

  @override
  String get chineseLanguage => '中文';

  @override
  String get englishLanguage => '英文';

  @override
  String get japaneseLanguage => '日文';

  @override
  String get koreanLanguage => '韩文';

  @override
  String get frenchLanguage => '法文';

  @override
  String get germanLanguage => '德文';

  @override
  String get spanishLanguage => '西班牙文';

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
  String get portugueseLanguage => '葡萄牙文';

  @override
  String get russianLanguage => '俄文';

  @override
  String get systemLanguage => '系统语言';

  @override
  String get targetLanguage => '目标语言';

  @override
  String get whatAreAiLyrics => '什么是 AI 歌词？';

  @override
  String get whatIsAiLyricTranslation => '什么是 AI 歌词翻译？';

  @override
  String get aiLyricsIntroGeneration => 'AI 可以根据歌曲内容生成歌词，并自动匹配时间轴。';

  @override
  String get aiLyricsIntroTranslation => 'AI 可以把歌词翻译成你熟悉的语言，方便理解歌曲内容。';

  @override
  String get whyNeedApiKey => '为什么需要 API Key？';

  @override
  String get apiKeyExplanation =>
      'API Key 相当于你在 AI 服务商那里的访问凭证。应用会用它直接向服务商发起请求，完成歌词生成、时间轴调整或翻译。';

  @override
  String get apiKeyLocalOnly => 'API Key 只保存在你的本地设备，不会上传到 Vynody 开发者服务器。';

  @override
  String get chooseAnAiProvider => '选择一个 AI 服务商：';

  @override
  String get googleProviderPros => 'Google 官方通道，Gemini 模型能力强，免费额度较多。';

  @override
  String get googleProviderCons =>
      '中国大陆直连受限，需要稳定的 VPN/代理。请求人数较多时可能报 429，遇到 429 请切换到其他渠道。';

  @override
  String get openRouterProviderPros => '海外大模型聚合平台，可使用多个模型，也有部分免费模型。';

  @override
  String get openRouterProviderCons => '充值需要支付手续费，网页只有英文。';

  @override
  String get doubaoProviderPros => '字节跳动出品，国内访问快，中文效果好。新用户每个模型有 50 万免费 token。';

  @override
  String get doubaoProviderCons => '注册步骤相对繁琐，需要实名认证。';

  @override
  String get deepseekProviderPros => '中文理解好，价格便宜，适合歌词翻译。';

  @override
  String get deepseekProviderCons => '仅支持文本输入。如需歌词生成、时间轴调整，需要填入其他渠道 API Key。';

  @override
  String get highlights => '【特点】';

  @override
  String get notes => '【注意事项】';

  @override
  String enterProviderApiKey(Object provider) {
    return '请输入 $provider 的 API Key：';
  }

  @override
  String get pasteYourApiKey => '在此粘贴你的 API Key';

  @override
  String get getApiKey => '获取 API Key';

  @override
  String get testConnectionButton => '测试连接';

  @override
  String get enableAiLyricGeneration => '启用 AI 歌词生成';

  @override
  String get enableAiLyricTranslation => '启用 AI 歌词翻译';

  @override
  String get notNow => '暂不启用';

  @override
  String get startSetup => '开始配置';

  @override
  String get chooseAiProvider => '选择 AI 服务商';

  @override
  String get backStep => '上一步';

  @override
  String get continueAction => '继续';

  @override
  String get nextStep => '下一步';

  @override
  String get configureApiKey => '配置 API Key';

  @override
  String get saveAndFinish => '保存并完成';

  @override
  String get testing => '正在测试...';

  @override
  String get noteTitle => '提示';

  @override
  String get deepseekTextInputOnlyNote =>
      'DeepSeek 仅支持文本输入。如需歌词生成、时间轴调整，需要填入其他渠道 API Key。';

  @override
  String retryAttemptOfMax(Object attempt, Object maxRetry) {
    return '重试第 $attempt 次 / 共 $maxRetry 次';
  }

  @override
  String generatingTaskKind(Object taskKind) {
    return '正在生成$taskKind';
  }

  @override
  String connectionTestException(Object error) {
    return '连接测试异常：$error';
  }

  @override
  String get testingConnectionProgress => '正在测试连接...';

  @override
  String get clear => '清空';

  @override
  String get enterDoubaoApiKey => '输入豆包 API Key';

  @override
  String get doubaoApiKeyDescription => '请输入火山方舟 / 豆包的 API Key，用于歌词生成和翻译。';

  @override
  String get enterDeepseekApiKey => '输入 DeepSeek API Key';

  @override
  String get deepseekApiKeyDescription => '请输入 DeepSeek 的 API Key，仅用于歌词翻译。';

  @override
  String get pleaseEnterApiKeyHint => '请输入 API Key';

  @override
  String get platform => '平台';

  @override
  String get showRecommendedOnly => '仅显示推荐模型';

  @override
  String get noAvailableChannels => '暂无可用渠道';

  @override
  String get noMatchingModels => '没有找到匹配的模型';

  @override
  String get leaveEmpty => '留空';

  @override
  String get leaveEmptyFallbackDescription => '不设置备用模型时可选择此项。';

  @override
  String get modelSearchHint => '输入模型名、ID';

  @override
  String sendFilesFailed(Object error) {
    return '发送文件失败: $error';
  }

  @override
  String get scanningFolderMusic => '正在扫描文件夹中的音乐文件...';

  @override
  String scanFolderFailed(Object error) {
    return '扫描文件夹失败: $error';
  }

  @override
  String get noMusicFilesFound => '未在此文件夹中找到支持的音乐文件';

  @override
  String sendFolderFailed(Object error) {
    return '发送文件夹失败: $error';
  }

  @override
  String get lanSharingStartFailed => '局域网互联启动失败，请检查本地网络权限是否已开启';

  @override
  String syncingLyricsToDevice(Object deviceName) {
    return '正在向 $deviceName 同步歌词...';
  }

  @override
  String syncLyricsSuccess(Object matched, Object overwritten, Object skipped) {
    return '同步成功: 匹配 $matched 首, 更新 $overwritten 首, 忽略 $skipped 首';
  }

  @override
  String syncLyricsFailed(Object error) {
    return '同步歌词失败: $error';
  }

  @override
  String syncingLyricsFromDevice(Object deviceName) {
    return '正在从 $deviceName 同步歌词...';
  }

  @override
  String get transferInProgressDoNotLeave => '正在传输文件，请勿离开共享页';

  @override
  String get lanSharingTitle => '局域网互联';

  @override
  String get lanSharingEnabledStatus => '局域网互联已开启';

  @override
  String get lanSharingDisabledStatus => '局域网互联已关闭';

  @override
  String lanSharingRunningStatus(Object ip, Object port) {
    return '本机 IP: $ip（端口: $port）';
  }

  @override
  String get lanSharingDefaultOffHint => '默认关闭，开启后会请求局域网权限';

  @override
  String get receiveDirectoryNotSetWarning => '安卓接收文件需要先选择接收目录，请点击设置。';

  @override
  String get receiveDirectoryNoWritePermission => '当前保存目录无写入权限，请重新设置';

  @override
  String get restoreDefaultDirectory => '恢复默认目录';

  @override
  String get chooseOtherDirectory => '选择其他目录';

  @override
  String get receiveDirectoryRestoredDefault => '已恢复为默认保存目录';

  @override
  String receiveDirectoryUpdated(Object path) {
    return '接收目录已更新为: $path';
  }

  @override
  String get receiveDirectoryTitle => '接收文件保存目录';

  @override
  String get linkCopiedToClipboard => '链接已复制到剪贴板';

  @override
  String get nearbyDevices => '附近的设备';

  @override
  String get searchingDevices => '正在寻找局域网内其他设备...';

  @override
  String get startSharingToFindDevices => '开启共享后开始寻找设备';

  @override
  String get deviceOnline => '在线';

  @override
  String get deviceOffline => '已断开';

  @override
  String get sendMusicFiles => '发送音乐文件';

  @override
  String get sendFolder => '发送文件夹';

  @override
  String get syncLyricsToDeviceAction => '同步歌词至该设备';

  @override
  String loadDevicesError(Object error) {
    return '加载设备出错: $error';
  }

  @override
  String incomingFilesFormat(Object name1, Object name2, Object count) {
    return '$name1、$name2 等共 $count 个文件';
  }

  @override
  String get incomingTransferRequestTitle => '收到文件共享请求';

  @override
  String incomingTransferFrom(Object senderName) {
    return '来自 \"$senderName\" 的发送请求：';
  }

  @override
  String fileSizeMb(Object sizeMb) {
    return '文件大小: $sizeMb MB';
  }

  @override
  String get receiveFileHint => '提示：接收后文件将自动保存至本地音乐文件夹并加入媒体库。';

  @override
  String get reject => '拒绝';

  @override
  String get accept => '接收';

  @override
  String get incomingLyricsImportTitle => '收到歌词导入更新请求';

  @override
  String incomingLyricsImportFrom(Object senderName, Object count) {
    return '设备 \"$senderName\" 申请向您设备导入共 $count 首歌曲的歌词。';
  }

  @override
  String get lyricsRequestRejected => '对方拒绝了歌词同步请求';

  @override
  String sendCompleted(Object fileName) {
    return '\"$fileName\" 发送完毕';
  }

  @override
  String receiveCompleted(int count) {
    return '成功接收了 $count 首歌曲';
  }

  @override
  String transferCancelledWithReason(Object direction, Object reason) {
    return '$direction已取消（$reason）';
  }

  @override
  String transferFailedFormat(Object direction, Object fileName) {
    return '$direction \"$fileName\" 失败';
  }

  @override
  String sendingToDevice(Object deviceName) {
    return '正在发送到 $deviceName';
  }

  @override
  String receivingFromDevice(Object deviceName) {
    return '正在从 $deviceName 接收';
  }

  @override
  String progressFormat(Object percent) {
    return '进度: $percent%';
  }

  @override
  String get currentlyTransferring => '当前正在传输';

  @override
  String get fileConflictTitle => '文件冲突';

  @override
  String get fileConflictMessage => '目标设备已存在同名文件：';

  @override
  String get fileConflictChooseAction => '请选择您要执行的操作：';

  @override
  String get skipAction => '跳过';

  @override
  String get overwriteAction => '覆盖';

  @override
  String get skipAllAction => '全部跳过';

  @override
  String get overwriteAllAction => '全部覆盖';

  @override
  String get sendDirection => '发送';

  @override
  String get receiveDirection => '接收';

  @override
  String get fileAssociationEnabled => '已开启关联';

  @override
  String get fileAssociationDisabled => '未开启关联';

  @override
  String get windowsAutoRepairShortcut => '自动修复开始菜单快捷方式';

  @override
  String get windowsAutoRepairShortcutDescription =>
      '每次启动时自动检查并创建开始菜单快捷方式以正确显示媒体控制项名称与图标';

  @override
  String get confirmDisableShortcutRepair => '确定关闭此功能吗？';

  @override
  String get confirmDisableShortcutRepairContent =>
      '如果缺少开始菜单快捷方式，Windows 媒体控制中心（音量调节弹窗）将会把应用显示为「未知应用」，并且无法展示应用图标。是否确定关闭此功能？';

  @override
  String get confirmDisable => '确定关闭';

  @override
  String get enableSystemTray => '启用系统托盘';

  @override
  String get enableSystemTrayDescription => '在系统任务栏托盘中显示图标，方便快速控制播放';

  @override
  String get closeToTray => '点击关闭按钮时最小化到后台';

  @override
  String get closeToTrayDescription => '关闭主界面时保持后台播放，不直接退出程序';

  @override
  String get closeWindowActionTitle => '点击关闭按钮时';

  @override
  String get closeWindowActionDescription => '选择点击主界面关闭按钮时的操作';

  @override
  String get closeWindowActionAsk => '每次询问';

  @override
  String get closeWindowActionMinimize => '最小化到系统托盘';

  @override
  String get closeWindowActionExit => '完全退出应用';

  @override
  String get closeWindowActionRemember => '记住我的选择，不再提示';

  @override
  String get closeWindowActionTrayDisabledTip => '（需先启用系统托盘）';

  @override
  String get closeWindowDialogTitle => '关闭应用确认';

  @override
  String get closeWindowDialogContent => '请选择点击关闭按钮时的操作：';

  @override
  String get googleAiStudioApiKey => 'Google AI Studio API Key';

  @override
  String get openRouterApiKey => 'OpenRouter API Key';

  @override
  String get doubaoApiKey => '豆包 API Key';

  @override
  String get deepseekApiKey => 'DeepSeek API Key';

  @override
  String get unexpectedResponseFormat => '意外的响应格式。';

  @override
  String get baseUrl => 'Base URL';

  @override
  String get openaiCompatibleEndpoint => '兼容 OpenAI 的 API 端点';

  @override
  String onboardingAddedDirectoriesCount(Object count) {
    return '已添加的目录（$count）：';
  }

  @override
  String get gnomeDisksOpenFailed => '无法自动打开磁盘管理器，请在应用菜单中手动搜索并打开「磁盘 (Disks)」';

  @override
  String get gnomeDisksNotInstalled => '系统未安装 gnome-disks，请手动打开系统磁盘管理工具进行配置。';

  @override
  String get linuxMountGuideTitle => '配置硬盘自动挂载';

  @override
  String get linuxMountGuideDescription =>
      'Linux默认设置下不会挂载外置分区，如果没有设置启动时挂载分区则每次重启时外置分区的路径可能发生变化，从而导致播放器访问不到音乐目录。为了避免这种情况，请将存放音乐的分区设置成启动时自动挂载。';

  @override
  String get linuxMountGuideWarning =>
      '注意：如果您的音乐位于需要挂载才能使用的外置/内部硬盘分区内，务必将该分区设置为「开机自动挂载」。否则，每次重启系统后可能会出现找不到音乐目录，或者需要输入密码授权才能访问的问题。';

  @override
  String get linuxMountGuideStep1 => '1. 打开系统的「磁盘 (Disks)」管理器';

  @override
  String get linuxMountGuideStep2 => '2. 选中包含音乐的分区，点击 ⚙️ 齿轮图标（附加分区选项）';

  @override
  String get linuxMountGuideStep3 =>
      '3. 选择\"编辑挂载选项\"，关闭\"用户会话默认值\"并勾选\"系统启动时挂载\"';

  @override
  String get linuxMountGuideOpenButton => '打开磁盘管理器 (Disks)';

  @override
  String get unmute => '取消静音';

  @override
  String get mute => '静音';

  @override
  String get disableSystemTray => '停用系统托盘';

  @override
  String get restoreWindow => '还原窗口';

  @override
  String get hideWindow => '隐藏窗口';

  @override
  String get onboardingAndroidBatteryTitle => '后台播放防误杀设置';

  @override
  String get onboardingAndroidBatteryDescription =>
      '由于安卓系统的电池管理策略非常严格，为了防止音乐在后台播放时被系统强制关闭，建议将 Vynody 的电池使用限制设置为「无限制」（Unrestricted）。';

  @override
  String get onboardingAndroidBatteryStep1 => '1. 点击下方的「去设置」按钮。';

  @override
  String get onboardingAndroidBatteryStep2 => '2. 在系统弹窗中允许忽略电池优化，或者跳转到电池设置页面。';

  @override
  String get onboardingAndroidBatteryStep3 =>
      '3. 如果跳转至设置列表，选择「无限制」或「允许后台活动 / 不限制电池使用」。';

  @override
  String get onboardingAndroidBatteryButton => '去设置';

  @override
  String get onboardingAndroidBatteryStatusOptimized => '当前状态：已限制（可能导致后台播放中断）';

  @override
  String get onboardingAndroidBatteryStatusUnrestricted =>
      '当前状态：无限制（推荐，后台播放已保护）';

  @override
  String get onboardingAndroidMediaTitle => '访问手机音乐库';

  @override
  String get onboardingAndroidMediaDescription =>
      '授权后，Vynody 可直接读取系统媒体库中的所有音乐，无需手动选择文件夹。不授权也可以手动导入指定文件夹中的音乐。';

  @override
  String get onboardingAndroidMediaStep1 => '1. 即开即用：直接显示手机里已有的全部音乐';

  @override
  String get onboardingAndroidMediaStep2 => '2. 自动发现：新下载或传入的音乐自动出现在乐库中';

  @override
  String get onboardingAndroidMediaStep3 =>
      '3. 隐私安全：仅在本地读取音频文件，不会自动上传你的音乐库（使用 AI 歌词等云端服务除外）';

  @override
  String get onboardingAndroidMediaButton => '授权访问音乐库';

  @override
  String get onboardingAndroidMediaStatusGranted => '当前状态：已授权（推荐）';

  @override
  String get onboardingAndroidMediaStatusNotGranted => '当前状态：未授权（可稍后手动导入文件夹）';

  @override
  String get exitApp => '退出';

  @override
  String get openPlaybackOnDirectorySongTap => '点击歌曲后跳转到播放页';

  @override
  String get openPlaybackOnDirectorySongTapDescription =>
      '在目录页点击歌曲播放时，自动跳转至全屏播放界面';

  @override
  String get defaultToLyricsModeOnPlaybackOpen => '进入播放页默认显示歌词';

  @override
  String get defaultToLyricsModeOnPlaybackOpenDescription =>
      '打开全屏播放界面时，默认自动切至歌词显示模式';

  @override
  String get rewindToStartOnPrevious => '点击上一首回到歌曲开头';

  @override
  String get rewindToStartOnPreviousDescription =>
      '当前播放时长超过 3 秒时，点击上一首将回到歌曲开头，而不是直接跳转上一首';

  @override
  String get tapCoverToEnterLyricsMode => '点击封面可以进入歌词模式';

  @override
  String get longPressLyricsPanelToOpenMenu => '长按歌词面板可以调出菜单';

  @override
  String get gotIt => '我知道了';

  @override
  String get doubleSpeedPlayingSwipeUpToLock => '快进播放中... 往上滑动锁定';

  @override
  String get doubleSpeedLockedSwipeDownToUnlock => '已锁定快进播放。长按并向下滑动解锁';

  @override
  String get doubleSpeedUnlocked => '已解除快进锁定';

  @override
  String get lyricsImportExportHeader => '导入与导出';

  @override
  String get exportAction => '导出';

  @override
  String get importAction => '导入';

  @override
  String get exportLyricsLabel => '导出歌词备份';

  @override
  String get exportLyricsDescription => '将所有缓存与调整过的歌词导出为 JSON 文件';

  @override
  String get importLyricsLabel => '导入歌词备份';

  @override
  String get importLyricsDescription => '从导出的 JSON 文件导入歌词缓存';

  @override
  String get importLyrics => '导入歌词';

  @override
  String get importLyricsSuccess => '歌词导入成功';

  @override
  String get importLyricsFailed => '歌词导入失败';

  @override
  String get emptyLyricsFile => '歌词文件内容为空';

  @override
  String exportSuccess(int count) {
    return '成功导出 $count 条歌词';
  }

  @override
  String exportFailed(String error) {
    return '导出失败: $error';
  }

  @override
  String importSuccess(int count) {
    return '导入完成！成功导入 $count 条歌词。';
  }

  @override
  String importFailed(String error) {
    return '导入失败: $error';
  }

  @override
  String get importConflictsTitle => '导入冲突';

  @override
  String importConflictsMessage(int conflictCount) {
    return '在备份中发现了 $conflictCount 条冲突的歌词（已有内容但与导入的不一致），请选择处理方式：';
  }

  @override
  String get overwriteAll => '全部覆盖';

  @override
  String get skipAllConflicts => '跳过冲突';

  @override
  String get decideOneByOne => '逐条确认';

  @override
  String conflictResolutionTitle(int current, int total) {
    return '解决冲突 ($current/$total)';
  }

  @override
  String get conflictExistingLabel => '现有歌词';

  @override
  String get conflictImportedLabel => '导入歌词';

  @override
  String conflictSourceLabel(String source) {
    return '来源: $source';
  }

  @override
  String conflictTimeLabel(String time) {
    return '时间: $time';
  }

  @override
  String get overwriteThis => '覆盖';

  @override
  String get skipThis => '跳过';

  @override
  String get overwriteRemaining => '覆盖后续所有';

  @override
  String get skipRemaining => '跳过后续所有';

  @override
  String get invalidBackupFile => '无效的备份文件';

  @override
  String get exportLogs => '导出日志';

  @override
  String get supportOnAfdian => '在爱发电支持我们';

  @override
  String get exportLogsSuccess => '日志已成功导出';

  @override
  String get exportLogsFailed => '导出日志失败';

  @override
  String get noLogFileFound => '未找到日志文件';

  @override
  String get uiDisplayScale => '界面显示缩放';

  @override
  String get uiDisplayScaleDescription => '全局调整所有界面组件与文字大小，适配车机大屏';

  @override
  String get uiDisplayScaleDialogTitle => '界面显示缩放 / 车机模式';

  @override
  String uiDisplayScaleCurrent(int percent) {
    return '当前缩放: $percent%';
  }

  @override
  String get audioSettings => '音频';

  @override
  String get audioSettingsDescription => '管理音频输出、均衡器、淡入淡出与响度均衡配置。';

  @override
  String get equalizerBandCount => '均衡器频段数量';

  @override
  String get equalizerBandCountDescription => '设置均衡器面板显示的频段数量，高频段模式将自动开启平滑横向滚动';

  @override
  String bandsCountOption(int count) {
    return '$count 段';
  }

  @override
  String get enableFadeEffect => '音频淡入淡出';

  @override
  String get enableFadeEffectDescription => '在切歌、播放/暂停时启用平滑淡入淡出和交叉叠化过渡';

  @override
  String get buttonLayoutSettings => '按钮排序';

  @override
  String get playbackButtonLayoutTitle => '播放页按钮布局';

  @override
  String get playbackButtonLayoutDescription => '自定义播放页主控制栏与扩展操作栏的按键显示及排列顺序';

  @override
  String get topButtonsRowTitle => '7按钮行排序';

  @override
  String get mainButtonsRowTitle => '5按钮行左右侧按钮';

  @override
  String get mainControlsLeftButton => '左侧按钮';

  @override
  String get mainControlsRightButton => '右侧按钮';

  @override
  String get lyricsHeaderRightButtonTitle => '歌词标题栏收起时右侧按钮';

  @override
  String get resetButtonOrder => '恢复默认布局';

  @override
  String get btnMore => '更多菜单';

  @override
  String get btnFavorite => '收藏';

  @override
  String get btnPlaylistMode => '播放模式';

  @override
  String get btnShuffle => '随机播放';

  @override
  String get btnTagCompletion => '标签自动补全';

  @override
  String get btnSleepTimer => '定时关闭';

  @override
  String get btnEqualizer => '音效';

  @override
  String get btnVisualizer => '律动/频谱';

  @override
  String get btnVolume => '音量';

  @override
  String get remoteControlAction => '远程控制';

  @override
  String get remoteControlRequestTitle => '远程控制请求';

  @override
  String remoteControlRequestFrom(String name) {
    return '设备「$name」请求控制本机播放';
  }

  @override
  String get remotePinPairHint => '请在控制端输入以下配对验证码：';

  @override
  String get remotePinExpiresIn => '验证码有效期：';

  @override
  String get allowDirectly => '直接允许';

  @override
  String get enterRemotePinTitle => '设备配对';

  @override
  String enterRemotePinPrompt(String name) {
    return '请输入设备「$name」屏幕上显示的 4 位配对验证码：';
  }

  @override
  String get remotePinInvalid => '验证码错误或已失效，请重试';

  @override
  String remotePinCooldown(int seconds) {
    return '验证码错误，请在 $seconds 秒后重试';
  }

  @override
  String remotePinAttemptsRemaining(int count) {
    return '（剩余 $count 次机会）';
  }

  @override
  String get remotePinTooManyAttempts => '错误次数过多，配对已失效，请重新连接';

  @override
  String get remoteConnected => '已连接';

  @override
  String get remoteConnecting => '正在连接...';

  @override
  String get remoteDisconnect => '断开连接';

  @override
  String get remoteConnectFailed => '远程连接失败';

  @override
  String controlledByRemoteDevices(String devices) {
    return '正在接受以下设备的远程控制: $devices';
  }

  @override
  String get trustedDevicesTitle => '已信任遥控设备';

  @override
  String get manageTrustedDevicesTitle => '管理已信任遥控设备';

  @override
  String get removeTrustedDevice => '移除信任';

  @override
  String get noMusicPlaying => '当前未在播放';

  @override
  String get previousSong => '上一首';

  @override
  String get nextSong => '下一首';

  @override
  String get shufflePlayback => '随机播放';

  @override
  String get allowRemoteControlTitle => '允许被远程控制';

  @override
  String get allowRemoteControlSubtitle => '允许局域网内的其他设备在配对后控制本机音乐播放';

  @override
  String get onlyAllowTrustedRemoteControlTitle => '仅允许受信任的设备控制';

  @override
  String get onlyAllowTrustedRemoteControlSubtitle =>
      '仅允许已信任设备直接连接，静默拒绝所有新设备配对请求';

  @override
  String get onlyTrustedDevicesNoDevicesHint => '当前暂无受信任设备，请先配对设备';

  @override
  String get onlyTrustedRemoteDevicesAllowed => '该主机仅允许受信任的设备控制';

  @override
  String get remoteControlDisabledOnHost => '对方设备未开启允许远程控制';

  @override
  String get trustThisDevice => '信任该设备，以后默认允许连接';

  @override
  String get remoteRequestRejected => '对方已拒绝连接请求';

  @override
  String get turkishLanguage => '土耳其文';

  @override
  String get nativeLanguageTr => 'Türkçe';

  @override
  String trustedDevicesCount(int count) {
    return '已信任 $count 台设备';
  }

  @override
  String get noTrustedDevices => '暂无已信任的设备';

  @override
  String get noTrustedDevicesHint => '在接受配对时勾选“信任该设备”后将在此显示';

  @override
  String pairedAtFormat(String time) {
    return '配对时间: $time';
  }

  @override
  String transferCancelled(String direction) {
    return '$direction已取消';
  }

  @override
  String get audioFiles => '音频文件';

  @override
  String get remotePairCancelledByClient => '对方已取消配对请求';

  @override
  String get proFeatureAiLyricsTitle => 'AI 逐字歌词与翻译';

  @override
  String get proFeatureAiLyricsDesc => '大模型智能生成逐字/卡拉OK歌词、时间轴打轴与多语言翻译';

  @override
  String get proFeatureTagCompletionTitle => '歌曲元数据自动补全';

  @override
  String get proFeatureTagCompletionDesc => '基于 MusicBrainz 自动补全歌曲标签与专辑元数据信息';

  @override
  String get proFeatureEqualizerTitle => '多段音频均衡器与播放速度 (EQ)';

  @override
  String get proFeatureEqualizerDesc => '专业级多频段音频调节、0.5x~5.0x 变速播放、前级放大与声音风格定制';

  @override
  String get proFeatureCustomThemeColorTitle => '全色域主题与高级配色';

  @override
  String get proFeatureCustomThemeColorDesc => '解锁调色盘自由拾色与全套专属高级预设主题色';

  @override
  String get proFeatureFftVisualizerTitle => '实时音频 FFT 频谱';

  @override
  String get proFeatureFftVisualizerDesc =>
      '沉浸式音频可视化动效与多样式频谱，支持平滑波浪、浮动顶帽、环形光晕、点阵矩阵、对称镜像波等 6 种频谱样式';

  @override
  String get proFeatureWaveformBarTitle => '动态音频波形进度条';

  @override
  String get proFeatureWaveformBarDesc => '实时提取音频振幅波形，高帧率动态交互进度条';

  @override
  String get proFeatureLanSharingTitle => '跨设备歌单歌词同步与局域网互传';

  @override
  String get proFeatureLanSharingDesc => '多端极速同步歌单、歌词与曲库文件，局域网点对点免流量传输';

  @override
  String get proFeatureRemoteControlTitle => '多端远程控制';

  @override
  String get proFeatureRemoteControlDesc => '手机、平板与电脑端无缝联动与切歌遥控';

  @override
  String get proFeatureTranscoderTitle => '音频批量转码工具';

  @override
  String get proFeatureTranscoderDesc => '无损格式快速压缩转换与随身设备批量导出';

  @override
  String get proFeatureCloudLibraryTitle => '云端媒体库';

  @override
  String get proFeatureCloudLibraryDesc =>
      '支持挂载与串流 WebDAV、Navidrome、Jellyfin 及 SMB 媒体服务器';

  @override
  String get proFeatureDynamicMeshBackgroundTitle => '流体 Mesh 动态背景';

  @override
  String get proFeatureDynamicMeshBackgroundDesc => '基于封面色彩的高清流体渐变动效与流动速度自定义';

  @override
  String get proFeatureCustomImageBackgroundTitle => '自定义播放背景壁纸';

  @override
  String get proFeatureCustomImageBackgroundDesc => '自由导入本地高清壁纸与照片作为播放页沉浸背景';

  @override
  String get proFeatureBlendedArtworkBackgroundTitle => '大屏融合封面背景';

  @override
  String get proFeatureBlendedArtworkBackgroundDesc =>
      '无界贴边封面配合边缘柔焦与双色氛围渐变，呈现影院级大屏视觉体验';

  @override
  String get proFeatureWasapiExclusiveTitle => 'WASAPI 独占输出与 Bit-Perfect';

  @override
  String get proFeatureWasapiExclusiveDesc =>
      '绕过 Windows 系统混音器直接独占音频硬件，实现原生采样率直出与发烧级点对点输出';

  @override
  String get proCommunityUnlocked => '社区完全版已永久解锁全部高级特性';

  @override
  String proTrialActive(int days) {
    return '免费试用期生效中 (剩余 $days 天)';
  }

  @override
  String get proTrialExpired => '免费试用期已结束，升级解锁高级体验';

  @override
  String get proPermanentlyActivated => '已永久激活全部 Pro 功能';

  @override
  String proStatusTrialTitle(int days) {
    return '授权状态：$days 天免费试用期中';
  }

  @override
  String get proStatusTrialExpiredTitle => '授权状态：试用已结束 (部分功能受限)';

  @override
  String get proStatusActivatedTitle => '授权状态：已激活 Vynody Pro';

  @override
  String proSettingsTrialRemaining(int days) {
    return '剩余 $days 天试用期';
  }

  @override
  String get proSettingsUpgradePrompt => '升级解锁 AI 逐字歌词、跨设备同步、FFT 频谱与高级特性';

  @override
  String get proSettingsLifetimeNotice => '享有全部高级特性与更新支持';

  @override
  String proSettingsCardTrialSubtitle(int days) {
    return '剩余 $days 天 · 畅享 AI 逐字歌词、跨设备同步等全功能';
  }

  @override
  String get proSettingsCardExpiredSubtitle => '升级解锁 AI 逐字歌词、跨设备同步、FFT 频谱与高级特性';

  @override
  String get proSettingsCardActivatedSubtitle => '已解锁 AI 逐字歌词、跨设备同步等全部特权';

  @override
  String get proSettingsUpgrade => '升级';

  @override
  String get proSettingsView => '查看';

  @override
  String get connectingToStore => '正在连接商店...';

  @override
  String get buyFullVersionWindowsTrial => '前往微软商店提前购买完整版';

  @override
  String get buyFullVersionWindows => '前往微软商店购买完整版';

  @override
  String unlockProLifetimeWithPrice(String price) {
    return '$price 永久解锁 Pro 全功能';
  }

  @override
  String get buyProTrialEarly => '提前购买永久解锁 Pro';

  @override
  String get upgradeToProNow => '立即升级解锁 Pro 全功能';

  @override
  String get iUnderstand => '我知道了';

  @override
  String get restorePurchases => '恢复已购记录';

  @override
  String get redeemCode => '兑换优惠码';

  @override
  String get restoringPurchases => '正在恢复已购记录...';

  @override
  String get sharingProDescription =>
      '局域网互联为 Vynody Pro 专属高级功能。解锁后可在同一局域网下实现极速歌曲互传、曲库同步与跨设备无线遥控。';

  @override
  String get sharingHighlightSpeedTitle => '极速局域网互传';

  @override
  String get sharingHighlightSpeedDesc =>
      '同 Wi-Fi 局域网内点对点极速传输无损音频与完整歌单，免流量、免压缩。';

  @override
  String get sharingHighlightSyncTitle => '曲库与歌词同步';

  @override
  String get sharingHighlightSyncDesc => '跨设备一键推送已下载的歌词文件与歌曲，快速保持多终端音乐库一致。';

  @override
  String get sharingHighlightRemoteTitle => '跨端无线遥控';

  @override
  String get sharingHighlightRemoteDesc => '手机、平板与电脑无缝互联，随时随地无线遥控播放、切歌与音量调节。';

  @override
  String get sharingHighlightSecurityTitle => '端到端 TLS 安全加密';

  @override
  String get sharingHighlightSecurityDesc =>
      '局域网通信全链路 TLS 证书加密与设备信任配对，确保个人传输私密与安全。';

  @override
  String get upgradeToProToUnlock => '升级至 Vynody Pro 解锁';

  @override
  String get proOneTimePurchaseNotice => '一次性购买，永久解锁当前平台所有 Pro 高级特权';

  @override
  String get proOneTimePurchaseNoticeApple =>
      '一次性购买，永久解锁 Apple 平台全部高级功能（iPhone / iPad / Mac）';

  @override
  String get proUniversalPurchaseNoticeApple => '一次购买，iPhone、iPad 和 Mac 均可使用';

  @override
  String get iapPurchaseSuccess => 'Vynody Pro 购买成功！感谢您的支持！';

  @override
  String get iapRestoreSuccess => '已成功恢复 Vynody Pro 购买权益！';

  @override
  String iapPurchaseCancelledOrFailed(String message) {
    return '购买未完成或已取消: $message';
  }

  @override
  String get tabLanSharing => '局域网互传 & 遥控';

  @override
  String get tabCloudServers => '云端媒体库';

  @override
  String get addRemoteServer => '添加媒体服务器';

  @override
  String get editRemoteServer => '编辑媒体服务器';

  @override
  String get serverName => '服务器名称';

  @override
  String get serverNameAlreadyExists => '服务器名称已存在，请使用其他名称';

  @override
  String get serverType => '服务类型';

  @override
  String get serverUrl => '服务器地址 (URL)';

  @override
  String get serverUsername => '用户名';

  @override
  String get serverPassword => '密码 / Token';

  @override
  String get customPath => '指定路径 (可选)';

  @override
  String get maxBitRate => '转码码率限制 (kbps)';

  @override
  String get ignoreSsl => '忽略 SSL 证书校验';

  @override
  String get connectionSuccess => '连接成功';

  @override
  String get connectionFailed => '连接失败';

  @override
  String get noRemoteServers => '暂无连接的媒体服务器';

  @override
  String get noRemoteServersDesc =>
      '添加 Navidrome (Subsonic)、WebDAV 或 SMB 共享，畅享自建私有云音乐';

  @override
  String get browseServer => '浏览';

  @override
  String get manageServer => '管理';

  @override
  String get deleteServerConfirm => '确定要删除此媒体服务器连接吗？';

  @override
  String get remoteSongCannotEditTags => '远程歌曲不可修改标签';

  @override
  String get addToServerPlaylist => '添加到服务端歌单';

  @override
  String get addToLocalPlaylist => '添加到本地歌单';

  @override
  String get serverPlaylists => '服务端歌单';

  @override
  String get localPlaylists => '本地歌单';

  @override
  String get createNewServerPlaylist => '新建服务端歌单';

  @override
  String get downloadSong => '下载歌曲';

  @override
  String get downloadAlbum => '下载整张专辑';

  @override
  String get downloadArtist => '下载艺术家全部歌曲';

  @override
  String downloadStarted(Object title) {
    return '正在下载: $title';
  }

  @override
  String downloadCompleted(Object title) {
    return '已保存至本地音乐库: $title';
  }

  @override
  String downloadFailed(Object error) {
    return '下载失败: $error';
  }

  @override
  String get alreadyDownloaded => '该歌曲已在本地音乐库中存在';

  @override
  String get starItem => '加入服务端收藏';

  @override
  String get unstarItem => '取消服务端收藏';

  @override
  String get starredSuccess => '已加入服务端收藏';

  @override
  String get unstarredSuccess => '已取消服务端收藏';

  @override
  String batchDownloadStarted(Object count) {
    return '正在后台下载 $count 首歌曲...';
  }

  @override
  String batchDownloadCompleted(Object count) {
    return '已下载 $count 首歌曲到本地音乐库';
  }

  @override
  String get viewAlbum => '查看专辑';

  @override
  String get viewArtist => '查看艺术家';

  @override
  String get downloadManager => '下载管理';

  @override
  String get downloadingTab => '正在下载';

  @override
  String get completedTab => '已完成';

  @override
  String get pauseAll => '全部暂停';

  @override
  String get resumeAll => '全部继续';

  @override
  String get cancelAll => '全部取消';

  @override
  String get clearCompleted => '清空记录';

  @override
  String get noActiveDownloads => '没有正在进行的下载任务';

  @override
  String get noCompletedDownloads => '暂无已完成的下载记录';

  @override
  String get viewDownloadProgress => '查看进度';

  @override
  String get addedToDownloadQueue => '已加入下载队列';

  @override
  String batchAddedToDownloadQueue(Object count) {
    return '已将 $count 首歌曲加入下载队列';
  }

  @override
  String get downloadFolder => '下载保存位置';

  @override
  String get downloadAllAudio => '下载文件夹内所有音频';

  @override
  String get starredSongs => '我喜欢的音乐';

  @override
  String get starredSongsDesc => 'Navidrome 服务端已收藏歌曲';

  @override
  String get starredArtists => '已收藏歌手';

  @override
  String get starredAlbums => '已收藏专辑';

  @override
  String get shuffleAlbumOrder => '随机打乱专辑顺序';

  @override
  String get threeDView => '3D 视图';

  @override
  String receiveFailed(Object fileName) {
    return '接收 \"$fileName\" 失败';
  }

  @override
  String get quickPresets => '快捷预设';

  @override
  String get presetStandard => '100% 标准';

  @override
  String get presetModerate => '125% 适中';

  @override
  String get presetCarRecommended => '135% 车机推荐';

  @override
  String get presetLarge => '150% 大号';

  @override
  String get safFallbackScanningNotice => '（未授予媒体库权限，已启用存储访问框架进行兼容扫描，速度可能较慢）';

  @override
  String get justNow => '刚刚';

  @override
  String minutesAgo(Object minutes) {
    return '$minutes分钟前';
  }

  @override
  String todayTime(Object time) {
    return '今天 $time';
  }

  @override
  String yesterdayTime(Object time) {
    return '昨天 $time';
  }

  @override
  String get playlists => '歌单';

  @override
  String get songs => '歌曲';

  @override
  String createdPlaylistSuccess(String name) {
    return '已创建歌单: $name';
  }

  @override
  String get loadingAlbumTracks => '正在加载专辑曲目...';

  @override
  String get loadingArtistTracks => '正在加载艺术家歌曲...';

  @override
  String get downloadPrepLoadingTracks => '正在加载曲目';

  @override
  String get downloadPrepQueueingTracks => '正在加入下载队列';

  @override
  String trackLoadLoadedKnown(int loaded, int total) {
    return '已加载 $loaded / 共 $total 首';
  }

  @override
  String trackLoadLoadedUnknown(int loaded) {
    return '已加载 $loaded 首';
  }

  @override
  String trackLoadQueuedKnown(int loaded, int total) {
    return '已加入 $loaded / 共 $total 首';
  }

  @override
  String trackLoadQueuedUnknown(int loaded) {
    return '已加入 $loaded 首';
  }

  @override
  String get loadingFolderAudio => '正在加载文件夹音频...';

  @override
  String get noAudioFilesInFolder => '该文件夹内没有音频文件';

  @override
  String failedToLoadFolder(String error) {
    return '加载文件夹失败: $error';
  }

  @override
  String get starFailed => '收藏失败';

  @override
  String playAlbumFailed(String error) {
    return '播放专辑失败: $error';
  }

  @override
  String get sortAllAZ => '全部 (A-Z)';

  @override
  String get sortRecentlyPlayed => '最近播放';

  @override
  String get sortMostPlayed => '最多播放';

  @override
  String get sortStarred => '已收藏';

  @override
  String get sortRandom => '随机';

  @override
  String get filterAlbums => '筛选专辑...';

  @override
  String get filterSongs => '筛选歌曲...';

  @override
  String get noSongsOnServer => '服务端未找到歌曲';

  @override
  String get noMatchingSongs => '没有匹配的歌曲';

  @override
  String get searchInGenre => '在这个流派内搜索专辑或歌曲';

  @override
  String get noMatchingInGenre => '没有匹配的专辑或歌曲';

  @override
  String get searchInArtist => '在这位艺术家内搜索专辑或歌曲';

  @override
  String get noMatchingInArtist => '没有匹配的专辑或歌曲';

  @override
  String get searchInYear => '在这一年里搜索专辑或歌曲';

  @override
  String get noMatchingInYear => '没有匹配的专辑或歌曲';

  @override
  String errorLoadingSongs(String error) {
    return '加载歌曲失败: $error';
  }

  @override
  String get starredSongsOnly => '已收藏';

  @override
  String get loadMore => '加载更多';

  @override
  String get filterArtists => '筛选艺术家...';

  @override
  String get searchPlaylists => '搜索歌单...';

  @override
  String get searchRemoteHint => '搜索歌曲、专辑、艺术家...';

  @override
  String get searchLibraryHint => '搜索歌曲、专辑、艺术家、歌单...';

  @override
  String errorLoadingAlbums(String error) {
    return '加载专辑失败: $error';
  }

  @override
  String get noAlbumsOnServer => '服务端未找到专辑';

  @override
  String get noMatchingAlbums => '没有匹配的专辑';

  @override
  String get playAlbum => '播放专辑';

  @override
  String get shuffleAlbum => '随机播放专辑';

  @override
  String errorLoadingArtists(String error) {
    return '加载艺术家失败: $error';
  }

  @override
  String get noArtistsFound => '未找到艺术家';

  @override
  String get noMatchingArtists => '没有匹配的艺术家';

  @override
  String get noArtistSelected => '未选择艺术家';

  @override
  String errorLoadingPlaylists(String error) {
    return '加载歌单失败: $error';
  }

  @override
  String get noPlaylistsFound => '未找到歌单';

  @override
  String get noMatchingPlaylists => '没有匹配的歌单';

  @override
  String get noPlaylistSelected => '未选择歌单';

  @override
  String get typeToSearch => '输入内容以开始搜索';

  @override
  String get albumNotFound => '未找到专辑详情';

  @override
  String playingTracksCount(int count) {
    return '正在播放 $count 首歌曲';
  }

  @override
  String get artistNotFound => '服务端未找到该艺术家详情';

  @override
  String get noTracksForArtist => '未找到该艺术家的歌曲';

  @override
  String get noAlbumsForArtist => '未找到该艺术家的专辑';

  @override
  String get playlistNotFound => '服务端未找到该歌单详情';

  @override
  String removedFromPlaylistSuccess(String title) {
    return '已从歌单移除 \"$title\"';
  }

  @override
  String get removeTrackFailed => '移除歌曲失败';

  @override
  String get playlistDeleted => '歌单已删除';

  @override
  String get deletePlaylistFailed => '删除歌单失败';

  @override
  String byAuthor(String author) {
    return '创建者: $author';
  }

  @override
  String get downloadAllTracks => '全部下载';

  @override
  String get downloadFailedGeneric => '下载失败';

  @override
  String downloadPaused(String progress) {
    return '已暂停 ($progress%)';
  }

  @override
  String get waitingInQueue => '排队等待中...';

  @override
  String get downloadCancelled => '已取消';

  @override
  String get remoteServerDownloadsDisabled => '服务端已关闭下载';

  @override
  String get remoteDownloadNotAudioResponse => '服务器返回错误页而非音频，请检查反向代理设置';

  @override
  String get remoteDownloadUnauthorized => '服务端拒绝下载：认证失败或没有下载权限';

  @override
  String get remoteDownloadTrackMissing => '服务端上找不到该曲目，可能已删除或无权访问';

  @override
  String fileNotFoundAtPath(String path) {
    return '未找到文件: $path';
  }

  @override
  String addedTracksToPlaylistSuccess(int count, String name) {
    return '已将 $count 首歌曲添加到 \"$name\"';
  }

  @override
  String get addToPlaylistFailed => '添加到歌单失败';

  @override
  String errorAddingToPlaylist(String error) {
    return '添加到歌单出错: $error';
  }

  @override
  String createdPlaylistWithTracksSuccess(String name, int count) {
    return '已创建歌单 \"$name\" 并添加 $count 首歌曲';
  }

  @override
  String get createServerPlaylistFailed => '创建服务端歌单失败';

  @override
  String errorCreatingPlaylist(String error) {
    return '创建歌单出错: $error';
  }

  @override
  String get noServerPlaylistsFound => '暂无服务端歌单';

  @override
  String get download => '下载';

  @override
  String get resume => '继续';

  @override
  String get remove => '移除';

  @override
  String get refresh => '刷新';

  @override
  String get copyFilePath => '复制文件路径';

  @override
  String get openFolder => '打开文件夹';

  @override
  String get copyFolderName => '复制文件夹名称';

  @override
  String get copyFolderPath => '复制文件夹路径';

  @override
  String errorWithMessage(String error) {
    return '错误: $error';
  }

  @override
  String get importPlaylist => '导入播放列表';

  @override
  String get exportPlaylist => '导出播放列表';

  @override
  String get exportPlaylistAsM3u => '导出为 M3U';

  @override
  String importPlaylistSuccess(String name, int count) {
    return '成功导入播放列表“$name”（共 $count 首歌曲）';
  }

  @override
  String get exportPlaylistSuccess => '播放列表已导出';

  @override
  String importPlaylistFailed(String error) {
    return '导入播放列表失败: $error';
  }

  @override
  String exportPlaylistFailed(String error) {
    return '导出播放列表失败: $error';
  }

  @override
  String get noSongsInPlaylist => '播放列表中没有歌曲';

  @override
  String get sendPlaylistsToDeviceAction => '发送播放列表到设备';

  @override
  String get selectPlaylistsToSend => '选择要发送的播放列表';

  @override
  String sendPlaylistsSuccess(int count) {
    return '成功发送 $count 个播放列表';
  }

  @override
  String receivePlaylistsSuccess(int count) {
    return '成功接收 $count 个播放列表';
  }

  @override
  String sendPlaylistsFailed(String error) {
    return '发送播放列表失败: $error';
  }

  @override
  String syncingPlaylistsToDevice(String device) {
    return '正在发送播放列表到“$device”...';
  }

  @override
  String get incomingPlaylistImportTitle => '收到播放列表共享请求';

  @override
  String incomingPlaylistImportFrom(
    String senderName,
    int count,
    int songsCount,
  ) {
    return '设备 “$senderName” 请求向您发送 $count 个播放列表（共 $songsCount 首歌曲）。';
  }

  @override
  String get noPlaylistsAvailable => '暂无可用播放列表';

  @override
  String get playlistRequestRejected => '播放列表共享请求已被对方拒绝';

  @override
  String get windowsAudioOutputTitle => '音频输出模式 (Windows)';

  @override
  String get windowsAudioOutputDescription =>
      '选择共享输出或 WASAPI 独占输出模式（独占模式可绕过 Windows 系统混音器，实现高保真 Bit-Perfect 点对点播放）。';

  @override
  String get audioOutputModeShared => '标准共享模式 (Shared)';

  @override
  String get audioOutputModeExclusive =>
      'WASAPI 独占模式 (Exclusive / Bit-Perfect)';

  @override
  String get audioOutputDeviceTitle => '音频输出设备';

  @override
  String get audioOutputDeviceDefault => '系统默认音频设备';

  @override
  String get wasapiBitPerfectTitle => '自动切换采样率 (Bit-Perfect)';

  @override
  String get wasapiBitPerfectDescription =>
      '跟随音源文件的原生采样率和声道动态配置 DAC 硬件输出，避免重采样失真。';

  @override
  String get wasapiReleaseOnPauseTitle => '暂停时释放独占占用';

  @override
  String get wasapiReleaseOnPauseDescription => '播放暂停时临时释放音频设备，允许其他应用程序发声。';

  @override
  String get activeHardwareFormatTitle => '当前硬件输出规格';

  @override
  String get activeHardwareFormatDescription => 'DAC 实际工作采样率与位深';

  @override
  String get activeHardwareBitPerfectBadge => 'Bit-Perfect 点对点直通';

  @override
  String get exclusiveModeTitle => '独占模式';

  @override
  String get exclusiveModeTooltip => 'WASAPI 独占模式已启用（已独占音频输出设备）';

  @override
  String get toggleWasapiExclusive => '切换 WASAPI 独占模式';

  @override
  String get toggleWasapiExclusiveDescription =>
      '快速在 WASAPI 独占输出与系统共享输出之间切换 (Windows)';

  @override
  String get wasapiExclusiveShortcutTitle => '快捷键快速切换';

  @override
  String get wasapiExclusiveShortcutDescription => '使用快捷键快速在独占模式与系统共享输出间切换';

  @override
  String get wasapiExclusiveEnabledNotice => '已启用 WASAPI 独占模式';

  @override
  String get audioSharedModeEnabledNotice => '已切换至系统共享音频模式';

  @override
  String get editShortcutTitle => '编辑快捷键';

  @override
  String get nonRecommendedModelWarningTitle => '非推荐模型提醒';

  @override
  String nonRecommendedModelWarningMessage(
    String currentModel,
    String recommendedModel,
  ) {
    return '当前歌词生成模型为「$currentModel」，非官方推荐模型（推荐使用「$recommendedModel」）。非推荐模型可能存在生成歌词不准确、时间轴偏移等问题，是否换成推荐模型？';
  }

  @override
  String get switchAndGenerate => '换成推荐模型';

  @override
  String get continueGeneration => '继续生成';

  @override
  String get abortGeneration => '中止';

  @override
  String get doNotShowAgain => '以后不再弹出';

  @override
  String get proxySettingsTitle => '网络代理';

  @override
  String get proxySettingsDescription => '配置网络请求、封面加载及音频流媒体使用的代理服务器';

  @override
  String get proxyMode => '代理模式';

  @override
  String get proxyModeSystem => '跟随系统';

  @override
  String get proxyModeSystemDesc => '自动读取操作系统配置的网络代理';

  @override
  String get proxyModeDirect => '直连 (不使用代理)';

  @override
  String get proxyModeDirectDesc => '直接连接网络，绕过系统代理与外部代理';

  @override
  String get proxyModeCustom => '自定义代理';

  @override
  String get proxyModeCustomDesc => '手动指定 HTTP 代理服务器地址与端口';

  @override
  String get proxyHost => '代理服务器地址';

  @override
  String get proxyHostHint => '例如 127.0.0.1 或 proxy.example.com';

  @override
  String get proxyPort => '代理端口';

  @override
  String get proxyPortHint => '例如 7890';

  @override
  String get proxyBypass => '绕过代理地址 (白名单)';

  @override
  String get proxyBypassHint => '以逗号或分号分隔，例如: localhost, 127.0.0.1, <local>';

  @override
  String get proxyTestConnection => '测试连接';

  @override
  String get proxyTestSuccess => '代理连接测试成功';

  @override
  String get proxyTestFailed => '代理连接测试失败';

  @override
  String get proxyHostPortInvalid => '请输入有效的代理地址和端口';

  @override
  String get sortPlaylists => '播放列表排序';

  @override
  String get sortServerOrder => '服务端原序';

  @override
  String get sortRecentlyUpdated => '最近更新';

  @override
  String get sortRecentlyCreated => '最近创建';

  @override
  String get sortCustom => '自定义排序';

  @override
  String get addToMediaLibrary => '加入媒体库索引';

  @override
  String get removeFromMediaLibrary => '从媒体库索引移除';

  @override
  String get addedToMediaLibrary => '已加入媒体库索引，正在后台扫描...';

  @override
  String get removedFromMediaLibrary => '已从媒体库索引移除';

  @override
  String get indexingRemoteFolders => '正在索引远程目录...';

  @override
  String get remoteMediaFolders => '远程网络目录';

  @override
  String get remoteFolderAlreadyIndexed => '该目录已在媒体库索引中';

  @override
  String get remoteLibraryDisconnectConfirm =>
      '断开当前媒体库？重新进入需要重新连接，正在播放的歌曲不受影响。';

  @override
  String get remoteLibrary => '远程媒体库';

  @override
  String get remoteLibraryOverview => '概览';

  @override
  String get remoteLibraryBadge => '云端';

  @override
  String get remoteLibraryTooltip => '来自远程媒体库';

  @override
  String get remoteSourceTitle => '远程媒体来源';

  @override
  String get remoteServer => '服务器';

  @override
  String get remoteChannel => '渠道类型';

  @override
  String get remoteFolder => '所在文件夹';

  @override
  String get remoteFilePath => '远程路径';

  @override
  String get copyPath => '复制路径';

  @override
  String get pathCopied => '已复制路径到剪贴板';

  @override
  String get viewInRemoteFolder => '在网络目录中查看';

  @override
  String get remoteServerNotFound => '未找到关联的媒体服务器';

  @override
  String get visualizerCapDropSpeed => '浮帽下落速度';

  @override
  String get desktopLyrics => '桌面歌词';

  @override
  String get enableDesktopLyrics => '启用桌面歌词';

  @override
  String get enableDesktopLyricsDescription => '在操作系统桌面上显示置顶半透明悬浮歌词';

  @override
  String get desktopLyricsWaylandPinHint =>
      '受 Wayland 协议限制，应用无法自动全局置顶。请按 Alt+Space 打开窗口菜单，或通过右键菜单及系统窗口设置手动启用「始终置顶」。';

  @override
  String get lockDesktopLyrics => '锁定歌词位置';

  @override
  String get lockDesktopLyricsDescription => '开启后固定歌词窗口位置禁止拖拽移动；悬停依然可呼出控制条及解锁';

  @override
  String get desktopLyricsShowTranslation => '显示翻译 / 双行歌词';

  @override
  String get desktopLyricsShowTranslationDescription =>
      '若当前歌曲包含翻译，则在桌面歌词中以双行形式同时展示';

  @override
  String get desktopLyricsShowBackground => '常驻暗色背景';

  @override
  String get desktopLyricsShowBackgroundDescription =>
      '在桌面歌词底层常驻显示半透明胶囊背景，改善浅色壁纸或复杂窗口下的文字可读性';

  @override
  String desktopLyricsFontSize(int size) {
    return '歌词字号大小 ($size px)';
  }

  @override
  String get noTranslationAiPrompt => '当前歌曲暂无翻译，是否使用 AI 生成翻译？';

  @override
  String get noKaraokeAiPrompt => '当前歌曲暂无逐字歌词，是否使用 AI 转换为逐字/卡拉OK歌词？';

  @override
  String get wordByWordLyricsEnabled => '已开启逐字歌词';

  @override
  String get wordByWordLyricsDisabled => '已关闭逐字歌词';

  @override
  String get ignoreSslDescription => '适用于自签名证书或内网 SSL 证书';

  @override
  String get copyCoverFailed => '复制封面失败';

  @override
  String get folderIsEmpty => '文件夹为空';

  @override
  String get openDesktopLyrics => '开启桌面歌词';

  @override
  String get closeDesktopLyrics => '关闭桌面歌词';

  @override
  String get unlockDesktopLyrics => '解锁桌面歌词 (恢复拖拽)';

  @override
  String get lockDesktopLyricsTray => '锁定桌面歌词 (固定位置)';

  @override
  String get msStoreLaunchFailed => '唤起微软商店失败，请前往商店搜索购买';

  @override
  String get storeConnectFailed => '无法连接应用商店获取商品信息，请检查网络后重试';

  @override
  String get msStoreSyncSuccess => '已同步微软商店购买与授权状态';

  @override
  String get allProFeaturesUnlocked => '当前版本无需兑换，所有 Pro 功能已完全开放';

  @override
  String get cannotConnectToMediaServer => '无法连接到媒体库服务器，请检查服务是否开启';

  @override
  String get playQueue => '播放队列';

  @override
  String get clearPlaybackQueue => '清空播放队列';

  @override
  String get confirmClearPlaybackQueue => '确定要清空当前所有待播放的歌曲吗？';

  @override
  String get exitMultiSelect => '退出多选';

  @override
  String selectedItemsCount(Object count) {
    return '已选 $count 项';
  }

  @override
  String removeFromQueueWithCount(Object count) {
    return '从队列中移除 ($count 首)';
  }

  @override
  String get cancelSelection => '取消选择';

  @override
  String get multiSelect => '多选';

  @override
  String get create => '创建';

  @override
  String get moreOptions => '更多选项';

  @override
  String get detachToStandaloneWindow => '分离为独立窗口';

  @override
  String get closeDrawer => '关闭抽屉';

  @override
  String get queueEmptyDragHint => '可从左侧媒体库、目录或歌单\n直接将歌曲拖拽到此处';

  @override
  String get appendToQueueEnd => '追加到队列末尾';

  @override
  String addedSongsToQueueEnd(Object count) {
    return '已将 $count 首歌曲追加到队列末尾';
  }

  @override
  String playlistSongsCleared(Object name) {
    return '已清空【$name】';
  }

  @override
  String playlistDeletedWithName(Object name) {
    return '已删除歌单【$name】';
  }

  @override
  String get clearSongs => '清空歌曲';

  @override
  String get playlistEmptyDragHint => '可从左侧媒体库拖拽歌曲\n或直接拖拽本地音频文件至此';

  @override
  String get standaloneQueueWindowTitle => '播放队列与歌单 - Vynody';

  @override
  String get standaloneQueueManagerTitle => '播放队列 - Vynody';

  @override
  String get dockBackToMainWindow => '吸附回主窗口';

  @override
  String get unpin => '取消置顶';

  @override
  String get playNow => '立即播放';

  @override
  String get standalonePlaylistDragHint => '可直接拖拽本地音频文件至此添加';

  @override
  String get standaloneQueueDragHint => '从媒体库、目录页或外部将歌曲拖拽到此处';

  @override
  String get closeStandaloneQueue => '关闭独立播放队列';

  @override
  String get collapsePlayQueue => '收起播放队列';

  @override
  String get expandPlayQueue => '展开播放队列';

  @override
  String get enableLyricsTranslation => '开启歌词翻译';

  @override
  String get disableLyricsTranslation => '关闭歌词翻译';

  @override
  String get generateLyricsTranslation => '生成歌词翻译';

  @override
  String get enableWordByWordLyrics => '开启逐字歌词';

  @override
  String get disableWordByWordLyrics => '关闭逐字歌词';

  @override
  String get generateWordByWordLyrics => '生成逐字歌词';

  @override
  String get lyricsTranslationEnabled => '已开启歌词翻译';

  @override
  String get lyricsTranslationDisabled => '已关闭歌词翻译';

  @override
  String get enableDescending => '启用降序';

  @override
  String get currentlyDescending => '当前为降序排列';

  @override
  String get currentlyAscending => '当前为升序排列';

  @override
  String get librarySourceFilterTitle => '媒体库来源筛选';

  @override
  String get librarySourceAll => '全部音乐';

  @override
  String get librarySourceAllDescription => '包含本地与所有已索引的远程音乐';

  @override
  String get librarySourceLocalOnly => '仅本地设备';

  @override
  String get librarySourceLocalOnlyDescription => '仅显示本设备存储的音乐';

  @override
  String get librarySourceIndexedRemote => '已索引的远程服务器';

  @override
  String get visualizerStyle => '频谱样式';

  @override
  String get visualizerStyleBars => '经典柱状';

  @override
  String get visualizerStyleSmoothWave => '平滑波浪';

  @override
  String get visualizerStyleFloatingBars => '浮动顶帽';

  @override
  String get visualizerStyleRadial => '环形光晕';

  @override
  String get visualizerStyleMatrix => '点阵矩阵';

  @override
  String get visualizerStyleMirroredWave => '对称镜像波';

  @override
  String get replaceButton => '替换按键';

  @override
  String selectedArtistsWithTotalSongs(Object artistCount, Object songCount) {
    return '已选择 $artistCount 位艺术家 ($songCount 首歌曲)';
  }

  @override
  String get jellyfinAlbum => 'Jellyfin 专辑';

  @override
  String get navidromeAlbum => 'Navidrome 专辑';

  @override
  String get jellyfinArtist => 'Jellyfin 艺术家';

  @override
  String get navidromeArtist => 'Navidrome 艺术家';

  @override
  String get jellyfinPlaylist => 'Jellyfin 歌单';

  @override
  String get navidromePlaylist => 'Navidrome 歌单';

  @override
  String get unknownPlaylist => '未知歌单';

  @override
  String get loadingServerPlaylists => '正在加载服务端歌单...';

  @override
  String get jellyfinMediaDeletionPermissionHint =>
      '（请检查 Jellyfin 用户是否开启“允许删除媒体”权限）';

  @override
  String get trialResetDialogTitle => '试用期已重置';

  @override
  String trialResetDialogSubtitle(Object days) {
    return '已为您重新开启 $days 天 Pro 完整试用';
  }

  @override
  String trialResetDialogMessage(Object days) {
    return '由于之前版本存在影响体验的已知问题，新版本已为您重新重置了 $days 天的完整 Pro 试用期。所有高级功能已恢复可用，感谢您的支持与理解！';
  }

  @override
  String get trialResetDialogButton => '开始体验';

  @override
  String get eqClippingWarning => '音量过大，为了防止爆音请降低前置增益';

  @override
  String get eqAutoPreamp => '自动降益';

  @override
  String get eqAutoPreampTooltip => '自动调低前置增益以防止爆音';

  @override
  String get lyricsTimelineTitle => '歌词时间线';

  @override
  String lyricsTimelineSubtitle(int count) {
    return '最多保留最近$count次修改快照，可随时对比与还原';
  }

  @override
  String get lyricsTimelineMaxHistoryLabel => '歌词时间线记录上限';

  @override
  String get lyricsTimelineMaxHistoryDescription =>
      '单首歌曲最多保留的历史修改版本数量（最高 50 条）';

  @override
  String lyricsTimelineMaxHistoryCountOption(int count) {
    return '$count 条';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionDefault(int count) {
    return '$count 条（默认）';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionMax(int count) {
    return '$count 条（最高）';
  }

  @override
  String get restoreThisVersion => '恢复此版本';

  @override
  String get noTimelineHistory => '暂无历史修改记录';

  @override
  String get noTimelineHistoryHint => '在编辑、平移时间轴或导入歌词后，修改快照将自动记录在此';

  @override
  String get currentVersion => '当前版本';

  @override
  String get timelineActionManualEdit => '手动编辑';

  @override
  String get timelineActionTimelineAdjust => '时间轴调整';

  @override
  String get timelineActionOnlineMatch => '在线匹配';

  @override
  String get timelineActionImportFile => '文件导入';

  @override
  String get timelineActionAiGenerate => 'AI 生成';

  @override
  String get timelineActionInitial => '初始歌词';

  @override
  String get timelineActionRestore => '版本回滚';

  @override
  String get lyricsRestoredSuccess => '已成功恢复该版本歌词';

  @override
  String get genres => '流派';

  @override
  String get viewGenreDetails => '查看流派详情';

  @override
  String get copyGenreName => '复制流派名称';

  @override
  String selectedGenresWithTotalSongs(Object genreCount, Object songCount) {
    return '已选择 $genreCount 个流派 ($songCount 首歌曲)';
  }

  @override
  String get viewYearDetails => '查看年份详情';

  @override
  String get copyYearName => '复制年份';

  @override
  String get years => '年份';

  @override
  String get unknownYear => '未知年份';

  @override
  String selectedYearsWithTotalSongs(Object yearCount, Object songCount) {
    return '已选择 $yearCount 个年份 ($songCount 首歌曲)';
  }

  @override
  String get ratedSongs => '已评分';

  @override
  String get thisWeekTop => '本周常听';

  @override
  String get thisWeekTopSubtitle => '近 7 天循环最多的单曲';

  @override
  String get thisWeekTopAlbumsSubtitle => '近 7 天循环最多的专辑';

  @override
  String get timeMachine => '重温旧爱';

  @override
  String get timeMachineSubtitle => '重温好久没听的常听或高分专辑';

  @override
  String get timeMachineSongsSubtitle => '重温好久没听的常听或高分歌曲';

  @override
  String get emptyTimeMachineSongs => '暂无需要重温的歌曲';

  @override
  String get topRated => '高评分';

  @override
  String get topRatedSubtitle => '你的 4~5 星典藏歌曲';

  @override
  String get emptyTimeMachine => '暂无需要重温的专辑';

  @override
  String get emptyTopRated => '暂无 4~5 星评分歌曲';

  @override
  String get emptyThisWeekTop => '本周暂无播放记录';

  @override
  String get quickEntries => '快速入口';

  @override
  String get viewAll => '查看全部';

  @override
  String get ratedSongsSubtitle => '全部已打分的本地歌曲';

  @override
  String get emptyRatedSongs => '暂无评分歌曲';

  @override
  String get sortRating => '评分星级';

  @override
  String get sortSongTitle => '歌曲标题';

  @override
  String get sortArtist => '艺术家';

  @override
  String get sortByName => '名称';

  @override
  String get sortAlbumCount => '专辑数量';

  @override
  String get allStars => '全部星级';

  @override
  String get homeTab => '媒体库';

  @override
  String get allPlaylists => '全部播放列表';

  @override
  String get viewPlaylistDetails => '查看歌单详情';

  @override
  String get lastFmSectionTitle => 'Last.fm';

  @override
  String get lastFmSectionDescription => '把正在播放的曲目记录到你的 Last.fm 账号。';

  @override
  String get lastFmScrobblingEnabledTitle => '启用上报';

  @override
  String get lastFmScrobblingEnabledDescription => '播放时长达到规则门槛后自动记录到 Last.fm。';

  @override
  String get lastFmScrobbleRemoteTitle => '包含远程媒体库';

  @override
  String get lastFmScrobbleRemoteDescription =>
      '上报 Subsonic、Jellyfin、WebDAV、SMB 中的曲目。若服务器端已接入 Last.fm，同时开启会产生重复记录。';

  @override
  String get lastFmAccountTitle => '账号';

  @override
  String get lastFmNotConnected => '未连接';

  @override
  String lastFmConnectedAs(Object username) {
    return '已连接：$username';
  }

  @override
  String get lastFmConnect => '连接 Last.fm';

  @override
  String get lastFmCompleteAuthorization => '我已完成授权';

  @override
  String get lastFmDisconnect => '断开连接';

  @override
  String get lastFmAuthorizationPending => '已在浏览器中打开授权页。';

  @override
  String get lastFmAuthorizationHint =>
      '请在浏览器中登录 Last.fm 并允许 Vynody 访问你的账号，完成后回到这里点击「我已完成授权」。';

  @override
  String get lastFmAuthorizationSuccess => '已连接 Last.fm。';

  @override
  String lastFmAuthorizationFailed(Object message) {
    return '连接失败：$message';
  }

  @override
  String get lastFmOpenAuthorizationPage => '重新打开授权页';

  @override
  String lastFmLastScrobble(Object time) {
    return '上次成功上报：$time';
  }

  @override
  String get lastFmNeverScrobbled => '还没有成功上报的记录';

  @override
  String lastFmPendingCount(Object count) {
    return '$count 条待上报';
  }

  @override
  String get lastFmCredentialsMissing => '当前构建未包含 Last.fm 凭据，上报功能不可用。';

  @override
  String lanSyncLyricsReceived(int added, int updated, int skipped) {
    return '歌词同步完成：新增 $added 首，更新 $updated 首，忽略 $skipped 首';
  }

  @override
  String lanSyncLyricsSent(int count) {
    return '歌词已发送：$count 首';
  }

  @override
  String lanSyncLyricsSyncResult(
    int matched,
    int added,
    int updated,
    int skipped,
  ) {
    return '同步完成：匹配 $matched 首，新增 $added 首，更新 $updated 首，忽略 $skipped 首';
  }

  @override
  String lanSyncPlaylistsReceived(int playlists, int songs) {
    return '已接收 $playlists 个歌单，共 $songs 首';
  }

  @override
  String lanSyncPlaylistsReceivedPartial(
    int playlists,
    int songs,
    int missing,
  ) {
    return '已接收 $playlists 个歌单，$songs 首，$missing 首未匹配';
  }

  @override
  String lanSyncPlaylistsSent(int playlists, int songs) {
    return '已发送 $playlists 个歌单，共 $songs 首';
  }

  @override
  String lanSyncErrorStatus(int status) {
    return '对端返回错误（HTTP $status）';
  }

  @override
  String get lanSyncErrorTimeout => '连接超时，请确认两台设备在同一网络';

  @override
  String get lanSyncErrorNetwork => '无法连接到设备';

  @override
  String lanSyncPlaylistsAmbiguous(int count) {
    return '其中 $count 首存在多个候选，已取最可能的一个';
  }

  @override
  String get lanSyncErrorBusy => '这台设备上一次同步还没结束，请稍候';

  @override
  String get lanSyncErrorSessionExpired => '传输会话已过期，请重试';

  @override
  String get lanSyncProgressPreparing => '正在整理要同步的内容…';

  @override
  String get lanSyncProgressTransferring => '正在传输';

  @override
  String get lanSyncProgressImporting => '正在导入';

  @override
  String get lanSyncProgressIngesting => '正在入库…';

  @override
  String lanSyncProgressCount(int processed, int total) {
    return '$processed/$total';
  }

  @override
  String get lanSyncCancel => '取消';

  @override
  String get lanSyncCancelling => '正在取消…';

  @override
  String get lanSyncCancelled => '已取消同步';

  @override
  String lanSyncSendingTo(String device) {
    return '正在发送到 $device';
  }

  @override
  String lanSyncReceivingFrom(String device) {
    return '正在从 $device 接收';
  }

  @override
  String get lanSyncResultTitle => '同步完成';

  @override
  String get lanSyncResultPlaylists => '歌单';

  @override
  String get lanSyncResultAdded => '新增';

  @override
  String get lanSyncResultUpdated => '更新';

  @override
  String get lanSyncResultSkipped => '跳过';

  @override
  String get lanSyncResultMissing => '未匹配';

  @override
  String get lanSyncResultAmbiguous => '多个候选';

  @override
  String lanSyncResultMoreSamples(int count) {
    return '还有 $count 条…';
  }

  @override
  String get lanSyncViewDetails => '查看详情';

  @override
  String get lanSyncLastSync => '最近一次同步';

  @override
  String get lanSyncLastSyncNever => '这台设备还没有同步过';

  @override
  String get animationsAndEffectsGroup => '动画与特效';

  @override
  String get playingIndicatorAnimation => '正在播放图标动画';

  @override
  String get playingIndicatorAnimationDescription =>
      '关闭后，当前歌曲显示静止的暂停或播放图标，不再随音乐跳动。';

  @override
  String get miniPlayerSpectrum => '迷你播放器频谱动画';

  @override
  String get miniPlayerSpectrumDescription => '关闭后，浮动栏迷你播放器背后的频谱不再显示。';

  @override
  String get blurEffect => '毛玻璃与模糊效果';

  @override
  String get blurEffectDescription =>
      '在底栏、弹窗及浮层使用毛玻璃模糊效果；关闭后可显著降低 GPU 渲染开销并提升滑动流畅度。';

  @override
  String get lyricsBlurEffect => '歌词毛玻璃效果';

  @override
  String get lyricsBlurEffectDescription =>
      '为歌词模式下的非聚焦行提供高斯模糊效果；关闭后可显著提升展开与滚动的帧率。';

  @override
  String get searchResultsCurrentFolder => '当前目录及子目录结果';

  @override
  String get searchResultsGlobal => '全局其他目录结果';

  @override
  String get searchResultsFolders => '匹配的文件夹';

  @override
  String get searchResultsSongs => '匹配的歌曲';

  @override
  String get remoteSearchCachedTitle => '已缓存内容结果';

  @override
  String get remoteSearchDeepAction => '在服务器深层递归搜索当前目录';

  @override
  String get remoteSearchDeepSearching => '正在深层检索远程目录...';

  @override
  String get remoteSearchDeepStop => '停止搜索';

  @override
  String get remoteSearchDeepCompleted => '递归搜索完成';

  @override
  String get searchFolderHint => '搜索当前目录或全局歌曲、文件夹...';

  @override
  String get spatialAudio => '空间音效';

  @override
  String get spatialAudioOff => '关闭';

  @override
  String get spatialAudioConcertHall => '音乐厅空间';

  @override
  String get spatialAudioNaturalEcho => '轻度回响';

  @override
  String get spatialAudioOffDescription => '保持原始干声，不叠加空间混响';

  @override
  String get spatialAudioConcertHallDescription => '营造宽广立体的音乐厅声场效果';

  @override
  String get spatialAudioNaturalEchoDescription => '仅施加轻微自然回响，忠实保留原声细节';

  @override
  String get proFeatureUsbAudioExclusiveTitle => 'USB DAC 独占模式';

  @override
  String get proFeatureUsbAudioExclusiveDesc =>
      '绕过 Android 系统音频重采样，直接向外部 USB 解码耳放输出原生 PCM 音频流';

  @override
  String get androidUsbAudioTitle => 'USB 音频输出';

  @override
  String get androidUsbAudioDescription =>
      '绕过 Android 系统混音器，将音频流直接输出至外接 USB 解码耳放（DAC）。启用独占期间，其他应用将暂时静音。';

  @override
  String get androidUsbExclusiveModeTitle => 'USB 独占模式';

  @override
  String get androidUsbExclusiveModeDescription => '独占接管已连接的 USB 音频设备，实现源码直出';

  @override
  String get androidUsbDeviceTitle => 'USB 音频设备';

  @override
  String get androidUsbNoDeviceDetected => '未检测到 USB 音频设备，请连接解码耳放后刷新';

  @override
  String get androidUsbRefreshDevices => '刷新设备';

  @override
  String get androidUsbExclusiveDetachedNotice => 'USB 音频设备已断开，已恢复系统音频输出';

  @override
  String get androidUsbExclusiveBadgeTooltip => 'USB 独占模式已启用（点击进入音频设置）';

  @override
  String get androidUsbExclusiveEffectsDisabledBanner =>
      '当前处于 USB DAC 独占模式（源码直出），音效与倍速调节已停用';

  @override
  String get androidUsbExclusiveEffectsDisabledStatus => 'USB DAC 独占模式下不可用';

  @override
  String get androidUsbExclusiveFadeDisabledHint => 'USB DAC 独占模式下音频淡入淡出已自动停用';

  @override
  String get applyCoverToDirectorySongs => '将封面应用到同目录下的所有歌曲';

  @override
  String applyCoverToDirectoryEligibleHint(Object album, Object count) {
    return '同目录共 $count 首歌曲均属于《$album》，将仅同步封面';
  }

  @override
  String get applyCoverToDirectoryExternalHint => '外部打开或未纳入曲库的歌曲不支持同步封面到同目录';

  @override
  String get applyCoverToDirectorySingleTrackHint => '当前目录下暂无其他歌曲';

  @override
  String get applyCoverToDirectoryAlbumMismatchHint =>
      '同目录下歌曲的专辑名称不一致或存在空缺，已禁用';

  @override
  String tagCompletionSuccessWithDirectoryCover(Object count) {
    return '标签已补全并保存，封面已同步应用至同目录 $count 首歌曲';
  }

  @override
  String get smbShareLabel => '共享文件夹 / Share (可选)';

  @override
  String get smbShareHint => '如: music (留空则先浏览共享列表)';

  @override
  String get smbDomainLabel => '工作组 / Domain (可选)';

  @override
  String get detectedSharesHint => '检测到以下共享文件夹 (点击填入):';

  @override
  String get noDirectoriesAddedTitle => '暂未添加任何目录';

  @override
  String get noDirectoriesAddedDesc => '你尚未添加音乐根目录，是否先进入应用稍后再添加？';

  @override
  String get exploreAppFirst => '先去逛逛';

  @override
  String get selectFoldersToScan => '选择要扫描的音乐文件夹';

  @override
  String get noRootFoldersSelected => '暂无已选根目录';

  @override
  String get tapAddFolderTip => '请点击下方按钮添加你的本地音乐文件夹';

  @override
  String get addFolder => '本地文件夹';

  @override
  String get saveAndScan => '保存并扫描';

  @override
  String get filterBySource => '渠道与来源筛选';

  @override
  String get collapsePlaybackTip => '下拉或点击收起播放页';

  @override
  String get collapsePlayback => '收起播放页';

  @override
  String get loadingPlaylistTracks => '正在加载歌单曲目...';

  @override
  String get loadingRemoteLibrary => '正在载入远程媒体库...';

  @override
  String get noIndexedRemoteFolders => '暂无已索引的远程目录';

  @override
  String get noIndexedRemoteFoldersDesc => '可在 SMB / WebDAV 浏览界面中右键或多选文件夹加入媒体库';

  @override
  String get miniMode => '迷你模式';

  @override
  String errorLoadingServers(String error) {
    return '加载服务器失败: $error';
  }

  @override
  String userLabel(String username) {
    return '用户: $username';
  }

  @override
  String get anonymousUser => '匿名';

  @override
  String get transcodeBitrateRaw => '原始音质 (不转码)';

  @override
  String get transcodeBitrate320 => '320 kbps (高音质)';

  @override
  String get transcodeBitrate192 => '192 kbps (标准)';

  @override
  String get transcodeBitrate128 => '128 kbps (低带宽)';

  @override
  String songsFoundCount(int count) {
    return '已发现 $count 首歌曲';
  }

  @override
  String autoDetectedPath(String path) {
    return '自动检测路径: $path';
  }

  @override
  String get directoryNotSelected => '未选择';

  @override
  String errorWithDetails(String error) {
    return '错误: $error';
  }

  @override
  String get renamePlaylistFailed => '重命名歌单失败';

  @override
  String get emptyParen => '(空)';

  @override
  String lyricsLinesCount(int count) {
    return '$count 行';
  }

  @override
  String timelineOffsetMs(String offset) {
    return '偏移: ${offset}ms';
  }

  @override
  String get smbConnectedNoShares => '连接成功，但未找到共享文件夹。';

  @override
  String smbConnectedFoundShares(int count) {
    return '连接成功！发现 $count 个共享文件夹。';
  }

  @override
  String get loudnessNormalizationGroup => '响度均衡';

  @override
  String get loudnessNormalizationTitle => '自动均衡歌曲音量';

  @override
  String get loudnessNormalizationDescription =>
      '依据 ITU-R BS.1770 / ReplayGain 标准调节不同曲目的回放电平，减少切歌时的音量落差。';

  @override
  String get loudnessNormalizationModeLabel => '均衡模式';

  @override
  String get loudnessModeTrack => '按单曲';

  @override
  String get loudnessModeAlbum => '按专辑';

  @override
  String get loudnessTargetLufsLabel => '目标响度';

  @override
  String get loudnessClippingProtectionTitle => '防削波保护';

  @override
  String get loudnessClippingProtectionDescription =>
      '依据真峰值限制正向增益上限（-1.0 dBTP），避免高动态曲目失真。';

  @override
  String get loudnessMultithreadedAnalysisTitle => '多线程分析';

  @override
  String get loudnessMultithreadedAnalysisDescription =>
      '根据设备 CPU 核心数自动启用多线程并发分析响度数据以加快处理速度，可能会提高 CPU 与磁盘负载。';

  @override
  String get loudnessBackfillButton => '补全歌曲响度数据';

  @override
  String get loudnessBackfillStopButton => '停止分析';

  @override
  String get loudnessBackfillStopping => '正在停止...';

  @override
  String loudnessBackfillProgress(int analyzed, int total) {
    return '已具备响度数据：$analyzed / $total 首本地曲目';
  }

  @override
  String loudnessBackfillRunningDetail(String name, int completed) {
    return '正在分析：$name（本次已完成 $completed 首）';
  }

  @override
  String loudnessBackfillFailedSummary(int failed) {
    return '另有 $failed 首本地曲目因文件缺失或无法解码而跳过';
  }

  @override
  String loudnessBackfillLastError(String error) {
    return '最近异常：$error';
  }

  @override
  String loudnessBackfillRetryFailedButton(int count) {
    return '重试失败曲目（$count）';
  }

  @override
  String get serverTypeMediaLibrary => '媒体库';

  @override
  String get serverTypeRemoteDirectory => '远程目录';

  @override
  String serverTypeMismatchWarning(String detectedType, String selectedType) {
    return '检测到目标服务器实际为 $detectedType，当前选择为 $selectedType。';
  }

  @override
  String switchToServerType(String type) {
    return '切换为 $type';
  }

  @override
  String cueFilesSectionTitle(int count) {
    return 'CUE 索引文件（$count）';
  }

  @override
  String get cueParseAction => '解析';

  @override
  String get cueDialogTitle => 'CUE 解析与分割';

  @override
  String get cueTextEncoding => '文本编码';

  @override
  String get cueEncodingAuto => '自动检测';

  @override
  String cueDetectedEncodingHint(String encoding) {
    return '当前识别：$encoding';
  }

  @override
  String get cueSourceAudio => '关联音频';

  @override
  String get cueSourceAudioMissing => '未匹配到源音频文件';

  @override
  String cueSourceAudioFallbackHint(String fileName) {
    return '已通过同目录同名匹配：$fileName';
  }

  @override
  String get cueSelectSourceAudio => '选择音频文件';

  @override
  String cueTracksSelected(int selected, int total) {
    return '已选择 $selected/$total 首曲目';
  }

  @override
  String get cueSelectAllTracks => '全选';

  @override
  String get cueDeselectAllTracks => '取消全选';

  @override
  String get cueEditTrackTooltip => '编辑曲目信息';

  @override
  String get cueCreateAlbumSubfolder => '按专辑名称创建子目录';

  @override
  String get cueCopyCoverArt => '继承专辑封面';

  @override
  String get cueKeepOriginalHint => '原始 CUE 与整轨音频文件将完整保留，不会被修改或删除。';

  @override
  String get cueStartSplit => '开始分割';

  @override
  String cueSplittingProgress(int current, int total) {
    return '正在分割 $current/$total';
  }

  @override
  String cueSplitCompleted(int count) {
    return '分割完成，共导出 $count 首曲目';
  }

  @override
  String cueSplitCompletedWithFailures(int success, int failed) {
    return '已导出 $success 首，失败 $failed 首';
  }

  @override
  String cueSplitCancelled(int count) {
    return '已取消分割（已导出 $count 首）';
  }

  @override
  String get cueNoTracksFound => '未能从该 CUE 文件解析出有效音轨';

  @override
  String get cueLoadFailed => '读取或解析 CUE 文件失败';

  @override
  String get cueUnknownAlbum => '未知专辑';

  @override
  String get cueUnknownArtist => '未知艺术家';

  @override
  String get autoCheckUpdatesTitle => '启动时自动检查更新';

  @override
  String get autoCheckUpdatesDescription => '静默检测新版本，不干扰本地播放体验';

  @override
  String get ignoreThisVersion => '忽略此版本';

  @override
  String get viewUpdate => '查看';

  @override
  String updateAvailableToast(String version) {
    return '发现新版本 v$version';
  }

  @override
  String updateAvailableBannerSubtitle(String currentVersion) {
    return '当前版本 v$currentVersion，可前往发布页获取最新版本';
  }

  @override
  String get includePrereleaseUpdatesTitle => '接收测试版更新';

  @override
  String get includePrereleaseUpdatesDescription => '提前体验尚未正式发布的新特性，可能存在不稳定情况';

  @override
  String get enablePrereleaseDialogTitle => '启用测试版更新通道';

  @override
  String get enablePrereleaseDialogContent =>
      '测试版包含仍在验证中的新功能与改动，可能出现未知异常。此外，若测试版涉及本地数据架构升级，暂不支持直接降级回旧的正式版本。是否确认接收测试版更新？';

  @override
  String get enablePrereleaseConfirm => '确认启用';

  @override
  String get disablePrereleaseReturnToStableHint =>
      '已关闭测试版更新，将在更高版本的正式版发布后自动切回稳定通道';

  @override
  String get betaReleaseBadge => '测试版';

  @override
  String betaUpdateAvailableToast(String version) {
    return '发现测试版更新 v$version';
  }

  @override
  String discNumberLabel(int number) {
    return '第 $number 碟';
  }

  @override
  String discNumberLabelWithTotal(int number, int total) {
    return '第 $number 碟 / 共 $total 碟';
  }

  @override
  String get cloudBackupSectionTitle => '云端备份';

  @override
  String get cloudBackupDescription => '将设置项、歌词与歌单备份到你的云端目录。';

  @override
  String get cloudBackupStatusTitle => '备份状态';

  @override
  String get cloudBackupNoTargetTitle => '尚未配置备份目标';

  @override
  String get cloudBackupNoTargetSubtitle => '添加 WebDAV 或 SMB 目标后即可开始备份。';

  @override
  String cloudBackupLastBackup(String time, String target) {
    return '上次备份：$time · $target';
  }

  @override
  String cloudBackupLastSummary(int settings, int lyrics, int playlists) {
    return '设置 $settings 项 · 歌词 $lyrics 条 · 歌单 $playlists 个';
  }

  @override
  String get cloudBackupNeverBackedUp => '当前目标尚未备份';

  @override
  String get cloudBackupBackupNow => '立即备份';

  @override
  String get cloudBackupAddTarget => '添加备份目标';

  @override
  String get cloudBackupScopeTitle => '备份范围';

  @override
  String get cloudBackupScopeSettings => '设置项';

  @override
  String get cloudBackupScopeSettingsDesc =>
      '界面、播放、音效与歌词 AI 偏好；不含 API Key 与账号口令';

  @override
  String get cloudBackupScopeLyrics => '歌词';

  @override
  String get cloudBackupScopeLyricsDesc => '歌词缓存与译文缓存';

  @override
  String get cloudBackupScopePlaylists => '歌单';

  @override
  String get cloudBackupScopePlaylistsDesc => '全部歌单与收藏夹，恢复时按元数据匹配本地曲目';

  @override
  String cloudBackupSettingsCount(int count) {
    return '$count 项';
  }

  @override
  String cloudBackupLyricsCount(int lyrics, int translations) {
    return '$lyrics 条歌词 · $translations 条译文';
  }

  @override
  String cloudBackupPlaylistsCount(int count) {
    return '$count 个歌单';
  }

  @override
  String get cloudBackupTargetsTitle => '备份目标';

  @override
  String get cloudBackupNoTargets => '还没有备份目标';

  @override
  String get cloudBackupActiveTag => '当前';

  @override
  String get cloudBackupTestConnection => '测试连接';

  @override
  String get cloudBackupEditTarget => '编辑';

  @override
  String get cloudBackupDeleteTarget => '删除';

  @override
  String get cloudBackupDeleteTargetConfirm => '删除该备份目标？云端已有备份文件不会被删除。';

  @override
  String get cloudBackupConnectionSuccess => '连接成功';

  @override
  String cloudBackupConnectionFailed(String error) {
    return '连接失败：$error';
  }

  @override
  String get cloudBackupTargetTypeWebdav => 'WebDAV';

  @override
  String get cloudBackupTargetTypeSmb => 'SMB';

  @override
  String get cloudBackupTargetTypeGdrive => 'Google Drive';

  @override
  String get cloudBackupTargetTypeBaidu => '百度网盘';

  @override
  String get cloudBackupComingSoon => '即将支持';

  @override
  String get cloudBackupChooseType => '选择备份目标类型';

  @override
  String get cloudBackupRestoreTitle => '从云端恢复';

  @override
  String get cloudBackupRestoreDesc => '选择备份，预览变更并处理冲突';

  @override
  String get cloudBackupHistoryTitle => '备份记录';

  @override
  String get cloudBackupHistoryDesc => '查看最近一次备份结果与大小';

  @override
  String get cloudBackupChooseBackup => '选择要恢复的备份';

  @override
  String get cloudBackupRestoreEmpty => '云端目录里还没有备份文件';

  @override
  String get cloudBackupPreviewTitle => '恢复预览';

  @override
  String cloudBackupPreviewSource(
    String device,
    String appVersion,
    String time,
  ) {
    return '来源：$device · $appVersion · $time';
  }

  @override
  String cloudBackupPreviewSettings(int count) {
    return '设置项：$count 项将被写入';
  }

  @override
  String cloudBackupPreviewLyrics(int added, int modified, int unchanged) {
    return '歌词：新增 $added，修改 $modified，未变 $unchanged';
  }

  @override
  String cloudBackupPreviewPlaylists(
    int count,
    int matched,
    int missing,
    int ambiguous,
  ) {
    return '歌单：$count 个；匹配歌曲 $matched 首，未命中 $missing 首，多候选 $ambiguous 首';
  }

  @override
  String get cloudBackupPreviewNoScope => '该备份不包含可恢复的数据';

  @override
  String get cloudBackupRestoreLyricsPolicy => '歌词冲突处理';

  @override
  String get cloudBackupLyricsKeepLocal => '保留本地已有歌词';

  @override
  String get cloudBackupLyricsPreferCloud => '使用备份覆盖本地歌词';

  @override
  String get cloudBackupRestorePlaylistPolicy => '同名歌单处理';

  @override
  String get cloudBackupPlaylistMerge => '合并歌曲';

  @override
  String get cloudBackupPlaylistOverwrite => '覆盖本地同名歌单';

  @override
  String get cloudBackupPlaylistCopy => '另存为副本';

  @override
  String get cloudBackupRestoreConfirm => '开始恢复';

  @override
  String get cloudBackupCancel => '取消';

  @override
  String get cloudBackupDone => '完成';

  @override
  String get cloudBackupProgressBackup => '正在备份…';

  @override
  String get cloudBackupProgressRestore => '正在恢复…';

  @override
  String get cloudBackupProgressList => '正在读取云端备份…';

  @override
  String get cloudBackupProgressDownload => '正在下载并解析备份…';

  @override
  String cloudBackupBackupSuccess(int settings, int lyrics, int playlists) {
    return '备份完成：$settings 项设置、$lyrics 条歌词、$playlists 个歌单';
  }

  @override
  String cloudBackupBackupFailed(String error) {
    return '备份失败：$error';
  }

  @override
  String cloudBackupRestoreFailed(String error) {
    return '恢复失败：$error';
  }

  @override
  String get cloudBackupRestoreDoneTitle => '恢复完成';

  @override
  String cloudBackupRestoreSettingsSummary(int count) {
    return '设置项写入 $count 项';
  }

  @override
  String cloudBackupRestoreLyricsSummary(
    int added,
    int updated,
    int unchanged,
    int translations,
  ) {
    return '歌词：新增 $added，更新 $updated，未变 $unchanged，写入译文 $translations';
  }

  @override
  String cloudBackupRestorePlaylistsSummary(
    int created,
    int updated,
    int songsAdded,
    int missing,
    int ambiguous,
  ) {
    return '歌单：新建 $created，更新 $updated，新增歌曲 $songsAdded，未命中 $missing，多候选 $ambiguous';
  }

  @override
  String get cloudBackupRestartNeeded => '部分设置项需重启应用后生效。';

  @override
  String get cloudBackupMissingSamples => '未匹配歌曲（示例）';

  @override
  String get cloudBackupAmbiguousSamples => '多候选歌曲（示例）';

  @override
  String get cloudBackupNoScopeSelected => '至少选择一个备份范围';

  @override
  String get cloudBackupNoTargetSelected => '请先添加并选择备份目标';

  @override
  String get cloudBackupTargetName => '名称';

  @override
  String get cloudBackupTargetUrl => '服务器地址';

  @override
  String get cloudBackupTargetUsername => '用户名';

  @override
  String get cloudBackupTargetPassword => '密码';

  @override
  String get cloudBackupTargetShare => 'SMB 共享名称';

  @override
  String get cloudBackupTargetRemoteDir => '远端目录';

  @override
  String get cloudBackupTargetIgnoreSsl => '忽略 SSL 证书错误';

  @override
  String get cloudBackupTargetTest => '测试连接';

  @override
  String get cloudBackupTargetSave => '保存';

  @override
  String get cloudBackupTargetRequired => '请填写必填项';

  @override
  String get cloudBackupTargetSaved => '备份目标已保存';

  @override
  String get cloudBackupTargetDeleted => '备份目标已删除';

  @override
  String cloudBackupTargetTestFailed(String error) {
    return '测试失败：$error';
  }

  @override
  String cloudBackupRemoteFileSize(String size, String time) {
    return '$size · $time';
  }

  @override
  String get updateNow => '立即更新';

  @override
  String get updateOnExit => '退出时更新';

  @override
  String get updateRestartNow => '立即重启更新';

  @override
  String get updateScheduled => '将在下次退出 Vynody 时安装更新。最小化到托盘不会触发安装。';

  @override
  String get updateUnavailable => '此版本暂时无法在应用内更新，请前往 GitHub Releases 手动下载。';

  @override
  String get updateReady => '更新已下载并通过校验。';

  @override
  String get updateNotes => '更新日志';

  @override
  String get updateAttemptFailed => '更新失败，请重试或前往 GitHub Releases 手动下载。';

  @override
  String get cloudBackupRestoreSourceFallback => '未知设备';

  @override
  String get cloudBackupAppVersionUnknown => '未知版本';

  @override
  String get cloudBackupTargetEditTitle => '编辑备份目标';

  @override
  String get cloudBackupTargetAddTitle => '添加备份目标';

  @override
  String get cloudBackupNamePlaceholder => '例如：家里的 NAS';

  @override
  String get cloudBackupUrlWebdavPlaceholder =>
      '例如：http://192.168.1.10:5244/dav';

  @override
  String get cloudBackupUrlSmbPlaceholder =>
      '例如：192.168.1.10 或 smb://192.168.1.10';

  @override
  String get cloudBackupRemoteDirPlaceholder => '例如：/VynodyBackups';

  @override
  String get cloudBackupRestoreSettings => '恢复设置项';

  @override
  String get cloudBackupRestoreLyrics => '恢复歌词';

  @override
  String get cloudBackupRestorePlaylists => '恢复歌单';

  @override
  String get cloudBackupDesktopOnly => '目前仅支持桌面端';

  @override
  String get cloudBackupNotConfigured => '未配置应用凭据';

  @override
  String get cloudBackupOAuthHint =>
      '点击「测试连接」会打开系统浏览器完成账号授权，授权令牌加密保存在本机；也可以直接保存，在首次备份或恢复时再授权。';

  @override
  String get aiPaletteSettingsGroup => 'AI 配色建议';

  @override
  String get aiPaletteModelTitle => '视觉识别模型';

  @override
  String get aiPaletteNotConfiguredStatus => '尚未配置可用模型';

  @override
  String get aiPaletteVisionModelHint =>
      '请选择支持图像识别的多模态模型；若已配置 AI 歌词服务商，可直接复用现有凭据。';

  @override
  String get aiPaletteConfigure => '配置';

  @override
  String get aiPaletteMenuAction => 'AI 配色建议';

  @override
  String get aiPaletteSuggestionTitle => 'AI 配色建议';

  @override
  String get aiPaletteNoCover => '当前曲目暂无可用封面，无法生成配色建议。';

  @override
  String get aiPaletteGenerating => '正在解析封面色彩与构图，构思暗调与亮调多套配色方案…';

  @override
  String get aiPaletteGenerateFailed => '配色方案生成失败';

  @override
  String get aiPalettePreviewHint => '点击下方方案可实时预览播放页背景效果，确认后点击「应用配色」保存。';

  @override
  String get aiPaletteMeshLabel => '流变背景（4 色）';

  @override
  String get aiPaletteBlendedLandscapeLabel => '融合封面 · 横屏';

  @override
  String get aiPaletteBlendedPortraitLabel => '融合封面 · 竖屏';

  @override
  String get aiPaletteApplyToSameAlbum => '同时应用至同专辑曲目';

  @override
  String get aiPaletteApplyScopeLabel => '应用范围';

  @override
  String get aiPaletteScopeMesh => '动态流变';

  @override
  String get aiPaletteScopeBlended => '融合封面';

  @override
  String get aiPaletteSchemePanelAction => '配色方案';

  @override
  String get aiPaletteSchemePanelTitle => '配色方案';

  @override
  String get aiPaletteSchemePanelHint =>
      '可分别为不同背景模式选择算法取色、手动自定义配色或已生成的 AI 配色，互不影响。';

  @override
  String get paletteSchemePanelHintNoAi => '可分别为不同背景模式选择算法取色或手动自定义配色，互不影响。';

  @override
  String get aiPaletteAlgorithmSchemeTitle => '算法配色';

  @override
  String get aiPaletteAlgorithmSchemeDesc => '依据封面主色调与边缘色彩自动提取';

  @override
  String get aiPaletteAiSchemeTitle => 'AI 配色';

  @override
  String get aiPaletteNotGeneratedForMode => '该背景模式尚未生成 AI 配色';

  @override
  String get aiPaletteGenerateNow => '立即生成';

  @override
  String get aiPaletteSchemeSwitchedSuccess => '已更新配色方案';

  @override
  String get aiPaletteToneDark => '暗调';

  @override
  String get aiPaletteToneBright => '亮调';

  @override
  String get aiPaletteToneDarkGroup => '暗调方案';

  @override
  String get aiPaletteToneBrightGroup => '亮调方案';

  @override
  String get aiPalettePrimaryBadge => '首选';

  @override
  String get aiPaletteAlternativeBadge => '备选';

  @override
  String aiPaletteSchemeSwitchedAlbum(int count) {
    return '已为同专辑 $count 首曲目更新配色方案';
  }

  @override
  String get aiPaletteRegenerate => '重新生成';

  @override
  String get aiPaletteApply => '应用配色';

  @override
  String get aiPaletteOverwriteConfirmTitle => '已有 AI 配色方案';

  @override
  String get aiPaletteOverwriteConfirmMessage =>
      '当前封面已保存 AI 配色方案。重新生成并在应用配色后，将覆盖原有 AI 配色方案；若仅预览后取消，原有方案仍会保留。';

  @override
  String get aiPaletteViewExistingAction => '查看已有配色';

  @override
  String get aiPaletteContinueGenerateAction => '继续生成';

  @override
  String get aiPaletteAppliedSuccess => '已应用所选 AI 配色方案';

  @override
  String aiPaletteAppliedToAlbum(int count) {
    return '已将所选 AI 配色方案应用至同专辑 $count 首曲目';
  }

  @override
  String get aiPaletteResetToDefault => '恢复默认取色';

  @override
  String get aiPaletteResetSuccess => '已恢复默认算法取色';

  @override
  String get aiPaletteResetFailed => '未能恢复默认取色，请确认封面文件可访问。';

  @override
  String get enableAiPaletteTitle => '启用 AI 配色建议';

  @override
  String get aiPaletteEnabledDescription =>
      '实验性功能。开启后可在播放页菜单与配色方案面板中使用视觉模型生成背景配色；不同模型审美差异较大且识图调用成本较高。';

  @override
  String get whatIsAiPaletteTitle => '什么是 AI 配色建议？';

  @override
  String get aiPaletteIntroDescription =>
      '当您对当前曲目的自动取色效果不满意时，AI 配色建议可将专辑封面与真实边缘采样色提交至视觉模型，一次生成深邃暗调与明快亮调两套流变背景及横竖屏融合封面方案，供您预览并择优应用。';

  @override
  String get paletteCustomSchemeTitle => '手动配色';

  @override
  String get paletteCustomSchemeDesc => '从封面取色或输入色号自定义背景色彩';

  @override
  String get paletteCustomNotConfigured => '该背景模式尚未自定义配色';

  @override
  String get paletteCustomPickAction => '手动取色';

  @override
  String get paletteCustomEditAction => '编辑配色';

  @override
  String get paletteCustomEditorTitle => '手动取色';

  @override
  String get paletteCustomCoverHint => '点击或拖动封面任意位置即可实时取色';

  @override
  String get paletteCustomNoCoverHint => '当前曲目暂无可用封面，可直接输入色号或使用色盘调色';

  @override
  String get paletteCustomHexLabel => '十六进制色号';

  @override
  String get paletteCustomHexInvalid => '请输入 6 位十六进制色号，例如 #1E293B';

  @override
  String get paletteCustomColorWheel => '色盘微调';

  @override
  String paletteCustomMeshSlot(int index) {
    return '流变色 $index';
  }

  @override
  String get paletteCustomNearColor => '近端底色';

  @override
  String get paletteCustomFarColor => '远端氛围色';

  @override
  String get paletteCustomConfirm => '使用此配色';

  @override
  String get syncMetadataToDeviceAction => '同步元数据至该设备';

  @override
  String metadataSyncDialogTitle(String deviceName) {
    return '同步元数据至 $deviceName';
  }

  @override
  String get metadataSyncScopeLyrics => '歌词与译文';

  @override
  String get metadataSyncScopePalettes => '封面配色方案';

  @override
  String get metadataSyncScopeArtwork => '自定义封面';

  @override
  String get metadataSyncScopeVideoCover => '视频封面';

  @override
  String metadataSyncScopeSummary(int count, String size) {
    return '$count 项 · 预计 $size';
  }

  @override
  String metadataSyncScopeSummaryWithBlobs(int count, int blobs, String size) {
    return '$count 项 · $blobs 个文件 · 预计 $size';
  }

  @override
  String get metadataSyncEmbeddedArtworkHint => '含内嵌原图待提取';

  @override
  String get metadataSyncEstimatedTotal => '预计传输总量';

  @override
  String get metadataSyncEstimateFootnote =>
      '预估值为本地候选上限，实际传输量在对端曲目匹配、冲突裁决与内容去重后会更小。';

  @override
  String get metadataSyncLegacyPeerHint =>
      '对端设备版本较低，暂不支持配色、封面与视频同步，已自动降级为仅同步歌词。';

  @override
  String get metadataSyncStartAction => '开始同步';

  @override
  String get incomingMetadataSyncTitle => '收到元数据同步请求';

  @override
  String incomingMetadataSyncFrom(String senderName, int count, String size) {
    return '$senderName 请求同步元数据（共 $count 项，预计上限 $size）';
  }

  @override
  String metadataSyncConflictTitle(String deviceName, int count) {
    return '与 $deviceName 存在 $count 项冲突';
  }

  @override
  String get metadataSyncConflictHint =>
      '请按类目选择处理方式，或展开列表逐条勾选（勾选表示以本机覆盖对端）。不同类目互不影响。';

  @override
  String metadataSyncConflictSelectedCount(int selected, int total) {
    return '覆盖 $selected/$total';
  }

  @override
  String get metadataSyncStrategySmart => '智能合并';

  @override
  String get metadataSyncStrategyOverwriteAll => '全部覆盖';

  @override
  String get metadataSyncStrategySkipAll => '全部跳过';

  @override
  String get metadataSyncConflictSenderTime => '本机';

  @override
  String get metadataSyncConflictLocalTime => '对端';

  @override
  String get metadataSyncConflictAbort => '中止同步';

  @override
  String get metadataSyncConflictContinue => '继续同步';

  @override
  String lanSyncMetadataReceived(int added, int updated, int skipped) {
    return '已接收元数据：新增 $added，更新 $updated，跳过 $skipped';
  }

  @override
  String lanSyncMetadataSent(int added, int updated, int skipped) {
    return '已同步元数据：新增 $added，更新 $updated，跳过 $skipped';
  }

  @override
  String get lanSyncResultFailed => '失败';

  @override
  String lanSyncResultFailedCount(int count) {
    return '其中 $count 项传输或校验失败';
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
    return '新增 $added · 更新 $updated · 跳过 $skipped · 未匹配 $missing · 多候选 $ambiguous · 失败 $failed';
  }

  @override
  String get searchSettingsHint => '搜索设置项';

  @override
  String get audioTransitionGroup => '播放过渡';

  @override
  String get windowsSectionDescription => '配置文件打开方式关联与开始菜单快捷方式等 Windows 系统集成项。';

  @override
  String get windowsSystemIntegrationGroup => '系统集成';

  @override
  String get resetOnboardingConfirmTitle => '重置新手引导';

  @override
  String get resetOnboardingConfirmContent => '确定要清除引导状态并立即返回首页重新展示新手引导吗？';

  @override
  String get onboardingAndGuideGroup => '引导与帮助';

  @override
  String get storageSectionDescription => '管理远程音频流缓存与本地波形缓存占用。';

  @override
  String get preloadLyricsAction => '预加载歌词';

  @override
  String get preloadLyricsShort => '预加载歌词';

  @override
  String get preloadLyricsDialogTitle => '预加载歌词';

  @override
  String get preloadingLyrics => '正在预加载歌词';

  @override
  String get lyricsPreheatLookupPhase => '检索中';

  @override
  String get lyricsPreheatLookupSource => '本地与在线歌词源';

  @override
  String get preloadLyricsUseAiFallback => '未找到歌词时使用 AI 生成';

  @override
  String get preloadLyricsGenerateTranslation => '同时生成歌词翻译';

  @override
  String preloadLyricsSummaryTotal(int count) {
    return '共 $count 首';
  }

  @override
  String preloadLyricsSummaryCached(int count) {
    return '已有缓存 $count 首';
  }

  @override
  String preloadLyricsSummaryMissing(int count) {
    return '待查找 $count 首';
  }

  @override
  String get preloadLyricsSkipHint => '已有歌词或对应语种译文的曲目将自动跳过，任务将在后台依次执行并可随时取消。';

  @override
  String get preloadLyricsAppendQueueHint => '当前已有预加载任务正在运行，新曲目将追加至后台队列。';

  @override
  String get preloadLyricsApiKeyMissingHint => '请先在歌词设置中配置对应模型的 API Key';

  @override
  String get preloadLyricsProRequiredHint => '需升级至 Pro 以使用 AI 能力';

  @override
  String get startPreloadLyrics => '开始预加载';

  @override
  String preloadLyricsCompletedSummary(
    int fetched,
    int generated,
    int translated,
    int skipped,
    int failed,
  ) {
    return '歌词预加载已完成：获取 $fetched 首，AI 生成 $generated 首，翻译 $translated 首，跳过 $skipped 首，失败 $failed 首。';
  }

  @override
  String preloadLyricsCancelledSummary(int processed, int total) {
    return '已取消歌词预加载（已完成 $processed / $total 首）。';
  }
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get vinylMount => '放上唱機';

  @override
  String get vinylBooklet => '歌詞冊';

  @override
  String get vinylOpenBooklet => '翻開歌詞冊';

  @override
  String get vinylLift => '抬針';

  @override
  String get vinylDrop => '落針';

  @override
  String get vinylAuto => '自動翻面';

  @override
  String get vinylEject => '取下唱片';

  @override
  String get vinylDeckHint => '拖曳唱頭選曲，橫滑唱片翻面，點曲名查看曲目';

  @override
  String get vinylSideEnd => '本面已播放完畢';

  @override
  String get vinylFailed => '播放失敗，請重新落針';

  @override
  String get vinylPower => '轉盤電源';

  @override
  String get vinylInspect => '檢視黑膠唱片';

  @override
  String get vinylUnwrap => '拆開封膜';

  @override
  String get vinylExtract => '抽出唱片';

  @override
  String get vinylReturn => '收回唱片';

  @override
  String get vinylFlip => '翻面';

  @override
  String get vinylSealedHint => '拖曳封套旋轉，向下拉動右側封條拆封';

  @override
  String get vinylOpenHint => '拖曳封套旋轉，向外抽出唱片';

  @override
  String get vinylSpinHint => '撥動唱片使其旋轉，拖曳空白處調整視角';

  @override
  String get appTitle => 'Vynody';

  @override
  String get alwaysOnTop => '置頂';

  @override
  String get backToRootDirectory => '回到根目錄';

  @override
  String get systemMediaLibrary => '系統媒體庫';

  @override
  String get scanningDirectory => '正在掃描目錄...';

  @override
  String filesDiscovered(Object count) {
    return '已發現 $count';
  }

  @override
  String filesFullyProcessed(Object count) {
    return '已完整處理 $count';
  }

  @override
  String get directoryAddedSuccess => '目錄新增成功';

  @override
  String get directoryAddedNoMusic => '目錄已新增，但未發現可播放的音訊檔案';

  @override
  String get selectDirectoryHint => '所選項目為單曲檔案，請選擇資料夾或點擊右上角「開啟」';

  @override
  String get scanDirectory => '媒體源';

  @override
  String get sort => '排序';

  @override
  String get addRootDirectory => '新增根目錄';

  @override
  String get addMediaSource => '新增媒體來源';

  @override
  String get goBack => '返回上一層';

  @override
  String get noMediaLibraryPermission => '未取得媒體庫存取權限';

  @override
  String get grantPermission => '授予權限';

  @override
  String get needPermissionToScan => '需授予權限以掃描本地音樂';

  @override
  String get rebuildTagDatabase => '重建標籤資料庫';

  @override
  String get rebuildDatabase => '重建資料庫';

  @override
  String get confirmRebuildDatabase =>
      '確定要手動重新整理所有歌曲的標籤資訊嗎？這可能需要一些時間來重新載入封面和中繼資料。';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '確定';

  @override
  String get rebuildingDatabase => '正在重建歌曲標籤資料庫...';

  @override
  String get sortBy => '排序方式';

  @override
  String get sortOnlyThisFolder => '僅此目錄';

  @override
  String get sortOrder => '排序順序';

  @override
  String get title => '標題';

  @override
  String get fileName => '檔案名稱';

  @override
  String get trackNumber => '曲目號碼';

  @override
  String get ascending => '遞增';

  @override
  String get descending => '遞減';

  @override
  String get sortOnlyThisFolderHint => '此目錄單獨使用上面的排序設定';

  @override
  String get sortFollowsGlobalHint => '此目錄跟隨全域排序設定';

  @override
  String get visualizerSettings => '播放頁設定';

  @override
  String get algorithm => '頻譜';

  @override
  String get appearance => '外觀';

  @override
  String get spectrumAppearanceGroup => '頻譜外觀';

  @override
  String get spectrumAdvancedOptions => '頻譜進階選項';

  @override
  String get resetAlgorithm => '重設演算法';

  @override
  String get resetAppearance => '重設外觀';

  @override
  String get smoothing => '平滑係數 (Smoothing)';

  @override
  String get gravity => '重力係數 (Gravity)';

  @override
  String get logScale => '對數縮放 (Log Scale)';

  @override
  String get contrast => '對比度 (Contrast)';

  @override
  String get normalization => '正規化 (Normalization)';

  @override
  String get multiplier => '增益 (Multiplier)';

  @override
  String get skipHighFrequency => '略過高頻';

  @override
  String get frequencyGroups => '頻率分組 (Frequency Groups)';

  @override
  String get aggregationMode => '聚合模式 (Aggregation Mode)';

  @override
  String get opacity => '不透明度 (Opacity)';

  @override
  String get enableGradient => '啟用漸層色';

  @override
  String get startColor => '起始顏色';

  @override
  String get endColor => '結束顏色';

  @override
  String get gradientRangeStop1 => '漸層範圍 Stop 1';

  @override
  String get gradientRangeStop2 => '漸層範圍 Stop 2';

  @override
  String get gradientRepeatMode => '漸層重複模式 (TileMode)';

  @override
  String get color => '顏色';

  @override
  String get followCoverColor => '跟隨封面變色';

  @override
  String get selectColor => '選擇顏色';

  @override
  String get volume => '音量';

  @override
  String get clearQueue => '清空佇列';

  @override
  String get confirmClearQueue => '確定要清空目前的佇列嗎？';

  @override
  String get queueCleared => '佇列已清空';

  @override
  String get locateCurrentSong => '定位目前播放';

  @override
  String get songNotInScannedFolders => '目前歌曲不在掃描的目錄中';

  @override
  String get remoteAlbumUnavailable => '無法定位到該歌曲的專輯，可能已被移除或伺服器無法使用';

  @override
  String get queue => '佇列';

  @override
  String get queueEmpty => '佇列為空';

  @override
  String selectedSongs(int count) {
    return '已選擇 $count 首';
  }

  @override
  String get unknownArtist => '未知藝術家';

  @override
  String deletedSongs(int count) {
    return '已刪除 $count 首歌曲';
  }

  @override
  String get delete => '刪除';

  @override
  String get createPlaylist => '建立播放清單';

  @override
  String get playlistName => '播放清單名稱';

  @override
  String get enterPlaylistName => '請輸入播放清單名稱';

  @override
  String get playlistNameExists => '播放清單名稱已存在';

  @override
  String get renamePlaylist => '重新命名播放清單';

  @override
  String get deletePlaylist => '刪除播放清單';

  @override
  String confirmDeletePlaylist(String name) {
    return '確定要刪除播放清單「$name」嗎？';
  }

  @override
  String get deletePlaylists => '刪除播放清單';

  @override
  String confirmDeletePlaylists(int count) {
    return '確定要刪除選取的 $count 個播放清單嗎？';
  }

  @override
  String playlistsDeleted(int count) {
    return '已刪除 $count 個播放清單';
  }

  @override
  String selectedPlaylistsCount(int count) {
    return '已選擇 $count 個播放清單';
  }

  @override
  String get batchDelete => '批次刪除';

  @override
  String get addToPlaylist => '新增到播放清單';

  @override
  String get selectAll => '全選';

  @override
  String get addToQueue => '新增到佇列';

  @override
  String get addedToQueue => '已新增到佇列';

  @override
  String songCount(int count) {
    return '$count 首歌曲';
  }

  @override
  String addedToPlaylist(int count, String playlist) {
    return '已新增 $count 首歌曲到 $playlist';
  }

  @override
  String get createNewList => '新增清單';

  @override
  String createdPlaylist(String name, int count) {
    return '已建立播放清單「$name」並新增 $count 首歌曲';
  }

  @override
  String get rename => '重新命名';

  @override
  String get playlist => '播放清單';

  @override
  String get mostPlayed => '最多播放';

  @override
  String get recentlyPlayed => '最近播放';

  @override
  String get recentlyAdded => '最近新增';

  @override
  String get recentlyReleased => '最新發佈';

  @override
  String get albums => '專輯';

  @override
  String get artists => '藝術家';

  @override
  String get mostPlayedDescription => '依有效播放次數排序';

  @override
  String get recentlyPlayedDescription => '依最近播放時間排序，包含未入庫檔案';

  @override
  String get recentlyAddedDescription => '依進入媒體庫的時間排序';

  @override
  String get allTime => '所有時間';

  @override
  String get pastWeek => '過去一週';

  @override
  String get pastMonth => '過去一個月';

  @override
  String get past90Days => '過去三個月';

  @override
  String get noPlayHistory => '還沒有播放記錄';

  @override
  String get noPlayHistoryInRange => '這個時間範圍內還沒有播放記錄';

  @override
  String get noRecentlyPlayedSongs => '暫無播放歷史記錄';

  @override
  String get noRecentlyPlayedInRange => '這個時間範圍內暫無播放歷史';

  @override
  String get noRecentlyAddedSongs => '媒體庫中還沒有歌曲';

  @override
  String get noRecentlyAddedInRange => '這個時間範圍內沒有新新增的歌曲';

  @override
  String get addedOn => '新增時間';

  @override
  String get externalSourceTag => '外部';

  @override
  String get lastPlayed => '最近播放';

  @override
  String playCountLabel(int count) {
    return '$count 次';
  }

  @override
  String get playAll => '播放全部';

  @override
  String get shufflePlay => '隨機播放';

  @override
  String get noAlbums => '還沒有可顯示的專輯';

  @override
  String get noArtists => '還沒有可顯示的藝術家';

  @override
  String get searchAlbums => '搜尋專輯或藝術家';

  @override
  String get searchArtists => '搜尋藝術家';

  @override
  String get albumSort => '排序';

  @override
  String get sortArtistAsc => '藝術家 A-Z';

  @override
  String get sortTitleAsc => '專輯名稱 A-Z';

  @override
  String get sortTrackCount => '歌曲數量';

  @override
  String get sortDuration => '總時長';

  @override
  String get sortRecentAdded => '最近新增';

  @override
  String get sortAscending => '遞增';

  @override
  String get sortDescending => '遞減';

  @override
  String get playNext => '下一首播放';

  @override
  String get addToFavorites => '加入收藏';

  @override
  String get removeFromFavorites => '取消收藏';

  @override
  String get addToLocalFavorites => '本地最愛';

  @override
  String get addToCloudFavorites => '雲端最愛';

  @override
  String get batchAddedToCloudFavorites => '已加入雲端最愛';

  @override
  String get batchAddedToLocalFavorites => '已加入本地最愛';

  @override
  String get viewAlbumDetails => '檢視專輯詳情';

  @override
  String get viewArtistDetails => '檢視藝術家詳情';

  @override
  String get openFileLocation => '開啟檔案所在位置';

  @override
  String get copyAlbumTitle => '複製專輯名稱';

  @override
  String get copyArtistName => '複製藝術家名稱';

  @override
  String albumCount(int count) {
    return '$count 張專輯';
  }

  @override
  String playlistCount(int count) {
    return '$count 個播放列表';
  }

  @override
  String get emptyList => '清單為空';

  @override
  String get dragToAddMusic => '拖入檔案或資料夾以新增音樂';

  @override
  String get unknownAlbum => '未知專輯';

  @override
  String get managePlaylists => '管理播放清單';

  @override
  String get createNewPlaylist => '建立新的播放清單';

  @override
  String get defaultList => '預設清單';

  @override
  String get playbackMode => '播放模式';

  @override
  String get playbackOptions => '播放選項';

  @override
  String get setVisualizerDisplay => '設定頻譜顯示';

  @override
  String get noPlaybackContent => '目前沒有播放內容';

  @override
  String get file => '檔案';

  @override
  String get play => '播放';

  @override
  String get list => '媒體庫';

  @override
  String get queueTab => '佇列';

  @override
  String get more => '更多';

  @override
  String get settings => '設定';

  @override
  String get themeMode => '主題';

  @override
  String get themeModeSystem => '跟隨系統';

  @override
  String get themeModeLight => '亮色';

  @override
  String get themeModeDark => '暗色';

  @override
  String get iconStyle => '圖示風格';

  @override
  String get iconStyleDesktop => '桌面版';

  @override
  String get iconStyleMobile => '行動版';

  @override
  String get themeColor => '主題色';

  @override
  String get customThemeColor => '自訂主題色';

  @override
  String get themeColorMikuTeal => '初音綠';

  @override
  String get themeColorClassicBlue => '經典藍';

  @override
  String get themeColorIrisPurple => '鳶尾紫';

  @override
  String get themeColorViolet => '羅蘭紫';

  @override
  String get themeColorSakuraPink => '櫻花粉';

  @override
  String get themeColorCoralOrange => '珊瑚橙';

  @override
  String get themeColorAmberGold => '琥珀黃';

  @override
  String get themeColorForestGreen => '森林綠';

  @override
  String get themeColorAuroraCyan => '極光青';

  @override
  String get themeColorCrimsonRed => '熱情紅';

  @override
  String get themeColorSlateGrey => '典雅灰';

  @override
  String get immersiveTabBar => '沉浸式導覽列';

  @override
  String get immersiveTabBarDescription => '進入播放頁時隱藏底部導覽列，釋放底部空間';

  @override
  String get collapseButtonsInLandscapeLyrics => '進入橫屏歌詞模式後收起按鈕';

  @override
  String get collapseButtonsInLandscapeLyricsDescription =>
      '進入橫屏歌詞模式時收起 7 按鈕列、標題左對齊並在右側顯示快捷按鈕';

  @override
  String get expandPortraitLyricsControlsOnScroll => '直向歌詞滾動展開播放控制元件';

  @override
  String get expandPortraitLyricsControlsOnScrollDescription =>
      '在直向歌詞模式下滾動歌詞時自動展開底部播放控制元件與進度條';

  @override
  String get floatingDockScrollCollapse => '懸浮欄隨捲動收起';

  @override
  String get floatingDockScrollCollapseDescription =>
      '向下捲動清單時自動收攏懸浮欄，僅保留單行迷你播放器；向上捲動或回到清單頂部、底部時自動展開。關閉後懸浮欄不再收起，始終保持完整展開。';

  @override
  String get sampleStride => '取樣步長';

  @override
  String get sampleStrideDescription => '值越大掃描越快但波形精度越低（預設：4）';

  @override
  String get waveformSegments => '波形分段';

  @override
  String get waveformSegmentsDescription => '要顯示的波形柱數量（預設：80）';

  @override
  String get showDeveloperOptions => '顯示開發人員選項';

  @override
  String get playbackBackground => '播放頁背景';

  @override
  String get playbackRadialGradient => '中心暗色漸層';

  @override
  String get blurIntensity => '模糊強度';

  @override
  String get blurredArtwork => '模糊封面（預設）';

  @override
  String get dynamicMesh => '動態流變';

  @override
  String get dynamicMeshV2 => '動態流變 v2';

  @override
  String get meshFlowEdgeStyle => '流變邊緣風格';

  @override
  String get meshFlowEdgeStyleRandom => '隨機交替';

  @override
  String get meshFlowEdgeStyleSoft => '柔和彌散';

  @override
  String get meshFlowEdgeStyleSharp => '稜角光刃';

  @override
  String get solidColor => '純色';

  @override
  String get customImage => '自訂圖片';

  @override
  String get blendedArtwork => '融合封面';

  @override
  String get blendedArtworkRequirementHint =>
      '在桌面端橫置寬螢幕視窗或行動端全螢幕非分割畫面的寬比例螢幕上生效，其餘視窗形態下自動回退為模糊封面。';

  @override
  String get presetColors => '預設顏色';

  @override
  String get customColor => '自訂顏色';

  @override
  String get uploadImage => '選擇圖片';

  @override
  String get normalOpacity => '一般暗色層不透明度';

  @override
  String get autoDarkLayer => '自適應暗色層';

  @override
  String get autoDarkLayerDesc => '根據背景色彩亮度自動調節暗色層，深暗畫面自動去除遮罩';

  @override
  String get lyricsOpacity => '歌詞暗色層不透明度';

  @override
  String get chooseImageError => '選擇圖片失敗';

  @override
  String get noImageSelected => '未選擇圖片';

  @override
  String get unknown => '未知';

  @override
  String get playlistModeSingle => '單曲播放';

  @override
  String get playlistModeSingleLoop => '單曲循環';

  @override
  String get playlistModeQueue => '播放清單';

  @override
  String get playlistModeQueueLoop => '清單循環';

  @override
  String get playlistModeAutoQueueLoop => '自動清單循環';

  @override
  String get visualizer => '視覺化';

  @override
  String get previous => '上一首';

  @override
  String get next => '下一首';

  @override
  String get pause => '暫停';

  @override
  String get autoMode => '自動模式';

  @override
  String get advancedOptions => '進階選項';

  @override
  String get spectrumQuantity => '頻譜數量';

  @override
  String get speed => '速度';

  @override
  String get quantityHigh => '多';

  @override
  String get quantityMedium => '中';

  @override
  String get quantityLow => '少';

  @override
  String get speedFast => '快';

  @override
  String get speedMedium => '中';

  @override
  String get speedSlow => '慢';

  @override
  String get portraitFrequencyGroups => '直向頻譜數量';

  @override
  String get landscapeFrequencyGroups => '橫向頻譜數量';

  @override
  String get portraitGap => '直向頻譜間距';

  @override
  String get landscapeGap => '橫向頻譜間距';

  @override
  String get enableWaveformProgressBar => '啟用波形進度列';

  @override
  String get enableWaveformProgressBarDescription => '使用整首歌曲的波形圖代替標準滑桿';

  @override
  String get playbackElementsGroup => '介面元素';

  @override
  String get progressBarStyle => '進度列樣式';

  @override
  String get progressBarStyleDescription => '選擇播放進度列的顯示樣式';

  @override
  String get progressBarStyleStandard => '標準滑桿';

  @override
  String get progressBarStyleFullWaveform => '全景靜態波形';

  @override
  String get progressBarStyleScrollingWaveform => '居中滾動波形';

  @override
  String get showPlaybackAudioInfo => '顯示音訊規格資訊';

  @override
  String get showPlaybackAudioInfoDescription => '在播放控制下方顯示音訊格式、取樣率和位元率等詳細資訊';

  @override
  String get showSongRating => '顯示歌曲評分';

  @override
  String get showSongRatingDescription => '在播放頁封面左下角顯示五星評分元件';

  @override
  String get playbackCoverDisplayMode => '封面展示模式';

  @override
  String get playbackCoverDisplayModeDescription => '選擇非 1:1 比例封面在輪播區域的適配方式';

  @override
  String get playbackCoverDisplayModeContain => '完整展示';

  @override
  String get playbackCoverDisplayModeCover => '置中裁切';

  @override
  String get topDragHandleSectionTitle => '頂部指示條';

  @override
  String get showPlaybackTopDragHandle => '顯示頂部拖拽橫條';

  @override
  String get showPlaybackTopDragHandleDescription => '在播放頁頂部顯示下拉收起指示條';

  @override
  String get playbackStatusBarMode => '播放頁狀態列';

  @override
  String get playbackStatusBarModeDescription => '控制進入播放頁時行動裝置頂部狀態列的顯示方式';

  @override
  String get playbackStatusBarLandscapeOnly => '僅橫向隱藏';

  @override
  String get playbackStatusBarAlwaysHide => '始終隱藏';

  @override
  String get playbackStatusBarAlwaysShow => '始終顯示';

  @override
  String get waveformLongPressSeekSpeed => '長按波形快進速度';

  @override
  String get waveformLongPressSeekSpeedDescription => '長按滾動波形進度條時快進的播放速度（×）';

  @override
  String get enableWaveformLongPressSeek => '啟用長按波形快進';

  @override
  String get enableWaveformLongPressSeekDescription => '長按滾動波形進度條啟用快進播放';

  @override
  String get clearWaveformCache => '清除全曲波形快取';

  @override
  String get clearWaveformCacheDescription => '清空資料庫中已快取的歌曲波形資料並重新擷取';

  @override
  String get waveformCacheCleared => '已清除全曲波形快取';

  @override
  String get storageAndCache => '儲存與快取';

  @override
  String get remoteAudioCache => '遠端音訊快取';

  @override
  String get remoteAudioCacheDescription => 'Navidrome 與 WebDAV 線上播放及預取的本機歌曲快取';

  @override
  String get remoteCacheLimit => '遠端快取容量上限';

  @override
  String get remotePrefetchCount => '遠端歌曲預載入數量';

  @override
  String get remotePrefetchCountDescription => '在背景預先下載播放佇列中的後續遠端歌曲，實現切歌秒開';

  @override
  String get clearRemoteCache => '清除遠端音訊快取';

  @override
  String get remoteCacheCleared => '遠端音訊快取已清除';

  @override
  String get unlimited => '無限制';

  @override
  String get off => '關閉';

  @override
  String get randomMode => '隨機模式';

  @override
  String get randomHistory => '隨機歷史';

  @override
  String get randomRange => '隨機範圍';

  @override
  String get randomMethod => '隨機方式';

  @override
  String get currentQueue => '目前佇列';

  @override
  String get globalRange => '全域（包含所有清單歌曲）';

  @override
  String get completeRandom => '完全隨機';

  @override
  String get shuffleRandom => '洗牌隨機';

  @override
  String get randomQueue => '隨機佇列';

  @override
  String get notSelected => '未選擇音樂';

  @override
  String get saveTagsToFile => '儲存標籤至檔案';

  @override
  String get saveCurrentTagsToFile => '儲存目前歌曲標籤至檔案';

  @override
  String get saveQueueTagsToFile => '儲存佇列中所有標籤至檔案';

  @override
  String get tagsSaved => '標籤儲存成功';

  @override
  String tagsSavedCount(Object count) {
    return '標籤已儲存（$count 首）';
  }

  @override
  String get tagsSaveFailed => '儲存標籤失敗';

  @override
  String tagsSaveFailedCount(Object count) {
    return '$count 首儲存失敗';
  }

  @override
  String unsupportedFormat(Object count) {
    return '$count 首歌曲的格式不支援寫入標籤';
  }

  @override
  String get unsupportedFormatSingle => '此格式不支援寫入標籤';

  @override
  String get savingTags => '正在儲存標籤...';

  @override
  String get noModifiedTagsToSave => '沒有需要儲存的已修改標籤';

  @override
  String get clearPlaylist => '清空清單';

  @override
  String confirmClearPlaylist(String name) {
    return '確定要清空播放清單\"$name\"中的所有歌曲嗎？';
  }

  @override
  String get copyTitle => '複製標題';

  @override
  String get transcodeAction => '轉碼';

  @override
  String get transcodeSectionTitle => '音訊轉碼';

  @override
  String get transcodeSectionDescription => '設定預設輸出格式與品質預設值。';

  @override
  String get transcodeDefaultFormat => '預設輸出格式';

  @override
  String get transcodeDefaultQuality => '預設品質設定';

  @override
  String get transcodeTitle => '音訊轉碼';

  @override
  String transcodeSongCount(int count) {
    return '$count 首歌曲';
  }

  @override
  String transcodeCompletedCount(int count) {
    return '已完成 $count 個轉碼任務';
  }

  @override
  String transcodeCompletedWithFailures(int success, int total, int failed) {
    return '已完成 $success/$total 個轉碼任務，失敗 $failed 個';
  }

  @override
  String get transcodeFailedGeneric => '轉碼失敗';

  @override
  String get transcodePreparing => '正在準備轉碼...';

  @override
  String transcodeProgress(int current, int total) {
    return '正在轉碼 $current/$total';
  }

  @override
  String get transcoding => '轉碼中...';

  @override
  String get startTranscode => '開始轉碼';

  @override
  String transcodeEngine(Object engine) {
    return '引擎：$engine';
  }

  @override
  String get transcodeUsingSystemFfmpeg => '使用系統 PATH 中的 ffmpeg。';

  @override
  String transcodeUsingCustomFfmpeg(Object path) {
    return '使用自訂 ffmpeg：$path';
  }

  @override
  String get transcodeFormat => '輸出格式';

  @override
  String get transcodeQualityPreset => '品質預設值';

  @override
  String get transcodeQualityLow => '低';

  @override
  String get transcodeQualityMedium => '中';

  @override
  String get transcodeQualityHigh => '高';

  @override
  String get transcodeQualityExtreme => '最高';

  @override
  String get transcodeLosslessPresetHint => '目前的無損格式不使用品質檔位和位元率控制模式。';

  @override
  String get transcodeAdvancedOptions => '進階選項';

  @override
  String get transcodeAdvancedCustomized => '進階參數已被手動修改';

  @override
  String get transcodeAdvancedFollowingPreset => '進階參數跟隨目前預設值';

  @override
  String get transcodeLosslessAdvancedHint => '目前的無損格式僅保留與來源檔案相關的進階選項。';

  @override
  String get transcodeBitRateInvalid => '請輸入有效的位元率';

  @override
  String get transcodeBitRate => '位元率';

  @override
  String get transcodeBitRateMode => '位元率控制模式';

  @override
  String get transcodeEncodingEngine => '編碼引擎';

  @override
  String get transcodeSystemEncoder => 'Media3（系統）';

  @override
  String get transcodeFfmpegRustEncoder => 'FFmpeg（Rust）';

  @override
  String get transcodeAacEncoder => 'AAC 編碼器';

  @override
  String get transcodeSampleRate => '取樣率';

  @override
  String get transcodeChannels => '聲道';

  @override
  String get transcodeResetToPreset => '重設為目前預設值';

  @override
  String get transcodeResetLosslessOptions => '重設無損選項';

  @override
  String get transcodeOutputDirectory => '輸出目錄';

  @override
  String get transcodeOutputPreview => '預覽';

  @override
  String get transcodeChooseDirectory => '選擇目錄';

  @override
  String get transcodeUseSourceDirectory => '使用來源檔案目錄';

  @override
  String get transcodeKeepSource => '保留來源檔案';

  @override
  String get transcodeMono => '單聲道';

  @override
  String get transcodeStereo => '雙聲道';

  @override
  String get openFolderLocation => '開啟資料夾所在位置';

  @override
  String get songTagsSavedToSourceFileAndApp => '歌曲標籤已儲存至來源檔案和 App';

  @override
  String get songTagsSavedToApp => '歌曲標籤已儲存至 App';

  @override
  String get durationZero => '0:00';

  @override
  String get generateLyrics => '生成歌詞';

  @override
  String get generateTimeline => '生成時間軸';

  @override
  String get convertToKaraoke => '轉換為逐字歌詞';

  @override
  String get queueGenerateLyrics => '排隊生成';

  @override
  String get pauseAutoScroll => '暫停自動捲動';

  @override
  String get resumeAutoScroll => '恢復自動捲動';

  @override
  String get returnToCurrentLine => '回到當前行';

  @override
  String get translateLyrics => '翻譯歌詞';

  @override
  String get switchTranslationLanguage => '切換翻譯語言';

  @override
  String get translateToOtherLanguage => '翻譯成其他語言…';

  @override
  String get translationFollowGlobalSetting => '跟隨全域設定';

  @override
  String get clearLyricsCache => '清除目前歌詞快取';

  @override
  String get clearTranslationCache => '清除目前翻譯快取';

  @override
  String get requery => '重新查詢';

  @override
  String get sleepTimerTitle => '睡眠定時器';

  @override
  String get sleepTimerDescription => '選擇倒數計時，時間到後會暫停播放。';

  @override
  String get sleepTimerRunningTitle => '睡眠定時器執行中';

  @override
  String get sleepTimerRunningDescription => '倒數結束後會自動暫停目前播放。';

  @override
  String get sleepTimerStopAfterCurrentSong => '播放完最後一首歌曲後停止';

  @override
  String get remainingTime => '剩餘時間';

  @override
  String get startCountdown => '開始倒數';

  @override
  String get end => '結束';

  @override
  String get equalizer => '等化器';

  @override
  String get equalizerEnabledStatus => '已啟用高保真調整';

  @override
  String get equalizerDisabledStatus => '已停用';

  @override
  String get eqPresetFlat => '原聲平直';

  @override
  String get eqPresetPop => '流行';

  @override
  String get eqPresetRock => '搖滾';

  @override
  String get eqPresetVocal => '清亮人聲';

  @override
  String get eqPresetBassBoost => '重低音';

  @override
  String get eqPresetElectronic => '電子';

  @override
  String get eqPresetJazz => '爵士';

  @override
  String get eqPresetClassical => '古典';

  @override
  String get eqPresetAcoustic => '柔和原聲';

  @override
  String get eqPresetDance => '舞曲';

  @override
  String get eqPresetHifi => 'Hi-Fi';

  @override
  String get eqPresets => '等化器預設';

  @override
  String get customPresets => '自訂預設';

  @override
  String get builtInPresets => '官方預設';

  @override
  String get saveAsPreset => '儲存為預設';

  @override
  String get saveCurrentAsPreset => '儲存目前效果為新預設';

  @override
  String get enterPresetName => '請輸入預設名稱';

  @override
  String get presetName => '預設名稱';

  @override
  String get presetNameAlreadyExists => '預設名稱已存在';

  @override
  String get presetNameCannotBeEmpty => '預設名稱不能為空';

  @override
  String get presetSaved => '預設已儲存';

  @override
  String get updatePreset => '更新預設';

  @override
  String get presetUpdated => '預設已更新';

  @override
  String get renamePreset => '重命名預設';

  @override
  String get presetRenamed => '預設已重命名';

  @override
  String get saveAsNewPreset => '另存為新預設';

  @override
  String get updateWithCurrentSettings => '用目前效果覆蓋';

  @override
  String get modified => '已修改';

  @override
  String get deletePreset => '刪除預設';

  @override
  String get deletePresetConfirm => '確定要刪除該預設嗎？';

  @override
  String get custom => '自訂';

  @override
  String get noCustomPresets => '暫無自訂預設';

  @override
  String get savePresetPrompt => '儲存目前調節的 EQ 頻段增益、低音增強和前置增益';

  @override
  String get effects => '音效';

  @override
  String get playbackSpeed => '播放速度';

  @override
  String get playbackSpeedLimit5x => '5倍速上限';

  @override
  String get normal => '正常';

  @override
  String get bassBoost => '低音增強';

  @override
  String get preampGain => '前置增益';

  @override
  String get reset => '重設';

  @override
  String get close => '關閉';

  @override
  String get timelineAdjustmentTitle => '手動調整時間軸';

  @override
  String get timelineAdjustmentDescription => '向右拖曳會讓歌詞整體延後，向左拖曳會讓歌詞整體提前。';

  @override
  String timelineOffsetEarlier(Object seconds) {
    return '提前 $seconds 秒';
  }

  @override
  String timelineOffsetLater(Object seconds) {
    return '延後 $seconds 秒';
  }

  @override
  String get timelineOffsetCurrent => '目前偏移：0.0 秒';

  @override
  String get timelineMaxRangeLabel => '最大範圍（秒）';

  @override
  String get timelineApplyToLyrics => '儲存至歌詞';

  @override
  String get timelineAppliedToLyrics => '已將偏移寫入歌詞並重設為 0';

  @override
  String get enterAcoustidApiKeyTitle => '填寫 AcoustID API Key';

  @override
  String get acoustidApiKeyDescription => '用於音訊指紋辨識。留空後會恢復使用應用程式內建的預設 key。';

  @override
  String get acoustidApiKeyHint => '貼上你的 AcoustID API Key';

  @override
  String get apiKey => 'API Key';

  @override
  String get save => '儲存';

  @override
  String get enterLyricsTitle => '填寫歌詞';

  @override
  String get lyricsInputHint => '在這裡貼上或輸入歌詞，支援多行文字';

  @override
  String get enterGoogleAiStudioApiKeyTitle => '填寫 Google AI Studio API Key';

  @override
  String get googleAiStudioApiKeyDescription =>
      '用於 Google AI Studio 的歌詞生成、時間軸生成和翻譯。';

  @override
  String get pasteGoogleAiStudioApiKey => '貼上 Google AI Studio API Key';

  @override
  String get enterOpenRouterApiKeyTitle => '填寫 OpenRouter API Key';

  @override
  String get openRouterApiKeyDescription => '用於 OpenRouter 歌詞生成、時間軸生成和歌詞翻譯。';

  @override
  String get pasteOpenRouterApiKey => '貼上 OpenRouter API Key';

  @override
  String get enterGeminiApiKeyTitle => '填寫 Gemini API Key';

  @override
  String get geminiApiKeyDescription => '用於歌詞翻譯。';

  @override
  String get pasteGeminiApiKey => '貼上 Gemini API Key';

  @override
  String get testConnection => '測試連線';

  @override
  String get enterApiKey => '請輸入 API key。';

  @override
  String get testingConnection => '正在測試連線...';

  @override
  String get getKey => '取得 key';

  @override
  String get editTagsAction => '編輯標籤';

  @override
  String get editSongTagsTitle => '編輯歌曲標籤';

  @override
  String get changeArtwork => '更換封面';

  @override
  String get chooseFromPhotos => '從相簿選取';

  @override
  String get chooseFromFiles => '從檔案選取';

  @override
  String get clearArtwork => '清除封面';

  @override
  String get exportArtwork => '匯出封面';

  @override
  String get exportArtworkSuccess => '封面已成功匯出';

  @override
  String get exportArtworkFailed => '匯出封面失敗';

  @override
  String get importArtwork => '匯入封面';

  @override
  String get importArtworkSuccess => '封面已成功匯入';

  @override
  String get importArtworkFailed => '匯入封面失敗';

  @override
  String get editSongTagsDescription => '修改後會寫回來源檔案；目前格式無法寫入時自動儲存到 App。';

  @override
  String get artistLabel => '藝術家';

  @override
  String get albumArtistLabel => '專輯藝術家';

  @override
  String get albumLabel => '專輯';

  @override
  String get trackNumberLabel => '曲目號碼';

  @override
  String get trackNumberMustBeInteger => '曲目號碼必須是整數';

  @override
  String get genreLabel => '流派';

  @override
  String get yearLabel => '年份';

  @override
  String get yearMustBeInteger => '年份必須是整數';

  @override
  String get genresSeparatorHint => '多個流派用逗號分隔';

  @override
  String get leaveBlankKeepsCurrentValue => '留空則清空該項';

  @override
  String get currentFileFormatCannotWriteBack => '目前檔案格式不支援寫回來源檔案，只能儲存到 App。';

  @override
  String get leaveBlankDoesNotClearOriginalValue => '提示：留空會清空對應標籤的值。';

  @override
  String get saveToApp => '儲存到 App';

  @override
  String get saveToSourceFileAndApp => '儲存到來源檔案和 App';

  @override
  String get saveToSourceFileFailed => '儲存到來源檔案失敗，請確認檔案格式支援寫入且檔案未被佔用';

  @override
  String get fileOccupiedByOtherApp => '檔案被其他 App 佔用，無法寫入';

  @override
  String get saveFailed => '儲存失敗，請稍後重試';

  @override
  String get batchEditSongTagsTitle => '批量編輯歌曲標籤';

  @override
  String get batchEditSongTagsDescription =>
      '修改後會寫回來源檔案；目前格式無法寫入時自動儲存到 App。值為 <keep> 的欄位將保持原值。';

  @override
  String get keepFieldHint => '提示：值為 <keep> 的屬性將保留每首歌曲的原值';

  @override
  String get multipleArtworkKeep => '保留各歌曲原封面';

  @override
  String tagSavePartiallyWritten(int written, int appOnly) {
    return '已將 $written 首寫回來源檔案，$appOnly 首僅儲存到 App';
  }

  @override
  String batchSongTagsSavedToApp(int count) {
    return '已將 $count 首歌曲標籤儲存到 App';
  }

  @override
  String batchSongTagsSavedToSourceFileAndApp(int count) {
    return '已將 $count 首歌曲標籤儲存到來源檔案和 App';
  }

  @override
  String apiKeySaved(Object provider) {
    return '$provider API Key 已儲存';
  }

  @override
  String get apiKeySavedAcoustid => 'AcoustID API Key 已儲存';

  @override
  String get generalSectionTitle => '介面與行為';

  @override
  String get generalSectionDescription => '設定軟體的介面外觀、播放互動以及視窗與系統行為。';

  @override
  String get uiAppearanceGroup => '外觀與顯示';

  @override
  String get playbackBehaviorGroup => '播放與互動行為';

  @override
  String get systemWindowBehaviorGroup => '視窗與系統行為';

  @override
  String get interfaceLanguage => '介面語言';

  @override
  String get interfaceLanguageDescription => '選擇軟體的介面顯示語言。';

  @override
  String get scanSectionTitle => '掃描';

  @override
  String get scanSectionDescription => '這些選項會控制媒體庫掃描如何處理音訊檔案。';

  @override
  String get skipShortAudioDuringScan => '掃描時略過短音訊';

  @override
  String get skipShortAudioDuringScanDescription => '短於閾值的音訊不會加入媒體庫。';

  @override
  String get shortAudioScanThreshold => '短音訊閾值';

  @override
  String get shortAudioScanThresholdDescription => '短於此時長的檔案會被略過。';

  @override
  String shortAudioScanThresholdValue(Object seconds) {
    return '$seconds 秒';
  }

  @override
  String get shortcutSettingsTitle => '自訂快捷鍵';

  @override
  String get shortcutSettingsDescription => '點選後可以為播放器操作重新錄製快捷鍵並儲存。';

  @override
  String get shortcutPhysicalKeyboardHint => '快速鍵適用於外接實體鍵盤（如藍牙鍵盤、巧控鍵盤）。';

  @override
  String get edit => '編輯';

  @override
  String get done => '完成';

  @override
  String get lyricsSectionTitle => '歌詞';

  @override
  String get lyricsSectionDescription => '設定歌詞顯示、桌面歌詞、儲存方式、備份及 AI 歌詞服務。';

  @override
  String get lyricsTranslationTargetLanguageLabel => '翻譯目標語言';

  @override
  String get lyricsTranslationTargetLanguageDescription => '預設跟隨系統語言，也可以單獨指定。';

  @override
  String get lyricsSaveMethodLabel => '歌詞儲存位置';

  @override
  String get lyricsSaveMethodDescription => '選擇將歌詞寫入檔案時的儲存位置。';

  @override
  String get lyricsSaveMethodOriginal => '原處';

  @override
  String get lyricsSaveMethodEmbedded => '內嵌';

  @override
  String get lyricsSaveMethodLrcFile => 'LRC 檔案';

  @override
  String get lyricsStyleLabel => '歌詞面板樣式';

  @override
  String get lyricsStyleDescription => '選擇歌詞面板的展示和互動樣式。';

  @override
  String get lyricsStyleTraditional => '傳統捲動';

  @override
  String get lyricsStyleApple => '逐行聚焦';

  @override
  String get lyricsLatinFontLabel => '歌詞英文字體';

  @override
  String get lyricsLatinFontDescription => '設定歌詞中西文字元及數字的顯示字體。';

  @override
  String get lyricsCjkFontLabel => '歌詞中文字體';

  @override
  String get lyricsCjkFontDescription => '設定歌詞中中文字元的顯示字體。';

  @override
  String get customFontOption => '自訂字體...';

  @override
  String get customFontDialogTitle => '輸入字體名稱';

  @override
  String get customFontDialogHint => '例如: 霞鶩文楷 / Inter / Fira Code';

  @override
  String get selectLyricsFont => '選擇歌詞字體';

  @override
  String get systemFonts => '系統字體';

  @override
  String get recommendedFonts => '推薦預設';

  @override
  String get cjkFonts => '中文字體';

  @override
  String get latinFonts => '西文字體';

  @override
  String get allFonts => '全部字體';

  @override
  String get searchFontHint => '搜尋字體名稱或別名...';

  @override
  String get lyricsFontPreview => '字體效果預覽';

  @override
  String get defaultFontOption => '預設（跟隨系統）';

  @override
  String get importFontFile => '匯入字體檔案';

  @override
  String get importedFonts => '已匯入字體';

  @override
  String get noImportedFontsHint => '暫無匯入字體，點擊下方按鈕匯入本地 .ttf / .otf 字體檔案';

  @override
  String deleteFontConfirm(String name) {
    return '確定刪除字體 \"$name\" 嗎？';
  }

  @override
  String get fontImportSuccess => '字體匯入成功';

  @override
  String get fontImportFailed => '字體匯入失敗';

  @override
  String get resumeLyricsSync => '恢復歌詞同步';

  @override
  String get followSystemLanguage => '跟隨系統';

  @override
  String get autoSwitchLyricsProvider => '自動切換歌詞供應商';

  @override
  String get autoSwitchLyricsProviderEnabledDesc =>
      '開啟後會先請求 Google AI Studio；主要模型和備用模型都因 429 或 5xx 失敗時，再自動切換到 OpenRouter 繼續請求。';

  @override
  String get autoSwitchLyricsProviderDisabledDesc =>
      '請先同時填寫 Google AI Studio 和 OpenRouter 的 API Key，才可以開啟自動切換。';

  @override
  String get lyricsAiProviderTitle => '歌詞生成 AI 提供方';

  @override
  String get lyricsAiProviderDescription =>
      '這裡只影響歌詞生成和時間軸生成。翻譯始終使用 Google AI Studio。';

  @override
  String get googleAiStudioApiKeySaved => 'Google AI Studio API Key 已儲存';

  @override
  String get googleAiStudioApiKeyMissing =>
      '目前未儲存 Google AI Studio key，歌詞生成和時間軸生成會先彈窗提示。';

  @override
  String get openRouterApiKeySaved => 'OpenRouter API Key 已儲存';

  @override
  String get openRouterApiKeyMissing =>
      '目前未儲存 OpenRouter key，歌詞生成和時間軸生成會先彈窗提示。';

  @override
  String get apiKeySavedStatus => '已儲存';

  @override
  String get apiKeyMissingStatus => '未填寫';

  @override
  String get platformApiKeysSectionTitle => '平台 API Key';

  @override
  String get fill => '填寫';

  @override
  String get modify => '修改';

  @override
  String get geminiModelsSectionTitle => '選擇模型';

  @override
  String get geminiModelsSectionDescription =>
      '這些模型會用於 Google AI Studio 的歌詞生成、時間軸生成以及歌詞翻譯。';

  @override
  String get primaryModelLabel => '主要模型';

  @override
  String get backupModelLabel => '備用模型';

  @override
  String get translationModelLabel => '翻譯模型';

  @override
  String get fetching => '取得中...';

  @override
  String get fetchModelList => '取得模型清單';

  @override
  String get restoreDefault => '恢復預設';

  @override
  String get acoustidSectionTitle => '聽歌辨識';

  @override
  String get acoustidApiKeyTitle => 'AcoustID API Key';

  @override
  String get acoustidApiKeyHelp => 'AcoustID 用於聽歌辨識，建議使用你自己的 API Key。';

  @override
  String get acoustidApiKeySaved => 'AcoustID API Key 已儲存';

  @override
  String get acoustidApiKeyDefault => '目前使用應用程式內建的預設 key，建議申請你自己的 key 後替換。';

  @override
  String get applyForApiKey =>
      '申請 API key: https://acoustid.org/new-application';

  @override
  String get queueTabBarFavoriteAdded => '已加入收藏';

  @override
  String get queueTabBarFavoriteRemoved => '已取消收藏';

  @override
  String get tagCompletion => '歌曲標籤補全';

  @override
  String get tagCompletionDescription => '根據 AcoustID 和 MusicBrainz 結果比對標籤';

  @override
  String get goToSettings => '前往設定';

  @override
  String get searchReleaseTitles => '搜尋 release 標題';

  @override
  String get closeSearch => '關閉搜尋';

  @override
  String get refreshResults => '重新整理結果';

  @override
  String get filterMusicBrainzReleaseTitle => '篩選 MusicBrainz release 標題';

  @override
  String get clearSearch => '清空搜尋';

  @override
  String get localTitle => '本地標題';

  @override
  String get queryConditions => '查詢條件';

  @override
  String get musicBrainzLoading => '正在查詢 MusicBrainz';

  @override
  String get musicBrainzLoadingWithResults => '現有結果會先保留在面板裡';

  @override
  String get musicBrainzLoadingHint => '請稍候';

  @override
  String get musicBrainzQueryFailed => 'MusicBrainz 查詢失敗';

  @override
  String get musicBrainzNetworkErrorHint =>
      'MusicBrainz 請求失敗，通常是網路連線不穩定、逾時或被伺服器端拒絕。可以稍後重試。';

  @override
  String get musicBrainzFilteredEmptyHint => '目前篩選條件下沒有包含該關鍵字的 release 標題。';

  @override
  String get musicBrainzEmptyHint =>
      'MusicBrainz 沒有傳回可用結果。可以放寬標題、藝人或專輯條件後再試一次。';

  @override
  String get musicBrainzEmptyMoreCompleteHint => '可以稍後重試，或者確認目前歌曲標題／藝人資訊是否更完整。';

  @override
  String get retry => '重試';

  @override
  String get noMatchingRelease => '沒有找到符合的 release';

  @override
  String get noMatchingResults => '未找到匹配結果';

  @override
  String get networkConnectionFailed => '網路連線失敗';

  @override
  String get searchAgain => '重新搜尋';

  @override
  String get acoustidRecognitionRecords => 'AcoustID 辨識記錄';

  @override
  String get musicBrainzRecordings => 'MusicBrainz 錄音';

  @override
  String get noExpandableReleaseGroups => '沒有可展開的發行版分組';

  @override
  String get noExpandableReleases => '沒有可展開的發行版';

  @override
  String get noMatchingResultHint => '可以稍後重試，或者確認目前歌曲標題／藝人資訊是否更完整。';

  @override
  String releaseCountLabel(int count) {
    return '$count 個發行版';
  }

  @override
  String recordingCountLabel(int count) {
    return '$count 條錄音';
  }

  @override
  String trackCountShort(int count) {
    return '$count 首';
  }

  @override
  String scoreLabel(int score) {
    return '評分 $score';
  }

  @override
  String matchScoreLabel(int score) {
    return '符合度 $score%';
  }

  @override
  String get editQueryCondition => '編輯查詢條件';

  @override
  String get enterNewQueryText => '輸入新的查詢文字';

  @override
  String get durationLabel => '時長';

  @override
  String get customShortcuts => '自訂快捷鍵';

  @override
  String get pressShortcutCombo => '請按下組合鍵';

  @override
  String get clickToRecord => '點選錄製';

  @override
  String get searchingLyrics => '正在尋找歌詞';

  @override
  String get noLyrics => '暫無歌詞';

  @override
  String get providerLabel => '供應商';

  @override
  String get modelLabel => '模型';

  @override
  String get unspecified => '未指定';

  @override
  String targetTimeLabel(String duration) {
    return '目標時間 $duration';
  }

  @override
  String get songDeletedSkipped => '歌曲已刪除，已略過';

  @override
  String get songDeleted => '歌曲已刪除';

  @override
  String get songCorruptedSkipped => '歌曲損壞，已略過';

  @override
  String get songCorrupted => '歌曲已損壞';

  @override
  String get lyricsTaskUploading => '上傳中';

  @override
  String get lyricsTaskWaiting => '等待就緒';

  @override
  String get lyricsTaskRequesting => '請求中';

  @override
  String get lyricsTaskGenerating => '生成中';

  @override
  String get lyricsTaskRetrying => '重試中';

  @override
  String get lyricsTaskProcessing => '正在處理';

  @override
  String get unknownModel => '未知模型';

  @override
  String selectedFolders(int count) {
    return '已選取 $count 個目錄';
  }

  @override
  String foldersDeleted(int count) {
    return '已刪除 $count 個目錄';
  }

  @override
  String get persistentAccessDenied => '無法儲存該目錄的存取權限，請重新選擇一次';

  @override
  String get folderAddFailed => '目錄新增失敗';

  @override
  String get sleepTimer => '睡眠定時器';

  @override
  String sleepTimerRemaining(Object duration) {
    return '睡眠定時器 $duration';
  }

  @override
  String get unknownArtistOrAlbum => '未知';

  @override
  String get pressAgainToExit => '再按一次離開應用程式';

  @override
  String get tagCompletionSuccessWithCover => '標籤已補全並儲存，封面已下載到暫存目錄';

  @override
  String get tagCompletionSuccess => '標籤已補全並儲存';

  @override
  String get selectOnlineLyrics => '選擇線上歌詞';

  @override
  String get increaseLyricsFont => '增大歌詞文字';

  @override
  String get decreaseLyricsFont => '減小歌詞文字';

  @override
  String get restoreDefaultSize => '恢復預設大小';

  @override
  String get adjustLyricsFont => '調整文字大小';

  @override
  String get searchingOnlineLyrics => '正在查詢線上歌詞';

  @override
  String get onlineLyricsResults => '線上歌詞結果';

  @override
  String get untitledLyrics => '未命名歌詞';

  @override
  String get hasTimeline => '附時間軸';

  @override
  String get viewLyricsDetails => '檢視歌詞詳情';

  @override
  String get lyricsDetails => '歌詞詳情';

  @override
  String get lyricsContent => '歌詞內容';

  @override
  String get noLyricsContent => '無歌詞內容';

  @override
  String get queryContentLabel => '內容';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get remoteCollectionDropFailed => '無法讀取遠端專輯曲目，請檢查網路或伺服器狀態';

  @override
  String dropAddedSongs(int addedCount) {
    return '已新增 $addedCount 首歌曲';
  }

  @override
  String dropAddedSongsWithExisting(int addedCount, int existingCount) {
    return '已新增 $addedCount 首歌曲，$existingCount 首已存在';
  }

  @override
  String get copyCover => '複製封面到剪貼簿';

  @override
  String get copyCoverSuccess => '已成功複製封面';

  @override
  String get searchLyricsPlaceholder => '輸入歌名、歌手或歌詞進行搜尋';

  @override
  String get share => '互聯';

  @override
  String get windowsSettingsTitle => 'Windows 專屬設定';

  @override
  String get fileAssociationTitle => '檔案開啟方式關聯';

  @override
  String get fileAssociationDescription =>
      '將常見的音樂格式（mp3、flac、wav 等）關聯到此應用程式，支援按兩下直接開啟播放。';

  @override
  String get associateButton => '一鍵關聯';

  @override
  String get disassociateButton => '移除關聯';

  @override
  String get associationSuccess =>
      '關聯成功！若按兩下檔案未生效，請在 Windows 系統設定的【預設應用程式】中選擇 Vynody。';

  @override
  String get disassociationSuccess => '已成功清除檔案關聯。';

  @override
  String associationFailed(Object error) {
    return '關聯失敗：$error';
  }

  @override
  String get onboardingTitle => '歡迎使用 Vynody';

  @override
  String get onboardingSubtitle => '只需幾個簡單步驟，即可開始你的音樂之旅。';

  @override
  String onboardingProTrialBadge(int days) {
    return '已為您開啟 $days 天全功能免費體驗';
  }

  @override
  String get onboardingProPurchasedBadge => '已激活 Vynody Pro 專業版';

  @override
  String get onboardingProExpiredBadge => 'Pro 試用已結束 · 基礎播放永久免費';

  @override
  String get onboardingStepFileAssociation => '關聯檔案開啟方式';

  @override
  String get onboardingFileAssociationDesc =>
      '將常見的音樂格式（mp3、flac、wav 等）與 Vynody 關聯，在檔案總管中按兩下即可直接播放。';

  @override
  String get onboardingFileAssociationTip =>
      '關聯後，系統可能會彈出選擇預設開啟程式的對話方塊。請務必在清單中選擇「Vynody」並設為始終使用。';

  @override
  String get onboardingStepRootDirectory => '新增音樂根目錄';

  @override
  String get onboardingRootDirectoryDesc =>
      '選擇存放音樂檔案的資料夾。Vynody 會自動掃描並建立你的本地音樂庫。';

  @override
  String get onboardingAndroidPermissionTip =>
      '注意：Android 系統在匯入與掃描本地歌曲時需要授予媒體庫存取權限。點擊【選擇資料夾】時將觸發權限請求，請予以允許。';

  @override
  String get onboardingSelectDirectory => '選擇資料夾';

  @override
  String get onboardingStepProgressBarStyle => '選擇進度列樣式';

  @override
  String get onboardingProgressBarStyleDesc => '為桌面端寬螢幕體驗選擇心儀的播放進度列展示形式。';

  @override
  String get onboardingProgressBarStyleFullWaveformDesc =>
      '寬螢幕首選，全曲節奏一覽無餘，支援滑鼠懸停與精準跳段';

  @override
  String get onboardingProgressBarStyleScrollingWaveformDesc =>
      '沉浸律動，波形隨音樂播放即時平移捲動';

  @override
  String get onboardingProgressBarStyleStandardDesc => '傳統纖細滑桿，低調極簡';

  @override
  String get onboardingRecommendedTag => '推薦';

  @override
  String get onboardingSuccessTitle => '一切準備就緒！';

  @override
  String get onboardingSuccessDesc => '已成功新增媒體庫。讓我們開始享受音樂吧！';

  @override
  String get onboardingStartButton => '進入 Vynody';

  @override
  String get onboardingSkip => '稍後設定';

  @override
  String get onboardingNext => '下一步';

  @override
  String get onboardingBack => '上一步';

  @override
  String get resetOnboarding => '重設新手引導';

  @override
  String get resetOnboardingDesc => '清除首次啟動引導狀態，並立即返回首頁重新顯示新手引導。';

  @override
  String get songProperties => '歌曲屬性';

  @override
  String get failedToLoadDetails => '無法取得詳細資訊';

  @override
  String get remoteAudioNotCachedHint => '此歌曲位於雲端且未完全快取，播放或下載後可解析完整聲學參數。';

  @override
  String get noPropertiesAvailable => '暫無歌曲詳細屬性';

  @override
  String get detailFilePath => '檔案路徑';

  @override
  String get detailFormat => '格式';

  @override
  String get detailCodec => '編碼';

  @override
  String get detailDuration => '時長';

  @override
  String get detailFileSize => '檔案大小';

  @override
  String get detailBitrate => '位元率';

  @override
  String get detailSampleRate => '取樣率';

  @override
  String get detailChannels => '聲道數';

  @override
  String get detailBitDepth => '取樣深度';

  @override
  String get detailMono => '單聲道 (Mono)';

  @override
  String get detailStereo => '立體聲 (Stereo)';

  @override
  String detailChannelsCount(int count) {
    return '$count 聲道';
  }

  @override
  String get localNetworkPermissionDeniedTitle => '區域網路存取受限';

  @override
  String get localNetworkPermissionDeniedMessage =>
      '未偵測到可用的區域網路 IP 位址，或區域網路存取權限被拒絕。\n\n請按照以下步驟操作：\n1. 確保您的裝置已連線到 Wi-Fi 或區域網路。\n2. 確保在系統設定中允許本應用程式存取區域網路：\n   - iOS/macOS：請前往系統的「設定 > 隱私權與安全性 > 區域網路」，開啟「Vynody」的開關。\n   - Windows：請確保已連線到網路，並檢查 Windows 防火牆設定是否允許「Vynody」通過。';

  @override
  String get localNetworkPermissionWindowsMessage =>
      '未偵測到可用的區域網路 IP 位址。\n\n請按照以下步驟操作：\n1. 確保您的裝置已連線到區域網路（Wi-Fi 或乙太網路）。\n2. 如果已連線但仍提示此錯誤，請檢查 Windows 防火牆設定，確保允許「Vynody」通過防火牆存取網路。';

  @override
  String get openSettingsButton => '前往設定';

  @override
  String get closeButton => '關閉';

  @override
  String get copyTranslationResults => '複製翻譯結果';

  @override
  String get copyTranslation => '複製譯文';

  @override
  String get copyTranslationWithTimestamps => '複製帶時間戳譯文';

  @override
  String get writeLyricsToFile => '將歌詞寫入檔案';

  @override
  String get selectLyricSource => '選擇歌詞來源';

  @override
  String get regenerateLyrics => '重新生成歌詞';

  @override
  String get regenerateLyricsConfirmation => '將清空目前歌詞並重新生成，是否繼續？';

  @override
  String get regenerateTimeline => '重新生成時間軸';

  @override
  String get regenerateTimelineConfirmation => '將清空目前時間軸並重新生成，是否繼續？';

  @override
  String get convertToKaraokeConfirmation => '將目前歌詞轉換為逐字歌詞並重新生成時間軸，是否繼續？';

  @override
  String get retranslateLyrics => '重新翻譯歌詞';

  @override
  String get retranslateLyricsConfirmation =>
      '將重新翻譯目前語言的譯文，原有譯文會保留到新結果產出，是否繼續？';

  @override
  String get translationCopiedToClipboard => '已複製翻譯結果到剪貼簿';

  @override
  String get writingLyrics => '正在寫入歌詞...';

  @override
  String get lyricsWrittenToFile => '歌詞寫入檔案成功';

  @override
  String get writeLyricsFailed => '寫入歌詞失敗';

  @override
  String get externalLrcFile => '同名外置 LRC 檔案';

  @override
  String get embeddedLyrics => '音訊內嵌歌詞';

  @override
  String get manuallyAdjustedLyrics => '手動修改的歌詞';

  @override
  String get lrclibOnlineLyrics => 'LrcLib 線上歌詞';

  @override
  String get aiGeneratedLyrics => 'AI 生成的歌詞';

  @override
  String get matchScore => '符合度';

  @override
  String get untitledRelease => '未命名發行版';

  @override
  String get localSongFileNotFoundForGeneration => '本機歌曲檔案不存在，無法生成歌詞。';

  @override
  String get localSongFileNotFoundForTimeline => '本機歌曲檔案不存在，無法生成時間軸。';

  @override
  String get noLyricsForTimelineGeneration => '沒有可用歌詞，無法生成時間軸。';

  @override
  String get karaokeRequiresSyncedLyrics => '僅支援包含時間軸的同步歌詞轉換為逐字歌詞，純文字歌詞無法轉換。';

  @override
  String get noLyricsAvailableForTranslation => '沒有可用於翻譯的歌詞。';

  @override
  String get noCurrentSongAvailable => '沒有可用的目前歌曲。';

  @override
  String get invalidTargetLanguage => '目標語言無效。';

  @override
  String get songAlreadyQueuedForTranslation => '目前歌曲的歌詞任務已在排隊或翻譯中。';

  @override
  String get songAlreadyQueuedForGeneration => '目前歌曲的歌詞任務已在排隊或生成中。';

  @override
  String get songNoLongerExistsForTranslation => '目前歌曲已不存在，無法翻譯歌詞。';

  @override
  String get generationFailed => '生成失敗。';

  @override
  String get generatingLyrics => '正在生成歌詞';

  @override
  String get generatingTimeline => '正在生成時間軸';

  @override
  String get convertingToKaraoke => '正在轉換為逐字歌詞';

  @override
  String get regeneratingLyrics => '正在重新生成歌詞';

  @override
  String get translatingLyrics => '正在翻譯歌詞';

  @override
  String get transcodingSongFile => '正在轉碼歌曲檔案';

  @override
  String get uploadingSongFile => '正在上傳歌曲檔案';

  @override
  String get fileUploadedWaitingForReadiness => '檔案已上傳，正在等待檔案就緒';

  @override
  String get waitingForFileReadiness => '正在等待檔案就緒';

  @override
  String get requestingModelResponse => '正在請求模型回應';

  @override
  String retryingTaskKindGeneration(Object taskKind) {
    return '正在重試生成 $taskKind';
  }

  @override
  String get retrying => '正在重試';

  @override
  String get processing => '正在處理';

  @override
  String get timeline => '時間軸';

  @override
  String get lyrics => '歌詞';

  @override
  String lyricGenerationError(Object error) {
    return '生成歌詞時發生錯誤：$error';
  }

  @override
  String timelineGenerationError(Object error) {
    return '生成時間軸時發生錯誤：$error';
  }

  @override
  String get unknownGenerationError => '生成歌詞時發生未知錯誤。';

  @override
  String get unknownTimelineGenerationError => '生成時間軸時發生未知錯誤。';

  @override
  String get unknownTranslationError => '翻譯歌詞時發生未知錯誤。';

  @override
  String get unknownError => '未知錯誤';

  @override
  String get modelRefusedToGenerateLyrics => '模型拒絕生成歌詞。';

  @override
  String get modelRefusedToGenerateTimeline => '模型拒絕生成時間軸。';

  @override
  String get doubaoPreUploadTranscodingFailed => '豆包上傳前音訊轉碼失敗。';

  @override
  String get doubaoTempTranscodeNotInTempDir => '豆包暫存轉碼檔案未產生在暫存目錄。';

  @override
  String get doubaoEmptyStreamingResponse => '豆包傳回了空串流回應。';

  @override
  String get doubaoEmptyResponse => '豆包傳回了空回應。';

  @override
  String get geminiEmptyStreamingResponse => 'Gemini 傳回了空串流回應。';

  @override
  String get geminiEmptyResponse => 'Gemini 傳回了空回應。';

  @override
  String get openRouterEmptyStreamingResponse => 'OpenRouter 傳回了空串流回應。';

  @override
  String get openRouterEmptyResponse => 'OpenRouter 傳回了空回應。';

  @override
  String get deepseekEmptyStreamingResponse => 'DeepSeek 傳回了空串流回應。';

  @override
  String get deepseekEmptyResponse => 'DeepSeek 傳回了空回應。';

  @override
  String get customProviderEmptyStreamingResponse => '自訂供應商傳回了空串流回應。';

  @override
  String get customProviderEmptyResponse => '自訂供應商傳回了空回應。';

  @override
  String get fileUploadFailed => '檔案上傳失敗，請重試。';

  @override
  String get uploadedFileNotReady => '上傳後的檔案未能就緒，請稍後重試。';

  @override
  String get audioTranscodingFailed => '音訊轉碼失敗。';

  @override
  String get tempTranscodeNotInTempDir => '暫存轉碼檔案未產生在暫存目錄。';

  @override
  String get networkRequestFailedCheckProxy => '網路請求失敗，請檢查網路及代理狀態。';

  @override
  String get quotaExhaustedToday => '今日額度已用完，請等待明日額度恢復再試';

  @override
  String get googleAiHeavyLoad => 'Google AI 服務承載大量請求，暫時無法使用';

  @override
  String lyricsGenerationFailedWithError(Object error) {
    return '生成歌詞失敗：$error';
  }

  @override
  String missingApiKeyForAction(Object action, Object providerName) {
    return '找不到 $providerName API Key，無法$action。';
  }

  @override
  String locationNotSupportedForModel(String modelName) {
    return '所在位置不支援 $modelName';
  }

  @override
  String get apiKeyInvalidCheckKey => 'API Key 無效，請檢查 Key 的有效性';

  @override
  String get aiBadRequestError => '請求參數有誤或目前模型不支援此功能（400）';

  @override
  String get aiAccessForbiddenError => '無權存取該模型或目前地區暫不支援（403）';

  @override
  String get aiNotFoundError => '找不到對應的模型或介面位址，請檢查模型名稱與 Base URL（404）';

  @override
  String get aiRateLimitError => '請求過於頻繁或額度已耗盡，請稍後重試或切換其他管道（429）';

  @override
  String aiServerError(int statusCode) {
    return '伺服器暫時繁忙或發生異常，請稍後重試或切換其他模型（$statusCode）';
  }

  @override
  String get googleServerFlaky => 'Google 伺服器暫時有點狀況，重試一下或許就會成功';

  @override
  String get translateLyricsAction => '翻譯歌詞';

  @override
  String get generateLyricsAction => '生成歌詞';

  @override
  String get generateTimelineAction => '生成時間軸';

  @override
  String get convertToKaraokeAction => '轉換為逐字歌詞';

  @override
  String get deepseekOnlyTranslation => 'DeepSeek 僅支援歌詞翻譯。';

  @override
  String get customProviderOnlyTranslation => '自訂供應商僅支援歌詞翻譯。';

  @override
  String get customProviderNoBaseUrl => '未設定自訂供應商的 Base URL。';

  @override
  String get pleaseEnterApiKey => '請輸入 API key。';

  @override
  String get connectionSuccessVerificationPassed => '連線成功，已通過驗證。';

  @override
  String connectionSuccessDetectedModels(Object count) {
    return '連線成功，偵測到 $count 個模型。';
  }

  @override
  String testFailedWithStatus(Object message, Object statusCode) {
    return '測試失敗（$statusCode）：$message';
  }

  @override
  String get testFailedCheckNetworkOrApiKey => '測試失敗，請檢查網路或 API key。';

  @override
  String testFailedStatusCheckApiKey(Object statusCode) {
    return '測試失敗（$statusCode），請檢查 API key 是否有效。';
  }

  @override
  String get enterGoogleAiStudioApiKeyFirst => '請先填寫 Google AI Studio API Key。';

  @override
  String get enterDoubaoApiKeyFirst => '請先填寫豆包 API Key。';

  @override
  String get enterDeepseekApiKeyFirst => '請先填寫 DeepSeek API Key。';

  @override
  String get enterCustomApiKeyAndBaseUrl => '請先填寫自訂 API Key 和 Base URL。';

  @override
  String fetchedCountModels(Object count) {
    return '已取得 $count 個模型。';
  }

  @override
  String requestFailedWithStatus(Object message, Object statusCode) {
    return '請求失敗（$statusCode）：$message';
  }

  @override
  String get requestFailedCheckNetwork => '請求失敗，請檢查網路。';

  @override
  String requestFailedStatus(Object statusCode) {
    return '請求失敗（$statusCode）。';
  }

  @override
  String get doubao => '豆包';

  @override
  String get noModelSelected => '未選擇模型';

  @override
  String get acoustidRequestFailed => 'AcoustID 請求失敗';

  @override
  String acoustidRequestReturnedStatus(Object statusCode) {
    return 'AcoustID 請求傳回 $statusCode。請申請你自己的 AcoustID API key 並填入設定頁。';
  }

  @override
  String get writeTagDatabaseFailed => '寫入標籤資料庫失敗';

  @override
  String get playPause => '播放／暫停';

  @override
  String get nextTrack => '下一首';

  @override
  String get previousTrack => '上一首';

  @override
  String get volumeUp => '音量增加';

  @override
  String get volumeDown => '音量減少';

  @override
  String get toggleMute => '切換靜音';

  @override
  String get seekForward5s => '快轉 5 秒';

  @override
  String get seekBackward5s => '倒轉 5 秒';

  @override
  String get toggleFullScreen => '切換全螢幕';

  @override
  String get playPauseDescription => '控制目前播放狀態。';

  @override
  String get nextDescription => '切換到下一首歌曲。';

  @override
  String get previousDescription => '切換到上一首歌曲。';

  @override
  String get volumeUpDescription => '每次增加 5% 音量。';

  @override
  String get volumeDownDescription => '每次減少 5% 音量。';

  @override
  String get toggleMuteDescription => '切換靜音。';

  @override
  String get seekForward5sDescription => '向前快轉 5 秒。';

  @override
  String get seekBackward5sDescription => '向後倒轉 5 秒。';

  @override
  String get toggleFullScreenDescription => '在視窗模式和全螢幕模式之間切換。';

  @override
  String get unknownKey => '未知按鍵';

  @override
  String get removeFromQueue => '從佇列中移除';

  @override
  String get removeFromPlaylist => '從歌單中移除';

  @override
  String get alreadyLatestVersion => '目前已經是最新版本。';

  @override
  String get updateAvailable => '發現新版本';

  @override
  String newVersionAvailable(Object version) {
    return '偵測到新版本 v$version，前往 GitHub Release 頁面下載更新。';
  }

  @override
  String get openRelease => '前往 Release';

  @override
  String get checkUpdateFailedNetwork => '檢查更新失敗，可能是網路問題或 GitHub 限流。';

  @override
  String get tags => '標籤';

  @override
  String get about => '關於';

  @override
  String get rebuildIndex => '重建索引';

  @override
  String get rebuildIndexDescription => '清空除外部來源以外的所有歌曲記錄並重新掃描所有根目錄。';

  @override
  String get rebuildIndexConfirmation =>
      '確認清空除外部來源以外的所有歌曲記錄並重新掃描所有根目錄嗎？此操作需要一些時間。';

  @override
  String get rebuildIndexStarted => '重建索引已啟動';

  @override
  String get rebuild => '重建';

  @override
  String get advanced => '進階';

  @override
  String get advancedOptionsDescription => '偏向偵錯和行為控制的選項。';

  @override
  String get showDeveloperOptionsDescription => '顯示更多偏向偵錯用途的進階選項。';

  @override
  String get onboardingReset => '已重設新手引導狀態，下次啟動時生效。';

  @override
  String get tagsSectionDescription => '關於音訊檔案中繼資料和自動補全的設定。';

  @override
  String get autoSaveToSourceFile => '自動寫入來源檔案';

  @override
  String get autoSaveToSourceFileDescription => '補全或更新歌曲標籤時，預設同步寫入實體音訊檔案。';

  @override
  String get aboutSectionDescription => '版本資訊、專案連結和相關資料。';

  @override
  String get checkForUpdates => '檢查更新';

  @override
  String get storeUpdateNotice =>
      '目前應用由 Microsoft Store 託管更新。您可以前往 Microsoft Store 查看或獲取最新版本。';

  @override
  String get openMicrosoftStore => '前往 Microsoft Store';

  @override
  String get appStoreUpdateNotice =>
      '目前應用程式由 App Store 託管更新。您可以前往 App Store 查看或取得最新版本。';

  @override
  String get openAppStore => '前往 App Store';

  @override
  String get lyricsGenerationModel => '歌詞生成模型';

  @override
  String get lyricsGenerationModelDescription =>
      '用於 AI 聽歌生成歌詞，以及為現有歌詞生成／修正時間軸。';

  @override
  String get lyricsKaraokeModel => '逐字歌詞模型';

  @override
  String get lyricsKaraokeModelDescription => '用於將歌詞轉換為逐字卡拉OK時間軸的高精度音訊對齊模型。';

  @override
  String get lyricsTranslationModel => '歌詞翻譯模型';

  @override
  String get lyricsTranslationModelDescription => '用於將歌詞翻譯到目標語言。';

  @override
  String get onlyForLyricTranslation => '僅用於歌詞翻譯';

  @override
  String get fillApiKeyFirstEnablesModels => '請先填寫至少一個 API Key，模型選擇才會啟用。';

  @override
  String get customApiProvider => '自訂 API 供應商';

  @override
  String get customLyricsProcessingApi => '自訂歌詞處理 API';

  @override
  String get clearedGoogleAiStudioApiKey => '已清空 Google AI Studio API Key';

  @override
  String get clearedOpenRouterApiKey => '已清空 OpenRouter API Key';

  @override
  String get clearedDoubaoApiKey => '已清空豆包 API Key';

  @override
  String get clearedDeepseekApiKey => '已清空 DeepSeek API Key';

  @override
  String get clearedCustomProviderConfig => '已清空自訂供應商設定';

  @override
  String get savedDoubaoApiKey => '已儲存豆包 API Key';

  @override
  String get savedDeepseekApiKey => '已儲存 DeepSeek API Key';

  @override
  String get savedCustomProviderConfig => '已儲存自訂供應商設定';

  @override
  String get addCustomProvider => '新增管道';

  @override
  String get deleteCustomProviderTitle => '刪除自訂管道';

  @override
  String deleteCustomProviderConfirm(String name) {
    return '確定要刪除自訂管道 \"$name\" 嗎？';
  }

  @override
  String get deletedCustomProviderConfig => '已刪除自訂管道';

  @override
  String get customProviderNameOptionalHint => '選填，留空則使用網域';

  @override
  String get noCustomProvidersYet => '尚未新增自訂管道，可點擊右上角新增。';

  @override
  String get enterBaseUrlAndApiKey => '請填寫 Base URL 和 API Key。';

  @override
  String get advancedSettings => '進階設定';

  @override
  String get apiProtocol => '介面協定';

  @override
  String get protocolAutoDetect => '自動偵測';

  @override
  String get protocolOpenAiCompatible => 'OpenAI 相容';

  @override
  String get protocolGeminiNative => 'Gemini 原生';

  @override
  String get openAiAudioFormat => 'OpenAI 音訊上傳格式';

  @override
  String get openAiAudioFormatFile => 'file 欄位（推薦，相容性較佳）';

  @override
  String get openAiAudioFormatInputAudio => 'input_audio 欄位（標準）';

  @override
  String get geminiAudioUploadMode => 'Gemini 音訊上傳方式';

  @override
  String get geminiAudioUploadInline => '內嵌 Base64（相容中轉站）';

  @override
  String get geminiAudioUploadFilesApi => 'Files API（官方推薦）';

  @override
  String get noMatchingFoldersOrSongs => '找不到符合的資料夾或歌曲';

  @override
  String get searching => '正在搜尋...';

  @override
  String get listView => '清單檢視';

  @override
  String get gridView => '格線檢視';

  @override
  String get zoomTierMinimal => '極簡';

  @override
  String get zoomTierCompact => '緊湊';

  @override
  String get zoomTierStandard => '標準';

  @override
  String get zoomTierLargeList => '大圖';

  @override
  String get zoomTierSmallGrid => '小';

  @override
  String get zoomTierMediumGrid => '中';

  @override
  String get zoomTierLargeGrid => '大';

  @override
  String zoomTierShortcutHint(String modifier) {
    return '$modifier + 滾輪，或雙指捏合，可逐檔調節';
  }

  @override
  String get hybridView => '混合檢視';

  @override
  String get masterDetailView => '主從檢視';

  @override
  String get hybridViewSettings => '混合檢視設定';

  @override
  String get hybridViewFolderItemLabel => '目錄項目檢視';

  @override
  String get hybridViewSongItemLabel => '歌曲項目檢視';

  @override
  String songsCountFormat(Object count) {
    return '$count 首歌曲';
  }

  @override
  String get searchInFolderAndSubfolders => '在目前目錄及子目錄下搜尋...';

  @override
  String get shuffle => '隨機播放';

  @override
  String get search => '搜尋';

  @override
  String get selectFolders => '選擇目錄';

  @override
  String get removeDirectory => '移除目錄';

  @override
  String removeRootDirectoryConfirmation(Object name) {
    return '確定要移除根目錄「$name」嗎？此操作不會刪除磁碟上的實體檔案。';
  }

  @override
  String get deselectAll => '取消全選';

  @override
  String get favorites => '收藏';

  @override
  String get aggregationPeak => '峰值';

  @override
  String get aggregationMean => '平均值';

  @override
  String get aggregationRms => '均方根';

  @override
  String get filesToTranscode => '待轉碼檔案';

  @override
  String get chooseAndroidOutputDirectoryFirst => '請先選擇一個 Android 輸出目錄。';

  @override
  String currentSongProgressPercent(Object percent) {
    return '目前歌曲 $percent%';
  }

  @override
  String overallProgressPercent(Object percent) {
    return '整體 $percent%';
  }

  @override
  String get pleaseChooseOutputDirectory => '請先選擇一個輸出目錄。';

  @override
  String selectedArtistsCount(Object count) {
    return '已選擇 $count 位藝術家';
  }

  @override
  String selectedAlbumsCount(Object count) {
    return '已選擇 $count 張專輯';
  }

  @override
  String get simplifiedChinese => '簡體中文';

  @override
  String get traditionalChinese => '繁體中文';

  @override
  String get chineseLanguage => '中文';

  @override
  String get englishLanguage => '英文';

  @override
  String get japaneseLanguage => '日文';

  @override
  String get koreanLanguage => '韓文';

  @override
  String get frenchLanguage => '法文';

  @override
  String get germanLanguage => '德文';

  @override
  String get spanishLanguage => '西班牙文';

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
  String get portugueseLanguage => '葡萄牙文';

  @override
  String get russianLanguage => '俄文';

  @override
  String get systemLanguage => '系統語言';

  @override
  String get targetLanguage => '目標語言';

  @override
  String get whatAreAiLyrics => '什麼是 AI 歌詞？';

  @override
  String get whatIsAiLyricTranslation => '什麼是 AI 歌詞翻譯？';

  @override
  String get aiLyricsIntroGeneration => 'AI 可以根據歌曲內容生成歌詞，並自動比對時間軸。';

  @override
  String get aiLyricsIntroTranslation => 'AI 可以將歌詞翻譯成你熟悉的語言，方便理解歌曲內容。';

  @override
  String get whyNeedApiKey => '為什麼需要 API Key？';

  @override
  String get apiKeyExplanation =>
      'API Key 相當於你在 AI 服務商那裡的存取憑證。應用程式會用它直接向服務商發起請求，完成歌詞生成、時間軸調整或翻譯。';

  @override
  String get apiKeyLocalOnly => 'API Key 只儲存在你的本機裝置，不會上傳到 Vynody 開發者伺服器。';

  @override
  String get chooseAnAiProvider => '選擇一個 AI 服務商：';

  @override
  String get googleProviderPros => 'Google 官方管道，Gemini 模型能力強，免費額度較多。';

  @override
  String get googleProviderCons =>
      '中國大陸直連受限，需要穩定的 VPN／代理。請求人數較多時可能回報 429，遇到 429 請切換到其他管道。';

  @override
  String get openRouterProviderPros => '海外大模型聚合平台，可使用多個模型，也有部分免費模型。';

  @override
  String get openRouterProviderCons => '儲值需支付手續費，網頁只有英文。';

  @override
  String get doubaoProviderPros =>
      '字節跳動出品，國內存取快速，中文效果好。新使用者每個模型有 50 萬免費 token。';

  @override
  String get doubaoProviderCons => '註冊步驟相對繁瑣，需要實名認證。';

  @override
  String get deepseekProviderPros => '中文理解好，價格便宜，適合歌詞翻譯。';

  @override
  String get deepseekProviderCons => '僅支援文字輸入。如需歌詞生成、時間軸調整，需要填入其他管道 API Key。';

  @override
  String get highlights => '【特點】';

  @override
  String get notes => '【注意事項】';

  @override
  String enterProviderApiKey(Object provider) {
    return '請輸入 $provider 的 API Key：';
  }

  @override
  String get pasteYourApiKey => '在此貼上你的 API Key';

  @override
  String get getApiKey => '取得 API Key';

  @override
  String get testConnectionButton => '測試連線';

  @override
  String get enableAiLyricGeneration => '啟用 AI 歌詞生成';

  @override
  String get enableAiLyricTranslation => '啟用 AI 歌詞翻譯';

  @override
  String get notNow => '暫不啟用';

  @override
  String get startSetup => '開始設定';

  @override
  String get chooseAiProvider => '選擇 AI 服務商';

  @override
  String get backStep => '上一步';

  @override
  String get continueAction => '繼續';

  @override
  String get nextStep => '下一步';

  @override
  String get configureApiKey => '設定 API Key';

  @override
  String get saveAndFinish => '儲存並完成';

  @override
  String get testing => '正在測試...';

  @override
  String get noteTitle => '提示';

  @override
  String get deepseekTextInputOnlyNote =>
      'DeepSeek 僅支援文字輸入。如需歌詞生成、時間軸調整，需要填入其他管道 API Key。';

  @override
  String retryAttemptOfMax(Object attempt, Object maxRetry) {
    return '重試第 $attempt 次／共 $maxRetry 次';
  }

  @override
  String generatingTaskKind(Object taskKind) {
    return '正在生成 $taskKind';
  }

  @override
  String connectionTestException(Object error) {
    return '連線測試異常：$error';
  }

  @override
  String get testingConnectionProgress => '正在測試連線...';

  @override
  String get clear => '清空';

  @override
  String get enterDoubaoApiKey => '輸入豆包 API Key';

  @override
  String get doubaoApiKeyDescription => '請輸入火山方舟／豆包的 API Key，用於歌詞生成和翻譯。';

  @override
  String get enterDeepseekApiKey => '輸入 DeepSeek API Key';

  @override
  String get deepseekApiKeyDescription => '請輸入 DeepSeek 的 API Key，僅用於歌詞翻譯。';

  @override
  String get pleaseEnterApiKeyHint => '請輸入 API Key';

  @override
  String get platform => '平台';

  @override
  String get showRecommendedOnly => '僅顯示推薦模型';

  @override
  String get noAvailableChannels => '暫無可用管道';

  @override
  String get noMatchingModels => '找不到符合的模型';

  @override
  String get leaveEmpty => '留空';

  @override
  String get leaveEmptyFallbackDescription => '不設定備用模型時可選擇此項。';

  @override
  String get modelSearchHint => '輸入模型名稱、ID';

  @override
  String sendFilesFailed(Object error) {
    return '傳送檔案失敗: $error';
  }

  @override
  String get scanningFolderMusic => '正在掃描資料夾中的音樂檔案...';

  @override
  String scanFolderFailed(Object error) {
    return '掃描資料夾失敗: $error';
  }

  @override
  String get noMusicFilesFound => '未在此資料夾中找到支援的音樂檔案';

  @override
  String sendFolderFailed(Object error) {
    return '傳送資料夾失敗: $error';
  }

  @override
  String get lanSharingStartFailed => '區域網路互聯啟動失敗，請檢查本機網路權限是否已開啟';

  @override
  String syncingLyricsToDevice(Object deviceName) {
    return '正在向 $deviceName 同步歌詞...';
  }

  @override
  String syncLyricsSuccess(Object matched, Object overwritten, Object skipped) {
    return '同步成功: 符合 $matched 首、更新 $overwritten 首、忽略 $skipped 首';
  }

  @override
  String syncLyricsFailed(Object error) {
    return '同步歌詞失敗: $error';
  }

  @override
  String syncingLyricsFromDevice(Object deviceName) {
    return '正在從 $deviceName 同步歌詞...';
  }

  @override
  String get transferInProgressDoNotLeave => '正在傳輸檔案，請勿離開共用頁面';

  @override
  String get lanSharingTitle => '區域網路互聯';

  @override
  String get lanSharingEnabledStatus => '區域網路互聯已開啟';

  @override
  String get lanSharingDisabledStatus => '區域網路互聯已關閉';

  @override
  String lanSharingRunningStatus(Object ip, Object port) {
    return '本機 IP: $ip（連接埠: $port）';
  }

  @override
  String get lanSharingDefaultOffHint => '預設關閉，開啟後會請求區域網路權限';

  @override
  String get receiveDirectoryNotSetWarning => '安卓接收檔案需要先選擇接收目錄，請點擊設定。';

  @override
  String get receiveDirectoryNoWritePermission => '目前儲存目錄無寫入權限，請重新設定';

  @override
  String get restoreDefaultDirectory => '恢復預設目錄';

  @override
  String get chooseOtherDirectory => '選擇其他目錄';

  @override
  String get receiveDirectoryRestoredDefault => '已恢復為預設儲存目錄';

  @override
  String receiveDirectoryUpdated(Object path) {
    return '接收目錄已更新為: $path';
  }

  @override
  String get receiveDirectoryTitle => '接收檔案儲存目錄';

  @override
  String get linkCopiedToClipboard => '連結已複製到剪貼簿';

  @override
  String get nearbyDevices => '附近的裝置';

  @override
  String get searchingDevices => '正在尋找區域網路內其他裝置...';

  @override
  String get startSharingToFindDevices => '開啟共用後開始尋找裝置';

  @override
  String get deviceOnline => '線上';

  @override
  String get deviceOffline => '已中斷';

  @override
  String get sendMusicFiles => '傳送音樂檔案';

  @override
  String get sendFolder => '傳送資料夾';

  @override
  String get syncLyricsToDeviceAction => '同步歌詞至該裝置';

  @override
  String loadDevicesError(Object error) {
    return '載入裝置時出錯: $error';
  }

  @override
  String incomingFilesFormat(Object name1, Object name2, Object count) {
    return '$name1、$name2 等共 $count 個檔案';
  }

  @override
  String get incomingTransferRequestTitle => '收到檔案共用請求';

  @override
  String incomingTransferFrom(Object senderName) {
    return '來自「$senderName」的傳送請求：';
  }

  @override
  String fileSizeMb(Object sizeMb) {
    return '檔案大小: $sizeMb MB';
  }

  @override
  String get receiveFileHint => '提示：接收後檔案將自動儲存至本機音樂資料夾並加入媒體庫。';

  @override
  String get reject => '拒絕';

  @override
  String get accept => '接收';

  @override
  String get incomingLyricsImportTitle => '收到歌詞匯入更新請求';

  @override
  String incomingLyricsImportFrom(Object senderName, Object count) {
    return '裝置 \"$senderName\" 申請向您裝置匯入共 $count 首歌曲的歌詞。';
  }

  @override
  String get lyricsRequestRejected => '對方拒絕了歌詞同步請求';

  @override
  String sendCompleted(Object fileName) {
    return '「$fileName」傳送完畢';
  }

  @override
  String receiveCompleted(int count) {
    return '成功接收了 $count 首歌曲';
  }

  @override
  String transferCancelledWithReason(Object direction, Object reason) {
    return '$direction已取消（$reason）';
  }

  @override
  String transferFailedFormat(Object direction, Object fileName) {
    return '$direction「$fileName」失敗';
  }

  @override
  String sendingToDevice(Object deviceName) {
    return '正在傳送到 $deviceName';
  }

  @override
  String receivingFromDevice(Object deviceName) {
    return '正在從 $deviceName 接收';
  }

  @override
  String progressFormat(Object percent) {
    return '進度: $percent%';
  }

  @override
  String get currentlyTransferring => '目前正在傳輸';

  @override
  String get fileConflictTitle => '檔案衝突';

  @override
  String get fileConflictMessage => '目標裝置已存在同名檔案：';

  @override
  String get fileConflictChooseAction => '請選擇您要執行的操作：';

  @override
  String get skipAction => '略過';

  @override
  String get overwriteAction => '覆寫';

  @override
  String get skipAllAction => '全部略過';

  @override
  String get overwriteAllAction => '全部覆寫';

  @override
  String get sendDirection => '傳送';

  @override
  String get receiveDirection => '接收';

  @override
  String get fileAssociationEnabled => '已開啟關聯';

  @override
  String get fileAssociationDisabled => '未開啟關聯';

  @override
  String get windowsAutoRepairShortcut => '自動修復開始功能表捷徑';

  @override
  String get windowsAutoRepairShortcutDescription =>
      '每次啟動時自動檢查並建立開始功能表捷徑，以正確顯示媒體控制項名稱與圖示';

  @override
  String get confirmDisableShortcutRepair => '確定關閉此功能嗎？';

  @override
  String get confirmDisableShortcutRepairContent =>
      '如果缺少開始功能表捷徑，Windows 媒體控制中心（音量調整彈窗）將會把軟體顯示為「未知應用程式」，並且無法展示應用程式圖示。是否確定關閉此功能？';

  @override
  String get confirmDisable => '確定關閉';

  @override
  String get enableSystemTray => '啟用系統匣';

  @override
  String get enableSystemTrayDescription => '在系統工作列匣中顯示圖示，方便快速控制播放';

  @override
  String get closeToTray => '點擊關閉按鈕時最小化到背景';

  @override
  String get closeToTrayDescription => '關閉主介面時保持背景播放，不直接退出程式';

  @override
  String get closeWindowActionTitle => '點擊關閉按鈕時';

  @override
  String get closeWindowActionDescription => '選擇點擊主介面關閉按鈕時的操作';

  @override
  String get closeWindowActionAsk => '每次詢問';

  @override
  String get closeWindowActionMinimize => '最小化到系統托盤';

  @override
  String get closeWindowActionExit => '完全退出應用程式';

  @override
  String get closeWindowActionRemember => '記住我的選擇，不再提示';

  @override
  String get closeWindowActionTrayDisabledTip => '（需先啟用系統托盤）';

  @override
  String get closeWindowDialogTitle => '關閉應用程式確認';

  @override
  String get closeWindowDialogContent => '請選擇點擊關閉按鈕時的操作：';

  @override
  String get googleAiStudioApiKey => 'Google AI Studio API Key';

  @override
  String get openRouterApiKey => 'OpenRouter API Key';

  @override
  String get doubaoApiKey => '豆包 API Key';

  @override
  String get deepseekApiKey => 'DeepSeek API Key';

  @override
  String get unexpectedResponseFormat => '非預期的回應格式。';

  @override
  String get baseUrl => 'Base URL';

  @override
  String get openaiCompatibleEndpoint => '相容 OpenAI 的 API 端點';

  @override
  String onboardingAddedDirectoriesCount(Object count) {
    return '已新增的目錄（$count）：';
  }

  @override
  String get gnomeDisksOpenFailed => '無法自動開啟磁碟管理員，請在應用程式選單中手動搜尋並開啟「磁碟 (Disks)」';

  @override
  String get gnomeDisksNotInstalled => '系統未安裝 gnome-disks，請手動開啟系統磁碟管理工具進行設定。';

  @override
  String get linuxMountGuideTitle => '設定硬碟自動掛載';

  @override
  String get linuxMountGuideDescription =>
      'Linux 預設設定下不會掛載外接分割區，如果沒有設定啟動時掛載分割區則每次重新啟動時外接分割區的路徑可能發生變化，從而導致播放器存取不到音樂目錄。為了避免這種情況，請將存放音樂的分割區設定為啟動時自動掛載。';

  @override
  String get linuxMountGuideWarning =>
      '注意：如果您的音樂位於需要掛載才能使用的外接／內部硬碟分割區內，請務必將該分割區設定為「開機自動掛載」。否則，每次重新啟動系統後可能會出現找不到音樂目錄，或者需要輸入密碼授權才能存取的問題。';

  @override
  String get linuxMountGuideStep1 => '1. 開啟系統的「磁碟 (Disks)」管理員';

  @override
  String get linuxMountGuideStep2 => '2. 選取包含音樂的分割區，點選 ⚙️ 齒輪圖示（附加分割區選項）';

  @override
  String get linuxMountGuideStep3 => '3. 選擇「編輯掛載選項」，關閉「使用者工作階段預設值」並勾選「系統啟動時掛載」';

  @override
  String get linuxMountGuideOpenButton => '開啟磁碟管理員 (Disks)';

  @override
  String get unmute => '取消靜音';

  @override
  String get mute => '靜音';

  @override
  String get disableSystemTray => '停用系統匣';

  @override
  String get restoreWindow => '還原視窗';

  @override
  String get hideWindow => '隱藏視窗';

  @override
  String get onboardingAndroidBatteryTitle => '背景播放防誤殺設定';

  @override
  String get onboardingAndroidBatteryDescription =>
      '由於 Android 系統的電池管理策略非常嚴格，為了防止音樂在背景播放時被系統強制關閉，建議將 Vynody 的電池使用限制設定為「無限制」（Unrestricted）。';

  @override
  String get onboardingAndroidBatteryStep1 => '1. 點選下方的「前往設定」按鈕。';

  @override
  String get onboardingAndroidBatteryStep2 => '2. 在系統彈窗中允許忽略電池最佳化，或者跳轉到電池設定頁面。';

  @override
  String get onboardingAndroidBatteryStep3 =>
      '3. 如果跳轉至設定清單，選擇「無限制」或「允許背景活動／不限制電池使用」。';

  @override
  String get onboardingAndroidBatteryButton => '前往設定';

  @override
  String get onboardingAndroidBatteryStatusOptimized => '目前狀態：已限制（可能導致背景播放中斷）';

  @override
  String get onboardingAndroidBatteryStatusUnrestricted =>
      '目前狀態：無限制（建議，背景播放已保護）';

  @override
  String get onboardingAndroidMediaTitle => '存取手機音樂庫';

  @override
  String get onboardingAndroidMediaDescription =>
      '授權後，Vynody 可直接讀取系統媒體庫中的所有音樂，無需手動選擇資料夾。不授權也可以手動匯入指定資料夾中的音樂。';

  @override
  String get onboardingAndroidMediaStep1 => '1. 即開即用：直接顯示手機裡已有的全部音樂';

  @override
  String get onboardingAndroidMediaStep2 => '2. 自動發現：新下載或傳入的音樂自動出現在樂庫中';

  @override
  String get onboardingAndroidMediaStep3 =>
      '3. 隱私安全：僅在本機讀取音訊檔案，不會自動上傳你的音樂庫（使用 AI 歌詞等雲端服務除外）';

  @override
  String get onboardingAndroidMediaButton => '授權存取音樂庫';

  @override
  String get onboardingAndroidMediaStatusGranted => '目前狀態：已授權（推薦）';

  @override
  String get onboardingAndroidMediaStatusNotGranted => '目前狀態：未授權（可稍後手動匯入資料夾）';

  @override
  String get exitApp => '離開';

  @override
  String get openPlaybackOnDirectorySongTap => '點擊歌曲後跳轉到播放頁';

  @override
  String get openPlaybackOnDirectorySongTapDescription =>
      '在目錄頁點擊歌曲播放時，自動跳轉至全螢幕播放介面';

  @override
  String get defaultToLyricsModeOnPlaybackOpen => '進入播放頁預設顯示歌詞';

  @override
  String get defaultToLyricsModeOnPlaybackOpenDescription =>
      '打開全螢幕播放介面時，預設自動切至歌詞顯示模式';

  @override
  String get rewindToStartOnPrevious => '點擊上一首回到歌曲開頭';

  @override
  String get rewindToStartOnPreviousDescription =>
      '當前播放時長超過 3 秒時，點擊上一首將回到歌曲開頭，而不是直接跳轉上一首';

  @override
  String get tapCoverToEnterLyricsMode => '點選封面可以進入歌詞模式';

  @override
  String get longPressLyricsPanelToOpenMenu => '長按歌詞面板可以調出選單';

  @override
  String get gotIt => '我知道了';

  @override
  String get doubleSpeedPlayingSwipeUpToLock => '快進播放中... 往上滑動鎖定';

  @override
  String get doubleSpeedLockedSwipeDownToUnlock => '已鎖定快進播放。長按並向下滑動解鎖';

  @override
  String get doubleSpeedUnlocked => '已解除快進鎖定';

  @override
  String get lyricsImportExportHeader => '匯入與匯出';

  @override
  String get exportAction => '匯出';

  @override
  String get importAction => '匯入';

  @override
  String get exportLyricsLabel => '匯出歌詞備份';

  @override
  String get exportLyricsDescription => '將所有快取和已調整的歌詞匯出為 JSON 檔案';

  @override
  String get importLyricsLabel => '匯入歌詞備份';

  @override
  String get importLyricsDescription => '從匯出的 JSON 檔案匯入歌詞快取';

  @override
  String get importLyrics => '匯入歌詞';

  @override
  String get importLyricsSuccess => '歌詞匯入成功';

  @override
  String get importLyricsFailed => '歌詞匯入失敗';

  @override
  String get emptyLyricsFile => '歌詞檔案內容為空';

  @override
  String exportSuccess(int count) {
    return '成功匯出 $count 首歌詞。';
  }

  @override
  String exportFailed(String error) {
    return '匯出失敗：$error';
  }

  @override
  String importSuccess(int count) {
    return '匯入完成！成功匯入 $count 首歌詞。';
  }

  @override
  String importFailed(String error) {
    return '匯入失敗：$error';
  }

  @override
  String get importConflictsTitle => '匯入衝突';

  @override
  String importConflictsMessage(int conflictCount) {
    return '備份中發現 $conflictCount 首歌詞存在衝突（本地存在但內容不同）。請選擇處理方式：';
  }

  @override
  String get overwriteAll => '全部覆寫';

  @override
  String get skipAllConflicts => '跳過衝突';

  @override
  String get decideOneByOne => '逐一決定';

  @override
  String conflictResolutionTitle(int current, int total) {
    return '解決衝突（$current/$total）';
  }

  @override
  String get conflictExistingLabel => '現有歌詞';

  @override
  String get conflictImportedLabel => '匯入歌詞';

  @override
  String conflictSourceLabel(String source) {
    return '來源：$source';
  }

  @override
  String conflictTimeLabel(String time) {
    return '時間：$time';
  }

  @override
  String get overwriteThis => '覆寫';

  @override
  String get skipThis => '跳過';

  @override
  String get overwriteRemaining => '覆寫所有剩餘項目';

  @override
  String get skipRemaining => '跳過所有剩餘項目';

  @override
  String get invalidBackupFile => '無效的備份檔案';

  @override
  String get exportLogs => '匯出日誌';

  @override
  String get supportOnAfdian => '在愛發電支持我們';

  @override
  String get exportLogsSuccess => '日誌已成功匯出';

  @override
  String get exportLogsFailed => '匯出日誌失敗';

  @override
  String get noLogFileFound => '未找到日誌檔案';

  @override
  String get uiDisplayScale => '介面顯示縮放';

  @override
  String get uiDisplayScaleDescription => '全域調整所有介面元件與文字大小，適應車機大螢幕';

  @override
  String get uiDisplayScaleDialogTitle => '介面顯示縮放 / 車機模式';

  @override
  String uiDisplayScaleCurrent(int percent) {
    return '目前縮放: $percent%';
  }

  @override
  String get audioSettings => '音訊設定';

  @override
  String get audioSettingsDescription => '管理音訊輸出、等化器、淡入淡出與響度均衡設定。';

  @override
  String get equalizerBandCount => '等化器頻段數量';

  @override
  String get equalizerBandCountDescription => '設定等化器面板顯示的頻段數量，高頻段模式將自動開啟平滑橫向滾動';

  @override
  String bandsCountOption(int count) {
    return '$count 段';
  }

  @override
  String get enableFadeEffect => '音訊淡入淡出';

  @override
  String get enableFadeEffectDescription => '在切換歌曲、播放/暫停時啟用平滑淡入淡出和交叉疊化過渡';

  @override
  String get buttonLayoutSettings => '按鈕排序';

  @override
  String get playbackButtonLayoutTitle => '播放頁按鈕佈局';

  @override
  String get playbackButtonLayoutDescription => '自訂播放頁 7 按鈕列與 5 按鈕列的按鈕顯示與排列順序';

  @override
  String get topButtonsRowTitle => '7按鈕列排序';

  @override
  String get mainButtonsRowTitle => '5按鈕列左右側按鈕';

  @override
  String get mainControlsLeftButton => '左側按鈕';

  @override
  String get mainControlsRightButton => '右側按鈕';

  @override
  String get lyricsHeaderRightButtonTitle => '歌詞標題列收起時右側按鈕';

  @override
  String get resetButtonOrder => '恢復預設佈局';

  @override
  String get btnMore => '更多選單';

  @override
  String get btnFavorite => '收藏';

  @override
  String get btnPlaylistMode => '播放模式';

  @override
  String get btnShuffle => '隨機播放';

  @override
  String get btnTagCompletion => '標籤自動補全';

  @override
  String get btnSleepTimer => '定時關閉';

  @override
  String get btnEqualizer => '音效';

  @override
  String get btnVisualizer => '律動/頻譜';

  @override
  String get btnVolume => '音量';

  @override
  String get remoteControlAction => '遠端控制';

  @override
  String get remoteControlRequestTitle => '遠端控制請求';

  @override
  String remoteControlRequestFrom(String name) {
    return '裝置「$name」請求控制本機播放';
  }

  @override
  String get remotePinPairHint => '請在控制端輸入以下配對驗證碼：';

  @override
  String get remotePinExpiresIn => '驗證碼有效期限：';

  @override
  String get allowDirectly => '直接允許';

  @override
  String get enterRemotePinTitle => '裝置配對';

  @override
  String enterRemotePinPrompt(String name) {
    return '請輸入裝置「$name」螢幕上顯示的 4 位配對驗證碼：';
  }

  @override
  String get remotePinInvalid => '驗證碼錯誤或已失效，請重試';

  @override
  String remotePinCooldown(int seconds) {
    return '驗證碼錯誤，請在 $seconds 秒後重試';
  }

  @override
  String remotePinAttemptsRemaining(int count) {
    return '（剩餘 $count 次機會）';
  }

  @override
  String get remotePinTooManyAttempts => '錯誤次數過多，配對已失效，請重新連接';

  @override
  String get remoteConnected => '已連線';

  @override
  String get remoteConnecting => '正在連線...';

  @override
  String get remoteDisconnect => '中斷連線';

  @override
  String get remoteConnectFailed => '遠端連線失敗';

  @override
  String controlledByRemoteDevices(String devices) {
    return '正在接受以下裝置的遠端控制: $devices';
  }

  @override
  String get trustedDevicesTitle => '已信任遙控裝置';

  @override
  String get manageTrustedDevicesTitle => '管理已信任遙控裝置';

  @override
  String get removeTrustedDevice => '移除信任';

  @override
  String get noMusicPlaying => '目前未在播放';

  @override
  String get previousSong => '上一首';

  @override
  String get nextSong => '下一首';

  @override
  String get shufflePlayback => '隨機播放';

  @override
  String get allowRemoteControlTitle => '允許被遠端控制';

  @override
  String get allowRemoteControlSubtitle => '允許區域網路內的其他裝置在配對後控制本機音樂播放';

  @override
  String get onlyAllowTrustedRemoteControlTitle => '僅允許受信任的裝置控制';

  @override
  String get onlyAllowTrustedRemoteControlSubtitle =>
      '僅允許已信任裝置直接連線，靜默拒絕所有新裝置配對請求';

  @override
  String get onlyTrustedDevicesNoDevicesHint => '目前暫無受信任裝置，請先配對裝置';

  @override
  String get onlyTrustedRemoteDevicesAllowed => '該主機僅允許受信任的裝置控制';

  @override
  String get remoteControlDisabledOnHost => '對方裝置未開啟允許遠端控制';

  @override
  String get trustThisDevice => '信任該裝置，以後預設允許連線';

  @override
  String get remoteRequestRejected => '對方已拒絕連線請求';

  @override
  String get turkishLanguage => '土耳其文';

  @override
  String get nativeLanguageTr => 'Türkçe';

  @override
  String trustedDevicesCount(int count) {
    return '已信任 $count 台裝置';
  }

  @override
  String get noTrustedDevices => '暫無已信任的裝置';

  @override
  String get noTrustedDevicesHint => '在接受配對時勾選「信任該裝置」後將在此顯示';

  @override
  String pairedAtFormat(String time) {
    return '配對時間: $time';
  }

  @override
  String transferCancelled(String direction) {
    return '$direction已取消';
  }

  @override
  String get audioFiles => '音訊檔案';

  @override
  String get remotePairCancelledByClient => '對方已取消配對請求';

  @override
  String get proFeatureAiLyricsTitle => 'AI 逐字歌詞與翻譯';

  @override
  String get proFeatureAiLyricsDesc => '大模型智慧生成逐字/卡拉OK歌詞、時間軸打軸與多語言翻譯';

  @override
  String get proFeatureTagCompletionTitle => '歌曲元數據自動補全';

  @override
  String get proFeatureTagCompletionDesc => '基於 MusicBrainz 自動補全歌曲標籤與專輯元數據資訊';

  @override
  String get proFeatureEqualizerTitle => '多段音訊等化器與播放速度 (EQ)';

  @override
  String get proFeatureEqualizerDesc => '專業級多頻段音訊調節、0.5x~5.0x 變速播放、前级放大與聲音風格自訂';

  @override
  String get proFeatureCustomThemeColorTitle => '全色域主題與進階配色';

  @override
  String get proFeatureCustomThemeColorDesc => '解鎖調色盤自由拾色與全套專屬進階預設主題色';

  @override
  String get proFeatureFftVisualizerTitle => '即時音訊 FFT 頻譜';

  @override
  String get proFeatureFftVisualizerDesc =>
      '沉浸式音訊視覺化動效與多樣式頻譜，支援平滑波浪、浮動頂帽、環形光暈、點陣矩陣、對稱鏡像波等 6 種頻譜樣式';

  @override
  String get proFeatureWaveformBarTitle => '動態音訊波形進度條';

  @override
  String get proFeatureWaveformBarDesc => '即時擷取音訊振幅波形，高幀率動態互動進度條';

  @override
  String get proFeatureLanSharingTitle => '跨裝置歌單歌詞同步與區域網路互傳';

  @override
  String get proFeatureLanSharingDesc => '多端極速同步歌單、歌詞與曲庫檔案，區域網路點對點免流量傳輸';

  @override
  String get proFeatureRemoteControlTitle => '多端遠端控制';

  @override
  String get proFeatureRemoteControlDesc => '手機、平板與電腦端無縫聯動與切歌遙控';

  @override
  String get proFeatureTranscoderTitle => '音訊批次轉碼工具';

  @override
  String get proFeatureTranscoderDesc => '無損格式快速壓縮轉換與隨身裝置批次匯出';

  @override
  String get proFeatureCloudLibraryTitle => '雲端媒體庫';

  @override
  String get proFeatureCloudLibraryDesc =>
      '支援掛載與串流 WebDAV、Navidrome、Jellyfin 及 SMB 媒體伺服器';

  @override
  String get proFeatureDynamicMeshBackgroundTitle => '流體 Mesh 動態背景';

  @override
  String get proFeatureDynamicMeshBackgroundDesc => '基於封面色彩的高畫質流體漸變動效與流動速度自訂';

  @override
  String get proFeatureCustomImageBackgroundTitle => '自訂播放背景桌布';

  @override
  String get proFeatureCustomImageBackgroundDesc => '自由匯入本機高畫質桌布與照片作為播放頁沉浸背景';

  @override
  String get proFeatureBlendedArtworkBackgroundTitle => '大螢幕融合封面背景';

  @override
  String get proFeatureBlendedArtworkBackgroundDesc =>
      '無界貼邊封面搭配邊緣柔焦與雙色氛圍漸層，呈現劇院級大螢幕視覺體驗';

  @override
  String get proFeatureWasapiExclusiveTitle => 'WASAPI 獨佔輸出與 Bit-Perfect';

  @override
  String get proFeatureWasapiExclusiveDesc =>
      '繞過 Windows 系統混音器直接獨佔音訊硬體，實現原生取樣率直出與發燒級點對點輸出';

  @override
  String get proCommunityUnlocked => '社群完全版已永久解鎖全部高級特性';

  @override
  String proTrialActive(int days) {
    return '免費試用期生效中 (剩餘 $days 天)';
  }

  @override
  String get proTrialExpired => '免費試用期已結束，升級解鎖高級體驗';

  @override
  String get proPermanentlyActivated => '已永久啟用全部 Pro 功能';

  @override
  String proStatusTrialTitle(int days) {
    return '授權狀態：$days 天免費試用期中';
  }

  @override
  String get proStatusTrialExpiredTitle => '授權狀態：試用已結束 (部分功能受限)';

  @override
  String get proStatusActivatedTitle => '授權狀態：已啟用 Vynody Pro';

  @override
  String proSettingsTrialRemaining(int days) {
    return '剩餘 $days 天試用期';
  }

  @override
  String get proSettingsUpgradePrompt => '可升級解鎖 AI 歌詞、FFT 頻譜與高級特性';

  @override
  String get proSettingsLifetimeNotice => '享有全部高級特性與更新支援';

  @override
  String proSettingsCardTrialSubtitle(int days) {
    return '剩餘 $days 天 · 暢享 AI 逐字歌詞、跨裝置同步等全功能';
  }

  @override
  String get proSettingsCardExpiredSubtitle => '升級解鎖 AI 逐字歌詞生成、跨裝置同步與進階功能';

  @override
  String get proSettingsCardActivatedSubtitle => '已解鎖 AI 逐字歌詞、跨裝置同步等全部特權';

  @override
  String get proSettingsUpgrade => '升級';

  @override
  String get proSettingsView => '檢視';

  @override
  String get connectingToStore => '正在連線商店...';

  @override
  String get buyFullVersionWindowsTrial => '前往微軟商店提前購買完整版';

  @override
  String get buyFullVersionWindows => '前往微軟商店購買完整版';

  @override
  String unlockProLifetimeWithPrice(String price) {
    return '$price 永久解鎖 Pro 全功能';
  }

  @override
  String get buyProTrialEarly => '提前購買永久解鎖 Pro';

  @override
  String get upgradeToProNow => '立即升級解鎖 Pro 全功能';

  @override
  String get iUnderstand => '我知道了';

  @override
  String get restorePurchases => '恢復已購記錄';

  @override
  String get redeemCode => '兌換優惠碼';

  @override
  String get restoringPurchases => '正在恢復已購記錄...';

  @override
  String get sharingProDescription =>
      '區域網路互聯為 Vynody Pro 專屬高級功能。解鎖後可在同一區域網路下實現極速歌曲互傳、曲庫同步與跨裝置無線遙控。';

  @override
  String get sharingHighlightSpeedTitle => '極速區域網路互傳';

  @override
  String get sharingHighlightSpeedDesc =>
      '同 Wi-Fi 區域網路內點對點極速傳輸無損音訊與完整歌單，免流量、免壓縮。';

  @override
  String get sharingHighlightSyncTitle => '曲庫與歌詞同步';

  @override
  String get sharingHighlightSyncDesc => '跨裝置一鍵推送已下載的歌詞檔案與歌曲，快速保持多終端音樂庫一致。';

  @override
  String get sharingHighlightRemoteTitle => '跨端無線遙控';

  @override
  String get sharingHighlightRemoteDesc => '手機、平板與電腦無縫互聯，隨時隨地無線遙控播放、切歌與音量調節。';

  @override
  String get sharingHighlightSecurityTitle => '端到端 TLS 安全加密';

  @override
  String get sharingHighlightSecurityDesc =>
      '區域網路通訊全鏈路 TLS 憑證加密與裝置信任配對，確保個人傳輸私密與安全。';

  @override
  String get upgradeToProToUnlock => '升級至 Vynody Pro 解鎖';

  @override
  String get proOneTimePurchaseNotice => '一次性購買，永久解鎖目前平台所有 Pro 高級特權';

  @override
  String get proOneTimePurchaseNoticeApple =>
      '一次性購買，永久解鎖 Apple 平台全部高級功能（iPhone / iPad / Mac）';

  @override
  String get proUniversalPurchaseNoticeApple => '一次購買，iPhone、iPad 和 Mac 均可使用';

  @override
  String get iapPurchaseSuccess => 'Vynody Pro 購買成功！感謝您的支持！';

  @override
  String get iapRestoreSuccess => '已成功恢復 Vynody Pro 購買權益！';

  @override
  String iapPurchaseCancelledOrFailed(String message) {
    return '購買未完成或已取消: $message';
  }

  @override
  String get tabLanSharing => '區域網路互傳 & 遙控';

  @override
  String get tabCloudServers => '雲端媒體庫';

  @override
  String get addRemoteServer => '新增媒體伺服器';

  @override
  String get editRemoteServer => '編輯媒體伺服器';

  @override
  String get serverName => '伺服器名稱';

  @override
  String get serverNameAlreadyExists => '伺服器名稱已存在，請使用其他名稱';

  @override
  String get serverType => '服務類型';

  @override
  String get serverUrl => '伺服器位址 (URL)';

  @override
  String get serverUsername => '使用者名稱';

  @override
  String get serverPassword => '密碼 / Token';

  @override
  String get customPath => '自訂路徑 (選填)';

  @override
  String get maxBitRate => '轉碼位元速率限制 (kbps)';

  @override
  String get ignoreSsl => '忽略 SSL 憑證檢查';

  @override
  String get connectionSuccess => '連線成功';

  @override
  String get connectionFailed => '連線失敗';

  @override
  String get noRemoteServers => '尚未新增媒體伺服器';

  @override
  String get noRemoteServersDesc =>
      '新增 Navidrome (Subsonic) 或 WebDAV 伺服器，暢享自建私有雲音樂';

  @override
  String get browseServer => '瀏覽';

  @override
  String get manageServer => '管理';

  @override
  String get deleteServerConfirm => '確定要刪除此媒體伺服器連線嗎？';

  @override
  String get remoteSongCannotEditTags => '遠端歌曲無法修改標籤';

  @override
  String get addToServerPlaylist => '新增至伺服器播放清單';

  @override
  String get addToLocalPlaylist => '新增至本地播放清單';

  @override
  String get serverPlaylists => '伺服器播放清單';

  @override
  String get localPlaylists => '本地播放清單';

  @override
  String get createNewServerPlaylist => '建立伺服器播放清單';

  @override
  String get downloadSong => '下載歌曲';

  @override
  String get downloadAlbum => '下載整張專輯';

  @override
  String get downloadArtist => '下載演出者全部歌曲';

  @override
  String downloadStarted(Object title) {
    return '正在下載: $title';
  }

  @override
  String downloadCompleted(Object title) {
    return '已儲存至本地音樂庫: $title';
  }

  @override
  String downloadFailed(Object error) {
    return '下載失敗: $error';
  }

  @override
  String get alreadyDownloaded => '此歌曲已存在於本地音樂庫';

  @override
  String get starItem => '加入伺服器最愛';

  @override
  String get unstarItem => '取消伺服器最愛';

  @override
  String get starredSuccess => '已加入伺服器最愛';

  @override
  String get unstarredSuccess => '已取消伺服器最愛';

  @override
  String batchDownloadStarted(Object count) {
    return '正在背景下載 $count 首歌曲...';
  }

  @override
  String batchDownloadCompleted(Object count) {
    return '已下載 $count 首歌曲至本地音樂庫';
  }

  @override
  String get viewAlbum => '查看專輯';

  @override
  String get viewArtist => '查看演出者';

  @override
  String get downloadManager => '下載管理';

  @override
  String get downloadingTab => '正在下載';

  @override
  String get completedTab => '已完成';

  @override
  String get pauseAll => '全部暫停';

  @override
  String get resumeAll => '全部繼續';

  @override
  String get cancelAll => '全部取消';

  @override
  String get clearCompleted => '清除記錄';

  @override
  String get noActiveDownloads => '目前沒有正在進行的下載任務';

  @override
  String get noCompletedDownloads => '尚無已完成的下載記錄';

  @override
  String get viewDownloadProgress => '查看進度';

  @override
  String get addedToDownloadQueue => '已加入下載佇列';

  @override
  String batchAddedToDownloadQueue(Object count) {
    return '已將 $count 首歌曲加入下載佇列';
  }

  @override
  String get downloadFolder => '下載儲存位置';

  @override
  String get downloadAllAudio => '下載資料夾內所有音訊';

  @override
  String get starredSongs => '我喜愛的音樂';

  @override
  String get starredSongsDesc => 'Navidrome 伺服器已收藏歌曲';

  @override
  String get starredArtists => '已收藏歌手';

  @override
  String get starredAlbums => '已收藏專輯';

  @override
  String get shuffleAlbumOrder => '隨機打亂專輯順序';

  @override
  String get threeDView => '3D 檢視';

  @override
  String receiveFailed(Object fileName) {
    return '接收「$fileName」失敗';
  }

  @override
  String get quickPresets => '快速預設';

  @override
  String get presetStandard => '100% 標準';

  @override
  String get presetModerate => '125% 適中';

  @override
  String get presetCarRecommended => '135% 車載推薦';

  @override
  String get presetLarge => '150% 特大';

  @override
  String get safFallbackScanningNotice => '（未授予媒體庫權限，已啟用儲存存取架構進行相容掃描，速度可能較慢）';

  @override
  String get justNow => '剛剛';

  @override
  String minutesAgo(Object minutes) {
    return '$minutes分鐘前';
  }

  @override
  String todayTime(Object time) {
    return '今天 $time';
  }

  @override
  String yesterdayTime(Object time) {
    return '昨天 $time';
  }

  @override
  String get playlists => '歌單';

  @override
  String get songs => '歌曲';

  @override
  String createdPlaylistSuccess(String name) {
    return '已建立歌單: $name';
  }

  @override
  String get loadingAlbumTracks => '正在載入專輯曲目...';

  @override
  String get loadingArtistTracks => '正在載入藝術家歌曲...';

  @override
  String get downloadPrepLoadingTracks => '正在載入曲目';

  @override
  String get downloadPrepQueueingTracks => '正在加入下載佇列';

  @override
  String trackLoadLoadedKnown(int loaded, int total) {
    return '已載入 $loaded / 共 $total 首';
  }

  @override
  String trackLoadLoadedUnknown(int loaded) {
    return '已載入 $loaded 首';
  }

  @override
  String trackLoadQueuedKnown(int loaded, int total) {
    return '已加入 $loaded / 共 $total 首';
  }

  @override
  String trackLoadQueuedUnknown(int loaded) {
    return '已加入 $loaded 首';
  }

  @override
  String get loadingFolderAudio => '正在載入資料夾音訊...';

  @override
  String get noAudioFilesInFolder => '該資料夾內沒有音訊檔案';

  @override
  String failedToLoadFolder(String error) {
    return '載入資料夾失敗: $error';
  }

  @override
  String get starFailed => '收藏失敗';

  @override
  String playAlbumFailed(String error) {
    return '播放專輯失敗: $error';
  }

  @override
  String get sortAllAZ => '全部 (A-Z)';

  @override
  String get sortRecentlyPlayed => '最近播放';

  @override
  String get sortMostPlayed => '最多播放';

  @override
  String get sortStarred => '已收藏';

  @override
  String get sortRandom => '隨機';

  @override
  String get filterAlbums => '篩選專輯...';

  @override
  String get filterSongs => '篩選歌曲...';

  @override
  String get noSongsOnServer => '伺服端未找到歌曲';

  @override
  String get noMatchingSongs => '沒有匹配的歌曲';

  @override
  String get searchInGenre => '在這個流派內搜尋專輯或歌曲';

  @override
  String get noMatchingInGenre => '沒有匹配的專輯或歌曲';

  @override
  String get searchInArtist => '在這位藝術家內搜尋專輯或歌曲';

  @override
  String get noMatchingInArtist => '沒有匹配的專輯或歌曲';

  @override
  String get searchInYear => '在這一年裡搜尋專輯或歌曲';

  @override
  String get noMatchingInYear => '沒有匹配的專輯或歌曲';

  @override
  String errorLoadingSongs(String error) {
    return '載入歌曲失敗: $error';
  }

  @override
  String get starredSongsOnly => '已收藏';

  @override
  String get loadMore => '載入更多';

  @override
  String get filterArtists => '篩選藝術家...';

  @override
  String get searchPlaylists => '搜尋歌單...';

  @override
  String get searchRemoteHint => '搜尋歌曲、專輯、藝術家...';

  @override
  String get searchLibraryHint => '搜尋歌曲、專輯、藝術家、歌單...';

  @override
  String errorLoadingAlbums(String error) {
    return '載入專輯失敗: $error';
  }

  @override
  String get noAlbumsOnServer => '伺服端未找到專輯';

  @override
  String get noMatchingAlbums => '沒有匹配的專輯';

  @override
  String get playAlbum => '播放專輯';

  @override
  String get shuffleAlbum => '隨機播放專輯';

  @override
  String errorLoadingArtists(String error) {
    return '載入藝術家失敗: $error';
  }

  @override
  String get noArtistsFound => '未找到藝術家';

  @override
  String get noMatchingArtists => '沒有匹配的藝術家';

  @override
  String get noArtistSelected => '未選擇藝術家';

  @override
  String errorLoadingPlaylists(String error) {
    return '載入歌單失敗: $error';
  }

  @override
  String get noPlaylistsFound => '未找到歌單';

  @override
  String get noMatchingPlaylists => '沒有匹配的歌單';

  @override
  String get noPlaylistSelected => '未選擇歌單';

  @override
  String get typeToSearch => '輸入內容以開始搜尋';

  @override
  String get albumNotFound => '未找到專輯詳情';

  @override
  String playingTracksCount(int count) {
    return '正在播放 $count 首歌曲';
  }

  @override
  String get artistNotFound => '伺服端未找到該藝術家詳情';

  @override
  String get noTracksForArtist => '未找到該藝術家的歌曲';

  @override
  String get noAlbumsForArtist => '未找到該藝術家的專輯';

  @override
  String get playlistNotFound => '伺服端未找到該歌單詳情';

  @override
  String removedFromPlaylistSuccess(String title) {
    return '已從歌單移除 \"$title\"';
  }

  @override
  String get removeTrackFailed => '移除歌曲失敗';

  @override
  String get playlistDeleted => '歌單已刪除';

  @override
  String get deletePlaylistFailed => '刪除歌單失敗';

  @override
  String byAuthor(String author) {
    return '建立者: $author';
  }

  @override
  String get downloadAllTracks => '全部下載';

  @override
  String get downloadFailedGeneric => '下載失敗';

  @override
  String downloadPaused(String progress) {
    return '已暫停 ($progress%)';
  }

  @override
  String get waitingInQueue => '排隊等待中...';

  @override
  String get downloadCancelled => '已取消';

  @override
  String get remoteServerDownloadsDisabled => '伺服器已關閉下載';

  @override
  String get remoteDownloadNotAudioResponse => '伺服器傳回錯誤頁而非音訊，請檢查反向代理設定';

  @override
  String get remoteDownloadUnauthorized => '伺服器拒絕下載：驗證失敗或沒有下載權限';

  @override
  String get remoteDownloadTrackMissing => '伺服器上找不到該曲目，可能已刪除或無權存取';

  @override
  String fileNotFoundAtPath(String path) {
    return '未找到檔案: $path';
  }

  @override
  String addedTracksToPlaylistSuccess(int count, String name) {
    return '已將 $count 首歌曲新增至 \"$name\"';
  }

  @override
  String get addToPlaylistFailed => '新增至歌單失敗';

  @override
  String errorAddingToPlaylist(String error) {
    return '新增至歌單出錯: $error';
  }

  @override
  String createdPlaylistWithTracksSuccess(String name, int count) {
    return '已建立歌單 \"$name\" 並新增 $count 首歌曲';
  }

  @override
  String get createServerPlaylistFailed => '建立伺服端歌單失敗';

  @override
  String errorCreatingPlaylist(String error) {
    return '建立歌單出錯: $error';
  }

  @override
  String get noServerPlaylistsFound => '暫無伺服端歌單';

  @override
  String get download => '下載';

  @override
  String get resume => '繼續';

  @override
  String get remove => '移除';

  @override
  String get refresh => '重新整理';

  @override
  String get copyFilePath => '複製檔案路徑';

  @override
  String get openFolder => '打開資料夾';

  @override
  String get copyFolderName => '複製資料夾名稱';

  @override
  String get copyFolderPath => '複製資料夾路徑';

  @override
  String errorWithMessage(String error) {
    return '錯誤: $error';
  }

  @override
  String get importPlaylist => '匯入播放清單';

  @override
  String get exportPlaylist => '匯出播放清單';

  @override
  String get exportPlaylistAsM3u => '匯出為 M3U';

  @override
  String importPlaylistSuccess(String name, int count) {
    return '成功匯入播放清單「$name」（共 $count 首歌曲）';
  }

  @override
  String get exportPlaylistSuccess => '播放清單已匯出';

  @override
  String importPlaylistFailed(String error) {
    return '匯入播放清單失敗: $error';
  }

  @override
  String exportPlaylistFailed(String error) {
    return '匯出播放清單失敗: $error';
  }

  @override
  String get noSongsInPlaylist => '播放清單中沒有歌曲';

  @override
  String get sendPlaylistsToDeviceAction => '傳送播放清單到裝置';

  @override
  String get selectPlaylistsToSend => '選擇要傳送的播放清單';

  @override
  String sendPlaylistsSuccess(int count) {
    return '成功傳送 $count 個播放清單';
  }

  @override
  String receivePlaylistsSuccess(int count) {
    return '成功接收 $count 個播放清單';
  }

  @override
  String sendPlaylistsFailed(String error) {
    return '傳送播放清單失敗: $error';
  }

  @override
  String syncingPlaylistsToDevice(String device) {
    return '正在傳送播放清單到「$device」...';
  }

  @override
  String get incomingPlaylistImportTitle => '收到播放清單共享請求';

  @override
  String incomingPlaylistImportFrom(
    String senderName,
    int count,
    int songsCount,
  ) {
    return '裝置「$senderName」請求向您傳送 $count 個播放清單（共 $songsCount 首歌曲）。';
  }

  @override
  String get noPlaylistsAvailable => '暫無可用播放清單';

  @override
  String get playlistRequestRejected => '播放清單共享請求已被對方拒絕';

  @override
  String get windowsAudioOutputTitle => '音訊輸出模式 (Windows)';

  @override
  String get windowsAudioOutputDescription =>
      '選擇共享輸出或 WASAPI 獨佔輸出模式（獨佔模式可繞過 Windows 系統混音器，實現高保真 Bit-Perfect 點對點播放）。';

  @override
  String get audioOutputModeShared => '標準共享模式 (Shared)';

  @override
  String get audioOutputModeExclusive =>
      'WASAPI 獨佔模式 (Exclusive / Bit-Perfect)';

  @override
  String get audioOutputDeviceTitle => '音訊輸出裝置';

  @override
  String get audioOutputDeviceDefault => '系統預設音訊裝置';

  @override
  String get wasapiBitPerfectTitle => '自動切換取樣率 (Bit-Perfect)';

  @override
  String get wasapiBitPerfectDescription =>
      '跟隨音源檔案的原生取樣率和聲道動態配置 DAC 硬體輸出，避免重取樣失真。';

  @override
  String get wasapiReleaseOnPauseTitle => '暫停時釋放獨佔佔用';

  @override
  String get wasapiReleaseOnPauseDescription => '播放暫停時臨時釋放音訊裝置，允許其他應用程式發聲。';

  @override
  String get activeHardwareFormatTitle => '目前硬體輸出規格';

  @override
  String get activeHardwareFormatDescription => 'DAC 實際工作取樣率與位元深度';

  @override
  String get activeHardwareBitPerfectBadge => 'Bit-Perfect 點對點直通';

  @override
  String get exclusiveModeTitle => '獨佔模式';

  @override
  String get exclusiveModeTooltip => 'WASAPI 獨佔模式已啟用（已獨佔音訊輸出裝置）';

  @override
  String get toggleWasapiExclusive => '切換 WASAPI 獨佔模式';

  @override
  String get toggleWasapiExclusiveDescription =>
      '快速在 WASAPI 獨佔輸出與系統共享輸出之間切換 (Windows)';

  @override
  String get wasapiExclusiveShortcutTitle => '快速鍵快速切換';

  @override
  String get wasapiExclusiveShortcutDescription => '使用快速鍵快速在獨佔模式與系統共享輸出間切換';

  @override
  String get wasapiExclusiveEnabledNotice => '已啟用 WASAPI 獨佔模式';

  @override
  String get audioSharedModeEnabledNotice => '已切換至系統共享音訊模式';

  @override
  String get editShortcutTitle => '編輯快速鍵';

  @override
  String get nonRecommendedModelWarningTitle => '非推薦模型提醒';

  @override
  String nonRecommendedModelWarningMessage(
    String currentModel,
    String recommendedModel,
  ) {
    return '目前歌詞生成模型為「$currentModel」，非官方推薦模型（推薦使用「$recommendedModel」）。非推薦模型可能存在生成歌詞不準確、時間軸偏移等問題，是否換成推薦模型？';
  }

  @override
  String get switchAndGenerate => '換成推薦模型';

  @override
  String get continueGeneration => '繼續生成';

  @override
  String get abortGeneration => '中止';

  @override
  String get doNotShowAgain => '以後不再彈出';

  @override
  String get proxySettingsTitle => '網路代理';

  @override
  String get proxySettingsDescription => '設定網路請求、封面載入及音訊串流媒體使用的代理伺服器';

  @override
  String get proxyMode => '代理模式';

  @override
  String get proxyModeSystem => '跟隨系統';

  @override
  String get proxyModeSystemDesc => '自動讀取作業系統設定的網路代理';

  @override
  String get proxyModeDirect => '直連 (不使用代理)';

  @override
  String get proxyModeDirectDesc => '直接連線網路，繞過系統代理與外部代理';

  @override
  String get proxyModeCustom => '自訂代理';

  @override
  String get proxyModeCustomDesc => '手動指定 HTTP 代理伺服器位址與連接埠';

  @override
  String get proxyHost => '代理伺服器位址';

  @override
  String get proxyHostHint => '例如 127.0.0.1 或 proxy.example.com';

  @override
  String get proxyPort => '代理連接埠';

  @override
  String get proxyPortHint => '例如 7890';

  @override
  String get proxyBypass => '繞過代理位址 (白名單)';

  @override
  String get proxyBypassHint => '以逗號或分號分隔，例如: localhost, 127.0.0.1, <local>';

  @override
  String get proxyTestConnection => '測試連線';

  @override
  String get proxyTestSuccess => '代理連線測試成功';

  @override
  String get proxyTestFailed => '代理連線測試失敗';

  @override
  String get proxyHostPortInvalid => '請輸入有效的代理位址和連接埠';

  @override
  String get sortPlaylists => '播放清單排序';

  @override
  String get sortServerOrder => '伺服器原始順序';

  @override
  String get sortRecentlyUpdated => '最近更新';

  @override
  String get sortRecentlyCreated => '最近建立';

  @override
  String get sortCustom => '自訂排序';

  @override
  String get addToMediaLibrary => '加入媒體庫索引';

  @override
  String get removeFromMediaLibrary => '從媒體庫索引移除';

  @override
  String get addedToMediaLibrary => '已加入媒體庫索引，正在背景掃描...';

  @override
  String get removedFromMediaLibrary => '已從媒體庫索引移除';

  @override
  String get indexingRemoteFolders => '正在索引遠端目錄...';

  @override
  String get remoteMediaFolders => '遠端網路目錄';

  @override
  String get remoteFolderAlreadyIndexed => '該目錄已在媒體庫索引中';

  @override
  String get remoteLibraryDisconnectConfirm =>
      '中斷目前的媒體庫？重新進入需要重新連線，正在播放的歌曲不受影響。';

  @override
  String get remoteLibrary => '遠端媒體庫';

  @override
  String get remoteLibraryOverview => '總覽';

  @override
  String get remoteLibraryBadge => '雲端';

  @override
  String get remoteLibraryTooltip => '來自遠端媒體庫';

  @override
  String get remoteSourceTitle => '遠端媒體來源';

  @override
  String get remoteServer => '伺服器';

  @override
  String get remoteChannel => '渠道類型';

  @override
  String get remoteFolder => '所在資料夾';

  @override
  String get remoteFilePath => '遠端路徑';

  @override
  String get copyPath => '複製路徑';

  @override
  String get pathCopied => '已複製路徑至剪貼簿';

  @override
  String get viewInRemoteFolder => '在網路目錄中檢視';

  @override
  String get remoteServerNotFound => '未找到關聯的媒體伺服器';

  @override
  String get visualizerCapDropSpeed => '浮帽下落速度';

  @override
  String get desktopLyrics => '桌面歌詞';

  @override
  String get enableDesktopLyrics => '啟用桌面歌詞';

  @override
  String get enableDesktopLyricsDescription => '在作業系統桌面上顯示置頂半透明懸浮歌詞';

  @override
  String get desktopLyricsWaylandPinHint =>
      '受 Wayland 協定限制，應用程式無法自動全域置頂。請按 Alt+Space 開啟視窗選單，或透過右鍵選單及系統視窗設定手動啟用「始終置頂」。';

  @override
  String get lockDesktopLyrics => '鎖定歌詞位置';

  @override
  String get lockDesktopLyricsDescription => '開啟後固定歌詞視窗位置禁止拖曳移動；懸停依然可呼出控制列及解鎖';

  @override
  String get desktopLyricsShowTranslation => '顯示翻譯 / 雙行歌詞';

  @override
  String get desktopLyricsShowTranslationDescription =>
      '若當前歌曲包含翻譯，則在桌面歌詞中以雙行形式同時展示';

  @override
  String get desktopLyricsShowBackground => '常駐暗色背景';

  @override
  String get desktopLyricsShowBackgroundDescription =>
      '在桌面歌詞底層常駐顯示半透明膠囊背景，改善淺色桌布或複雜視窗下的文字可讀性';

  @override
  String desktopLyricsFontSize(int size) {
    return '歌詞字級大小 ($size px)';
  }

  @override
  String get noTranslationAiPrompt => '當前歌曲暫無翻譯，是否使用 AI 生成翻譯？';

  @override
  String get noKaraokeAiPrompt => '當前歌曲暫無逐字歌詞，是否使用 AI 轉換為逐字/卡拉OK歌詞？';

  @override
  String get wordByWordLyricsEnabled => '已開啟逐字歌詞';

  @override
  String get wordByWordLyricsDisabled => '已關閉逐字歌詞';

  @override
  String get ignoreSslDescription => '適用於自簽名憑證或內網 SSL 憑證';

  @override
  String get copyCoverFailed => '複製封面失敗';

  @override
  String get folderIsEmpty => '資料夾為空';

  @override
  String get openDesktopLyrics => '開啟桌面歌詞';

  @override
  String get closeDesktopLyrics => '關閉桌面歌詞';

  @override
  String get unlockDesktopLyrics => '解鎖桌面歌詞 (恢復拖曳)';

  @override
  String get lockDesktopLyricsTray => '鎖定桌面歌詞 (固定位置)';

  @override
  String get msStoreLaunchFailed => '開啟微軟商店失敗，請前往商店搜尋購買';

  @override
  String get storeConnectFailed => '無法連線至應用程式商店獲取商品資訊，請檢查網路後重試';

  @override
  String get msStoreSyncSuccess => '已同步微軟商店購買與授權狀態';

  @override
  String get allProFeaturesUnlocked => '當前版本無需兌換，所有 Pro 功能已完全開放';

  @override
  String get cannotConnectToMediaServer => '無法連線至媒體庫伺服器，請檢查服務是否開啟';

  @override
  String get playQueue => '播放佇列';

  @override
  String get clearPlaybackQueue => '清空播放佇列';

  @override
  String get confirmClearPlaybackQueue => '確定要清空目前所有待播放的歌曲嗎？';

  @override
  String get exitMultiSelect => '退出多選';

  @override
  String selectedItemsCount(Object count) {
    return '已選 $count 項';
  }

  @override
  String removeFromQueueWithCount(Object count) {
    return '從佇列中移除 ($count 首)';
  }

  @override
  String get cancelSelection => '取消選擇';

  @override
  String get multiSelect => '多選';

  @override
  String get create => '建立';

  @override
  String get moreOptions => '更多選項';

  @override
  String get detachToStandaloneWindow => '分離為獨立視窗';

  @override
  String get closeDrawer => '關閉側欄';

  @override
  String get queueEmptyDragHint => '可從左側媒體庫、目錄或歌單\n直接將歌曲拖曳到此處';

  @override
  String get appendToQueueEnd => '追加到佇列末尾';

  @override
  String addedSongsToQueueEnd(Object count) {
    return '已將 $count 首歌曲追加到佇列末尾';
  }

  @override
  String playlistSongsCleared(Object name) {
    return '已清空【$name】';
  }

  @override
  String playlistDeletedWithName(Object name) {
    return '已刪除歌單【$name】';
  }

  @override
  String get clearSongs => '清空歌曲';

  @override
  String get playlistEmptyDragHint => '可從左側媒體庫拖曳歌曲\n或直接拖曳本機音訊檔案至此';

  @override
  String get standaloneQueueWindowTitle => '播放佇列與歌單 - Vynody';

  @override
  String get standaloneQueueManagerTitle => '播放佇列 - Vynody';

  @override
  String get dockBackToMainWindow => '吸附回主視窗';

  @override
  String get unpin => '取消置頂';

  @override
  String get playNow => '立即播放';

  @override
  String get standalonePlaylistDragHint => '可直接拖曳本機音訊檔案至此新增';

  @override
  String get standaloneQueueDragHint => '從媒體庫、目錄頁或外部將歌曲拖曳到此處';

  @override
  String get closeStandaloneQueue => '關閉獨立播放佇列';

  @override
  String get collapsePlayQueue => '收起播放佇列';

  @override
  String get expandPlayQueue => '展開播放佇列';

  @override
  String get enableLyricsTranslation => '開啟歌詞翻譯';

  @override
  String get disableLyricsTranslation => '關閉歌詞翻譯';

  @override
  String get generateLyricsTranslation => '生成歌詞翻譯';

  @override
  String get enableWordByWordLyrics => '開啟逐字歌詞';

  @override
  String get disableWordByWordLyrics => '關閉逐字歌詞';

  @override
  String get generateWordByWordLyrics => '生成逐字歌詞';

  @override
  String get lyricsTranslationEnabled => '已開啟歌詞翻譯';

  @override
  String get lyricsTranslationDisabled => '已關閉歌詞翻譯';

  @override
  String get enableDescending => '啟用降冪';

  @override
  String get currentlyDescending => '目前為降冪排序';

  @override
  String get currentlyAscending => '目前為升冪排序';

  @override
  String get librarySourceFilterTitle => '媒體庫來源篩選';

  @override
  String get librarySourceAll => '全部音樂';

  @override
  String get librarySourceAllDescription => '包含本機與所有已建立索引的遠端音樂';

  @override
  String get librarySourceLocalOnly => '僅本機裝置';

  @override
  String get librarySourceLocalOnlyDescription => '僅顯示儲存於此裝置的音樂';

  @override
  String get librarySourceIndexedRemote => '已建立索引的遠端伺服器';

  @override
  String get visualizerStyle => '頻譜樣式';

  @override
  String get visualizerStyleBars => '經典柱狀';

  @override
  String get visualizerStyleSmoothWave => '平滑波浪';

  @override
  String get visualizerStyleFloatingBars => '浮動頂帽';

  @override
  String get visualizerStyleRadial => '環形光暈';

  @override
  String get visualizerStyleMatrix => '點陣矩陣';

  @override
  String get visualizerStyleMirroredWave => '對稱鏡像波';

  @override
  String get replaceButton => '替換按鍵';

  @override
  String selectedArtistsWithTotalSongs(Object artistCount, Object songCount) {
    return '已選擇 $artistCount 位演出者 ($songCount 首歌曲)';
  }

  @override
  String get jellyfinAlbum => 'Jellyfin 專輯';

  @override
  String get navidromeAlbum => 'Navidrome 專輯';

  @override
  String get jellyfinArtist => 'Jellyfin 演出者';

  @override
  String get navidromeArtist => 'Navidrome 演出者';

  @override
  String get jellyfinPlaylist => 'Jellyfin 歌單';

  @override
  String get navidromePlaylist => 'Navidrome 歌單';

  @override
  String get unknownPlaylist => '未知歌單';

  @override
  String get loadingServerPlaylists => '正在載入伺服器端歌單...';

  @override
  String get jellyfinMediaDeletionPermissionHint =>
      '（請檢查 Jellyfin 使用者是否開啟「允許刪除媒體」權限）';

  @override
  String get trialResetDialogTitle => '試用期已重置';

  @override
  String trialResetDialogSubtitle(Object days) {
    return '已為您重新開啟 $days 天 Pro 完整試用';
  }

  @override
  String trialResetDialogMessage(Object days) {
    return '由於之前版本存在影響體驗的已知問題，新版本已為您重新重置了 $days 天的完整 Pro 試用期。所有高級功能已恢復可用，感謝您的支持與理解！';
  }

  @override
  String get trialResetDialogButton => '開始體驗';

  @override
  String get eqClippingWarning => '音量過大，為了防止爆音請降低前置增益';

  @override
  String get eqAutoPreamp => '自動降益';

  @override
  String get eqAutoPreampTooltip => '自動調低前置增益以防止爆音';

  @override
  String get lyricsTimelineTitle => '歌詞時間線';

  @override
  String lyricsTimelineSubtitle(int count) {
    return '最多保留最近 $count 次修改快照，可隨時對比與還原';
  }

  @override
  String get lyricsTimelineMaxHistoryLabel => '歌詞時間線記錄上限';

  @override
  String get lyricsTimelineMaxHistoryDescription =>
      '單首歌曲最多保留的歷史修改版本數量（最高 50 條）';

  @override
  String lyricsTimelineMaxHistoryCountOption(int count) {
    return '$count 條';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionDefault(int count) {
    return '$count 條（預設）';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionMax(int count) {
    return '$count 條（最高）';
  }

  @override
  String get restoreThisVersion => '還原此版本';

  @override
  String get noTimelineHistory => '暫無歷史修改記錄';

  @override
  String get noTimelineHistoryHint => '在編輯、平移時間軸或匯入歌詞後，修改快照將自動記錄在此';

  @override
  String get currentVersion => '目前版本';

  @override
  String get timelineActionManualEdit => '手動編輯';

  @override
  String get timelineActionTimelineAdjust => '時間軸調整';

  @override
  String get timelineActionOnlineMatch => '線上匹配';

  @override
  String get timelineActionImportFile => '檔案匯入';

  @override
  String get timelineActionAiGenerate => 'AI 生成';

  @override
  String get timelineActionInitial => '初始歌詞';

  @override
  String get timelineActionRestore => '版本回滾';

  @override
  String get lyricsRestoredSuccess => '已成功還原該版本歌詞';

  @override
  String get genres => '流派';

  @override
  String get viewGenreDetails => '查看流派詳情';

  @override
  String get copyGenreName => '複製流派名稱';

  @override
  String selectedGenresWithTotalSongs(Object genreCount, Object songCount) {
    return '已選擇 $genreCount 個流派 ($songCount 首歌曲)';
  }

  @override
  String get viewYearDetails => '查看年份詳情';

  @override
  String get copyYearName => '複製年份';

  @override
  String get years => '年份';

  @override
  String get unknownYear => '未知年份';

  @override
  String selectedYearsWithTotalSongs(Object yearCount, Object songCount) {
    return '已選擇 $yearCount 個年份 ($songCount 首歌曲)';
  }

  @override
  String get ratedSongs => '已評分';

  @override
  String get thisWeekTop => '本週常聽';

  @override
  String get thisWeekTopSubtitle => '近 7 天循環最多的單曲';

  @override
  String get thisWeekTopAlbumsSubtitle => '近 7 天循環最多的專輯';

  @override
  String get timeMachine => '重溫舊愛';

  @override
  String get timeMachineSubtitle => '重溫好久沒聽的常聽或高分專輯';

  @override
  String get timeMachineSongsSubtitle => '重溫好久沒聽的常聽或高分歌曲';

  @override
  String get emptyTimeMachineSongs => '暫無需要重溫的歌曲';

  @override
  String get topRated => '高評分';

  @override
  String get topRatedSubtitle => '你的 4~5 星典藏歌曲';

  @override
  String get emptyTimeMachine => '暫無需要重溫的專輯';

  @override
  String get emptyTopRated => '暫無 4~5 星評分歌曲';

  @override
  String get emptyThisWeekTop => '本週暫無播放記錄';

  @override
  String get quickEntries => '快速入口';

  @override
  String get viewAll => '查看全部';

  @override
  String get ratedSongsSubtitle => '全部已打分的本機歌曲';

  @override
  String get emptyRatedSongs => '暫無評分歌曲';

  @override
  String get sortRating => '評分星級';

  @override
  String get sortSongTitle => '歌曲標題';

  @override
  String get sortArtist => '藝術家';

  @override
  String get sortByName => '名稱';

  @override
  String get sortAlbumCount => '專輯數量';

  @override
  String get allStars => '全部星級';

  @override
  String get homeTab => '媒體庫';

  @override
  String get allPlaylists => '全部播放清單';

  @override
  String get viewPlaylistDetails => '查看歌單詳情';

  @override
  String get lastFmSectionTitle => 'Last.fm';

  @override
  String get lastFmSectionDescription => '將正在播放的曲目記錄到你的 Last.fm 帳號。';

  @override
  String get lastFmScrobblingEnabledTitle => '啟用上報';

  @override
  String get lastFmScrobblingEnabledDescription => '播放時長達到規則門檻後自動記錄到 Last.fm。';

  @override
  String get lastFmScrobbleRemoteTitle => '包含遠端媒體庫';

  @override
  String get lastFmScrobbleRemoteDescription =>
      '上報 Subsonic、Jellyfin、WebDAV、SMB 中的曲目。若伺服器端已接入 Last.fm，同時開啟會產生重複記錄。';

  @override
  String get lastFmAccountTitle => '帳號';

  @override
  String get lastFmNotConnected => '未連線';

  @override
  String lastFmConnectedAs(Object username) {
    return '已連線：$username';
  }

  @override
  String get lastFmConnect => '連線 Last.fm';

  @override
  String get lastFmCompleteAuthorization => '我已完成授權';

  @override
  String get lastFmDisconnect => '中斷連線';

  @override
  String get lastFmAuthorizationPending => '已在瀏覽器中開啟授權頁面。';

  @override
  String get lastFmAuthorizationHint =>
      '請在瀏覽器中登入 Last.fm 並允許 Vynody 存取你的帳號，完成後回到這裡點擊「我已完成授權」。';

  @override
  String get lastFmAuthorizationSuccess => '已連線 Last.fm。';

  @override
  String lastFmAuthorizationFailed(Object message) {
    return '連線失敗：$message';
  }

  @override
  String get lastFmOpenAuthorizationPage => '重新開啟授權頁面';

  @override
  String lastFmLastScrobble(Object time) {
    return '上次成功上報：$time';
  }

  @override
  String get lastFmNeverScrobbled => '還沒有成功上報的記錄';

  @override
  String lastFmPendingCount(Object count) {
    return '$count 筆待上報';
  }

  @override
  String get lastFmCredentialsMissing => '目前建置未包含 Last.fm 憑證，上報功能無法使用。';

  @override
  String lanSyncLyricsReceived(int added, int updated, int skipped) {
    return '歌詞同步完成：新增 $added 首，更新 $updated 首，略過 $skipped 首';
  }

  @override
  String lanSyncLyricsSent(int count) {
    return '歌詞已傳送：$count 首';
  }

  @override
  String lanSyncLyricsSyncResult(
    int matched,
    int added,
    int updated,
    int skipped,
  ) {
    return '同步完成：符合 $matched 首，新增 $added 首，更新 $updated 首，略過 $skipped 首';
  }

  @override
  String lanSyncPlaylistsReceived(int playlists, int songs) {
    return '已接收 $playlists 個播放清單，共 $songs 首';
  }

  @override
  String lanSyncPlaylistsReceivedPartial(
    int playlists,
    int songs,
    int missing,
  ) {
    return '已接收 $playlists 個播放清單，$songs 首，$missing 首未符合';
  }

  @override
  String lanSyncPlaylistsSent(int playlists, int songs) {
    return '已傳送 $playlists 個播放清單，共 $songs 首';
  }

  @override
  String lanSyncErrorStatus(int status) {
    return '對方傳回錯誤（HTTP $status）';
  }

  @override
  String get lanSyncErrorTimeout => '連線逾時，請確認兩台裝置在同一個網路';

  @override
  String get lanSyncErrorNetwork => '無法連線到裝置';

  @override
  String lanSyncPlaylistsAmbiguous(int count) {
    return '其中 $count 首存在多個候選，已取最可能的一個';
  }

  @override
  String get lanSyncErrorBusy => '這台裝置上一次同步還沒結束，請稍候';

  @override
  String get lanSyncErrorSessionExpired => '傳輸工作階段已過期，請重試';

  @override
  String get lanSyncProgressPreparing => '正在整理要同步的內容…';

  @override
  String get lanSyncProgressTransferring => '正在傳輸';

  @override
  String get lanSyncProgressImporting => '正在匯入';

  @override
  String get lanSyncProgressIngesting => '正在入庫…';

  @override
  String lanSyncProgressCount(int processed, int total) {
    return '$processed/$total';
  }

  @override
  String get lanSyncCancel => '取消';

  @override
  String get lanSyncCancelling => '正在取消…';

  @override
  String get lanSyncCancelled => '已取消同步';

  @override
  String lanSyncSendingTo(String device) {
    return '正在傳送到 $device';
  }

  @override
  String lanSyncReceivingFrom(String device) {
    return '正在從 $device 接收';
  }

  @override
  String get lanSyncResultTitle => '同步完成';

  @override
  String get lanSyncResultPlaylists => '播放清單';

  @override
  String get lanSyncResultAdded => '新增';

  @override
  String get lanSyncResultUpdated => '更新';

  @override
  String get lanSyncResultSkipped => '略過';

  @override
  String get lanSyncResultMissing => '未符合';

  @override
  String get lanSyncResultAmbiguous => '多個候選';

  @override
  String lanSyncResultMoreSamples(int count) {
    return '還有 $count 筆…';
  }

  @override
  String get lanSyncViewDetails => '查看詳情';

  @override
  String get lanSyncLastSync => '最近一次同步';

  @override
  String get lanSyncLastSyncNever => '這台裝置還沒有同步過';

  @override
  String get animationsAndEffectsGroup => '動畫與特效';

  @override
  String get playingIndicatorAnimation => '正在播放圖示動畫';

  @override
  String get playingIndicatorAnimationDescription =>
      '關閉後，目前歌曲顯示靜止的暫停或播放圖示，不再隨音樂跳動。';

  @override
  String get miniPlayerSpectrum => '迷你播放器頻譜動畫';

  @override
  String get miniPlayerSpectrumDescription => '關閉後，浮動列迷你播放器背後的頻譜不再顯示。';

  @override
  String get blurEffect => '毛玻璃與模糊效果';

  @override
  String get blurEffectDescription =>
      '在底列、彈窗及浮層使用毛玻璃模糊效果；關閉後可顯著降低 GPU 渲染開銷並提升滑動流暢度。';

  @override
  String get lyricsBlurEffect => '歌詞毛玻璃效果';

  @override
  String get lyricsBlurEffectDescription =>
      '為歌詞模式下的非聚焦行提供高斯模糊效果；關閉後可顯著提升展開與滾動的幀率。';

  @override
  String get searchResultsCurrentFolder => '目前目錄及子目錄結果';

  @override
  String get searchResultsGlobal => '全域其他目錄結果';

  @override
  String get searchResultsFolders => '符合的資料夾';

  @override
  String get searchResultsSongs => '符合的歌曲';

  @override
  String get remoteSearchCachedTitle => '已快取的項目';

  @override
  String get remoteSearchDeepAction => '在遠端伺服器深層遞迴搜尋目前目錄';

  @override
  String get remoteSearchDeepSearching => '正在深層搜尋遠端目錄...';

  @override
  String get remoteSearchDeepStop => '停止搜尋';

  @override
  String get remoteSearchDeepCompleted => '深層搜尋完成';

  @override
  String get searchFolderHint => '搜尋目前目錄或全域歌曲、資料夾...';

  @override
  String get spatialAudio => '空間音效';

  @override
  String get spatialAudioOff => '關閉';

  @override
  String get spatialAudioConcertHall => '音樂廳空間';

  @override
  String get spatialAudioNaturalEcho => '輕度回響';

  @override
  String get spatialAudioOffDescription => '保持原始乾聲，不疊加空間混響';

  @override
  String get spatialAudioConcertHallDescription => '營造寬廣立體的音樂廳聲場效果';

  @override
  String get spatialAudioNaturalEchoDescription => '僅施加輕微自然回響，忠實保留原聲細節';

  @override
  String get proFeatureUsbAudioExclusiveTitle => 'USB DAC 獨佔模式';

  @override
  String get proFeatureUsbAudioExclusiveDesc =>
      '繞過 Android 系統音訊重採樣，直接向外部 USB 解碼耳擴輸出原生 PCM 音訊串流';

  @override
  String get androidUsbAudioTitle => 'USB 音訊輸出';

  @override
  String get androidUsbAudioDescription =>
      '繞過 Android 系統混音器，將音訊串流直接輸出至外接 USB 解碼耳擴（DAC）。啟用獨佔期間，其他應用程式將暫時靜音。';

  @override
  String get androidUsbExclusiveModeTitle => 'USB 獨佔模式';

  @override
  String get androidUsbExclusiveModeDescription => '獨佔接管已連接的 USB 音訊裝置，實現原始碼直出';

  @override
  String get androidUsbDeviceTitle => 'USB 音訊裝置';

  @override
  String get androidUsbNoDeviceDetected => '未偵測到 USB 音訊裝置，請連接解碼耳擴後重新整理';

  @override
  String get androidUsbRefreshDevices => '重新整理裝置';

  @override
  String get androidUsbExclusiveDetachedNotice => 'USB 音訊裝置已斷開，已恢復系統音訊輸出';

  @override
  String get androidUsbExclusiveBadgeTooltip => 'USB 獨佔模式已啟用（點擊進入音訊設定）';

  @override
  String get androidUsbExclusiveEffectsDisabledBanner =>
      '目前處於 USB DAC 獨佔模式（源碼直出），音效與倍速調整已停用';

  @override
  String get androidUsbExclusiveEffectsDisabledStatus => 'USB DAC 獨佔模式下無法使用';

  @override
  String get androidUsbExclusiveFadeDisabledHint => 'USB DAC 獨佔模式下音訊淡入淡出已自動停用';

  @override
  String get applyCoverToDirectorySongs => '將封面套用至同目錄下的所有歌曲';

  @override
  String applyCoverToDirectoryEligibleHint(Object album, Object count) {
    return '同目錄共 $count 首歌曲均屬於《$album》，將僅同步封面';
  }

  @override
  String get applyCoverToDirectoryExternalHint => '外部開啟或未納入曲庫的歌曲不支援同步封面至同目錄';

  @override
  String get applyCoverToDirectorySingleTrackHint => '目前目錄下暫無其他歌曲';

  @override
  String get applyCoverToDirectoryAlbumMismatchHint =>
      '同目錄下歌曲的專輯名稱不一致或存在空缺，已停用';

  @override
  String tagCompletionSuccessWithDirectoryCover(Object count) {
    return '標籤已補全並儲存，封面已同步套用至同目錄 $count 首歌曲';
  }

  @override
  String get smbShareLabel => '共用資料夾 / Share (可選)';

  @override
  String get smbShareHint => '如: music (留空則先瀏覽共用清單)';

  @override
  String get smbDomainLabel => '工作群組 / Domain (可選)';

  @override
  String get detectedSharesHint => '偵測到以下共用資料夾 (點擊填入):';

  @override
  String get noDirectoriesAddedTitle => '暫未新增任何目錄';

  @override
  String get noDirectoriesAddedDesc => '你尚未新增音樂根目錄，是否先進入應用稍後再新增？';

  @override
  String get exploreAppFirst => '先去逛逛';

  @override
  String get selectFoldersToScan => '選擇要掃描的音樂資料夾';

  @override
  String get noRootFoldersSelected => '暫無已選根目錄';

  @override
  String get tapAddFolderTip => '請點擊下方按鈕新增你的本地音樂資料夾';

  @override
  String get addFolder => '本地資料夾';

  @override
  String get saveAndScan => '儲存並掃描';

  @override
  String get filterBySource => '管道與來源篩選';

  @override
  String get collapsePlaybackTip => '下拉或點擊收合播放頁';

  @override
  String get collapsePlayback => '收合播放頁';

  @override
  String get loadingPlaylistTracks => '正在載入歌單曲目...';

  @override
  String get loadingRemoteLibrary => '正在載入遠端媒體庫...';

  @override
  String get noIndexedRemoteFolders => '暫無已索引的遠端目錄';

  @override
  String get noIndexedRemoteFoldersDesc => '可在 SMB / WebDAV 瀏覽介面中右鍵或多選資料夾加入媒體庫';

  @override
  String get miniMode => '迷你模式';

  @override
  String errorLoadingServers(String error) {
    return '載入伺服器失敗: $error';
  }

  @override
  String userLabel(String username) {
    return '使用者: $username';
  }

  @override
  String get anonymousUser => '匿名';

  @override
  String get transcodeBitrateRaw => '原始音質 (不轉碼)';

  @override
  String get transcodeBitrate320 => '320 kbps (高音質)';

  @override
  String get transcodeBitrate192 => '192 kbps (標準)';

  @override
  String get transcodeBitrate128 => '128 kbps (低頻寬)';

  @override
  String songsFoundCount(int count) {
    return '已發現 $count 首歌曲';
  }

  @override
  String autoDetectedPath(String path) {
    return '自動偵測路徑: $path';
  }

  @override
  String get directoryNotSelected => '未選擇';

  @override
  String errorWithDetails(String error) {
    return '錯誤: $error';
  }

  @override
  String get renamePlaylistFailed => '重新命名播放清單失敗';

  @override
  String get emptyParen => '(空)';

  @override
  String lyricsLinesCount(int count) {
    return '$count 行';
  }

  @override
  String timelineOffsetMs(String offset) {
    return '偏移: ${offset}ms';
  }

  @override
  String get smbConnectedNoShares => '連線成功，但未找到共用資料夾。';

  @override
  String smbConnectedFoundShares(int count) {
    return '連線成功！找到 $count 個共用資料夾。';
  }

  @override
  String get loudnessNormalizationGroup => '響度均衡';

  @override
  String get loudnessNormalizationTitle => '自動均衡歌曲音量';

  @override
  String get loudnessNormalizationDescription =>
      '依據 ITU-R BS.1770 / ReplayGain 標準調節不同曲目的回放電平，減少切歌時的音量落差。';

  @override
  String get loudnessNormalizationModeLabel => '均衡模式';

  @override
  String get loudnessModeTrack => '按單曲';

  @override
  String get loudnessModeAlbum => '按專輯';

  @override
  String get loudnessTargetLufsLabel => '目標響度';

  @override
  String get loudnessClippingProtectionTitle => '防削波保護';

  @override
  String get loudnessClippingProtectionDescription =>
      '依據真峰值限制正向增益上限（-1.0 dBTP），避免高動態曲目失真。';

  @override
  String get loudnessMultithreadedAnalysisTitle => '多執行緒分析';

  @override
  String get loudnessMultithreadedAnalysisDescription =>
      '根據裝置 CPU 核心數自動啟用多執行緒並行分析響度資料以加快處理速度，可能會提高 CPU 與磁碟負載。';

  @override
  String get loudnessBackfillButton => '補全歌曲響度資料';

  @override
  String get loudnessBackfillStopButton => '停止分析';

  @override
  String get loudnessBackfillStopping => '正在停止...';

  @override
  String loudnessBackfillProgress(int analyzed, int total) {
    return '已具備響度資料：$analyzed / $total 首本地曲目';
  }

  @override
  String loudnessBackfillRunningDetail(String name, int completed) {
    return '正在分析：$name（本次已完成 $completed 首）';
  }

  @override
  String loudnessBackfillFailedSummary(int failed) {
    return '另有 $failed 首本地曲目因檔案缺失或無法解碼而略過';
  }

  @override
  String loudnessBackfillLastError(String error) {
    return '最近異常：$error';
  }

  @override
  String loudnessBackfillRetryFailedButton(int count) {
    return '重試失敗曲目（$count）';
  }

  @override
  String get serverTypeMediaLibrary => '媒體庫';

  @override
  String get serverTypeRemoteDirectory => '遠端目錄';

  @override
  String serverTypeMismatchWarning(String detectedType, String selectedType) {
    return '偵測到目標伺服器實際為 $detectedType，目前選擇為 $selectedType。';
  }

  @override
  String switchToServerType(String type) {
    return '切換為 $type';
  }

  @override
  String cueFilesSectionTitle(int count) {
    return 'CUE 索引檔案（$count）';
  }

  @override
  String get cueParseAction => '解析';

  @override
  String get cueDialogTitle => 'CUE 解析與分割';

  @override
  String get cueTextEncoding => '文字編碼';

  @override
  String get cueEncodingAuto => '自動偵測';

  @override
  String cueDetectedEncodingHint(String encoding) {
    return '目前識別：$encoding';
  }

  @override
  String get cueSourceAudio => '關聯音訊';

  @override
  String get cueSourceAudioMissing => '未比對到來源音訊檔案';

  @override
  String cueSourceAudioFallbackHint(String fileName) {
    return '已透過同目錄同名比對：$fileName';
  }

  @override
  String get cueSelectSourceAudio => '選擇音訊檔案';

  @override
  String cueTracksSelected(int selected, int total) {
    return '已選擇 $selected/$total 首曲目';
  }

  @override
  String get cueSelectAllTracks => '全選';

  @override
  String get cueDeselectAllTracks => '取消全選';

  @override
  String get cueEditTrackTooltip => '編輯曲目資訊';

  @override
  String get cueCreateAlbumSubfolder => '依專輯名稱建立子目錄';

  @override
  String get cueCopyCoverArt => '繼承專輯封面';

  @override
  String get cueKeepOriginalHint => '原始 CUE 與整軌音訊檔案將完整保留，不會被修改或刪除。';

  @override
  String get cueStartSplit => '開始分割';

  @override
  String cueSplittingProgress(int current, int total) {
    return '正在分割 $current/$total';
  }

  @override
  String cueSplitCompleted(int count) {
    return '分割完成，共匯出 $count 首曲目';
  }

  @override
  String cueSplitCompletedWithFailures(int success, int failed) {
    return '已匯出 $success 首，失敗 $failed 首';
  }

  @override
  String cueSplitCancelled(int count) {
    return '已取消分割（已匯出 $count 首）';
  }

  @override
  String get cueNoTracksFound => '未能從該 CUE 檔案解析出有效音軌';

  @override
  String get cueLoadFailed => '讀取或解析 CUE 檔案失敗';

  @override
  String get cueUnknownAlbum => '未知專輯';

  @override
  String get cueUnknownArtist => '未知藝術家';

  @override
  String get autoCheckUpdatesTitle => '啟動時自動檢查更新';

  @override
  String get autoCheckUpdatesDescription => '靜默偵測新版本，不干擾本地播放體驗';

  @override
  String get ignoreThisVersion => '忽略此版本';

  @override
  String get viewUpdate => '檢視';

  @override
  String updateAvailableToast(String version) {
    return '發現新版本 v$version';
  }

  @override
  String updateAvailableBannerSubtitle(String currentVersion) {
    return '目前版本 v$currentVersion，可前往發佈頁取得最新版本';
  }

  @override
  String get includePrereleaseUpdatesTitle => '接收測試版更新';

  @override
  String get includePrereleaseUpdatesDescription => '提前體驗尚未正式發佈的新特性，可能存在不穩定情形';

  @override
  String get enablePrereleaseDialogTitle => '啟用測試版更新通道';

  @override
  String get enablePrereleaseDialogContent =>
      '測試版包含仍在驗證中的新功能與改動，可能出現未知異常。此外，若測試版涉及本機資料架構升級，暫不支援直接降級回舊的正式版本。是否確認接收測試版更新？';

  @override
  String get enablePrereleaseConfirm => '確認啟用';

  @override
  String get disablePrereleaseReturnToStableHint =>
      '已關閉測試版更新，將在更高版本的正式版發佈後自動切回穩定通道';

  @override
  String get betaReleaseBadge => '測試版';

  @override
  String betaUpdateAvailableToast(String version) {
    return '發現測試版更新 v$version';
  }

  @override
  String discNumberLabel(int number) {
    return '第 $number 碟';
  }

  @override
  String discNumberLabelWithTotal(int number, int total) {
    return '第 $number 碟 / 共 $total 碟';
  }

  @override
  String get cloudBackupSectionTitle => '雲端備份';

  @override
  String get cloudBackupDescription => '將設定項目、歌詞與歌單備份到你的雲端目錄。';

  @override
  String get cloudBackupStatusTitle => '備份狀態';

  @override
  String get cloudBackupNoTargetTitle => '尚未設定備份目標';

  @override
  String get cloudBackupNoTargetSubtitle => '新增 WebDAV 或 SMB 目標後即可開始備份。';

  @override
  String cloudBackupLastBackup(String time, String target) {
    return '上次備份：$time · $target';
  }

  @override
  String cloudBackupLastSummary(int settings, int lyrics, int playlists) {
    return '設定 $settings 項 · 歌詞 $lyrics 則 · 歌單 $playlists 個';
  }

  @override
  String get cloudBackupNeverBackedUp => '目前目標尚未備份';

  @override
  String get cloudBackupBackupNow => '立即備份';

  @override
  String get cloudBackupAddTarget => '新增備份目標';

  @override
  String get cloudBackupScopeTitle => '備份範圍';

  @override
  String get cloudBackupScopeSettings => '設定項目';

  @override
  String get cloudBackupScopeSettingsDesc =>
      '介面、播放、音效與歌詞 AI 偏好；不含 API Key 與帳號密碼';

  @override
  String get cloudBackupScopeLyrics => '歌詞';

  @override
  String get cloudBackupScopeLyricsDesc => '歌詞快取與譯文快取';

  @override
  String get cloudBackupScopePlaylists => '歌單';

  @override
  String get cloudBackupScopePlaylistsDesc => '所有歌單與收藏；還原時依中繼資料比對本機曲目';

  @override
  String cloudBackupSettingsCount(int count) {
    return '$count 項';
  }

  @override
  String cloudBackupLyricsCount(int lyrics, int translations) {
    return '$lyrics 則歌詞 · $translations 則譯文';
  }

  @override
  String cloudBackupPlaylistsCount(int count) {
    return '$count 個歌單';
  }

  @override
  String get cloudBackupTargetsTitle => '備份目標';

  @override
  String get cloudBackupNoTargets => '還沒有備份目標';

  @override
  String get cloudBackupActiveTag => '目前';

  @override
  String get cloudBackupTestConnection => '測試連線';

  @override
  String get cloudBackupEditTarget => '編輯';

  @override
  String get cloudBackupDeleteTarget => '刪除';

  @override
  String get cloudBackupDeleteTargetConfirm => '刪除這個備份目標？雲端既有的備份檔案不會被刪除。';

  @override
  String get cloudBackupConnectionSuccess => '連線成功';

  @override
  String cloudBackupConnectionFailed(String error) {
    return '連線失敗：$error';
  }

  @override
  String get cloudBackupTargetTypeWebdav => 'WebDAV';

  @override
  String get cloudBackupTargetTypeSmb => 'SMB';

  @override
  String get cloudBackupTargetTypeGdrive => 'Google Drive';

  @override
  String get cloudBackupTargetTypeBaidu => '百度網盤';

  @override
  String get cloudBackupComingSoon => '即將支援';

  @override
  String get cloudBackupChooseType => '選擇備份目標類型';

  @override
  String get cloudBackupRestoreTitle => '從雲端還原';

  @override
  String get cloudBackupRestoreDesc => '選擇備份、預覽變更並處理衝突';

  @override
  String get cloudBackupHistoryTitle => '備份紀錄';

  @override
  String get cloudBackupHistoryDesc => '查看最近一次備份結果與大小';

  @override
  String get cloudBackupChooseBackup => '選擇要還原的備份';

  @override
  String get cloudBackupRestoreEmpty => '雲端目錄中還沒有備份檔案';

  @override
  String get cloudBackupPreviewTitle => '還原預覽';

  @override
  String cloudBackupPreviewSource(
    String device,
    String appVersion,
    String time,
  ) {
    return '來源：$device · $appVersion · $time';
  }

  @override
  String cloudBackupPreviewSettings(int count) {
    return '設定項目：將寫入 $count 項';
  }

  @override
  String cloudBackupPreviewLyrics(int added, int modified, int unchanged) {
    return '歌詞：新增 $added，修改 $modified，未變 $unchanged';
  }

  @override
  String cloudBackupPreviewPlaylists(
    int count,
    int matched,
    int missing,
    int ambiguous,
  ) {
    return '歌單：$count 個；符合歌曲 $matched 首，未找到 $missing 首，多重候選 $ambiguous 首';
  }

  @override
  String get cloudBackupPreviewNoScope => '此備份不包含可還原的資料';

  @override
  String get cloudBackupRestoreLyricsPolicy => '歌詞衝突處理';

  @override
  String get cloudBackupLyricsKeepLocal => '保留本機既有歌詞';

  @override
  String get cloudBackupLyricsPreferCloud => '以備份覆寫本機歌詞';

  @override
  String get cloudBackupRestorePlaylistPolicy => '同名歌單處理';

  @override
  String get cloudBackupPlaylistMerge => '合併歌曲';

  @override
  String get cloudBackupPlaylistOverwrite => '覆寫本機同名歌單';

  @override
  String get cloudBackupPlaylistCopy => '另存為副本';

  @override
  String get cloudBackupRestoreConfirm => '開始還原';

  @override
  String get cloudBackupCancel => '取消';

  @override
  String get cloudBackupDone => '完成';

  @override
  String get cloudBackupProgressBackup => '正在備份…';

  @override
  String get cloudBackupProgressRestore => '正在還原…';

  @override
  String get cloudBackupProgressList => '正在讀取雲端備份…';

  @override
  String get cloudBackupProgressDownload => '正在下載並解析備份…';

  @override
  String cloudBackupBackupSuccess(int settings, int lyrics, int playlists) {
    return '備份完成：$settings 項設定、$lyrics 則歌詞、$playlists 個歌單';
  }

  @override
  String cloudBackupBackupFailed(String error) {
    return '備份失敗：$error';
  }

  @override
  String cloudBackupRestoreFailed(String error) {
    return '還原失敗：$error';
  }

  @override
  String get cloudBackupRestoreDoneTitle => '還原完成';

  @override
  String cloudBackupRestoreSettingsSummary(int count) {
    return '已寫入 $count 項設定';
  }

  @override
  String cloudBackupRestoreLyricsSummary(
    int added,
    int updated,
    int unchanged,
    int translations,
  ) {
    return '歌詞：新增 $added，更新 $updated，未變 $unchanged，寫入譯文 $translations';
  }

  @override
  String cloudBackupRestorePlaylistsSummary(
    int created,
    int updated,
    int songsAdded,
    int missing,
    int ambiguous,
  ) {
    return '歌單：新建 $created，更新 $updated，新增歌曲 $songsAdded，未找到 $missing，多重候選 $ambiguous';
  }

  @override
  String get cloudBackupRestartNeeded => '部分設定項目需重新啟動應用程式後生效。';

  @override
  String get cloudBackupMissingSamples => '未符合歌曲（範例）';

  @override
  String get cloudBackupAmbiguousSamples => '多重候選歌曲（範例）';

  @override
  String get cloudBackupNoScopeSelected => '請至少選擇一個備份範圍';

  @override
  String get cloudBackupNoTargetSelected => '請先新增並選擇備份目標';

  @override
  String get cloudBackupTargetName => '名稱';

  @override
  String get cloudBackupTargetUrl => '伺服器位址';

  @override
  String get cloudBackupTargetUsername => '使用者名稱';

  @override
  String get cloudBackupTargetPassword => '密碼';

  @override
  String get cloudBackupTargetShare => 'SMB 共用名稱';

  @override
  String get cloudBackupTargetRemoteDir => '遠端目錄';

  @override
  String get cloudBackupTargetIgnoreSsl => '忽略 SSL 憑證錯誤';

  @override
  String get cloudBackupTargetTest => '測試連線';

  @override
  String get cloudBackupTargetSave => '儲存';

  @override
  String get cloudBackupTargetRequired => '請填寫必填欄位';

  @override
  String get cloudBackupTargetSaved => '備份目標已儲存';

  @override
  String get cloudBackupTargetDeleted => '備份目標已刪除';

  @override
  String cloudBackupTargetTestFailed(String error) {
    return '測試失敗：$error';
  }

  @override
  String cloudBackupRemoteFileSize(String size, String time) {
    return '$size · $time';
  }

  @override
  String get updateNow => '立即更新';

  @override
  String get updateOnExit => '結束時更新';

  @override
  String get updateRestartNow => '立即重新啟動並更新';

  @override
  String get updateScheduled => '下次結束 Vynody 時將安裝更新。最小化至系統匣不會觸發安裝。';

  @override
  String get updateUnavailable => '此版本暫時無法在應用程式內更新，請前往 GitHub Releases 手動下載。';

  @override
  String get updateReady => '更新已下載並通過驗證。';

  @override
  String get updateNotes => '更新紀錄';

  @override
  String get updateAttemptFailed => '更新失敗，請重試或前往 GitHub Releases 手動下載。';

  @override
  String get cloudBackupRestoreSourceFallback => '未知裝置';

  @override
  String get cloudBackupAppVersionUnknown => '未知版本';

  @override
  String get cloudBackupTargetEditTitle => '編輯備份目標';

  @override
  String get cloudBackupTargetAddTitle => '新增備份目標';

  @override
  String get cloudBackupNamePlaceholder => '例如：家裡的 NAS';

  @override
  String get cloudBackupUrlWebdavPlaceholder =>
      '例如：http://192.168.1.10:5244/dav';

  @override
  String get cloudBackupUrlSmbPlaceholder =>
      '例如：192.168.1.10 或 smb://192.168.1.10';

  @override
  String get cloudBackupRemoteDirPlaceholder => '例如：/VynodyBackups';

  @override
  String get cloudBackupRestoreSettings => '還原設定項目';

  @override
  String get cloudBackupRestoreLyrics => '還原歌詞';

  @override
  String get cloudBackupRestorePlaylists => '還原歌單';

  @override
  String get cloudBackupDesktopOnly => '目前僅支援桌面版';

  @override
  String get cloudBackupNotConfigured => '未設定應用程式憑證';

  @override
  String get cloudBackupOAuthHint =>
      '點按「測試連線」會開啟系統瀏覽器完成帳號授權，授權權杖以加密方式儲存在本機；也可以直接儲存，在首次備份或還原時再授權。';

  @override
  String get aiPaletteSettingsGroup => 'AI 配色建議';

  @override
  String get aiPaletteModelTitle => '視覺辨識模型';

  @override
  String get aiPaletteNotConfiguredStatus => '尚未設定可用模型';

  @override
  String get aiPaletteVisionModelHint =>
      '請選擇支援影像辨識的多模態模型；若已設定 AI 歌詞服務商，可直接沿用現有憑證。';

  @override
  String get aiPaletteConfigure => '設定';

  @override
  String get aiPaletteMenuAction => 'AI 配色建議';

  @override
  String get aiPaletteSuggestionTitle => 'AI 配色建議';

  @override
  String get aiPaletteNoCover => '目前曲目暫無可用封面，無法產生配色建議。';

  @override
  String get aiPaletteGenerating => '正在解析封面色彩與構圖，構思暗調與亮調多套配色方案…';

  @override
  String get aiPaletteGenerateFailed => '配色方案產生失敗';

  @override
  String get aiPalettePreviewHint => '點選下方方案可即時預覽播放頁背景效果，確認後點選「套用配色」儲存。';

  @override
  String get aiPaletteMeshLabel => '流變背景（4 色）';

  @override
  String get aiPaletteBlendedLandscapeLabel => '融合封面 · 橫向';

  @override
  String get aiPaletteBlendedPortraitLabel => '融合封面 · 直向';

  @override
  String get aiPaletteApplyToSameAlbum => '同時套用至同專輯曲目';

  @override
  String get aiPaletteApplyScopeLabel => '套用範圍';

  @override
  String get aiPaletteScopeMesh => '動態流變';

  @override
  String get aiPaletteScopeBlended => '融合封面';

  @override
  String get aiPaletteSchemePanelAction => '配色方案';

  @override
  String get aiPaletteSchemePanelTitle => '配色方案';

  @override
  String get aiPaletteSchemePanelHint =>
      '可分別為不同背景模式選擇演算法取色、手動自訂配色或已產生的 AI 配色，互不影響。';

  @override
  String get paletteSchemePanelHintNoAi => '可分別為不同背景模式選擇演算法取色或手動自訂配色，互不影響。';

  @override
  String get aiPaletteAlgorithmSchemeTitle => '演算法配色';

  @override
  String get aiPaletteAlgorithmSchemeDesc => '依據封面主色調與邊緣色彩自動擷取';

  @override
  String get aiPaletteAiSchemeTitle => 'AI 配色';

  @override
  String get aiPaletteNotGeneratedForMode => '此背景模式尚未產生 AI 配色';

  @override
  String get aiPaletteGenerateNow => '立即產生';

  @override
  String get aiPaletteSchemeSwitchedSuccess => '已更新配色方案';

  @override
  String get aiPaletteToneDark => '暗調';

  @override
  String get aiPaletteToneBright => '亮調';

  @override
  String get aiPaletteToneDarkGroup => '暗調方案';

  @override
  String get aiPaletteToneBrightGroup => '亮調方案';

  @override
  String get aiPalettePrimaryBadge => '首選';

  @override
  String get aiPaletteAlternativeBadge => '備選';

  @override
  String aiPaletteSchemeSwitchedAlbum(int count) {
    return '已為同專輯 $count 首曲目更新配色方案';
  }

  @override
  String get aiPaletteRegenerate => '重新產生';

  @override
  String get aiPaletteApply => '套用配色';

  @override
  String get aiPaletteOverwriteConfirmTitle => '已有 AI 配色方案';

  @override
  String get aiPaletteOverwriteConfirmMessage =>
      '目前封面已儲存 AI 配色方案。重新產生並在套用配色後，將覆蓋原有 AI 配色方案；若僅預覽後取消，原有方案仍會保留。';

  @override
  String get aiPaletteViewExistingAction => '查看已有配色';

  @override
  String get aiPaletteContinueGenerateAction => '繼續產生';

  @override
  String get aiPaletteAppliedSuccess => '已套用所選 AI 配色方案';

  @override
  String aiPaletteAppliedToAlbum(int count) {
    return '已將所選 AI 配色方案套用至同專輯 $count 首曲目';
  }

  @override
  String get aiPaletteResetToDefault => '恢復預設取色';

  @override
  String get aiPaletteResetSuccess => '已恢復預設演算法取色';

  @override
  String get aiPaletteResetFailed => '未能恢復預設取色，請確認封面檔案可存取。';

  @override
  String get enableAiPaletteTitle => '啟用 AI 配色建議';

  @override
  String get aiPaletteEnabledDescription =>
      '實驗性功能。開啟後可在播放頁選單與配色方案面板中使用視覺模型產生背景配色；不同模型審美差異較大且識圖呼叫成本較高。';

  @override
  String get whatIsAiPaletteTitle => '什麼是 AI 配色建議？';

  @override
  String get aiPaletteIntroDescription =>
      '當您對目前曲目的自動取色效果不滿意時，AI 配色建議可將專輯封面與真實邊緣取樣色提交至視覺模型，一次產生深邃暗調與明快亮調兩套流變背景及橫直向融合封面方案，供您預覽並擇優套用。';

  @override
  String get paletteCustomSchemeTitle => '手動配色';

  @override
  String get paletteCustomSchemeDesc => '從封面取色或輸入色碼自訂背景色彩';

  @override
  String get paletteCustomNotConfigured => '此背景模式尚未自訂配色';

  @override
  String get paletteCustomPickAction => '手動取色';

  @override
  String get paletteCustomEditAction => '編輯配色';

  @override
  String get paletteCustomEditorTitle => '手動取色';

  @override
  String get paletteCustomCoverHint => '點選或拖曳封面任意位置即可即時取色';

  @override
  String get paletteCustomNoCoverHint => '目前曲目暫無可用封面，可直接輸入色碼或使用色盤調色';

  @override
  String get paletteCustomHexLabel => '十六進位色碼';

  @override
  String get paletteCustomHexInvalid => '請輸入 6 位十六進位色碼，例如 #1E293B';

  @override
  String get paletteCustomColorWheel => '色盤微調';

  @override
  String paletteCustomMeshSlot(int index) {
    return '流變色 $index';
  }

  @override
  String get paletteCustomNearColor => '近端底色';

  @override
  String get paletteCustomFarColor => '遠端氛圍色';

  @override
  String get paletteCustomConfirm => '使用此配色';

  @override
  String get syncMetadataToDeviceAction => '同步中繼資料至此裝置';

  @override
  String metadataSyncDialogTitle(String deviceName) {
    return '同步中繼資料至 $deviceName';
  }

  @override
  String get metadataSyncScopeLyrics => '歌詞與譯文';

  @override
  String get metadataSyncScopePalettes => '封面配色方案';

  @override
  String get metadataSyncScopeArtwork => '自訂封面';

  @override
  String get metadataSyncScopeVideoCover => '影片封面';

  @override
  String metadataSyncScopeSummary(int count, String size) {
    return '$count 項 · 預計 $size';
  }

  @override
  String metadataSyncScopeSummaryWithBlobs(int count, int blobs, String size) {
    return '$count 項 · $blobs 個檔案 · 預計 $size';
  }

  @override
  String get metadataSyncEmbeddedArtworkHint => '含內嵌原圖待擷取';

  @override
  String get metadataSyncEstimatedTotal => '預計傳輸總量';

  @override
  String get metadataSyncEstimateFootnote =>
      '預估值為本機候選上限，實際傳輸量在對端曲目比對、衝突裁決與內容去重後會更小。';

  @override
  String get metadataSyncLegacyPeerHint =>
      '對端裝置版本較低，暫不支援配色、封面與影片同步，已自動降級為僅同步歌詞。';

  @override
  String get metadataSyncStartAction => '開始同步';

  @override
  String get incomingMetadataSyncTitle => '收到中繼資料同步請求';

  @override
  String incomingMetadataSyncFrom(String senderName, int count, String size) {
    return '$senderName 請求同步中繼資料（共 $count 項，預計上限 $size）';
  }

  @override
  String metadataSyncConflictTitle(String deviceName, int count) {
    return '與 $deviceName 存在 $count 項衝突';
  }

  @override
  String get metadataSyncConflictHint =>
      '請依類目選擇處理方式，或展開列表逐筆勾選（勾選表示以本機覆蓋對端）。不同類目互不影響。';

  @override
  String metadataSyncConflictSelectedCount(int selected, int total) {
    return '覆蓋 $selected/$total';
  }

  @override
  String get metadataSyncStrategySmart => '智慧合併';

  @override
  String get metadataSyncStrategyOverwriteAll => '全部覆蓋';

  @override
  String get metadataSyncStrategySkipAll => '全部略過';

  @override
  String get metadataSyncConflictSenderTime => '本機';

  @override
  String get metadataSyncConflictLocalTime => '對端';

  @override
  String get metadataSyncConflictAbort => '中止同步';

  @override
  String get metadataSyncConflictContinue => '繼續同步';

  @override
  String lanSyncMetadataReceived(int added, int updated, int skipped) {
    return '已接收中繼資料：新增 $added，更新 $updated，略過 $skipped';
  }

  @override
  String lanSyncMetadataSent(int added, int updated, int skipped) {
    return '已同步中繼資料：新增 $added，更新 $updated，略過 $skipped';
  }

  @override
  String get lanSyncResultFailed => '失敗';

  @override
  String lanSyncResultFailedCount(int count) {
    return '其中 $count 項傳輸或驗證失敗';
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
    return '新增 $added · 更新 $updated · 略過 $skipped · 未比對 $missing · 多候選 $ambiguous · 失敗 $failed';
  }

  @override
  String get searchSettingsHint => '搜尋設定項目';

  @override
  String get audioTransitionGroup => '播放過渡';

  @override
  String get windowsSectionDescription => '設定檔案開啟方式關聯與開始功能表捷徑等 Windows 系統整合項目。';

  @override
  String get windowsSystemIntegrationGroup => '系統整合';

  @override
  String get resetOnboardingConfirmTitle => '重設新手引導';

  @override
  String get resetOnboardingConfirmContent => '確定要清除引導狀態並立即返回首頁重新顯示新手引導嗎？';

  @override
  String get onboardingAndGuideGroup => '引導與說明';

  @override
  String get storageSectionDescription => '管理遠端音訊串流快取與本機波形快取佔用。';

  @override
  String get preloadLyricsAction => '預載歌詞';

  @override
  String get preloadLyricsShort => '預載歌詞';

  @override
  String get preloadLyricsDialogTitle => '預載歌詞';

  @override
  String get preloadingLyrics => '正在預載歌詞';

  @override
  String get lyricsPreheatLookupPhase => '檢索中';

  @override
  String get lyricsPreheatLookupSource => '本機與線上歌詞來源';

  @override
  String get preloadLyricsUseAiFallback => '未找到歌詞時使用 AI 產生';

  @override
  String get preloadLyricsGenerateTranslation => '同時產生歌詞翻譯';

  @override
  String preloadLyricsSummaryTotal(int count) {
    return '共 $count 首';
  }

  @override
  String preloadLyricsSummaryCached(int count) {
    return '已有快取 $count 首';
  }

  @override
  String preloadLyricsSummaryMissing(int count) {
    return '待查詢 $count 首';
  }

  @override
  String get preloadLyricsSkipHint => '已有歌詞或對應語種譯文的曲目將自動略過，任務將在背景依序執行並可隨時取消。';

  @override
  String get preloadLyricsAppendQueueHint => '目前已有預載任務正在執行，新曲目將附加至背景佇列。';

  @override
  String get preloadLyricsApiKeyMissingHint => '請先在歌詞設定中設定對應模型的 API Key';

  @override
  String get preloadLyricsProRequiredHint => '需升級至 Pro 以使用 AI 能力';

  @override
  String get startPreloadLyrics => '開始預載';

  @override
  String preloadLyricsCompletedSummary(
    int fetched,
    int generated,
    int translated,
    int skipped,
    int failed,
  ) {
    return '歌詞預載已完成：取得 $fetched 首，AI 產生 $generated 首，翻譯 $translated 首，略過 $skipped 首，失敗 $failed 首。';
  }

  @override
  String preloadLyricsCancelledSummary(int processed, int total) {
    return '已取消歌詞預載（已完成 $processed / $total 首）。';
  }
}
