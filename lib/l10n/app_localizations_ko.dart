// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get vinylMount => '턴테이블에 올리기';

  @override
  String get vinylBooklet => '가사집';

  @override
  String get vinylOpenBooklet => '가사집 펼치기';

  @override
  String get vinylLift => '바늘 올리기';

  @override
  String get vinylDrop => '바늘 내리기';

  @override
  String get vinylAuto => '자동 뒤집기';

  @override
  String get vinylEject => '레코드 꺼내기';

  @override
  String get vinylDeckHint => '바늘을 끌어 선곡하고 레코드를 밀어 뒤집거나 제목을 눌러 곡 목록 보기';

  @override
  String get vinylSideEnd => '이 면의 재생이 끝났습니다';

  @override
  String get vinylFailed => '재생 실패. 바늘을 다시 내려 주세요.';

  @override
  String get vinylPower => '턴테이블 전원';

  @override
  String get vinylInspect => 'LP 보기';

  @override
  String get vinylUnwrap => '포장 뜯기';

  @override
  String get vinylExtract => '음반 꺼내기';

  @override
  String get vinylReturn => '음반 넣기';

  @override
  String get vinylFlip => '뒤집기';

  @override
  String get vinylSealedHint => '드래그하여 회전하거나 오른쪽 띠를 아래로 당겨 개봉하세요';

  @override
  String get vinylOpenHint => '드래그하여 회전하거나 음반을 바깥으로 당기세요';

  @override
  String get vinylSpinHint => '음반을 돌리거나 빈 곳을 드래그하여 각도를 조절하세요';

  @override
  String get appTitle => 'Vynody';

  @override
  String get alwaysOnTop => '항상 위에 표시';

  @override
  String get backToRootDirectory => '루트 디렉터리로 돌아가기';

  @override
  String get systemMediaLibrary => '시스템 미디어 라이브러리';

  @override
  String get scanningDirectory => '디렉토리 검색 중...';

  @override
  String filesDiscovered(Object count) {
    return '발견됨 $count';
  }

  @override
  String filesFullyProcessed(Object count) {
    return '완전히 처리됨 $count';
  }

  @override
  String get directoryAddedSuccess => '디렉토리가 성공적으로 추가되었습니다';

  @override
  String get directoryAddedNoMusic => '디렉토리가 추가되었지만 재생 가능한 오디오 파일이 없습니다';

  @override
  String get selectDirectoryHint =>
      '선택한 항목은 파일입니다. 폴더를 선택하거나 오른쪽 상단의 \'열기\'를 탭하세요';

  @override
  String get scanDirectory => '소스';

  @override
  String get sort => '정렬';

  @override
  String get addRootDirectory => '루트 디렉토리 추가';

  @override
  String get addMediaSource => '미디어 소스 추가';

  @override
  String get goBack => '뒤로 가기';

  @override
  String get noMediaLibraryPermission => '미디어 라이브러리 접근 권한 없음';

  @override
  String get grantPermission => '권한 허용';

  @override
  String get needPermissionToScan => '로컬 음악을 검색하려면 권한이 필요합니다';

  @override
  String get rebuildTagDatabase => '태그 데이터베이스 재구축';

  @override
  String get rebuildDatabase => '데이터베이스 재구축';

  @override
  String get confirmRebuildDatabase =>
      '모든 노래 태그 정보를 수동으로 새로고침하시겠습니까? 커버와 메타데이터를 다시 로드하는 데 시간이 걸릴 수 있습니다.';

  @override
  String get cancel => '취소';

  @override
  String get confirm => '확인';

  @override
  String get rebuildingDatabase => '노래 태그 데이터베이스 재구축 중...';

  @override
  String get sortBy => '정렬 기준';

  @override
  String get sortOnlyThisFolder => '이 폴더만';

  @override
  String get sortOrder => '정렬 순서';

  @override
  String get title => '제목';

  @override
  String get fileName => '파일 이름';

  @override
  String get trackNumber => '트랙 번호';

  @override
  String get ascending => '오름차순';

  @override
  String get descending => '내림차순';

  @override
  String get sortOnlyThisFolderHint => '이 폴더에만 위 설정을 사용합니다';

  @override
  String get sortFollowsGlobalHint => '이 폴더는 전역 정렬 설정을 따릅니다';

  @override
  String get visualizerSettings => '재생 페이지 설정';

  @override
  String get algorithm => '스펙트럼';

  @override
  String get appearance => '모양';

  @override
  String get spectrumAppearanceGroup => '스펙트럼 모양';

  @override
  String get spectrumAdvancedOptions => '스펙트럼 고급 옵션';

  @override
  String get resetAlgorithm => '알고리즘 초기화';

  @override
  String get resetAppearance => '모양 초기화';

  @override
  String get smoothing => '부드럽게';

  @override
  String get gravity => '중력';

  @override
  String get logScale => '로그 스케일';

  @override
  String get contrast => '대비';

  @override
  String get normalization => '정규화';

  @override
  String get multiplier => '승수';

  @override
  String get skipHighFrequency => '고주파 건너뛰기';

  @override
  String get frequencyGroups => '주파수 그룹';

  @override
  String get aggregationMode => '집계 모드';

  @override
  String get opacity => '불투명도';

  @override
  String get enableGradient => '그라데이션 사용';

  @override
  String get startColor => '시작 색상';

  @override
  String get endColor => '끝 색상';

  @override
  String get gradientRangeStop1 => '그라데이션 범위 중지점 1';

  @override
  String get gradientRangeStop2 => '그라데이션 범위 중지점 2';

  @override
  String get gradientRepeatMode => '그라데이션 반복 모드';

  @override
  String get color => '색상';

  @override
  String get followCoverColor => '커버 색상 따라가기';

  @override
  String get selectColor => '색상 선택';

  @override
  String get volume => '볼륨';

  @override
  String get clearQueue => '대기열 비우기';

  @override
  String get confirmClearQueue => '현재 대기열을 비우시겠습니까?';

  @override
  String get queueCleared => '대기열이 비워졌습니다';

  @override
  String get locateCurrentSong => '현재 노래 찾기';

  @override
  String get songNotInScannedFolders => '현재 노래가 검색된 디렉토리에 없습니다';

  @override
  String get remoteAlbumUnavailable =>
      '이 곡의 앨범을 찾을 수 없습니다. 삭제되었거나 서버에 연결할 수 없을 수 있습니다.';

  @override
  String get queue => '대기열';

  @override
  String get queueEmpty => '대기열이 비어 있습니다';

  @override
  String selectedSongs(int count) {
    return '$count곡 선택됨';
  }

  @override
  String get unknownArtist => '알 수 없는 아티스트';

  @override
  String deletedSongs(int count) {
    return '$count곡 삭제됨';
  }

  @override
  String get delete => '삭제';

  @override
  String get createPlaylist => '재생목록 만들기';

  @override
  String get playlistName => '재생목록 이름';

  @override
  String get enterPlaylistName => '재생목록 이름 입력';

  @override
  String get playlistNameExists => '재생목록 이름이 이미 존재합니다';

  @override
  String get renamePlaylist => '재생목록 이름 바꾸기';

  @override
  String get deletePlaylist => '재생목록 삭제';

  @override
  String confirmDeletePlaylist(String name) {
    return '재생목록 \"$name\"을(를) 삭제하시겠습니까?';
  }

  @override
  String get deletePlaylists => '재생목록 삭제';

  @override
  String confirmDeletePlaylists(int count) {
    return '선택한 $count개의 재생목록을 삭제하시겠습니까?';
  }

  @override
  String playlistsDeleted(int count) {
    return '$count개의 재생목록을 삭제했습니다';
  }

  @override
  String selectedPlaylistsCount(int count) {
    return '$count개의 재생목록 선택됨';
  }

  @override
  String get batchDelete => '일괄 삭제';

  @override
  String get addToPlaylist => '재생목록에 추가';

  @override
  String get selectAll => '모두 선택';

  @override
  String get addToQueue => '대기열에 추가';

  @override
  String get addedToQueue => '대기열에 추가됨';

  @override
  String songCount(int count) {
    return '$count곡';
  }

  @override
  String addedToPlaylist(int count, String playlist) {
    return '$count곡을 $playlist에 추가함';
  }

  @override
  String get createNewList => '새 목록 만들기';

  @override
  String createdPlaylist(String name, int count) {
    return '재생목록 \"$name\"을(를) 만들고 $count곡을 추가함';
  }

  @override
  String get rename => '이름 바꾸기';

  @override
  String get playlist => '재생목록';

  @override
  String get mostPlayed => '가장 많이 재생';

  @override
  String get recentlyPlayed => '최근 재생';

  @override
  String get recentlyAdded => '최근 추가됨';

  @override
  String get recentlyReleased => '최근 발매';

  @override
  String get albums => '앨범';

  @override
  String get artists => '아티스트';

  @override
  String get mostPlayedDescription => '완료된 재생 횟수 기준';

  @override
  String get recentlyPlayedDescription => '최근 재생 시간순 정렬 (외부 파일 포함)';

  @override
  String get recentlyAddedDescription => '라이브러리에 추가된 순서대로 정렬';

  @override
  String get allTime => '전체';

  @override
  String get pastWeek => '지난 주';

  @override
  String get pastMonth => '지난 달';

  @override
  String get past90Days => '지난 90일';

  @override
  String get noPlayHistory => '아직 재생 기록이 없습니다';

  @override
  String get noPlayHistoryInRange => '이 시간 범위에 재생 기록이 없습니다';

  @override
  String get noRecentlyPlayedSongs => '재생 기록이 없습니다';

  @override
  String get noRecentlyPlayedInRange => '해당 기간에 재생 기록이 없습니다';

  @override
  String get noRecentlyAddedSongs => '아직 라이브러리에 노래가 없습니다';

  @override
  String get noRecentlyAddedInRange => '이 시간 범위에 추가된 노래가 없습니다';

  @override
  String get addedOn => '추가된 날짜';

  @override
  String get externalSourceTag => '외부';

  @override
  String get lastPlayed => '마지막 재생';

  @override
  String playCountLabel(int count) {
    return '$count회 재생';
  }

  @override
  String get playAll => '전체 재생';

  @override
  String get shufflePlay => '셔플 재생';

  @override
  String get noAlbums => '아직 앨범이 없습니다';

  @override
  String get noArtists => '아직 아티스트가 없습니다';

  @override
  String get searchAlbums => '앨범 또는 아티스트 검색';

  @override
  String get searchArtists => '아티스트 검색';

  @override
  String get albumSort => '정렬';

  @override
  String get sortArtistAsc => '아티스트 A-Z';

  @override
  String get sortTitleAsc => '앨범 제목 A-Z';

  @override
  String get sortTrackCount => '곡 수';

  @override
  String get sortDuration => '총 재생 시간';

  @override
  String get sortRecentAdded => '최근 추가됨';

  @override
  String get sortAscending => '오름차순';

  @override
  String get sortDescending => '내림차순';

  @override
  String get playNext => '다음에 재생';

  @override
  String get addToFavorites => '즐겨찾기에 추가';

  @override
  String get removeFromFavorites => '즐겨찾기에서 제거';

  @override
  String get addToLocalFavorites => '로컬 즐겨찾기';

  @override
  String get addToCloudFavorites => '클라우드 즐겨찾기';

  @override
  String get batchAddedToCloudFavorites => '클라우드 즐겨찾기에 추가됨';

  @override
  String get batchAddedToLocalFavorites => '로컬 즐겨찾기에 추가됨';

  @override
  String get viewAlbumDetails => '앨범 상세 보기';

  @override
  String get viewArtistDetails => '아티스트 상세 보기';

  @override
  String get openFileLocation => '파일 위치 열기';

  @override
  String get copyAlbumTitle => '앨범 제목 복사';

  @override
  String get copyArtistName => '아티스트 이름 복사';

  @override
  String albumCount(int count) {
    return '$count개 앨범';
  }

  @override
  String playlistCount(int count) {
    return '$count개 재생목록';
  }

  @override
  String get emptyList => '목록이 비어 있습니다';

  @override
  String get dragToAddMusic => '파일이나 폴더를 끌어다 놓아 음악을 추가하세요';

  @override
  String get unknownAlbum => '알 수 없는 앨범';

  @override
  String get managePlaylists => '재생목록 관리';

  @override
  String get createNewPlaylist => '새 재생목록 만들기';

  @override
  String get defaultList => '기본 목록';

  @override
  String get playbackMode => '재생 모드';

  @override
  String get playbackOptions => '재생 옵션';

  @override
  String get setVisualizerDisplay => '비주얼라이저 표시 설정';

  @override
  String get noPlaybackContent => '재생 콘텐츠 없음';

  @override
  String get file => '파일';

  @override
  String get play => '재생';

  @override
  String get list => '라이브러리';

  @override
  String get queueTab => '대기열';

  @override
  String get more => '더보기';

  @override
  String get settings => '설정';

  @override
  String get themeMode => '테마';

  @override
  String get themeModeSystem => '시스템 따라가기';

  @override
  String get themeModeLight => '라이트';

  @override
  String get themeModeDark => '다크';

  @override
  String get iconStyle => '아이콘 스타일';

  @override
  String get iconStyleDesktop => '데스크톱';

  @override
  String get iconStyleMobile => '모바일';

  @override
  String get themeColor => '테마 색상';

  @override
  String get customThemeColor => '사용자 지정 테마 색상';

  @override
  String get themeColorMikuTeal => '하츠네 미쿠 틸';

  @override
  String get themeColorClassicBlue => '클래식 블루';

  @override
  String get themeColorIrisPurple => '아이리스 퍼플';

  @override
  String get themeColorViolet => '바이올렛';

  @override
  String get themeColorSakuraPink => '사쿠라 핑크';

  @override
  String get themeColorCoralOrange => '코랄 오렌지';

  @override
  String get themeColorAmberGold => '호박 골드';

  @override
  String get themeColorForestGreen => '포레스트 그린';

  @override
  String get themeColorAuroraCyan => '오로라 시안';

  @override
  String get themeColorCrimsonRed => '크림슨 레드';

  @override
  String get themeColorSlateGrey => '슬레이트 그레이';

  @override
  String get immersiveTabBar => '몰입형 탐색 모음';

  @override
  String get immersiveTabBarDescription => '재생 페이지에서 하단 탐색 모음을 숨겨 하단 공간을 확보합니다';

  @override
  String get collapseButtonsInLandscapeLyrics => '가로 가사 모드에서 버튼 접기';

  @override
  String get collapseButtonsInLandscapeLyricsDescription =>
      '가로 가사 모드에서 7개 버튼 행을 접고 제목을 왼쪽으로 정렬하며 오른쪽에 작업 버튼을 추가합니다';

  @override
  String get expandPortraitLyricsControlsOnScroll => '세로 가사 스크롤 시 재생 컨트롤 확장';

  @override
  String get expandPortraitLyricsControlsOnScrollDescription =>
      '세로 가사 모드에서 스크롤할 때 하단 재생 컨트롤과 진행률 표시줄을 확장합니다';

  @override
  String get floatingDockScrollCollapse => '스크롤 시 독 접기';

  @override
  String get floatingDockScrollCollapseDescription =>
      '아래로 스크롤하면 하단 독을 접어 한 줄 미니 플레이어만 표시하고, 위로 스크롤하거나 목록의 처음·끝에 도달하면 다시 펼칩니다. 끄면 독은 항상 완전히 펼쳐진 상태로 유지됩니다.';

  @override
  String get sampleStride => '샘플 간격';

  @override
  String get sampleStrideDescription =>
      '값이 클수록 빠르게 스캔하지만 파형 정밀도가 낮아집니다 (기본값: 4)';

  @override
  String get waveformSegments => '파형 세그먼트';

  @override
  String get waveformSegmentsDescription => '표시할 파형 막대 수 (기본값: 80)';

  @override
  String get showDeveloperOptions => '개발자 옵션 표시';

  @override
  String get playbackBackground => '재생 배경';

  @override
  String get playbackRadialGradient => '중앙 어두운 그라데이션';

  @override
  String get blurIntensity => '블러 강도';

  @override
  String get blurredArtwork => '블러 처리된 아트워크 (기본값)';

  @override
  String get dynamicMesh => '다이나믹 메시';

  @override
  String get dynamicMeshV2 => '다이나믹 메시 v2';

  @override
  String get meshFlowEdgeStyle => '메시 가장자리 스타일';

  @override
  String get meshFlowEdgeStyleRandom => '무작위 교차';

  @override
  String get meshFlowEdgeStyleSoft => '부드러움 및 확산';

  @override
  String get meshFlowEdgeStyleSharp => '선명함 및 프리즘';

  @override
  String get solidColor => '단색';

  @override
  String get customImage => '사용자 지정 이미지';

  @override
  String get blendedArtwork => '블렌디드 아트워크';

  @override
  String get blendedArtworkRequirementHint =>
      '데스크톱에서는 가로 비율이 넓은 창에서, 모바일에서는 분할 화면이 아닌 와이드 전체 화면에서 적용됩니다. 그 외 환경에서는 흐린 아트워크 배경으로 자동 전환됩니다.';

  @override
  String get presetColors => '프리셋 색상';

  @override
  String get customColor => '사용자 지정 색상';

  @override
  String get uploadImage => '이미지 선택';

  @override
  String get normalOpacity => '일반 어두운 레이어 불투명도';

  @override
  String get autoDarkLayer => '자동 어두운 레이어';

  @override
  String get autoDarkLayerDesc => '배경 밝기에 따라 어두운 레이어를 자동으로 조절합니다';

  @override
  String get lyricsOpacity => '가사 어두운 레이어 불투명도';

  @override
  String get chooseImageError => '이미지 선택 실패';

  @override
  String get noImageSelected => '선택된 이미지 없음';

  @override
  String get unknown => '알 수 없음';

  @override
  String get playlistModeSingle => '단일';

  @override
  String get playlistModeSingleLoop => '단일 반복';

  @override
  String get playlistModeQueue => '대기열';

  @override
  String get playlistModeQueueLoop => '대기열 반복';

  @override
  String get playlistModeAutoQueueLoop => '자동 대기열 반복';

  @override
  String get visualizer => '비주얼라이저';

  @override
  String get previous => '이전';

  @override
  String get next => '다음';

  @override
  String get pause => '일시 정지';

  @override
  String get autoMode => '자동 모드';

  @override
  String get advancedOptions => '고급 옵션';

  @override
  String get spectrumQuantity => '스펙트럼 수량';

  @override
  String get speed => '속도';

  @override
  String get quantityHigh => '높음';

  @override
  String get quantityMedium => '중간';

  @override
  String get quantityLow => '낮음';

  @override
  String get speedFast => '빠름';

  @override
  String get speedMedium => '중간';

  @override
  String get speedSlow => '느림';

  @override
  String get portraitFrequencyGroups => '세로 주파수 수량';

  @override
  String get landscapeFrequencyGroups => '가로 주파수 수량';

  @override
  String get portraitGap => '세로 간격';

  @override
  String get landscapeGap => '가로 간격';

  @override
  String get enableWaveformProgressBar => '파형 진행 표시줄 사용';

  @override
  String get enableWaveformProgressBarDescription => '표준 슬라이더 대신 전체 곡 파형 사용';

  @override
  String get playbackElementsGroup => '인터페이스 요소';

  @override
  String get progressBarStyle => '진행 표시줄 스타일';

  @override
  String get progressBarStyleDescription => '재생 진행 표시줄의 표시 스타일 선택';

  @override
  String get progressBarStyleStandard => '표준 슬라이더';

  @override
  String get progressBarStyleFullWaveform => '전체 파형 (정적)';

  @override
  String get progressBarStyleScrollingWaveform => '스크롤 파형';

  @override
  String get showPlaybackAudioInfo => '오디오 스펙 정보 표시';

  @override
  String get showPlaybackAudioInfoDescription =>
      '재생 컨트롤 아래에 오디오 포맷, 샘플링 레이트, 비트레이트 정보 표시';

  @override
  String get showSongRating => '곡 평점 표시';

  @override
  String get showSongRatingDescription => '재생 페이지 커버 왼쪽 아래에 별 5개 평점을 표시합니다';

  @override
  String get playbackCoverDisplayMode => '커버 표시 모드';

  @override
  String get playbackCoverDisplayModeDescription =>
      '1:1 비율이 아닌 커버를 캐러셀 영역에 맞추는 방식을 선택합니다';

  @override
  String get playbackCoverDisplayModeContain => '전체 표시';

  @override
  String get playbackCoverDisplayModeCover => '가운데 자르기';

  @override
  String get topDragHandleSectionTitle => '상단 표시줄';

  @override
  String get showPlaybackTopDragHandle => '상단 드래그 바 표시';

  @override
  String get showPlaybackTopDragHandleDescription =>
      '재생 화면 상단에 아래로 당겨 접기 표시줄을 표시합니다';

  @override
  String get playbackStatusBarMode => '재생 화면 상태 표시줄';

  @override
  String get playbackStatusBarModeDescription =>
      '재생 화면에서 모바일 상단 상태 표시줄의 표시 방식을 설정합니다';

  @override
  String get playbackStatusBarLandscapeOnly => '가로 모드에서만 숨기기';

  @override
  String get playbackStatusBarAlwaysHide => '항상 숨기기';

  @override
  String get playbackStatusBarAlwaysShow => '항상 표시';

  @override
  String get waveformLongPressSeekSpeed => '파형 길게 누르기 빨리감기 속도';

  @override
  String get waveformLongPressSeekSpeedDescription =>
      '스크롤 파형 진행 표시줄을 길게 누를 때 빨리감기 재생 속도(×)';

  @override
  String get enableWaveformLongPressSeek => '파형 길게 누르기 빨리감기 사용';

  @override
  String get enableWaveformLongPressSeekDescription =>
      '스크롤 파형 진행 표시줄을 길게 눌러 빨리감기 재생을 사용합니다';

  @override
  String get clearWaveformCache => '전체 곡 파형 캐시 삭제';

  @override
  String get clearWaveformCacheDescription => '데이터베이스의 파형 캐시를 지우고 다시 계산합니다';

  @override
  String get waveformCacheCleared => '파형 캐시가 삭제되었습니다';

  @override
  String get storageAndCache => '저장 공간 및 캐시';

  @override
  String get remoteAudioCache => '원격 오디오 캐시';

  @override
  String get remoteAudioCacheDescription =>
      'Navidrome 및 WebDAV 스트리밍 및 프리페치용 로컬 캐시';

  @override
  String get remoteCacheLimit => '원격 캐시 용량 제한';

  @override
  String get remotePrefetchCount => '원격 트랙 사전 로드 수';

  @override
  String get remotePrefetchCountDescription =>
      '원활한 재생 전환을 위해 재생 대기열의 다음 원격 트랙을 미리 다운로드합니다';

  @override
  String get clearRemoteCache => '원격 캐시 삭제';

  @override
  String get remoteCacheCleared => '원격 오디오 캐시가 삭제되었습니다';

  @override
  String get unlimited => '무제한';

  @override
  String get off => '끄기';

  @override
  String get randomMode => '랜덤 모드';

  @override
  String get randomHistory => '랜덤 기록';

  @override
  String get randomRange => '랜덤 범위';

  @override
  String get randomMethod => '랜덤 방식';

  @override
  String get currentQueue => '현재 대기열';

  @override
  String get globalRange => '전체 (모든 재생목록)';

  @override
  String get completeRandom => '완전 랜덤';

  @override
  String get shuffleRandom => '셔플 랜덤';

  @override
  String get randomQueue => '랜덤 대기열';

  @override
  String get notSelected => '선택된 음악 없음';

  @override
  String get saveTagsToFile => '태그를 파일에 저장';

  @override
  String get saveCurrentTagsToFile => '현재 노래 태그를 파일에 저장';

  @override
  String get saveQueueTagsToFile => '모든 대기열 태그를 파일에 저장';

  @override
  String get tagsSaved => '태그가 성공적으로 저장되었습니다';

  @override
  String tagsSavedCount(Object count) {
    return '태그 저장됨 ($count곡)';
  }

  @override
  String get tagsSaveFailed => '태그 저장 실패';

  @override
  String tagsSaveFailedCount(Object count) {
    return '$count곡 저장 실패';
  }

  @override
  String unsupportedFormat(Object count) {
    return '$count곡은 태그를 쓸 수 없는 형식입니다';
  }

  @override
  String get unsupportedFormatSingle => '이 형식은 태그 쓰기를 지원하지 않습니다';

  @override
  String get savingTags => '태그 저장 중...';

  @override
  String get noModifiedTagsToSave => '저장할 수정된 태그가 없습니다';

  @override
  String get clearPlaylist => '목록 비우기';

  @override
  String confirmClearPlaylist(String name) {
    return '재생목록 \"$name\"의 모든 곡을 비우시겠습니까?';
  }

  @override
  String get copyTitle => '제목 복사';

  @override
  String get transcodeAction => '트랜스코딩';

  @override
  String get transcodeSectionTitle => '오디오 트랜스코딩';

  @override
  String get transcodeSectionDescription =>
      '오디오 변환을 위한 기본 출력 형식 및 품질 프리셋을 설정합니다.';

  @override
  String get transcodeDefaultFormat => '기본 출력 형식';

  @override
  String get transcodeDefaultQuality => '기본 품질 프리셋';

  @override
  String get transcodeTitle => '오디오 트랜스코딩';

  @override
  String transcodeSongCount(int count) {
    return '$count곡';
  }

  @override
  String transcodeCompletedCount(int count) {
    return '$count개 파일 트랜스코딩 완료';
  }

  @override
  String transcodeCompletedWithFailures(int success, int total, int failed) {
    return '$success / $total개 파일 트랜스코딩 완료, $failed개 실패';
  }

  @override
  String get transcodeFailedGeneric => '트랜스코딩 실패';

  @override
  String get transcodePreparing => '트랜스코딩 준비 중...';

  @override
  String transcodeProgress(int current, int total) {
    return '트랜스코딩 중 $current / $total';
  }

  @override
  String get transcoding => '트랜스코딩 중...';

  @override
  String get startTranscode => '트랜스코딩 시작';

  @override
  String transcodeEngine(Object engine) {
    return '엔진: $engine';
  }

  @override
  String get transcodeUsingSystemFfmpeg => '시스템 PATH의 ffmpeg를 사용합니다.';

  @override
  String transcodeUsingCustomFfmpeg(Object path) {
    return '사용자 지정 ffmpeg 사용: $path';
  }

  @override
  String get transcodeFormat => '출력 형식';

  @override
  String get transcodeQualityPreset => '품질 프리셋';

  @override
  String get transcodeQualityLow => '낮음';

  @override
  String get transcodeQualityMedium => '중간';

  @override
  String get transcodeQualityHigh => '높음';

  @override
  String get transcodeQualityExtreme => '최고';

  @override
  String get transcodeLosslessPresetHint =>
      '이 무손실 형식은 품질 등급이나 비트레이트 모드를 사용하지 않습니다.';

  @override
  String get transcodeAdvancedOptions => '고급 옵션';

  @override
  String get transcodeAdvancedCustomized => '고급 매개변수가 사용자 지정되었습니다';

  @override
  String get transcodeAdvancedFollowingPreset => '고급 매개변수가 현재 프리셋을 따릅니다';

  @override
  String get transcodeLosslessAdvancedHint =>
      '이 무손실 형식에는 소스 보존 옵션만 사용할 수 있습니다.';

  @override
  String get transcodeBitRateInvalid => '유효한 비트레이트를 입력해주세요';

  @override
  String get transcodeBitRate => '비트레이트';

  @override
  String get transcodeBitRateMode => '비트레이트 모드';

  @override
  String get transcodeEncodingEngine => '인코딩 엔진';

  @override
  String get transcodeSystemEncoder => 'Media3 (시스템)';

  @override
  String get transcodeFfmpegRustEncoder => 'FFmpeg (Rust)';

  @override
  String get transcodeAacEncoder => 'AAC 인코더';

  @override
  String get transcodeSampleRate => '샘플레이트';

  @override
  String get transcodeChannels => '채널';

  @override
  String get transcodeResetToPreset => '현재 프리셋으로 초기화';

  @override
  String get transcodeResetLosslessOptions => '무손실 옵션 초기화';

  @override
  String get transcodeOutputDirectory => '출력 디렉토리';

  @override
  String get transcodeOutputPreview => '미리보기';

  @override
  String get transcodeChooseDirectory => '디렉토리 선택';

  @override
  String get transcodeUseSourceDirectory => '소스 디렉토리 사용';

  @override
  String get transcodeKeepSource => '소스 유지';

  @override
  String get transcodeMono => '모노';

  @override
  String get transcodeStereo => '스테레오';

  @override
  String get openFolderLocation => '폴더 위치 열기';

  @override
  String get songTagsSavedToSourceFileAndApp => '노래 태그가 소스 파일과 앱에 저장되었습니다';

  @override
  String get songTagsSavedToApp => '노래 태그가 앱에 저장되었습니다';

  @override
  String get durationZero => '0:00';

  @override
  String get generateLyrics => '가사 생성';

  @override
  String get generateTimeline => '타임라인 생성';

  @override
  String get convertToKaraoke => '단어별 가사로 변환';

  @override
  String get queueGenerateLyrics => '가사 생성 대기열';

  @override
  String get pauseAutoScroll => '자동 스크롤 일시 정지';

  @override
  String get resumeAutoScroll => '자동 스크롤 재개';

  @override
  String get returnToCurrentLine => '현재 줄로 돌아가기';

  @override
  String get translateLyrics => '가사 번역';

  @override
  String get switchTranslationLanguage => '번역 언어 전환';

  @override
  String get translateToOtherLanguage => '다른 언어로 번역…';

  @override
  String get translationFollowGlobalSetting => '전역 설정 따르기';

  @override
  String get clearLyricsCache => '현재 가사 캐시 지우기';

  @override
  String get clearTranslationCache => '현재 번역 캐시 지우기';

  @override
  String get requery => '재조회';

  @override
  String get sleepTimerTitle => '슬립 타이머';

  @override
  String get sleepTimerDescription => '카운트다운을 선택하면 시간이 되면 재생이 일시 정지됩니다.';

  @override
  String get sleepTimerRunningTitle => '슬립 타이머 작동 중';

  @override
  String get sleepTimerRunningDescription => '카운트다운이 종료되면 재생이 자동으로 일시 정지됩니다.';

  @override
  String get sleepTimerStopAfterCurrentSong => '마지막 곡이 끝난 후 중지';

  @override
  String get remainingTime => '남은 시간';

  @override
  String get startCountdown => '카운트다운 시작';

  @override
  String get end => '종료';

  @override
  String get equalizer => '이퀄라이저';

  @override
  String get equalizerEnabledStatus => '고음질 조정 활성화됨';

  @override
  String get equalizerDisabledStatus => '비활성화됨';

  @override
  String get eqPresetFlat => '플랫';

  @override
  String get eqPresetPop => '팝';

  @override
  String get eqPresetRock => '락';

  @override
  String get eqPresetVocal => '보컬';

  @override
  String get eqPresetBassBoost => '베이스 부스트';

  @override
  String get eqPresetElectronic => '일렉트로닉';

  @override
  String get eqPresetJazz => '재즈';

  @override
  String get eqPresetClassical => '클래식';

  @override
  String get eqPresetAcoustic => '어쿠스틱';

  @override
  String get eqPresetDance => '댄스';

  @override
  String get eqPresetHifi => 'Hi-Fi';

  @override
  String get eqPresets => '이퀄라이저 프리셋';

  @override
  String get customPresets => '사용자 정의 프리셋';

  @override
  String get builtInPresets => '기본 프리셋';

  @override
  String get saveAsPreset => '프리셋으로 저장';

  @override
  String get saveCurrentAsPreset => '현재 설정을 새 프리셋으로 저장';

  @override
  String get enterPresetName => '프리셋 이름 입력';

  @override
  String get presetName => '프리셋 이름';

  @override
  String get presetNameAlreadyExists => '이미 존재하는 프리셋 이름입니다';

  @override
  String get presetNameCannotBeEmpty => '프리셋 이름을 입력해주세요';

  @override
  String get presetSaved => '프리셋이 저장되었습니다';

  @override
  String get updatePreset => '프리셋 업데이트';

  @override
  String get presetUpdated => '프리셋이 업데이트되었습니다';

  @override
  String get renamePreset => '프리셋 이름 변경';

  @override
  String get presetRenamed => '프리셋 이름이 변경되었습니다';

  @override
  String get saveAsNewPreset => '새 프리셋으로 저장';

  @override
  String get updateWithCurrentSettings => '현재 설정으로 덮어쓰기';

  @override
  String get modified => '수정됨';

  @override
  String get deletePreset => '프리셋 삭제';

  @override
  String get deletePresetConfirm => '이 프리셋을 삭제하시겠습니까?';

  @override
  String get custom => '사용자 지정';

  @override
  String get noCustomPresets => '사용자 정의 프리셋이 없습니다';

  @override
  String get savePresetPrompt => '현재 EQ 대역 게인, 베이스 부스트 및 프리앰프 게인 저장';

  @override
  String get effects => '효과';

  @override
  String get playbackSpeed => '재생 속도';

  @override
  String get playbackSpeedLimit5x => '5배속 제한';

  @override
  String get normal => '일반';

  @override
  String get bassBoost => '베이스 부스트';

  @override
  String get preampGain => '프리앰프 게인';

  @override
  String get reset => '초기화';

  @override
  String get close => '닫기';

  @override
  String get timelineAdjustmentTitle => '타임라인 조정';

  @override
  String get timelineAdjustmentDescription =>
      '오른쪽으로 드래그하면 가사가 늦어지고, 왼쪽으로 드래그하면 빨리 재생됩니다.';

  @override
  String timelineOffsetEarlier(Object seconds) {
    return '$seconds초 앞서';
  }

  @override
  String timelineOffsetLater(Object seconds) {
    return '$seconds초 늦음';
  }

  @override
  String get timelineOffsetCurrent => '현재 오프셋: 0.0초';

  @override
  String get timelineMaxRangeLabel => '최대 범위(초)';

  @override
  String get timelineApplyToLyrics => '가사에 저장';

  @override
  String get timelineAppliedToLyrics => '오프셋을 가사에 저장하고 0으로 초기화했습니다';

  @override
  String get enterAcoustidApiKeyTitle => 'AcoustID API 키 입력';

  @override
  String get acoustidApiKeyDescription =>
      '오디오 핑거프린팅에 사용됩니다. 비워두면 기본 내장 키가 복원됩니다.';

  @override
  String get acoustidApiKeyHint => 'AcoustID API 키 붙여넣기';

  @override
  String get apiKey => 'API 키';

  @override
  String get save => '저장';

  @override
  String get enterLyricsTitle => '가사 입력';

  @override
  String get lyricsInputHint => '여기에 가사를 붙여넣거나 입력하세요. 여러 줄 텍스트를 지원합니다.';

  @override
  String get enterGoogleAiStudioApiKeyTitle => 'Google AI Studio API 키 입력';

  @override
  String get googleAiStudioApiKeyDescription =>
      'Google AI Studio에서 가사 생성, 타임라인 생성 및 번역에 사용됩니다.';

  @override
  String get pasteGoogleAiStudioApiKey => 'Google AI Studio API 키 붙여넣기';

  @override
  String get enterOpenRouterApiKeyTitle => 'OpenRouter API 키 입력';

  @override
  String get openRouterApiKeyDescription =>
      'OpenRouter에서 가사 생성, 타임라인 생성 및 가사 번역에 사용됩니다.';

  @override
  String get pasteOpenRouterApiKey => 'OpenRouter API 키 붙여넣기';

  @override
  String get enterGeminiApiKeyTitle => 'Gemini API 키 입력';

  @override
  String get geminiApiKeyDescription => '가사 번역에 사용됩니다.';

  @override
  String get pasteGeminiApiKey => 'Gemini API 키 붙여넣기';

  @override
  String get testConnection => '연결 테스트';

  @override
  String get enterApiKey => 'API 키를 입력해주세요.';

  @override
  String get testingConnection => '연결 테스트 중...';

  @override
  String get getKey => '키 받기';

  @override
  String get editTagsAction => '태그 편집';

  @override
  String get editSongTagsTitle => '노래 태그 편집';

  @override
  String get changeArtwork => '커버 변경';

  @override
  String get chooseFromPhotos => '사진에서 선택';

  @override
  String get chooseFromFiles => '파일에서 선택';

  @override
  String get clearArtwork => '커버 지우기';

  @override
  String get exportArtwork => '커버 내보내기';

  @override
  String get exportArtworkSuccess => '커버를 성공적으로 내보냈습니다';

  @override
  String get exportArtworkFailed => '커버 내보내기 실패';

  @override
  String get importArtwork => '아트워크 가져오기';

  @override
  String get importArtworkSuccess => '아트워크를 가져왔습니다';

  @override
  String get importArtworkFailed => '아트워크를 가져오지 못했습니다';

  @override
  String get editSongTagsDescription =>
      '변경 사항은 원본 파일에 다시 기록되며, 기록할 수 없는 형식이면 앱에만 저장됩니다.';

  @override
  String get artistLabel => '아티스트';

  @override
  String get albumArtistLabel => '앨범 아티스트';

  @override
  String get albumLabel => '앨범';

  @override
  String get trackNumberLabel => '트랙 번호';

  @override
  String get trackNumberMustBeInteger => '트랙 번호는 정수여야 합니다';

  @override
  String get genreLabel => '장르';

  @override
  String get yearLabel => '연도';

  @override
  String get yearMustBeInteger => '연도는 정수여야 합니다';

  @override
  String get genresSeparatorHint => '여러 장르는 쉼표로 구분하세요';

  @override
  String get leaveBlankKeepsCurrentValue => '비워두면 이 필드가 지워집니다';

  @override
  String get currentFileFormatCannotWriteBack =>
      '이 파일 형식은 소스 파일에 다시 쓰기를 지원하지 않습니다. 변경사항은 앱에만 저장할 수 있습니다.';

  @override
  String get leaveBlankDoesNotClearOriginalValue => '팁: 필드를 비워두면 값이 지워집니다.';

  @override
  String get saveToApp => '앱에 저장';

  @override
  String get saveToSourceFileAndApp => '소스 파일과 앱에 저장';

  @override
  String get saveToSourceFileFailed =>
      '소스 파일 저장에 실패했습니다. 파일 형식이 쓰기를 지원하고 파일이 사용 중이 아닌지 확인해주세요.';

  @override
  String get fileOccupiedByOtherApp => '파일이 다른 앱에서 사용 중이어서 쓸 수 없습니다';

  @override
  String get saveFailed => '저장 실패. 나중에 다시 시도해주세요.';

  @override
  String get batchEditSongTagsTitle => '곡 태그 일괄 편집';

  @override
  String get batchEditSongTagsDescription =>
      '변경 사항은 원본 파일에 다시 기록되며, 기록할 수 없는 형식이면 앱에만 저장됩니다. <keep>으로 표시된 필드는 원래 값을 유지합니다.';

  @override
  String get keepFieldHint => '팁: <keep> 값의 속성은 각 곡의 원래 값을 유지합니다.';

  @override
  String get multipleArtworkKeep => '각 곡의 원래 커버 유지';

  @override
  String tagSavePartiallyWritten(int written, int appOnly) {
    return '$written곡은 원본 파일에 기록하고, $appOnly곡은 앱에만 저장했습니다';
  }

  @override
  String batchSongTagsSavedToApp(int count) {
    return '$count개 곡 태그를 앱에 저장했습니다';
  }

  @override
  String batchSongTagsSavedToSourceFileAndApp(int count) {
    return '$count개 곡 태그를 원본 파일 및 앱에 저장했습니다';
  }

  @override
  String apiKeySaved(Object provider) {
    return '$provider API 키 저장됨';
  }

  @override
  String get apiKeySavedAcoustid => 'AcoustID API 키가 저장되었습니다';

  @override
  String get generalSectionTitle => '인터페이스 및 동작';

  @override
  String get generalSectionDescription => '모양, 재생 상호작용 및 창/시스템 동작을 설정합니다.';

  @override
  String get uiAppearanceGroup => '모양 및 디스플레이';

  @override
  String get playbackBehaviorGroup => '재생 및 상호작용';

  @override
  String get systemWindowBehaviorGroup => '창 및 시스템 동작';

  @override
  String get interfaceLanguage => '인터페이스 언어';

  @override
  String get interfaceLanguageDescription => '애플리케이션의 표시 언어를 선택합니다.';

  @override
  String get scanSectionTitle => '검색';

  @override
  String get scanSectionDescription =>
      '이 옵션들은 라이브러리 검색이 오디오 파일을 처리하는 방식을 제어합니다.';

  @override
  String get skipShortAudioDuringScan => '검색 중 짧은 오디오 건너뛰기';

  @override
  String get skipShortAudioDuringScanDescription =>
      '임계값보다 짧은 오디오는 라이브러리에 추가되지 않습니다.';

  @override
  String get shortAudioScanThreshold => '짧은 오디오 임계값';

  @override
  String get shortAudioScanThresholdDescription => '이 시간보다 짧은 파일은 건너뜁니다.';

  @override
  String shortAudioScanThresholdValue(Object seconds) {
    return '$seconds초';
  }

  @override
  String get shortcutSettingsTitle => '사용자 지정 단축키';

  @override
  String get shortcutSettingsDescription => '클릭하여 플레이어 동작의 단축키를 다시 기록하고 저장합니다.';

  @override
  String get shortcutPhysicalKeyboardHint =>
      '단축키는 외장 물리 키보드(예: 블루투스 또는 매직 키보드) 전용입니다.';

  @override
  String get edit => '편집';

  @override
  String get done => '완료';

  @override
  String get lyricsSectionTitle => '가사';

  @override
  String get lyricsSectionDescription =>
      '가사 표시, 데스크톱 가사, 저장 방식, 백업 및 AI 가사 서비스를 설정합니다.';

  @override
  String get lyricsTranslationTargetLanguageLabel => '번역 대상 언어';

  @override
  String get lyricsTranslationTargetLanguageDescription =>
      '기본값은 시스템 언어이며 수동으로 선택할 수도 있습니다.';

  @override
  String get lyricsSaveMethodLabel => '가사 저장 위치';

  @override
  String get lyricsSaveMethodDescription => '파일에 쓸 때 가사가 저장될 위치를 선택합니다.';

  @override
  String get lyricsSaveMethodOriginal => '원본 위치';

  @override
  String get lyricsSaveMethodEmbedded => '내장';

  @override
  String get lyricsSaveMethodLrcFile => 'LRC 파일';

  @override
  String get lyricsStyleLabel => '가사 패널 스타일';

  @override
  String get lyricsStyleDescription => '가사 패널의 표시 스타일을 선택합니다.';

  @override
  String get lyricsStyleTraditional => '기본 스크롤';

  @override
  String get lyricsStyleApple => '줄 단위 포커스';

  @override
  String get lyricsLatinFontLabel => '가사 영문/라틴 글꼴';

  @override
  String get lyricsLatinFontDescription =>
      '가사의 라틴 문자, 숫자 및 기호 표시에 사용할 글꼴을 설정합니다.';

  @override
  String get lyricsCjkFontLabel => '가사 한글/CJK 글꼴';

  @override
  String get lyricsCjkFontDescription => '가사의 한글 및 CJK 문자 표시에 사용할 글꼴을 설정합니다.';

  @override
  String get customFontOption => '사용자 지정 글꼴...';

  @override
  String get customFontDialogTitle => '글꼴 이름 입력';

  @override
  String get customFontDialogHint => '예: Pretendard / Inter / Fira Code';

  @override
  String get selectLyricsFont => '가사 글꼴 선택';

  @override
  String get systemFonts => '시스템 글꼴';

  @override
  String get recommendedFonts => '추천 프리셋';

  @override
  String get cjkFonts => '한글/CJK 글꼴';

  @override
  String get latinFonts => '영문/라틴 글꼴';

  @override
  String get allFonts => '모든 글꼴';

  @override
  String get searchFontHint => '글꼴 이름 또는 별칭 검색...';

  @override
  String get lyricsFontPreview => '글꼴 미리보기';

  @override
  String get defaultFontOption => '기본값 (시스템 설정)';

  @override
  String get importFontFile => '글꼴 파일 가져오기';

  @override
  String get importedFonts => '가져온 글꼴';

  @override
  String get noImportedFontsHint =>
      '가져온 글꼴이 없습니다. 아래 버튼을 눌러 로컬 .ttf / .otf 글꼴 파일을 가져오세요.';

  @override
  String deleteFontConfirm(String name) {
    return '\"$name\" 글꼴을 삭제하시겠습니까?';
  }

  @override
  String get fontImportSuccess => '글꼴 가져오기 성공';

  @override
  String get fontImportFailed => '글꼴 가져오기 실패';

  @override
  String get resumeLyricsSync => '가사 동기화 재개';

  @override
  String get followSystemLanguage => '시스템 언어 따르기';

  @override
  String get autoSwitchLyricsProvider => '자동 가사 제공자 전환';

  @override
  String get autoSwitchLyricsProviderEnabledDesc =>
      'Google AI Studio를 먼저 시도합니다. 기본 모델과 대체 모델 모두 429 또는 5xx 오류로 실패하면 앱이 자동으로 OpenRouter로 전환하여 계속 시도합니다.';

  @override
  String get autoSwitchLyricsProviderDisabledDesc =>
      '자동 전환을 활성화하려면 Google AI Studio와 OpenRouter 모두에 대한 API 키가 필요합니다.';

  @override
  String get lyricsAiProviderTitle => '가사 AI 제공자';

  @override
  String get lyricsAiProviderDescription =>
      '이 설정은 가사 생성 및 타임라인 생성에만 영향을 줍니다. 번역은 항상 Google AI Studio를 사용합니다.';

  @override
  String get googleAiStudioApiKeySaved => 'Google AI Studio API 키가 저장되었습니다';

  @override
  String get googleAiStudioApiKeyMissing =>
      '아직 Google AI Studio API 키가 저장되지 않았습니다. 가사 생성 및 타임라인 생성 시 먼저 입력하라는 메시지가 표시됩니다.';

  @override
  String get openRouterApiKeySaved => 'OpenRouter API 키가 저장되었습니다';

  @override
  String get openRouterApiKeyMissing =>
      '아직 OpenRouter API 키가 저장되지 않았습니다. 가사 생성 및 타임라인 생성 시 먼저 입력하라는 메시지가 표시됩니다.';

  @override
  String get apiKeySavedStatus => '저장됨';

  @override
  String get apiKeyMissingStatus => '입력되지 않음';

  @override
  String get platformApiKeysSectionTitle => '플랫폼 API 키';

  @override
  String get fill => '입력';

  @override
  String get modify => '수정';

  @override
  String get geminiModelsSectionTitle => '모델 선택';

  @override
  String get geminiModelsSectionDescription =>
      '이 모델들은 Google AI Studio에서 가사 생성, 타임라인 생성 및 가사 번역에 사용됩니다.';

  @override
  String get primaryModelLabel => '기본 모델';

  @override
  String get backupModelLabel => '대체 모델';

  @override
  String get translationModelLabel => '번역 모델';

  @override
  String get fetching => '가져오는 중...';

  @override
  String get fetchModelList => '모델 목록 가져오기';

  @override
  String get restoreDefault => '기본값 복원';

  @override
  String get acoustidSectionTitle => '핑거프린팅';

  @override
  String get acoustidApiKeyTitle => 'AcoustID API 키';

  @override
  String get acoustidApiKeyHelp =>
      'AcoustID는 오디오 핑거프린팅에 사용됩니다. 자체 API 키 사용을 권장합니다.';

  @override
  String get acoustidApiKeySaved => 'AcoustID API 키가 저장되었습니다';

  @override
  String get acoustidApiKeyDefault =>
      '현재 내장 기본 키가 사용 중입니다. 자체 키로 교체하는 것을 권장합니다.';

  @override
  String get applyForApiKey => 'API 키 신청: https://acoustid.org/new-application';

  @override
  String get queueTabBarFavoriteAdded => '즐겨찾기에 추가됨';

  @override
  String get queueTabBarFavoriteRemoved => '즐겨찾기에서 제거됨';

  @override
  String get tagCompletion => '태그 완성';

  @override
  String get tagCompletionDescription => 'AcoustID 및 MusicBrainz 결과로 태그 일치';

  @override
  String get goToSettings => '설정으로 이동';

  @override
  String get searchReleaseTitles => '릴리스 제목 검색';

  @override
  String get closeSearch => '검색 닫기';

  @override
  String get refreshResults => '결과 새로고침';

  @override
  String get filterMusicBrainzReleaseTitle => 'MusicBrainz 릴리스 제목 필터';

  @override
  String get clearSearch => '검색 지우기';

  @override
  String get localTitle => '로컬 제목';

  @override
  String get queryConditions => '쿼리 조건';

  @override
  String get musicBrainzLoading => 'MusicBrainz 로딩 중';

  @override
  String get musicBrainzLoadingWithResults => '기존 결과는 패널에 유지됩니다';

  @override
  String get musicBrainzLoadingHint => '잠시만 기다려주세요';

  @override
  String get musicBrainzQueryFailed => 'MusicBrainz 쿼리 실패';

  @override
  String get musicBrainzNetworkErrorHint =>
      '요청이 실패했습니다. 일반적으로 불안정한 네트워크, 시간 초과 또는 서버 거부로 인해 발생합니다. 나중에 다시 시도하세요.';

  @override
  String get musicBrainzFilteredEmptyHint =>
      '현재 필터에서 해당 키워드가 포함된 릴리스 제목을 찾을 수 없습니다.';

  @override
  String get musicBrainzEmptyHint =>
      'MusicBrainz가 사용 가능한 결과를 반환하지 않았습니다. 제목, 아티스트 또는 앨범 필터를 완화해보세요.';

  @override
  String get musicBrainzEmptyMoreCompleteHint =>
      '나중에 다시 시도하거나 현재 제목 또는 아티스트 정보를 더 완전하게 확인하세요.';

  @override
  String get retry => '재시도';

  @override
  String get noMatchingRelease => '일치하는 릴리스를 찾을 수 없습니다';

  @override
  String get noMatchingResults => '일치하는 결과가 없습니다';

  @override
  String get networkConnectionFailed => '네트워크 연결 실패';

  @override
  String get searchAgain => '다시 검색';

  @override
  String get acoustidRecognitionRecords => 'AcoustID 인식 기록';

  @override
  String get musicBrainzRecordings => 'MusicBrainz 녹음';

  @override
  String get noExpandableReleaseGroups => '확장 가능한 릴리스 그룹이 없습니다';

  @override
  String get noExpandableReleases => '확장 가능한 릴리스가 없습니다';

  @override
  String get noMatchingResultHint =>
      '나중에 다시 시도하거나 현재 제목 또는 아티스트 정보를 더 완전하게 확인하세요.';

  @override
  String releaseCountLabel(int count) {
    return '$count개 릴리스 버전';
  }

  @override
  String recordingCountLabel(int count) {
    return '$count개 녹음';
  }

  @override
  String trackCountShort(int count) {
    return '$count개 트랙';
  }

  @override
  String scoreLabel(int score) {
    return '점수 $score';
  }

  @override
  String matchScoreLabel(int score) {
    return '일치 $score%';
  }

  @override
  String get editQueryCondition => '쿼리 조건 편집';

  @override
  String get enterNewQueryText => '새 쿼리 텍스트 입력';

  @override
  String get durationLabel => '재생 시간';

  @override
  String get customShortcuts => '사용자 지정 단축키';

  @override
  String get pressShortcutCombo => '단축키 조합을 누르세요';

  @override
  String get clickToRecord => '클릭하여 설정';

  @override
  String get searchingLyrics => '가사 검색 중';

  @override
  String get noLyrics => '아직 가사가 없습니다';

  @override
  String get providerLabel => '제공자';

  @override
  String get modelLabel => '모델';

  @override
  String get unspecified => '지정되지 않음';

  @override
  String targetTimeLabel(String duration) {
    return '대상 시간 $duration';
  }

  @override
  String get songDeletedSkipped => '노래 삭제됨, 건너뜀';

  @override
  String get songDeleted => '노래 삭제됨';

  @override
  String get songCorruptedSkipped => '손상된 노래, 건너뜀';

  @override
  String get songCorrupted => '노래 손상됨';

  @override
  String get lyricsTaskUploading => '업로드 중';

  @override
  String get lyricsTaskWaiting => '대기 중';

  @override
  String get lyricsTaskRequesting => '요청 중';

  @override
  String get lyricsTaskGenerating => '생성 중';

  @override
  String get lyricsTaskRetrying => '재시도 중';

  @override
  String get lyricsTaskProcessing => '처리 중';

  @override
  String get unknownModel => '알 수 없는 모델';

  @override
  String selectedFolders(int count) {
    return '$count개 폴더 선택됨';
  }

  @override
  String foldersDeleted(int count) {
    return '$count개 폴더 삭제됨';
  }

  @override
  String get persistentAccessDenied => '해당 폴더에 대한 접근을 저장할 수 없습니다. 다시 선택해주세요.';

  @override
  String get folderAddFailed => '폴더 추가 실패';

  @override
  String get sleepTimer => '슬립 타이머';

  @override
  String sleepTimerRemaining(Object duration) {
    return '슬립 타이머 $duration';
  }

  @override
  String get unknownArtistOrAlbum => '알 수 없음';

  @override
  String get pressAgainToExit => '한 번 더 누르면 종료됩니다';

  @override
  String get tagCompletionSuccessWithCover =>
      '태그가 완성되어 저장되었으며, 커버가 임시 디렉토리에 다운로드되었습니다';

  @override
  String get tagCompletionSuccess => '태그가 완성되어 저장되었습니다';

  @override
  String get selectOnlineLyrics => '온라인 가사 선택';

  @override
  String get increaseLyricsFont => '가사 글꼴 크게';

  @override
  String get decreaseLyricsFont => '가사 글꼴 작게';

  @override
  String get restoreDefaultSize => '기본 크기로 복원';

  @override
  String get adjustLyricsFont => '텍스트 크기 조정';

  @override
  String get searchingOnlineLyrics => '온라인 가사 검색 중';

  @override
  String get onlineLyricsResults => '온라인 가사 결과';

  @override
  String get untitledLyrics => '제목 없는 가사';

  @override
  String get hasTimeline => '타임라인 있음';

  @override
  String get viewLyricsDetails => '가사 상세 보기';

  @override
  String get lyricsDetails => '가사 상세';

  @override
  String get lyricsContent => '가사 내용';

  @override
  String get noLyricsContent => '가사 내용 없음';

  @override
  String get queryContentLabel => '내용';

  @override
  String get yes => '예';

  @override
  String get no => '아니오';

  @override
  String get remoteCollectionDropFailed =>
      '원격 서버에서 곡을 불러오지 못했습니다. 네트워크나 서버 상태를 확인해 주세요.';

  @override
  String dropAddedSongs(int addedCount) {
    return '$addedCount곡 추가됨';
  }

  @override
  String dropAddedSongsWithExisting(int addedCount, int existingCount) {
    return '$addedCount곡 추가됨, $existingCount곡은 이미 존재함';
  }

  @override
  String get copyCover => '커버를 클립보드에 복사';

  @override
  String get copyCoverSuccess => '커버가 클립보드에 복사되었습니다';

  @override
  String get searchLyricsPlaceholder => '노래 제목, 아티스트 또는 가사를 입력하여 검색';

  @override
  String get share => '공유';

  @override
  String get windowsSettingsTitle => 'Windows 설정';

  @override
  String get fileAssociationTitle => '파일 연결';

  @override
  String get fileAssociationDescription =>
      '일반적인 음악 형식(mp3, flac, wav 등)을 이 앱과 연결하여 더블클릭으로 열 수 있습니다.';

  @override
  String get associateButton => '연결';

  @override
  String get disassociateButton => '제거';

  @override
  String get associationSuccess =>
      '연결 성공! 더블클릭이 작동하지 않으면 Windows 기본 앱 설정에서 Vynody를 선택해주세요.';

  @override
  String get disassociationSuccess => '파일 연결이 성공적으로 제거되었습니다.';

  @override
  String associationFailed(Object error) {
    return '연결 실패: $error';
  }

  @override
  String get onboardingTitle => 'Vynody에 오신 것을 환영합니다';

  @override
  String get onboardingSubtitle => '몇 가지 간단한 단계로 음악 여정을 시작하세요.';

  @override
  String onboardingProTrialBadge(int days) {
    return '$days일간의 모든 기능 무료 체험이 시작되었습니다';
  }

  @override
  String get onboardingProPurchasedBadge => 'Vynody Pro 활성화됨';

  @override
  String get onboardingProExpiredBadge => 'Pro 체험 종료 · 기본 재생 기능은 평생 무료';

  @override
  String get onboardingStepFileAssociation => '파일 형식 연결';

  @override
  String get onboardingFileAssociationDesc =>
      '일반적인 음악 형식(mp3, flac, wav 등)을 Vynody와 연결하여 파일 탐색기에서 더블클릭으로 음악을 재생하세요.';

  @override
  String get onboardingFileAssociationTip =>
      '연결 후 시스템에서 \'연결 프로그램\' 선택 메뉴가 나타날 수 있습니다. 목록에서 \'Vynody\'를 선택하고 \'항상 이 앱 사용\'을 선택해주세요.';

  @override
  String get onboardingStepRootDirectory => '음악 루트 디렉토리 추가';

  @override
  String get onboardingRootDirectoryDesc =>
      '음악 파일이 저장된 폴더를 선택하세요. Vynody가 자동으로 스캔하여 개인 음악 라이브러리를 구축합니다.';

  @override
  String get onboardingAndroidPermissionTip =>
      '참고: Android에서 로컬 음악을 가져오고 스캔하려면 미디어 라이브러리 접근 권한이 필요합니다. [폴더 선택]을 누르면 권한 요청이 표시되므로 허용해 주세요.';

  @override
  String get onboardingSelectDirectory => '폴더 선택';

  @override
  String get onboardingStepProgressBarStyle => '진행 표시줄 스타일';

  @override
  String get onboardingProgressBarStyleDesc =>
      '데스크톱 재생 시 선호하는 진행 표시줄 스타일을 선택하세요.';

  @override
  String get onboardingProgressBarStyleFullWaveformDesc =>
      '와이드스크린에 최적화. 전체 트랙 구성을 한눈에 확인하고 호버 탐색을 지원합니다.';

  @override
  String get onboardingProgressBarStyleScrollingWaveformDesc =>
      '다이내믹한 몰입감. 음악 재생에 따라 파형이 부드럽게 스크롤됩니다.';

  @override
  String get onboardingProgressBarStyleStandardDesc => '클래식하고 미니멀한 슬라이더 바.';

  @override
  String get onboardingRecommendedTag => '추천';

  @override
  String get onboardingSuccessTitle => '모든 준비 완료!';

  @override
  String get onboardingSuccessDesc => '미디어 라이브러리가 성공적으로 추가되었습니다. 음악을 즐겨보세요!';

  @override
  String get onboardingStartButton => '시작하기';

  @override
  String get onboardingSkip => '나중에 설정';

  @override
  String get onboardingNext => '다음';

  @override
  String get onboardingBack => '뒤로';

  @override
  String get resetOnboarding => '온보딩 초기화';

  @override
  String get resetOnboardingDesc =>
      '온보딩 상태를 지우고 즉시 홈 화면으로 돌아가 환영 가이드를 다시 표시합니다.';

  @override
  String get songProperties => '곡 속성';

  @override
  String get failedToLoadDetails => '세부 정보를 불러오지 못했습니다';

  @override
  String get remoteAudioNotCachedHint =>
      '이 트랙은 클라우드에 있으며 로컬에 캐시되지 않았습니다. 재생하거나 다운로드하여 전체 오디오 속성을 확인하세요.';

  @override
  String get noPropertiesAvailable => '사용 가능한 속성이 없습니다';

  @override
  String get detailFilePath => '파일 경로';

  @override
  String get detailFormat => '형식';

  @override
  String get detailCodec => '코덱';

  @override
  String get detailDuration => '재생 시간';

  @override
  String get detailFileSize => '파일 크기';

  @override
  String get detailBitrate => '비트레이트';

  @override
  String get detailSampleRate => '샘플레이트';

  @override
  String get detailChannels => '채널';

  @override
  String get detailBitDepth => '비트 심도';

  @override
  String get detailMono => '모노';

  @override
  String get detailStereo => '스테레오';

  @override
  String detailChannelsCount(int count) {
    return '$count채널';
  }

  @override
  String get localNetworkPermissionDeniedTitle => '로컬 네트워크 접근 제한';

  @override
  String get localNetworkPermissionDeniedMessage =>
      '사용 가능한 로컬 네트워크 IP 주소가 감지되지 않았거나 로컬 네트워크 권한이 거부되었습니다.\n\n다음 사항을 확인해주세요:\n1. 기기가 Wi-Fi 또는 로컬 네트워크에 연결되어 있는지 확인하세요.\n2. 시스템 설정에서 앱이 로컬 네트워크에 접근할 수 있는 권한이 있는지 확인하세요:\n   - iOS/macOS: 설정 > 개인정보 보호 및 보안 > 로컬 네트워크로 이동하여 Vynody의 스위치를 켜세요.\n   - Windows: 연결되어 있는지 확인하고 Windows 방화벽이 Vynody의 네트워크 접근을 허용하는지 확인하세요.';

  @override
  String get localNetworkPermissionWindowsMessage =>
      '사용 가능한 로컬 네트워크 IP 주소가 감지되지 않았습니다.\n\n다음 사항을 확인해주세요:\n1. 기기가 로컬 네트워크(Wi-Fi 또는 이더넷)에 연결되어 있는지 확인하세요.\n2. 연결되어 있지만 오류가 지속되면 Windows 방화벽 설정에서 Vynody가 방화벽을 통과하도록 허용되어 있는지 확인하세요.';

  @override
  String get openSettingsButton => '설정 열기';

  @override
  String get closeButton => '닫기';

  @override
  String get copyTranslationResults => '번역 결과 복사';

  @override
  String get copyTranslation => '번역 복사';

  @override
  String get copyTranslationWithTimestamps => '타임스탬프와 함께 번역 복사';

  @override
  String get writeLyricsToFile => '가사를 파일에 쓰기';

  @override
  String get selectLyricSource => '가사 소스 선택';

  @override
  String get regenerateLyrics => '가사 다시 생성';

  @override
  String get regenerateLyricsConfirmation => '현재 가사가 지워지고 다시 생성됩니다. 계속하시겠습니까?';

  @override
  String get regenerateTimeline => '타임라인 다시 생성';

  @override
  String get regenerateTimelineConfirmation =>
      '현재 타임라인이 지워지고 다시 생성됩니다. 계속하시겠습니까?';

  @override
  String get convertToKaraokeConfirmation =>
      '현재 가사를 단어별 가사로 변환하고 타임라인을 다시 생성하시겠습니까?';

  @override
  String get retranslateLyrics => '가사 다시 번역';

  @override
  String get retranslateLyricsConfirmation =>
      '현재 언어로 다시 번역합니다. 새 결과가 나올 때까지 기존 번역은 유지됩니다. 계속할까요?';

  @override
  String get translationCopiedToClipboard => '번역 결과가 클립보드에 복사되었습니다';

  @override
  String get writingLyrics => '가사 쓰는 중...';

  @override
  String get lyricsWrittenToFile => '가사가 파일에 성공적으로 저장되었습니다';

  @override
  String get writeLyricsFailed => '가사 쓰기 실패';

  @override
  String get externalLrcFile => '외부 LRC 파일';

  @override
  String get embeddedLyrics => '내장 가사';

  @override
  String get manuallyAdjustedLyrics => '수동 조정된 가사';

  @override
  String get lrclibOnlineLyrics => 'LrcLib 온라인 가사';

  @override
  String get aiGeneratedLyrics => 'AI 생성 가사';

  @override
  String get matchScore => '일치';

  @override
  String get untitledRelease => '제목 없는 릴리스';

  @override
  String get localSongFileNotFoundForGeneration =>
      '로컬 노래 파일이 존재하지 않아 가사를 생성할 수 없습니다.';

  @override
  String get localSongFileNotFoundForTimeline =>
      '로컬 노래 파일이 존재하지 않아 타임라인을 생성할 수 없습니다.';

  @override
  String get noLyricsForTimelineGeneration => '타임라인 생성에 사용할 수 있는 가사가 없습니다.';

  @override
  String get karaokeRequiresSyncedLyrics =>
      '타임라인이 있는 동기화된 가사만 단어별 가사로 변환할 수 있으며, 일반 텍스트 가사는 변환할 수 없습니다.';

  @override
  String get noLyricsAvailableForTranslation => '번역에 사용할 수 있는 가사가 없습니다.';

  @override
  String get noCurrentSongAvailable => '현재 노래가 없습니다.';

  @override
  String get invalidTargetLanguage => '유효하지 않은 대상 언어입니다.';

  @override
  String get songAlreadyQueuedForTranslation => '현재 노래가 이미 번역 대기열에 있습니다.';

  @override
  String get songAlreadyQueuedForGeneration => '현재 노래가 이미 가사 생성 대기열에 있습니다.';

  @override
  String get songNoLongerExistsForTranslation =>
      '현재 노래가 더 이상 존재하지 않아 가사를 번역할 수 없습니다.';

  @override
  String get generationFailed => '생성 실패.';

  @override
  String get generatingLyrics => '가사 생성 중';

  @override
  String get generatingTimeline => '타임라인 생성 중';

  @override
  String get convertingToKaraoke => '단어별 가사로 변환 중';

  @override
  String get regeneratingLyrics => '가사 다시 생성 중';

  @override
  String get translatingLyrics => '가사 번역 중';

  @override
  String get transcodingSongFile => '노래 파일 트랜스코딩 중';

  @override
  String get uploadingSongFile => '노래 파일 업로드 중';

  @override
  String get fileUploadedWaitingForReadiness => '파일 업로드됨, 준비 대기 중';

  @override
  String get waitingForFileReadiness => '파일 준비 대기 중';

  @override
  String get requestingModelResponse => '모델 응답 요청 중';

  @override
  String retryingTaskKindGeneration(Object taskKind) {
    return '$taskKind 생성 재시도 중';
  }

  @override
  String get retrying => '재시도 중';

  @override
  String get processing => '처리 중';

  @override
  String get timeline => '타임라인';

  @override
  String get lyrics => '가사';

  @override
  String lyricGenerationError(Object error) {
    return '가사 생성 중 오류 발생: $error';
  }

  @override
  String timelineGenerationError(Object error) {
    return '타임라인 생성 중 오류 발생: $error';
  }

  @override
  String get unknownGenerationError => '가사 생성 중 알 수 없는 오류가 발생했습니다.';

  @override
  String get unknownTimelineGenerationError => '타임라인 생성 중 알 수 없는 오류가 발생했습니다.';

  @override
  String get unknownTranslationError => '가사 번역 중 알 수 없는 오류가 발생했습니다.';

  @override
  String get unknownError => '알 수 없는 오류';

  @override
  String get modelRefusedToGenerateLyrics => '모델이 가사 생성을 거부했습니다.';

  @override
  String get modelRefusedToGenerateTimeline => '모델이 타임라인 생성을 거부했습니다.';

  @override
  String get doubaoPreUploadTranscodingFailed => 'Doubao 업로드 전 오디오 트랜스코딩 실패';

  @override
  String get doubaoTempTranscodeNotInTempDir =>
      '임시 트랜스코딩 파일이 임시 디렉토리에 생성되지 않았습니다.';

  @override
  String get doubaoEmptyStreamingResponse => 'Doubao가 빈 스트리밍 응답을 반환했습니다.';

  @override
  String get doubaoEmptyResponse => 'Doubao가 빈 응답을 반환했습니다.';

  @override
  String get geminiEmptyStreamingResponse => 'Gemini가 빈 스트리밍 응답을 반환했습니다.';

  @override
  String get geminiEmptyResponse => 'Gemini가 빈 응답을 반환했습니다.';

  @override
  String get openRouterEmptyStreamingResponse =>
      'OpenRouter가 빈 스트리밍 응답을 반환했습니다.';

  @override
  String get openRouterEmptyResponse => 'OpenRouter가 빈 응답을 반환했습니다.';

  @override
  String get deepseekEmptyStreamingResponse => 'DeepSeek가 빈 스트리밍 응답을 반환했습니다.';

  @override
  String get deepseekEmptyResponse => 'DeepSeek가 빈 응답을 반환했습니다.';

  @override
  String get customProviderEmptyStreamingResponse =>
      '사용자 지정 제공자가 빈 스트리밍 응답을 반환했습니다.';

  @override
  String get customProviderEmptyResponse => '사용자 지정 제공자가 빈 응답을 반환했습니다.';

  @override
  String get fileUploadFailed => '파일 업로드 실패. 다시 시도해주세요.';

  @override
  String get uploadedFileNotReady => '업로드된 파일이 준비되지 않았습니다. 나중에 다시 시도해주세요.';

  @override
  String get audioTranscodingFailed => '오디오 트랜스코딩 실패.';

  @override
  String get tempTranscodeNotInTempDir => '임시 트랜스코딩 파일이 임시 디렉토리에 생성되지 않았습니다.';

  @override
  String get networkRequestFailedCheckProxy =>
      '네트워크 요청 실패. 네트워크 및 프록시 설정을 확인해주세요.';

  @override
  String get quotaExhaustedToday => '오늘의 할당량이 소진되었습니다. 내일 초기화된 후 다시 시도해주세요.';

  @override
  String get googleAiHeavyLoad => 'Google AI가 과부하 상태여서 일시적으로 사용할 수 없습니다.';

  @override
  String lyricsGenerationFailedWithError(Object error) {
    return '가사 생성 실패: $error';
  }

  @override
  String missingApiKeyForAction(Object action, Object providerName) {
    return '$providerName의 API 키를 찾을 수 없어 $action을(를) 사용할 수 없습니다.';
  }

  @override
  String locationNotSupportedForModel(String modelName) {
    return '현재 위치에서는 $modelName을(를) 지원하지 않습니다';
  }

  @override
  String get apiKeyInvalidCheckKey => 'API 키가 유효하지 않습니다. 키의 유효성을 확인해 주세요.';

  @override
  String get aiBadRequestError => '요청 매개변수가 잘못되었거나 모델에서 지원하지 않는 기능입니다 (400).';

  @override
  String get aiAccessForbiddenError =>
      '접근 권한이 없거나 현재 지역에서 지원하지 않는 모델입니다 (403).';

  @override
  String get aiNotFoundError =>
      '모델 또는 엔드포인트를 찾을 수 없습니다. 모델 ID와 Base URL을 확인해 주세요 (404).';

  @override
  String get aiRateLimitError =>
      '요청이 너무 많거나 할당량이 소진되었습니다. 잠시 후 다시 시도하거나 다른 공급자로 전환해 주세요 (429).';

  @override
  String aiServerError(int statusCode) {
    return '서버가 일시적으로 혼잡하거나 오류가 발생했습니다. 잠시 후 다시 시도해 주세요 ($statusCode).';
  }

  @override
  String get googleServerFlaky => 'Google에 일시적인 문제가 있습니다. 다시 시도하면 성공할 수 있습니다.';

  @override
  String get translateLyricsAction => '가사 번역';

  @override
  String get generateLyricsAction => '가사 생성';

  @override
  String get generateTimelineAction => '타임라인 생성';

  @override
  String get convertToKaraokeAction => '단어별 가사로 변환';

  @override
  String get deepseekOnlyTranslation => 'DeepSeek는 가사 번역에만 사용할 수 있습니다.';

  @override
  String get customProviderOnlyTranslation => '사용자 지정 제공자는 가사 번역에만 사용할 수 있습니다.';

  @override
  String get customProviderNoBaseUrl => '사용자 지정 제공자의 기본 URL이 설정되지 않았습니다.';

  @override
  String get pleaseEnterApiKey => 'API 키를 입력해주세요.';

  @override
  String get connectionSuccessVerificationPassed => '연결 성공, 확인 통과.';

  @override
  String connectionSuccessDetectedModels(Object count) {
    return '연결 성공, $count개 모델 감지됨.';
  }

  @override
  String testFailedWithStatus(Object message, Object statusCode) {
    return '테스트 실패 ($statusCode): $message';
  }

  @override
  String get testFailedCheckNetworkOrApiKey => '테스트 실패. 네트워크 또는 API 키를 확인해주세요.';

  @override
  String testFailedStatusCheckApiKey(Object statusCode) {
    return '테스트 실패 ($statusCode). API 키가 유효한지 확인해주세요.';
  }

  @override
  String get enterGoogleAiStudioApiKeyFirst =>
      '먼저 Google AI Studio API 키를 입력해주세요.';

  @override
  String get enterDoubaoApiKeyFirst => '먼저 Doubao API 키를 입력해주세요.';

  @override
  String get enterDeepseekApiKeyFirst => '먼저 DeepSeek API 키를 입력해주세요.';

  @override
  String get enterCustomApiKeyAndBaseUrl => '먼저 사용자 지정 API 키와 기본 URL을 입력해주세요.';

  @override
  String fetchedCountModels(Object count) {
    return '$count개 모델을 가져왔습니다.';
  }

  @override
  String requestFailedWithStatus(Object message, Object statusCode) {
    return '요청 실패 ($statusCode): $message';
  }

  @override
  String get requestFailedCheckNetwork => '요청 실패. 네트워크를 확인하세요.';

  @override
  String requestFailedStatus(Object statusCode) {
    return '요청 실패 ($statusCode).';
  }

  @override
  String get doubao => 'Doubao';

  @override
  String get noModelSelected => '선택된 모델 없음';

  @override
  String get acoustidRequestFailed => 'AcoustID 요청 실패';

  @override
  String acoustidRequestReturnedStatus(Object statusCode) {
    return 'AcoustID 요청이 $statusCode을(를) 반환했습니다. 자체 AcoustID API 키를 신청하여 설정에 입력해주세요.';
  }

  @override
  String get writeTagDatabaseFailed => '태그 데이터베이스 쓰기 실패';

  @override
  String get playPause => '재생 / 일시 정지';

  @override
  String get nextTrack => '다음';

  @override
  String get previousTrack => '이전';

  @override
  String get volumeUp => '볼륨 업';

  @override
  String get volumeDown => '볼륨 다운';

  @override
  String get toggleMute => '음소거 전환';

  @override
  String get seekForward5s => '5초 앞으로';

  @override
  String get seekBackward5s => '5초 뒤로';

  @override
  String get toggleFullScreen => '전체 화면 전환';

  @override
  String get playPauseDescription => '현재 재생 상태를 제어합니다.';

  @override
  String get nextDescription => '다음 노래로 건너뜁니다.';

  @override
  String get previousDescription => '이전 노래로 돌아갑니다.';

  @override
  String get volumeUpDescription => '볼륨을 5%씩 올립니다.';

  @override
  String get volumeDownDescription => '볼륨을 5%씩 내립니다.';

  @override
  String get toggleMuteDescription => '음소거를 전환합니다.';

  @override
  String get seekForward5sDescription => '5초 앞으로 탐색합니다.';

  @override
  String get seekBackward5sDescription => '5초 뒤로 탐색합니다.';

  @override
  String get toggleFullScreenDescription => '창 모드와 전체 화면 간 전환합니다.';

  @override
  String get unknownKey => '알 수 없는 키';

  @override
  String get removeFromQueue => '대기열에서 제거';

  @override
  String get removeFromPlaylist => '재생목록에서 제거';

  @override
  String get alreadyLatestVersion => '이미 최신 버전입니다.';

  @override
  String get updateAvailable => '업데이트 가능';

  @override
  String newVersionAvailable(Object version) {
    return '새 버전 v$version을 사용할 수 있습니다. GitHub 릴리스 페이지에서 다운로드하세요.';
  }

  @override
  String get openRelease => '릴리스 열기';

  @override
  String get checkUpdateFailedNetwork =>
      '업데이트 확인 실패. 네트워크 문제 또는 GitHub 속도 제한일 수 있습니다.';

  @override
  String get tags => '태그';

  @override
  String get about => '정보';

  @override
  String get rebuildIndex => '인덱스 재구축';

  @override
  String get rebuildIndexDescription =>
      '모든 노래 기록(외부 소스 제외)을 지우고 모든 루트 디렉토리를 다시 검색합니다.';

  @override
  String get rebuildIndexConfirmation =>
      '모든 노래 기록(외부 소스 제외)을 지우고 모든 루트 디렉토리를 다시 검색하시겠습니까? 이 과정은 시간이 걸릴 수 있습니다.';

  @override
  String get rebuildIndexStarted => '인덱스 재구축 시작됨';

  @override
  String get rebuild => '재구축';

  @override
  String get advanced => '고급';

  @override
  String get advancedOptionsDescription => '디버깅 및 동작 튜닝을 위한 옵션입니다.';

  @override
  String get showDeveloperOptionsDescription => '디버깅용 더 많은 고급 옵션을 표시합니다.';

  @override
  String get onboardingReset => '온보딩이 초기화되었습니다. 다음 시작 시 적용됩니다.';

  @override
  String get tagsSectionDescription => '오디오 파일 메타데이터 및 자동 완성을 구성합니다.';

  @override
  String get autoSaveToSourceFile => '소스 파일에 자동 저장';

  @override
  String get autoSaveToSourceFileDescription =>
      '완료 시 태그를 물리적 오디오 파일에 자동으로 다시 씁니다.';

  @override
  String get aboutSectionDescription => '버전 정보, 프로젝트 링크 및 관련 정보.';

  @override
  String get checkForUpdates => '업데이트 확인';

  @override
  String get storeUpdateNotice =>
      '이 앱의 업데이트는 Microsoft Store에서 관리합니다. Microsoft Store에서 최신 버전을 확인하실 수 있습니다.';

  @override
  String get openMicrosoftStore => 'Microsoft Store로 이동';

  @override
  String get appStoreUpdateNotice =>
      '이 앱의 업데이트는 App Store에서 관리됩니다. App Store에서 최신 버전을 확인하거나 다운로드할 수 있습니다.';

  @override
  String get openAppStore => 'App Store로 이동';

  @override
  String get lyricsGenerationModel => '가사 생성 모델';

  @override
  String get lyricsGenerationModelDescription =>
      'AI 가사 생성 및 타임라인 생성/수정에 사용됩니다.';

  @override
  String get lyricsKaraokeModel => '노래방 가사 모델';

  @override
  String get lyricsKaraokeModelDescription =>
      '가사를 단어별 노래방 타임라인으로 변환하기 위한 고정밀 오디오 정렬 모델입니다。';

  @override
  String get lyricsTranslationModel => '가사 번역 모델';

  @override
  String get lyricsTranslationModelDescription => '대상 언어로 가사를 번역하는 데 사용됩니다.';

  @override
  String get onlyForLyricTranslation => '가사 번역 전용';

  @override
  String get fillApiKeyFirstEnablesModels => '하나 이상의 API 키를 입력해야 모델 선택이 가능합니다.';

  @override
  String get customApiProvider => '사용자 지정 API 제공자';

  @override
  String get customLyricsProcessingApi => '사용자 지정 가사 처리 API';

  @override
  String get clearedGoogleAiStudioApiKey => 'Google AI Studio API 키가 지워졌습니다';

  @override
  String get clearedOpenRouterApiKey => 'OpenRouter API 키가 지워졌습니다';

  @override
  String get clearedDoubaoApiKey => 'Doubao API 키가 지워졌습니다';

  @override
  String get clearedDeepseekApiKey => 'DeepSeek API 키가 지워졌습니다';

  @override
  String get clearedCustomProviderConfig => '사용자 지정 제공자 구성이 지워졌습니다';

  @override
  String get savedDoubaoApiKey => 'Doubao API 키가 저장되었습니다';

  @override
  String get savedDeepseekApiKey => 'DeepSeek API 키가 저장되었습니다';

  @override
  String get savedCustomProviderConfig => '사용자 지정 제공자 구성이 저장되었습니다';

  @override
  String get addCustomProvider => '제공자 추가';

  @override
  String get deleteCustomProviderTitle => '사용자 지정 제공자 삭제';

  @override
  String deleteCustomProviderConfirm(String name) {
    return '사용자 지정 제공자 \"$name\"을(를) 삭제하시겠습니까?';
  }

  @override
  String get deletedCustomProviderConfig => '사용자 지정 제공자가 삭제되었습니다';

  @override
  String get customProviderNameOptionalHint => '선택 사항 (비워두면 도메인 이름 사용)';

  @override
  String get noCustomProvidersYet =>
      '아직 추가된 사용자 지정 제공자가 없습니다. 오른쪽 상단의 추가를 눌러 등록하세요.';

  @override
  String get enterBaseUrlAndApiKey => 'Base URL과 API 키를 모두 입력해 주세요.';

  @override
  String get advancedSettings => '고급 설정';

  @override
  String get apiProtocol => 'API 프로토콜';

  @override
  String get protocolAutoDetect => '자동 감지';

  @override
  String get protocolOpenAiCompatible => 'OpenAI 호환';

  @override
  String get protocolGeminiNative => 'Gemini 네이티브';

  @override
  String get openAiAudioFormat => 'OpenAI 오디오 업로드 형식';

  @override
  String get openAiAudioFormatFile => 'file 필드 (권장, 호환성 우수)';

  @override
  String get openAiAudioFormatInputAudio => 'input_audio 필드 (표준)';

  @override
  String get geminiAudioUploadMode => 'Gemini 오디오 업로드 방식';

  @override
  String get geminiAudioUploadInline => '인라인 Base64 (프록시 호환)';

  @override
  String get geminiAudioUploadFilesApi => 'Files API (공식 권장)';

  @override
  String get noMatchingFoldersOrSongs => '일치하는 폴더 또는 노래가 없습니다';

  @override
  String get searching => '검색 중...';

  @override
  String get listView => '목록 보기';

  @override
  String get gridView => '격자 보기';

  @override
  String get zoomTierMinimal => '최소';

  @override
  String get zoomTierCompact => '컴팩트';

  @override
  String get zoomTierStandard => '표준';

  @override
  String get zoomTierLargeList => '크게';

  @override
  String get zoomTierSmallGrid => '작게';

  @override
  String get zoomTierMediumGrid => '중간';

  @override
  String get zoomTierLargeGrid => '크게';

  @override
  String zoomTierShortcutHint(String modifier) {
    return '$modifier + 스크롤 또는 두 손가락으로 단계 조절';
  }

  @override
  String get hybridView => '하이브리드 보기';

  @override
  String get masterDetailView => '마스터-세부 보기';

  @override
  String get hybridViewSettings => '하이브리드 보기 설정';

  @override
  String get hybridViewFolderItemLabel => '폴더 항목';

  @override
  String get hybridViewSongItemLabel => '노래 항목';

  @override
  String songsCountFormat(Object count) {
    return '$count곡';
  }

  @override
  String get searchInFolderAndSubfolders => '폴더 및 하위 폴더에서 검색...';

  @override
  String get shuffle => '셔플';

  @override
  String get search => '검색';

  @override
  String get selectFolders => '폴더 선택';

  @override
  String get removeDirectory => '디렉토리 제거';

  @override
  String removeRootDirectoryConfirmation(Object name) {
    return '루트 디렉토리 \"$name\"을(를) 제거하시겠습니까? 디스크의 물리적 파일은 삭제되지 않습니다.';
  }

  @override
  String get deselectAll => '모두 선택 해제';

  @override
  String get favorites => '즐겨찾기';

  @override
  String get aggregationPeak => '최고점';

  @override
  String get aggregationMean => '평균';

  @override
  String get aggregationRms => 'RMS';

  @override
  String get filesToTranscode => '트랜스코딩할 파일';

  @override
  String get chooseAndroidOutputDirectoryFirst => '먼저 Android 출력 디렉토리를 선택해주세요.';

  @override
  String currentSongProgressPercent(Object percent) {
    return '현재 노래 $percent%';
  }

  @override
  String overallProgressPercent(Object percent) {
    return '전체 $percent%';
  }

  @override
  String get pleaseChooseOutputDirectory => '출력 디렉토리를 선택해주세요.';

  @override
  String selectedArtistsCount(Object count) {
    return '$count명의 아티스트 선택됨';
  }

  @override
  String selectedAlbumsCount(Object count) {
    return '$count개 앨범 선택됨';
  }

  @override
  String get simplifiedChinese => '간체 중국어';

  @override
  String get traditionalChinese => '번체 중국어';

  @override
  String get chineseLanguage => '중국어';

  @override
  String get englishLanguage => '영어';

  @override
  String get japaneseLanguage => '일본어';

  @override
  String get koreanLanguage => '한국어';

  @override
  String get frenchLanguage => '프랑스어';

  @override
  String get germanLanguage => '독일어';

  @override
  String get spanishLanguage => '스페인어';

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
  String get portugueseLanguage => '포르투갈어';

  @override
  String get russianLanguage => '러시아어';

  @override
  String get systemLanguage => '시스템 언어';

  @override
  String get targetLanguage => '대상 언어';

  @override
  String get whatAreAiLyrics => 'AI 가사란 무엇인가요?';

  @override
  String get whatIsAiLyricTranslation => 'AI 가사 번역이란 무엇인가요?';

  @override
  String get aiLyricsIntroGeneration => 'AI가 노래에서 가사를 생성하고 타임라인에 맞출 수 있습니다.';

  @override
  String get aiLyricsIntroTranslation =>
      'AI가 가사를 원하는 언어로 번역하여 노래를 더 쉽게 이해할 수 있게 해줍니다.';

  @override
  String get whyNeedApiKey => 'API 키가 왜 필요한가요?';

  @override
  String get apiKeyExplanation =>
      'API 키는 AI 제공자에 대한 액세스 자격 증명입니다. 앱이 이를 사용하여 가사 생성, 타임라인 조정 또는 번역을 위해 직접 요청을 보냅니다.';

  @override
  String get apiKeyLocalOnly => 'API 키는 이 기기에만 저장되며 Vynody 개발자 서버에 업로드되지 않습니다.';

  @override
  String get chooseAnAiProvider => 'AI 제공자를 선택하세요:';

  @override
  String get googleProviderPros =>
      '공식 Google 채널로 강력한 Gemini 모델과 넉넉한 무료 할당량이 제공됩니다.';

  @override
  String get googleProviderCons =>
      '트래픽이 많으면 가끔 429 오류가 발생할 수 있습니다. 그런 경우 다른 제공자로 전환하세요.';

  @override
  String get openRouterProviderPros =>
      '다양한 AI 모델을 통합 제공하는 해외 플랫폼으로, 일부 무료 모델도 제공합니다.';

  @override
  String get openRouterProviderCons => '충전에 수수료가 포함될 수 있으며 웹사이트는 영어 전용입니다.';

  @override
  String get doubaoProviderPros =>
      'ByteDance에서 개발했으며 중국어 텍스트 처리에 강력합니다. 신규 사용자는 모델당 50만 개의 무료 토큰을 받습니다.';

  @override
  String get doubaoProviderCons => '가입 절차가 비교적 복잡하고 실명 인증이 필요합니다.';

  @override
  String get deepseekProviderPros => '중국어 이해도가 좋고 가격이 저렴하며 가사 번역에 적합합니다.';

  @override
  String get deepseekProviderCons =>
      '텍스트 입력만 가능합니다. 가사 생성 및 타임라인 조정은 다른 제공자의 API 키가 필요합니다.';

  @override
  String get highlights => '하이라이트';

  @override
  String get notes => '참고';

  @override
  String enterProviderApiKey(Object provider) {
    return '$provider API 키를 입력하세요:';
  }

  @override
  String get pasteYourApiKey => '여기에 API 키를 붙여넣으세요';

  @override
  String get getApiKey => 'API 키 받기';

  @override
  String get testConnectionButton => '연결 테스트';

  @override
  String get enableAiLyricGeneration => 'AI 가사 생성 활성화';

  @override
  String get enableAiLyricTranslation => 'AI 가사 번역 활성화';

  @override
  String get notNow => '나중에';

  @override
  String get startSetup => '설정 시작';

  @override
  String get chooseAiProvider => 'AI 제공자 선택';

  @override
  String get backStep => '뒤로';

  @override
  String get continueAction => '계속';

  @override
  String get nextStep => '다음';

  @override
  String get configureApiKey => 'API 키 구성';

  @override
  String get saveAndFinish => '저장 및 완료';

  @override
  String get testing => '테스트 중...';

  @override
  String get noteTitle => '참고';

  @override
  String get deepseekTextInputOnlyNote =>
      'DeepSeek는 텍스트 입력만 지원합니다. 가사 생성 및 타임라인 조정은 다른 제공자의 API 키가 필요합니다.';

  @override
  String retryAttemptOfMax(Object attempt, Object maxRetry) {
    return '재시도 $attempt / $maxRetry';
  }

  @override
  String generatingTaskKind(Object taskKind) {
    return '$taskKind 생성 중';
  }

  @override
  String connectionTestException(Object error) {
    return '연결 테스트 오류: $error';
  }

  @override
  String get testingConnectionProgress => '연결 테스트 중...';

  @override
  String get clear => '지우기';

  @override
  String get enterDoubaoApiKey => 'Doubao API 키 입력';

  @override
  String get doubaoApiKeyDescription =>
      '가사 생성 및 번역을 위한 Volcano/Doubao API 키를 입력해주세요.';

  @override
  String get enterDeepseekApiKey => 'DeepSeek API 키 입력';

  @override
  String get deepseekApiKeyDescription => '가사 번역 전용 DeepSeek API 키를 입력해주세요.';

  @override
  String get pleaseEnterApiKeyHint => 'API 키를 입력해주세요';

  @override
  String get platform => '플랫폼';

  @override
  String get showRecommendedOnly => '추천만 표시';

  @override
  String get noAvailableChannels => '사용 가능한 채널이 없습니다';

  @override
  String get noMatchingModels => '일치하는 모델을 찾을 수 없습니다';

  @override
  String get leaveEmpty => '비워두기';

  @override
  String get leaveEmptyFallbackDescription => '대체 모델을 설정하지 않으려면 선택하세요.';

  @override
  String get modelSearchHint => '모델 이름, ID 입력';

  @override
  String sendFilesFailed(Object error) {
    return '파일 전송 실패: $error';
  }

  @override
  String get scanningFolderMusic => '폴더에서 음악 파일 검색 중...';

  @override
  String scanFolderFailed(Object error) {
    return '폴더 검색 실패: $error';
  }

  @override
  String get noMusicFilesFound => '이 폴더에서 지원되는 음악 파일을 찾을 수 없습니다';

  @override
  String sendFolderFailed(Object error) {
    return '폴더 전송 실패: $error';
  }

  @override
  String get lanSharingStartFailed => 'LAN 공유 시작 실패. 로컬 네트워크 권한을 확인해주세요.';

  @override
  String syncingLyricsToDevice(Object deviceName) {
    return '$deviceName에 가사 동기화 중...';
  }

  @override
  String syncLyricsSuccess(Object matched, Object overwritten, Object skipped) {
    return '동기화 완료: 일치 $matched곡, 업데이트 $overwritten곡, 건너뜀 $skipped곡';
  }

  @override
  String syncLyricsFailed(Object error) {
    return '가사 동기화 실패: $error';
  }

  @override
  String syncingLyricsFromDevice(Object deviceName) {
    return '$deviceName에서 가사 동기화 중...';
  }

  @override
  String get transferInProgressDoNotLeave => '전송 중입니다. 공유 페이지를 떠나지 마세요';

  @override
  String get lanSharingTitle => 'LAN 연결';

  @override
  String get lanSharingEnabledStatus => 'LAN 공유가 활성화되었습니다';

  @override
  String get lanSharingDisabledStatus => 'LAN 공유가 비활성화되었습니다';

  @override
  String lanSharingRunningStatus(Object ip, Object port) {
    return '로컬 IP: $ip (포트: $port)';
  }

  @override
  String get lanSharingDefaultOffHint =>
      '기본적으로 비활성화됩니다. 활성화하면 로컬 네트워크 권한을 요청합니다.';

  @override
  String get receiveDirectoryNotSetWarning =>
      'Android에서 파일을 수신하려면 먼저 수신 디렉터리를 선택해야 합니다. 탭하여 설정하세요.';

  @override
  String get receiveDirectoryNoWritePermission =>
      '현재 저장 디렉토리에 쓰기 권한이 없습니다. 다시 설정해주세요.';

  @override
  String get restoreDefaultDirectory => '기본 디렉토리로 복원';

  @override
  String get chooseOtherDirectory => '다른 디렉토리 선택';

  @override
  String get receiveDirectoryRestoredDefault => '기본 수신 디렉토리로 복원되었습니다';

  @override
  String receiveDirectoryUpdated(Object path) {
    return '수신 디렉토리가 업데이트되었습니다: $path';
  }

  @override
  String get receiveDirectoryTitle => '수신 디렉토리';

  @override
  String get linkCopiedToClipboard => '클립보드에 링크가 복사되었습니다';

  @override
  String get nearbyDevices => '근처 기기';

  @override
  String get searchingDevices => 'LAN에서 다른 기기 검색 중...';

  @override
  String get startSharingToFindDevices => '공유를 활성화하여 기기 검색';

  @override
  String get deviceOnline => '온라인';

  @override
  String get deviceOffline => '오프라인';

  @override
  String get sendMusicFiles => '음악 파일 보내기';

  @override
  String get sendFolder => '폴더 보내기';

  @override
  String get syncLyricsToDeviceAction => '기기로 가사 동기화';

  @override
  String loadDevicesError(Object error) {
    return '기기 로드 실패: $error';
  }

  @override
  String incomingFilesFormat(Object name1, Object name2, Object count) {
    return '$name1, $name2 등 총 $count개 파일';
  }

  @override
  String get incomingTransferRequestTitle => '파일 전송 요청 수신';

  @override
  String incomingTransferFrom(Object senderName) {
    return '\"$senderName\"의 전송 요청:';
  }

  @override
  String fileSizeMb(Object sizeMb) {
    return '파일 크기: $sizeMb MB';
  }

  @override
  String get receiveFileHint => '수신된 파일은 음악 폴더에 저장되고 라이브러리에 추가됩니다.';

  @override
  String get reject => '거절';

  @override
  String get accept => '수락';

  @override
  String get incomingLyricsImportTitle => '가사 가져오기 요청';

  @override
  String incomingLyricsImportFrom(Object senderName, Object count) {
    return '\"$senderName\" 기기에서 $count개 곡의 가사 가져오기를 요청했습니다.';
  }

  @override
  String get lyricsRequestRejected => '상대 기기에서 가사 동기화 요청을 거절했습니다.';

  @override
  String sendCompleted(Object fileName) {
    return '\"$fileName\" 전송 완료';
  }

  @override
  String receiveCompleted(int count) {
    return '$count곡을 성공적으로 수신했습니다';
  }

  @override
  String transferCancelledWithReason(Object direction, Object reason) {
    return '$direction 취소됨 ($reason)';
  }

  @override
  String transferFailedFormat(Object direction, Object fileName) {
    return '$direction \"$fileName\" 실패';
  }

  @override
  String sendingToDevice(Object deviceName) {
    return '$deviceName에 보내는 중';
  }

  @override
  String receivingFromDevice(Object deviceName) {
    return '$deviceName에서 받는 중';
  }

  @override
  String progressFormat(Object percent) {
    return '진행: $percent%';
  }

  @override
  String get currentlyTransferring => '현재 전송 중';

  @override
  String get fileConflictTitle => '파일 충돌';

  @override
  String get fileConflictMessage => '대상 기기에 같은 이름의 파일이 이미 존재합니다:';

  @override
  String get fileConflictChooseAction => '수행할 작업을 선택하세요:';

  @override
  String get skipAction => '건너뛰기';

  @override
  String get overwriteAction => '덮어쓰기';

  @override
  String get skipAllAction => '모두 건너뛰기';

  @override
  String get overwriteAllAction => '모두 덮어쓰기';

  @override
  String get sendDirection => '보내기';

  @override
  String get receiveDirection => '받기';

  @override
  String get fileAssociationEnabled => '연결됨';

  @override
  String get fileAssociationDisabled => '연결 안 됨';

  @override
  String get windowsAutoRepairShortcut => '시작 메뉴 바로가기 자동 복구';

  @override
  String get windowsAutoRepairShortcutDescription =>
      '시작할 때마다 시작 메뉴 바로가기를 자동으로 확인 및 생성하여 미디어 컨트롤 이름과 아이콘을 올바르게 표시합니다';

  @override
  String get confirmDisableShortcutRepair => '이 기능을 비활성화하시겠습니까?';

  @override
  String get confirmDisableShortcutRepairContent =>
      '시작 메뉴 바로가기가 없으면 Windows 미디어 컨트롤에 앱이 \"알 수 없음\"으로 표시되고 아이콘이 표시되지 않을 수 있습니다. 정말 비활성화하시겠습니까?';

  @override
  String get confirmDisable => '비활성화';

  @override
  String get enableSystemTray => '시스템 트레이 활성화';

  @override
  String get enableSystemTrayDescription => '시스템 트레이에 아이콘을 표시하여 빠른 재생 제어';

  @override
  String get closeToTray => '닫기 버튼 클릭 시 백그라운드로 최소화';

  @override
  String get closeToTrayDescription => '메인 창을 닫아도 앱을 종료하지 않고 백그라운드 재생 유지';

  @override
  String get closeWindowActionTitle => '창을 닫을 때';

  @override
  String get closeWindowActionDescription => '메인 창 닫기 버튼을 누를 때 수행할 작업 선택';

  @override
  String get closeWindowActionAsk => '매번 확인';

  @override
  String get closeWindowActionMinimize => '시스템 트레이로 최소화';

  @override
  String get closeWindowActionExit => '앱 완전 종료';

  @override
  String get closeWindowActionRemember => '선택 기억하기 (다시 묻지 않음)';

  @override
  String get closeWindowActionTrayDisabledTip => '(먼저 시스템 트레이를 활성화해야 합니다)';

  @override
  String get closeWindowDialogTitle => '앱 종료 확인';

  @override
  String get closeWindowDialogContent => '닫기 버튼을 누를 때 수행할 작업을 선택하세요:';

  @override
  String get googleAiStudioApiKey => 'Google AI Studio API Key';

  @override
  String get openRouterApiKey => 'OpenRouter API Key';

  @override
  String get doubaoApiKey => 'Doubao API Key';

  @override
  String get deepseekApiKey => 'DeepSeek API Key';

  @override
  String get unexpectedResponseFormat => '예상치 못한 응답 형식입니다.';

  @override
  String get baseUrl => 'Base URL';

  @override
  String get openaiCompatibleEndpoint => 'OpenAI 호환 API 엔드포인트';

  @override
  String onboardingAddedDirectoriesCount(Object count) {
    return '추가된 디렉터리($count개):';
  }

  @override
  String get gnomeDisksOpenFailed =>
      '디스크 유틸리티를 자동으로 열 수 없습니다. 애플리케이션 메뉴에서 \"Disks\"를 수동으로 열어주세요.';

  @override
  String get gnomeDisksNotInstalled =>
      'gnome-disks가 설치되지 않았습니다. 시스템 디스크 유틸리티를 열어 설정하세요.';

  @override
  String get linuxMountGuideTitle => '디스크 자동 마운트 구성';

  @override
  String get linuxMountGuideDescription =>
      'Linux는 기본적으로 외부 파티션을 마운트하지 않습니다. 부팅 시 마운트를 설정하지 않으면 재부팅할 때마다 외부 파티션의 경로가 변경되어 플레이어가 음악 디렉토리에 접근할 수 없게 됩니다. 이를 방지하려면 음악이 저장된 파티션을 부팅 시 자동 마운트하도록 설정하세요.';

  @override
  String get linuxMountGuideWarning =>
      '주의: 음악이 마운트가 필요한 외장 또는 내장 파티션에 있는 경우, 반드시 \"시스템 시작 시 자동 마운트\"되도록 설정해야 합니다. 그렇지 않으면 재부팅 후 음악 디렉터리를 찾지 못하거나 액세스를 위해 비밀번호를 입력해야 할 수 있습니다.';

  @override
  String get linuxMountGuideStep1 => '1. 시스템의 \"Disks\" 유틸리티를 엽니다';

  @override
  String get linuxMountGuideStep2 =>
      '2. 음악 파티션을 선택하고 ⚙️ 톱니바퀴 아이콘을 클릭합니다 (추가 파티션 옵션)';

  @override
  String get linuxMountGuideStep3 =>
      '3. \"마운트 옵션 편집\"을 선택하고 \"사용자 세션 기본값\"을 끈 후 \"시스템 시작 시 마운트\"를 체크합니다';

  @override
  String get linuxMountGuideOpenButton => '디스크 관리자(Disks) 열기';

  @override
  String get unmute => '음소거 해제';

  @override
  String get mute => '음소거';

  @override
  String get disableSystemTray => '시스템 트레이 비활성화';

  @override
  String get restoreWindow => '창 복원';

  @override
  String get hideWindow => '창 숨기기';

  @override
  String get onboardingAndroidBatteryTitle => '백그라운드 재생 보호 설정';

  @override
  String get onboardingAndroidBatteryDescription =>
      '안드로이드의 엄격한 배터리 최적화 정책으로 인해 백그라운드에서 음악 재생이 강제 종료되는 것을 방지하려면 Vynody의 배터리 사용 제한을 \'제한 없음\'(Unrestricted)으로 설정하는 것이 좋습니다.';

  @override
  String get onboardingAndroidBatteryStep1 => '1. 아래 \'설정으로 이동\' 버튼을 누릅니다.';

  @override
  String get onboardingAndroidBatteryStep2 =>
      '2. 시스템 팝업에서 배터리 최적화 예외를 허용하거나 배터리 설정 페이지로 이동합니다.';

  @override
  String get onboardingAndroidBatteryStep3 =>
      '3. 설정 페이지로 이동하면 \'제한 없음\'을 선택하십시오.';

  @override
  String get onboardingAndroidBatteryButton => '설정으로 이동';

  @override
  String get onboardingAndroidBatteryStatusOptimized =>
      '현재 상태: 제한됨 (백그라운드 재생이 중단될 수 있음)';

  @override
  String get onboardingAndroidBatteryStatusUnrestricted =>
      '현재 상태: 제한 없음 (권장, 백그라운드 재생 보호됨)';

  @override
  String get onboardingAndroidMediaTitle => '음악 라이브러리 접근';

  @override
  String get onboardingAndroidMediaDescription =>
      '권한을 허용하면 Vynody가 수동으로 폴더를 선택할 필요 없이 기기 미디어 라이브러리의 모든 음악을 직접 읽어옵니다. 권한을 허용하지 않아도 수동으로 폴더를 가져올 수 있습니다.';

  @override
  String get onboardingAndroidMediaStep1 => '1. 즉시 사용: 휴대폰의 모든 음악을 즉시 표시';

  @override
  String get onboardingAndroidMediaStep2 =>
      '2. 자동 감지: 새로 추가된 음악이 라이브러리에 자동으로 나타남';

  @override
  String get onboardingAndroidMediaStep3 =>
      '3. 개인정보 보호: 로컬 오디오 파일만 읽으며 라이브러리를 자동으로 업로드하지 않음 (AI 가사 등 클라우드 서비스 제외)';

  @override
  String get onboardingAndroidMediaButton => '음악 라이브러리 접근 허용';

  @override
  String get onboardingAndroidMediaStatusGranted => '현재 상태: 허용됨 (권장)';

  @override
  String get onboardingAndroidMediaStatusNotGranted =>
      '현재 상태: 허용 안 됨 (나중에 수동으로 폴더를 가져올 수 있음)';

  @override
  String get exitApp => '종료';

  @override
  String get openPlaybackOnDirectorySongTap => '곡을 탭할 때 재생 페이지로 이동';

  @override
  String get openPlaybackOnDirectorySongTapDescription =>
      '폴더 뷰에서 곡을 탭하여 재생할 때 자동으로 재생 페이지로 이동합니다.';

  @override
  String get defaultToLyricsModeOnPlaybackOpen => '재생 페이지 진입 시 가사 모드 기본 사용';

  @override
  String get defaultToLyricsModeOnPlaybackOpenDescription =>
      '재생 페이지를 열 때 자동으로 가사 모드로 전환합니다.';

  @override
  String get rewindToStartOnPrevious => '이전 곡 클릭 시 처음으로 돌아가기';

  @override
  String get rewindToStartOnPreviousDescription =>
      '재생 시간이 3초를 초과한 경우 이전 곡을 누르면 이전 트랙으로 건너뛰지 않고 현재 곡의 처음으로 돌아갑니다';

  @override
  String get tapCoverToEnterLyricsMode => '커버를 탭하여 가사 모드로 전환';

  @override
  String get longPressLyricsPanelToOpenMenu => '가사 패널을 길게 누르면 메뉴가 나타납니다';

  @override
  String get gotIt => '확인';

  @override
  String get doubleSpeedPlayingSwipeUpToLock => '빨리 감기 중... 위로 스와이프하여 잠금';

  @override
  String get doubleSpeedLockedSwipeDownToUnlock =>
      '빨리 감기 잠금됨. 길게 누르고 아래로 스와이프하여 해제';

  @override
  String get doubleSpeedUnlocked => '빨리 감기 잠금 해제됨';

  @override
  String get lyricsImportExportHeader => '가져오기 및 내보내기';

  @override
  String get exportAction => '내보내기';

  @override
  String get importAction => '가져오기';

  @override
  String get exportLyricsLabel => '가사 백업 내보내기';

  @override
  String get exportLyricsDescription => '모든 캐시 및 조정된 가사를 JSON 파일로 내보내기';

  @override
  String get importLyricsLabel => '가사 백업 가져오기';

  @override
  String get importLyricsDescription => '내보낸 JSON 파일에서 가사 캐시 가져오기';

  @override
  String get importLyrics => '가사 가져오기';

  @override
  String get importLyricsSuccess => '가사를 성공적으로 가져왔습니다';

  @override
  String get importLyricsFailed => '가사를 가져오지 못했습니다';

  @override
  String get emptyLyricsFile => '가사 파일이 비어 있습니다';

  @override
  String exportSuccess(int count) {
    return '$count개의 가사를 성공적으로 내보냈습니다.';
  }

  @override
  String exportFailed(String error) {
    return '내보내기 실패: $error';
  }

  @override
  String importSuccess(int count) {
    return '가져오기 완료! $count개의 가사를 성공적으로 가져왔습니다.';
  }

  @override
  String importFailed(String error) {
    return '가져오기 실패: $error';
  }

  @override
  String get importConflictsTitle => '가져오기 충돌';

  @override
  String importConflictsMessage(int conflictCount) {
    return '백업에서 $conflictCount개의 충돌하는 가사를 발견했습니다(로컬에 존재하지만 내용이 다름). 처리 방법을 선택하세요:';
  }

  @override
  String get overwriteAll => '모두 덮어쓰기';

  @override
  String get skipAllConflicts => '충돌 건너뛰기';

  @override
  String get decideOneByOne => '하나씩 결정';

  @override
  String conflictResolutionTitle(int current, int total) {
    return '충돌 해결 ($current/$total)';
  }

  @override
  String get conflictExistingLabel => '기존 가사';

  @override
  String get conflictImportedLabel => '가져온 가사';

  @override
  String conflictSourceLabel(String source) {
    return '출처: $source';
  }

  @override
  String conflictTimeLabel(String time) {
    return '시간: $time';
  }

  @override
  String get overwriteThis => '덮어쓰기';

  @override
  String get skipThis => '건너뛰기';

  @override
  String get overwriteRemaining => '나머지 모두 덮어쓰기';

  @override
  String get skipRemaining => '나머지 모두 건너뛰기';

  @override
  String get invalidBackupFile => '유효하지 않은 백업 파일';

  @override
  String get exportLogs => '로그 내보내기';

  @override
  String get supportOnAfdian => 'Afdian에서 후원하기';

  @override
  String get exportLogsSuccess => '로그를 성공적으로 내보냈습니다';

  @override
  String get exportLogsFailed => '로그 내보내기 실패';

  @override
  String get noLogFileFound => '로그 파일을 찾을 수 없습니다';

  @override
  String get uiDisplayScale => 'UI 디스플레이 스케일';

  @override
  String get uiDisplayScaleDescription =>
      '차량용 디스플레이 등에 맞게 모든 UI 구성 요소 및 텍스트 크기를 전체적으로 조정';

  @override
  String get uiDisplayScaleDialogTitle => 'UI 디스플레이 스케일 / 차량 모드';

  @override
  String uiDisplayScaleCurrent(int percent) {
    return '현재 스케일: $percent%';
  }

  @override
  String get audioSettings => '오디오 설정';

  @override
  String get audioSettingsDescription =>
      '오디오 출력, 이퀄라이저, 페이드 효과 및 음량 정규화 설정 관리.';

  @override
  String get equalizerBandCount => '이퀄라이저 밴드 수';

  @override
  String get equalizerBandCountDescription =>
      '이퀄라이저 패널에 표시할 밴드 수를 설정합니다. 높은 밴드 모드에서는 부드러운 가로 스크롤이 자동으로 활성화됩니다.';

  @override
  String bandsCountOption(int count) {
    return '$count 밴드';
  }

  @override
  String get enableFadeEffect => '오디오 페이드 효과';

  @override
  String get enableFadeEffectDescription =>
      '곡 전환, 재생/일시정지 시 부드러운 페이드 인/아웃 및 크로스페이드 전환 사용';

  @override
  String get buttonLayoutSettings => '버튼 레이아웃';

  @override
  String get playbackButtonLayoutTitle => '재생 화면 버튼 레이아웃';

  @override
  String get playbackButtonLayoutDescription =>
      '재생 화면 7버튼 및 5버튼 행의 표시 및 순서 사용자 지정';

  @override
  String get topButtonsRowTitle => '7버튼 행 순서';

  @override
  String get mainButtonsRowTitle => '5버튼 행 좌우 버튼';

  @override
  String get mainControlsLeftButton => '좌측 버튼';

  @override
  String get mainControlsRightButton => '우측 버튼';

  @override
  String get lyricsHeaderRightButtonTitle => '가사 제목 표시줄 접힘 시 우측 버튼';

  @override
  String get resetButtonOrder => '기본 레이아웃으로 복원';

  @override
  String get btnMore => '더보기 메뉴';

  @override
  String get btnFavorite => '즐겨찾기';

  @override
  String get btnPlaylistMode => '재생 모드';

  @override
  String get btnShuffle => '셔플 재생';

  @override
  String get btnTagCompletion => '태그 자동 완성';

  @override
  String get btnSleepTimer => '취침 타이머';

  @override
  String get btnEqualizer => '이퀄라이저';

  @override
  String get btnVisualizer => '비주얼라이저';

  @override
  String get btnVolume => '음량';

  @override
  String get remoteControlAction => '원격 제어';

  @override
  String get remoteControlRequestTitle => '원격 제어 요청';

  @override
  String remoteControlRequestFrom(String name) {
    return '기기 \"$name\"에서 이 기기의 재생 제어를 요청합니다';
  }

  @override
  String get remotePinPairHint => '제어할 기기에 다음 페어링 PIN 코드를 입력하세요:';

  @override
  String get remotePinExpiresIn => 'PIN 코드 유효 시간:';

  @override
  String get allowDirectly => '바로 허용';

  @override
  String get enterRemotePinTitle => '기기 페어링';

  @override
  String enterRemotePinPrompt(String name) {
    return '\"$name\" 화면에 표시된 4자리 PIN 코드를 입력하세요:';
  }

  @override
  String get remotePinInvalid => 'PIN 코드가 잘못되었거나 만료되었습니다. 다시 시도해 주세요';

  @override
  String remotePinCooldown(int seconds) {
    return 'PIN 번호가 올바르지 않습니다. $seconds초 후 다시 시도하세요';
  }

  @override
  String remotePinAttemptsRemaining(int count) {
    return '(남은 시도 횟수: $count회)';
  }

  @override
  String get remotePinTooManyAttempts => '시도 횟수를 초과했습니다. 페어링이 만료되었습니다';

  @override
  String get remoteConnected => '연결됨';

  @override
  String get remoteConnecting => '연결 중...';

  @override
  String get remoteDisconnect => '연결 해제';

  @override
  String get remoteConnectFailed => '원격 연결 실패';

  @override
  String controlledByRemoteDevices(String devices) {
    return '다음 기기에서 원격 제어 중: $devices';
  }

  @override
  String get trustedDevicesTitle => '신뢰할 수 있는 원격 제어 기기';

  @override
  String get manageTrustedDevicesTitle => '신뢰할 수 있는 원격 제어 기기 관리';

  @override
  String get removeTrustedDevice => '신뢰 제거';

  @override
  String get noMusicPlaying => '현재 재생 중인 음악 없음';

  @override
  String get previousSong => '이전 곡';

  @override
  String get nextSong => '다음 곡';

  @override
  String get shufflePlayback => '셔플 재생';

  @override
  String get allowRemoteControlTitle => '원격 제어 허용';

  @override
  String get allowRemoteControlSubtitle =>
      '페어링 후 LAN 내 다른 기기가 이 기기의 음악 재생을 제어하도록 허용';

  @override
  String get onlyAllowTrustedRemoteControlTitle => '신뢰할 수 있는 기기만 허용';

  @override
  String get onlyAllowTrustedRemoteControlSubtitle =>
      '신뢰할 수 있는 기기의 직접 연결만 허용하고, 새로운 기기의 페어링 요청은 자동으로 거절합니다';

  @override
  String get onlyTrustedDevicesNoDevicesHint =>
      '현재 신뢰할 수 있는 기기가 없습니다. 먼저 기기를 페어링해 주세요.';

  @override
  String get onlyTrustedRemoteDevicesAllowed =>
      '해당 호스트는 신뢰할 수 있는 기기의 제어만 허용합니다';

  @override
  String get remoteControlDisabledOnHost => '상대 기기에서 원격 제어가 비활성화되어 있습니다';

  @override
  String get trustThisDevice => '이 기기를 신뢰하고 앞으로 자동으로 연결 허용';

  @override
  String get remoteRequestRejected => '상대 기기에서 연결 요청을 거부했습니다';

  @override
  String get turkishLanguage => '터키어';

  @override
  String get nativeLanguageTr => 'Türkçe';

  @override
  String trustedDevicesCount(int count) {
    return '$count개의 신뢰할 수 있는 기기';
  }

  @override
  String get noTrustedDevices => '신뢰할 수 있는 기기가 없습니다';

  @override
  String get noTrustedDevicesHint => '페어링 시 \'이 기기 신뢰\'를 체크하면 여기에 표시됩니다';

  @override
  String pairedAtFormat(String time) {
    return '페어링 시간: $time';
  }

  @override
  String transferCancelled(String direction) {
    return '$direction 취소됨';
  }

  @override
  String get audioFiles => '오디오 파일';

  @override
  String get remotePairCancelledByClient => '상대 기기에서 페어링 요청을 취소했습니다';

  @override
  String get proFeatureAiLyricsTitle => 'AI 글자별 가사 및 번역';

  @override
  String get proFeatureAiLyricsDesc => 'AI 글자별/노래방 가사 생성, 타임라인 정렬 및 다국어 번역';

  @override
  String get proFeatureTagCompletionTitle => '음악 메타데이터 자동 완성';

  @override
  String get proFeatureTagCompletionDesc =>
      'MusicBrainz를 통한 곡 태그 및 앨범 메타데이터 자동 완성';

  @override
  String get proFeatureEqualizerTitle => '다중 밴드 EQ 및 재생 속도 (EQ)';

  @override
  String get proFeatureEqualizerDesc =>
      '전문가 수준의 주파수 튜닝, 0.5x~5.0x 배속 재생, 프리앰프 및 사운드 스타일';

  @override
  String get proFeatureCustomThemeColorTitle => '풀 스펙트럼 테마 및 고급 색상 커스텀';

  @override
  String get proFeatureCustomThemeColorDesc =>
      '자유 색상 선택기 팔레트 및 독점 프리미엄 프리셋 테마 색상 잠금 해제';

  @override
  String get proFeatureFftVisualizerTitle => '실시간 FFT 오디오 스펙트럼';

  @override
  String get proFeatureFftVisualizerDesc =>
      '클래식 바, 스무스 웨이브, 플로팅 캡, 래디얼 헤일로, 네온 매트릭스, 미러 웨이브 등 6가지 스펙트럼 스타일 및 전체 화면 앰비언트 모드';

  @override
  String get proFeatureWaveformBarTitle => '동적 오디오 파형 진행률 바';

  @override
  String get proFeatureWaveformBarDesc => '실시간 오디오 진폭 파형 추출 및 부드러운 인터랙티브 탐색';

  @override
  String get proFeatureLanSharingTitle => '기기 간 플레이리스트·가사 동기화 및 LAN 전송';

  @override
  String get proFeatureLanSharingDesc =>
      '동일 네트워크에서 플레이리스트, 가사 및 음악 파일 초고속 동기화와 전송';

  @override
  String get proFeatureRemoteControlTitle => '멀티 디바이스 원격 제어';

  @override
  String get proFeatureRemoteControlDesc => '스마트폰, 태블릿, PC 간 매끄러운 무선 원격 제어';

  @override
  String get proFeatureTranscoderTitle => '오디오 일괄 변환 도구';

  @override
  String get proFeatureTranscoderDesc => '무손실 형식 빠른 변환 및 휴대용 기기를 위한 일괄 내보내기';

  @override
  String get proFeatureCloudLibraryTitle => '클라우드 미디어 라이브러리';

  @override
  String get proFeatureCloudLibraryDesc =>
      'WebDAV, Navidrome, Jellyfin 및 SMB를 통해 원격 미디어 서버 스트리밍 및 탐색';

  @override
  String get proFeatureDynamicMeshBackgroundTitle => '동적 메시 배경';

  @override
  String get proFeatureDynamicMeshBackgroundDesc =>
      '앨범 아트 색상 기반의 유체 그라데이션 애니메이션 및 속도 조절';

  @override
  String get proFeatureCustomImageBackgroundTitle => '사용자 지정 재생 배경';

  @override
  String get proFeatureCustomImageBackgroundDesc =>
      '로컬 이미지와 사진을 재생 화면 배경으로 자유롭게 설정';

  @override
  String get proFeatureBlendedArtworkBackgroundTitle => '몰입형 블렌디드 아트워크';

  @override
  String get proFeatureBlendedArtworkBackgroundDesc =>
      '가장자리 소프트 포커스와 2톤 앰비언트 그라데이션이 어우러진 와이드 화면 전용 아트워크 배경';

  @override
  String get proFeatureWasapiExclusiveTitle => 'WASAPI 독점 모드 & Bit-Perfect';

  @override
  String get proFeatureWasapiExclusiveDesc =>
      'Windows 믹서를 우회하여 오디오 하드웨어를 직접 독점하고 비트 퍼펙트 출력을 지원합니다';

  @override
  String get proCommunityUnlocked => '커뮤니티 버전: 모든 Pro 기능이 영구 잠금 해제되었습니다';

  @override
  String proTrialActive(int days) {
    return '무료 체험 진행 중 (남은 기간: $days일)';
  }

  @override
  String get proTrialExpired => '무료 체험 기간이 만료되었습니다. Pro로 업그레이드하세요';

  @override
  String get proPermanentlyActivated => '모든 Pro 기능이 영구 활성화되었습니다';

  @override
  String proStatusTrialTitle(int days) {
    return '라이선스 상태: $days일 무료 체험 중';
  }

  @override
  String get proStatusTrialExpiredTitle => '라이선스 상태: 체험 종료 (일부 기능 제한)';

  @override
  String get proStatusActivatedTitle => '라이선스 상태: Vynody Pro 활성화됨';

  @override
  String proSettingsTrialRemaining(int days) {
    return '남은 체험 기간 $days일';
  }

  @override
  String get proSettingsUpgradePrompt => '업그레이드하여 AI 가사, FFT 스펙트럼 및 고급 기능 해제';

  @override
  String get proSettingsLifetimeNotice => '모든 Pro 기능 및 향후 업데이트 포함';

  @override
  String proSettingsCardTrialSubtitle(int days) {
    return '남은 기간 $days일 · AI 실시간 가사 및 기기 간 동기화 등 모든 기능 지원';
  }

  @override
  String get proSettingsCardExpiredSubtitle =>
      'Pro로 업그레이드하여 AI 실시간 가사 및 기기 간 동기화 등 고급 기능을 잠금 해제하세요';

  @override
  String get proSettingsCardActivatedSubtitle =>
      'AI 실시간 가사 및 기기 간 동기화 등 모든 기능이 활성화되었습니다';

  @override
  String get proSettingsUpgrade => '업그레이드';

  @override
  String get proSettingsView => '확인';

  @override
  String get connectingToStore => '스토어에 연결 중...';

  @override
  String get buyFullVersionWindowsTrial => 'Microsoft Store에서 정식 버전 구매';

  @override
  String get buyFullVersionWindows => 'Microsoft Store에서 정식 버전 구매';

  @override
  String unlockProLifetimeWithPrice(String price) {
    return '$price로 Pro 전체 기능 평생 잠금 해제';
  }

  @override
  String get buyProTrialEarly => 'Pro 평생 라이선스 구매';

  @override
  String get upgradeToProNow => '지금 Pro로 업그레이드';

  @override
  String get iUnderstand => '확인';

  @override
  String get restorePurchases => '구매 내역 복원';

  @override
  String get redeemCode => '코드 교환';

  @override
  String get restoringPurchases => '구매 내역 복원 중...';

  @override
  String get sharingProDescription =>
      'LAN 상호 연결은 Vynody Pro 전용 고급 기능입니다. 동일 로컬 네트워크에서 초고속 음악 전송, 라이브러리 동기화 및 무선 원격 제어를 이용할 수 있습니다.';

  @override
  String get sharingHighlightSpeedTitle => '초고속 LAN 전송';

  @override
  String get sharingHighlightSpeedDesc =>
      'Wi-Fi LAN 내 P2P 초고속 전송. 데이터 소모 없이 무손실 음원과 재생목록을 무압축 전송.';

  @override
  String get sharingHighlightSyncTitle => '라이브러리 및 가사 동기화';

  @override
  String get sharingHighlightSyncDesc =>
      '다운로드한 가사 및 곡을 원클릭으로 전송하여 여러 기기의 음악 라이브러리를 동기화 유지.';

  @override
  String get sharingHighlightRemoteTitle => '크로스 플랫폼 원격 제어';

  @override
  String get sharingHighlightRemoteDesc =>
      '스마트폰, 태블릿, PC 간 매끄러운 연동으로 언제 어디서나 무선 재생 제어, 곡 전환 및 볼륨 조절.';

  @override
  String get sharingHighlightSecurityTitle => '종단간 TLS 보안 암호화';

  @override
  String get sharingHighlightSecurityDesc =>
      '전체 LAN 통신 구간 TLS 인증서 암호화 및 기기 인증으로 안전하고 개인적인 전송 보장.';

  @override
  String get upgradeToProToUnlock => 'Vynody Pro로 업그레이드하여 잠금 해제';

  @override
  String get proOneTimePurchaseNotice =>
      '일회성 구매로 현재 플랫폼의 모든 Pro 고급 기능 영구 잠금 해제';

  @override
  String get proOneTimePurchaseNoticeApple =>
      '일회성 구매로 Apple 플랫폼(iPhone / iPad / Mac)의 모든 Pro 고급 기능 영구 잠금 해제';

  @override
  String get proUniversalPurchaseNoticeApple =>
      '한 번 구매로 iPhone, iPad 및 Mac에서 모두 사용 가능';

  @override
  String get iapPurchaseSuccess => 'Vynody Pro 구매가 완료되었습니다! 지원해 주셔서 감사합니다!';

  @override
  String get iapRestoreSuccess => 'Vynody Pro 구매 내역이 성공적으로 복원되었습니다!';

  @override
  String iapPurchaseCancelledOrFailed(String message) {
    return '구매가 완료되지 않았거나 취소되었습니다: $message';
  }

  @override
  String get tabLanSharing => 'LAN 공유 & 리모컨';

  @override
  String get tabCloudServers => '클라우드 미디어 서버';

  @override
  String get addRemoteServer => '미디어 서버 추가';

  @override
  String get editRemoteServer => '미디어 서버 수정';

  @override
  String get serverName => '서버 이름';

  @override
  String get serverNameAlreadyExists => '이미 존재하는 서버 이름입니다. 다른 이름을 사용해주세요.';

  @override
  String get serverType => '서버 유형';

  @override
  String get serverUrl => '서버 URL';

  @override
  String get serverUsername => '사용자 이름';

  @override
  String get serverPassword => '비밀번호 / 토큰';

  @override
  String get customPath => '사용자 지정 경로 (선택 사항)';

  @override
  String get maxBitRate => '트랜스코딩 비트레이트 제한 (kbps)';

  @override
  String get ignoreSsl => 'SSL 인증서 오류 무시';

  @override
  String get connectionSuccess => '연결 성공';

  @override
  String get connectionFailed => '연결 실패';

  @override
  String get noRemoteServers => '추가된 미디어 서버 없음';

  @override
  String get noRemoteServersDesc =>
      'Navidrome (Subsonic) 또는 WebDAV 서버를 추가하여 개인 클라우드 음악을 즐겨보세요';

  @override
  String get browseServer => '탐색';

  @override
  String get manageServer => '관리';

  @override
  String get deleteServerConfirm => '이 미디어 서버 연결을 삭제하시겠습니까?';

  @override
  String get remoteSongCannotEditTags => '원격 곡의 태그는 수정할 수 없습니다';

  @override
  String get addToServerPlaylist => '서버 재생목록에 추가';

  @override
  String get addToLocalPlaylist => '로컬 재생목록에 추가';

  @override
  String get serverPlaylists => '서버 재생목록';

  @override
  String get localPlaylists => '로컬 재생목록';

  @override
  String get createNewServerPlaylist => '서버 재생목록 생성';

  @override
  String get downloadSong => '곡 다운로드';

  @override
  String get downloadAlbum => '앨범 전체 다운로드';

  @override
  String get downloadArtist => '아티스트 전곡 다운로드';

  @override
  String downloadStarted(Object title) {
    return '다운로드 중: $title';
  }

  @override
  String downloadCompleted(Object title) {
    return '로컬 라이브러리에 저장됨: $title';
  }

  @override
  String downloadFailed(Object error) {
    return '다운로드 실패: $error';
  }

  @override
  String get alreadyDownloaded => '이미 로컬 라이브러리에 존재하는 곡입니다';

  @override
  String get starItem => '서버 즐겨찾기에 추가';

  @override
  String get unstarItem => '서버 즐겨찾기에서 제거';

  @override
  String get starredSuccess => '서버 즐겨찾기에 추가되었습니다';

  @override
  String get unstarredSuccess => '서버 즐겨찾기에서 제거되었습니다';

  @override
  String batchDownloadStarted(Object count) {
    return '백그라운드에서 $count곡 다운로드 중...';
  }

  @override
  String batchDownloadCompleted(Object count) {
    return '$count곡을 로컬 라이브러리에 다운로드했습니다';
  }

  @override
  String get viewAlbum => '앨범 보기';

  @override
  String get viewArtist => '아티스트 보기';

  @override
  String get downloadManager => '다운로드 관리';

  @override
  String get downloadingTab => '다운로드 중';

  @override
  String get completedTab => '완료됨';

  @override
  String get pauseAll => '모두 일시중지';

  @override
  String get resumeAll => '모두 계속';

  @override
  String get cancelAll => '모두 취소';

  @override
  String get clearCompleted => '기록 삭제';

  @override
  String get noActiveDownloads => '진행 중인 다운로드 작업 없음';

  @override
  String get noCompletedDownloads => '완료된 다운로드 기록 없음';

  @override
  String get viewDownloadProgress => '진행 상황 보기';

  @override
  String get addedToDownloadQueue => '다운로드 큐에 추가됨';

  @override
  String batchAddedToDownloadQueue(Object count) {
    return '$count곡을 다운로드 큐에 추가했습니다';
  }

  @override
  String get downloadFolder => '다운로드 저장 위치';

  @override
  String get downloadAllAudio => '폴더 내 모든 오디오 다운로드';

  @override
  String get starredSongs => '좋아요 표시한 음악';

  @override
  String get starredSongsDesc => 'Navidrome 서버의 즐겨찾기 곡';

  @override
  String get starredArtists => '즐겨찾는 아티스트';

  @override
  String get starredAlbums => '즐겨찾는 앨범';

  @override
  String get shuffleAlbumOrder => '앨범 순서 셔플';

  @override
  String get threeDView => '3D 뷰';

  @override
  String receiveFailed(Object fileName) {
    return '\"$fileName\" 수신 실패';
  }

  @override
  String get quickPresets => '빠른 사전 설정';

  @override
  String get presetStandard => '100% 기본';

  @override
  String get presetModerate => '125% 중간';

  @override
  String get presetCarRecommended => '135% 차량용 추천';

  @override
  String get presetLarge => '150% 크게';

  @override
  String get safFallbackScanningNotice =>
      '(미디어 권한이 부여되지 않아 SAF 호환 스캔을 사용 중입니다. 속도가 느릴 수 있습니다)';

  @override
  String get justNow => '방금 전';

  @override
  String minutesAgo(Object minutes) {
    return '$minutes분 전';
  }

  @override
  String todayTime(Object time) {
    return '오늘 $time';
  }

  @override
  String yesterdayTime(Object time) {
    return '어제 $time';
  }

  @override
  String get playlists => '재생목록';

  @override
  String get songs => '노래';

  @override
  String createdPlaylistSuccess(String name) {
    return '재생목록 생성됨: $name';
  }

  @override
  String get loadingAlbumTracks => '앨범 트랙 로딩 중...';

  @override
  String get loadingArtistTracks => '아티스트 트랙 로딩 중...';

  @override
  String get downloadPrepLoadingTracks => '트랙 불러오는 중';

  @override
  String get downloadPrepQueueingTracks => '다운로드 대기열에 추가 중';

  @override
  String trackLoadLoadedKnown(int loaded, int total) {
    return '$total곡 중 $loaded곡 불러옴';
  }

  @override
  String trackLoadLoadedUnknown(int loaded) {
    return '$loaded곡 불러옴';
  }

  @override
  String trackLoadQueuedKnown(int loaded, int total) {
    return '$total곡 중 $loaded곡 추가함';
  }

  @override
  String trackLoadQueuedUnknown(int loaded) {
    return '$loaded곡 추가함';
  }

  @override
  String get loadingFolderAudio => '폴더 오디오 로딩 중...';

  @override
  String get noAudioFilesInFolder => '이 폴더에 오디오 파일이 없습니다';

  @override
  String failedToLoadFolder(String error) {
    return '폴더 로드 실패: $error';
  }

  @override
  String get starFailed => '즐겨찾기 실패';

  @override
  String playAlbumFailed(String error) {
    return '앨범 재생 실패: $error';
  }

  @override
  String get sortAllAZ => '전체 (A-Z)';

  @override
  String get sortRecentlyPlayed => '최근 재생';

  @override
  String get sortMostPlayed => '가장 많이 재생됨';

  @override
  String get sortStarred => '즐겨찾기';

  @override
  String get sortRandom => '무작위';

  @override
  String get filterAlbums => '앨범 필터링...';

  @override
  String get filterSongs => '노래 필터링...';

  @override
  String get noSongsOnServer => '서버에서 노래를 찾을 수 없습니다';

  @override
  String get noMatchingSongs => '일치하는 노래가 없습니다';

  @override
  String get searchInGenre => '이 장르에서 앨범 또는 곡 검색';

  @override
  String get noMatchingInGenre => '일치하는 앨범이나 곡이 없습니다';

  @override
  String get searchInArtist => '이 아티스트의 앨범 또는 곡 검색';

  @override
  String get noMatchingInArtist => '일치하는 앨범이나 곡이 없습니다';

  @override
  String get searchInYear => '이 연도의 앨범 또는 곡 검색';

  @override
  String get noMatchingInYear => '일치하는 앨범이나 곡이 없습니다';

  @override
  String errorLoadingSongs(String error) {
    return '노래 로드 실패: $error';
  }

  @override
  String get starredSongsOnly => '즐겨찾기';

  @override
  String get loadMore => '더 보기';

  @override
  String get filterArtists => '아티스트 필터링...';

  @override
  String get searchPlaylists => '재생목록 검색...';

  @override
  String get searchRemoteHint => '노래, 앨범, 아티스트 검색...';

  @override
  String get searchLibraryHint => '노래, 앨범, 아티스트, 재생 목록 검색...';

  @override
  String errorLoadingAlbums(String error) {
    return '앨범 로드 실패: $error';
  }

  @override
  String get noAlbumsOnServer => '서버에서 앨범을 찾을 수 없습니다';

  @override
  String get noMatchingAlbums => '일치하는 앨범이 없습니다';

  @override
  String get playAlbum => '앨범 재생';

  @override
  String get shuffleAlbum => '앨범 셔플 재생';

  @override
  String errorLoadingArtists(String error) {
    return '아티스트 로드 실패: $error';
  }

  @override
  String get noArtistsFound => '아티스트를 찾을 수 없습니다';

  @override
  String get noMatchingArtists => '일치하는 아티스트가 없습니다';

  @override
  String get noArtistSelected => '선택된 아티스트 없음';

  @override
  String errorLoadingPlaylists(String error) {
    return '재생목록 로드 실패: $error';
  }

  @override
  String get noPlaylistsFound => '재생목록을 찾을 수 없습니다';

  @override
  String get noMatchingPlaylists => '일치하는 재생목록이 없습니다';

  @override
  String get noPlaylistSelected => '선택된 재생목록 없음';

  @override
  String get typeToSearch => '검색어를 입력하세요';

  @override
  String get albumNotFound => '앨범 정보를 찾을 수 없습니다';

  @override
  String playingTracksCount(int count) {
    return '$count곡 재생 중';
  }

  @override
  String get artistNotFound => '서버에서 아티스트 정보를 찾을 수 없습니다';

  @override
  String get noTracksForArtist => '이 아티스트의 트랙을 찾을 수 없습니다';

  @override
  String get noAlbumsForArtist => '이 아티스트의 앨범을 찾을 수 없습니다';

  @override
  String get playlistNotFound => '서버에서 재생목록 정보를 찾을 수 없습니다';

  @override
  String removedFromPlaylistSuccess(String title) {
    return '재생목록에서 \"$title\" 제거됨';
  }

  @override
  String get removeTrackFailed => '트랙 제거 실패';

  @override
  String get playlistDeleted => '재생목록 삭제됨';

  @override
  String get deletePlaylistFailed => '재생목록 삭제 실패';

  @override
  String byAuthor(String author) {
    return '생성자: $author';
  }

  @override
  String get downloadAllTracks => '모두 다운로드';

  @override
  String get downloadFailedGeneric => '다운로드 실패';

  @override
  String downloadPaused(String progress) {
    return '일시 중지됨 ($progress%)';
  }

  @override
  String get waitingInQueue => '대기열 대기 중...';

  @override
  String get downloadCancelled => '취소됨';

  @override
  String get remoteServerDownloadsDisabled => '서버에서 다운로드가 비활성화되어 있습니다';

  @override
  String get remoteDownloadNotAudioResponse =>
      '서버가 오디오 대신 오류 페이지를 반환했습니다. 리버스 프록시 설정을 확인하세요';

  @override
  String get remoteDownloadUnauthorized =>
      '서버가 다운로드를 거부했습니다(인증 실패 또는 다운로드 권한 없음)';

  @override
  String get remoteDownloadTrackMissing =>
      '서버에서 이 곡을 찾을 수 없습니다. 삭제되었거나 접근 권한이 없을 수 있습니다';

  @override
  String fileNotFoundAtPath(String path) {
    return '파일을 찾을 수 없음: $path';
  }

  @override
  String addedTracksToPlaylistSuccess(int count, String name) {
    return '\"$name\"에 $count곡 추가됨';
  }

  @override
  String get addToPlaylistFailed => '재생목록에 추가 실패';

  @override
  String errorAddingToPlaylist(String error) {
    return '재생목록 추가 오류: $error';
  }

  @override
  String createdPlaylistWithTracksSuccess(String name, int count) {
    return '재생목록 \"$name\" 생성됨 ($count곡 추가)';
  }

  @override
  String get createServerPlaylistFailed => '서버 재생목록 생성 실패';

  @override
  String errorCreatingPlaylist(String error) {
    return '재생목록 생성 오류: $error';
  }

  @override
  String get noServerPlaylistsFound => '서버 재생목록 없음';

  @override
  String get download => '다운로드';

  @override
  String get resume => '재개';

  @override
  String get remove => '삭제';

  @override
  String get refresh => '새로고침';

  @override
  String get copyFilePath => '파일 경로 복사';

  @override
  String get openFolder => '폴더 열기';

  @override
  String get copyFolderName => '폴더 이름 복사';

  @override
  String get copyFolderPath => '폴더 경로 복사';

  @override
  String errorWithMessage(String error) {
    return '오류: $error';
  }

  @override
  String get importPlaylist => '재생목록 가져오기';

  @override
  String get exportPlaylist => '재생목록 내보내기';

  @override
  String get exportPlaylistAsM3u => 'M3U로 내보내기';

  @override
  String importPlaylistSuccess(String name, int count) {
    return '재생목록 \"$name\"을(를) 가져왔습니다 ($count곡)';
  }

  @override
  String get exportPlaylistSuccess => '재생목록을 내보냈습니다';

  @override
  String importPlaylistFailed(String error) {
    return '재생목록 가져오기 실패: $error';
  }

  @override
  String exportPlaylistFailed(String error) {
    return '재생목록 내보내기 실패: $error';
  }

  @override
  String get noSongsInPlaylist => '재생목록에 곡이 없습니다';

  @override
  String get sendPlaylistsToDeviceAction => '기기로 재생목록 전송';

  @override
  String get selectPlaylistsToSend => '전송할 재생목록 선택';

  @override
  String sendPlaylistsSuccess(int count) {
    return '$count개의 재생목록을 전송했습니다';
  }

  @override
  String receivePlaylistsSuccess(int count) {
    return '$count개의 재생목록을 수신했습니다';
  }

  @override
  String sendPlaylistsFailed(String error) {
    return '재생목록 전송 실패: $error';
  }

  @override
  String syncingPlaylistsToDevice(String device) {
    return '\"$device\" 기기로 재생목록 전송 중...';
  }

  @override
  String get incomingPlaylistImportTitle => '재생목록 공유 요청 수신';

  @override
  String incomingPlaylistImportFrom(
    String senderName,
    int count,
    int songsCount,
  ) {
    return '\"$senderName\" 기기에서 $count개의 재생목록(총 $songsCount곡)을 보내려고 합니다.';
  }

  @override
  String get noPlaylistsAvailable => '사용 가능한 재생목록이 없습니다';

  @override
  String get playlistRequestRejected => '상대방이 재생목록 공유 요청을 거절했습니다';

  @override
  String get windowsAudioOutputTitle => '오디오 출력 모드 (Windows)';

  @override
  String get windowsAudioOutputDescription =>
      '공유 모드 또는 WASAPI 독점 모드를 선택합니다 (독점 모드는 Windows 오디오 엔진을 우회하여 비트 퍼펙트 고음질 출력을 지원합니다).';

  @override
  String get audioOutputModeShared => '표준 공유 모드 (Shared)';

  @override
  String get audioOutputModeExclusive => 'WASAPI 독점 모드 (Bit-Perfect)';

  @override
  String get audioOutputDeviceTitle => '오디오 출력 장치';

  @override
  String get audioOutputDeviceDefault => '시스템 기본 오디오 장치';

  @override
  String get wasapiBitPerfectTitle => '샘플 레이트 자동 일치 (Bit-Perfect)';

  @override
  String get wasapiBitPerfectDescription =>
      '리샘플링 없이 음원 파일의 원본 샘플 레이트 및 채널에 맞춰 DAC 하드웨어 출력을 자동으로 구성합니다.';

  @override
  String get wasapiReleaseOnPauseTitle => '일시정지 시 장치 독점 해제';

  @override
  String get wasapiReleaseOnPauseDescription =>
      '재생 일시정지 시 오디오 장치를 일시적으로 해제하여 다른 애플리케이션에서 소리를 재생할 수 있도록 합니다.';

  @override
  String get activeHardwareFormatTitle => '현재 하드웨어 출력 형식';

  @override
  String get activeHardwareFormatDescription => 'DAC 활성 샘플 레이트 및 비트 심도';

  @override
  String get activeHardwareBitPerfectBadge => 'Bit-Perfect 다이렉트';

  @override
  String get exclusiveModeTitle => '독점 모드';

  @override
  String get exclusiveModeTooltip =>
      'WASAPI 독점 모드가 활성화되어 있습니다 (오디오 장치 독점 점유 중)';

  @override
  String get toggleWasapiExclusive => 'WASAPI 독점 모드 전환';

  @override
  String get toggleWasapiExclusiveDescription =>
      'WASAPI 독점 출력과 시스템 공유 출력 간을 빠르게 전환합니다 (Windows)';

  @override
  String get wasapiExclusiveShortcutTitle => '단축키 빠른 전환';

  @override
  String get wasapiExclusiveShortcutDescription =>
      '단축키를 사용하여 독점 모드와 시스템 공유 출력 간을 빠르게 전환합니다';

  @override
  String get wasapiExclusiveEnabledNotice => 'WASAPI 독점 모드가 활성화되었습니다';

  @override
  String get audioSharedModeEnabledNotice => '시스템 공유 오디오 모드로 전환되었습니다';

  @override
  String get editShortcutTitle => '단축키 수정';

  @override
  String get nonRecommendedModelWarningTitle => '비권장 모델 알림';

  @override
  String nonRecommendedModelWarningMessage(
    String currentModel,
    String recommendedModel,
  ) {
    return '현재 가사 생성 모델은 \"$currentModel\"이며, 권장 모델은 \"$recommendedModel\"입니다. 비권장 모델은 가사 정확도 저하 또는 타임스탬프 불일치가 발생할 수 있습니다. 권장 모델로 전환하시겠습니까?';
  }

  @override
  String get switchAndGenerate => '권장 모델로 변경 및 생성';

  @override
  String get continueGeneration => '계속 생성';

  @override
  String get abortGeneration => '중단';

  @override
  String get doNotShowAgain => '다시 묻지 않음';

  @override
  String get proxySettingsTitle => '네트워크 프록시';

  @override
  String get proxySettingsDescription =>
      '네트워크 요청, 커버 아트 로드 및 오디오 스트리밍에 사용할 프록시 서버 설정';

  @override
  String get proxyMode => '프록시 모드';

  @override
  String get proxyModeSystem => '시스템 설정 따르기';

  @override
  String get proxyModeSystemDesc => '운영체제에 설정된 네트워크 프록시를 자동으로 감지합니다';

  @override
  String get proxyModeDirect => '직접 연결 (프록시 미사용)';

  @override
  String get proxyModeDirectDesc => '프록시를 통하지 않고 네트워크에 직접 연결합니다';

  @override
  String get proxyModeCustom => '사용자 지정 프록시';

  @override
  String get proxyModeCustomDesc => 'HTTP 프록시 서버 주소와 포트를 직접 지정합니다';

  @override
  String get proxyHost => '프록시 서버 주소';

  @override
  String get proxyHostHint => '예: 127.0.0.1 또는 proxy.example.com';

  @override
  String get proxyPort => '프록시 포트';

  @override
  String get proxyPortHint => '예: 7890';

  @override
  String get proxyBypass => '프록시 우회 대상 (화이트리스트)';

  @override
  String get proxyBypassHint =>
      '쉼표 또는 세미콜론으로 구분 (예: localhost, 127.0.0.1, <local>)';

  @override
  String get proxyTestConnection => '연결 테스트';

  @override
  String get proxyTestSuccess => '프록시 연결 테스트 성공';

  @override
  String get proxyTestFailed => '프록시 연결 테스트 실패';

  @override
  String get proxyHostPortInvalid => '유효한 프록시 주소와 포트를 입력하세요';

  @override
  String get sortPlaylists => '재생목록 정렬';

  @override
  String get sortServerOrder => '서버 순서';

  @override
  String get sortRecentlyUpdated => '최근 업데이트';

  @override
  String get sortRecentlyCreated => '최근 생성';

  @override
  String get sortCustom => '사용자 지정 정렬';

  @override
  String get addToMediaLibrary => '미디어 라이브러리에 추가';

  @override
  String get removeFromMediaLibrary => '미디어 라이브러리에서 제거';

  @override
  String get addedToMediaLibrary => '미디어 라이브러리에 추가됨, 백그라운드에서 스캔 중...';

  @override
  String get removedFromMediaLibrary => '미디어 라이브러리에서 제거됨';

  @override
  String get indexingRemoteFolders => '원격 폴더 인덱싱 중...';

  @override
  String get remoteMediaFolders => '원격 네트워크 폴더';

  @override
  String get remoteFolderAlreadyIndexed => '해당 폴더는 이미 미디어 라이브러리에 인덱싱되어 있습니다';

  @override
  String get remoteLibraryDisconnectConfirm =>
      '이 라이브러리에서 연결을 해제할까요? 다시 열려면 재연결이 필요합니다. 재생 중인 곡에는 영향이 없습니다.';

  @override
  String get remoteLibrary => '원격 라이브러리';

  @override
  String get remoteLibraryOverview => '개요';

  @override
  String get remoteLibraryBadge => '클라우드';

  @override
  String get remoteLibraryTooltip => '원격 미디어 라이브러리 출처';

  @override
  String get remoteSourceTitle => '원격 미디어 소스';

  @override
  String get remoteServer => '서버';

  @override
  String get remoteChannel => '채널 유형';

  @override
  String get remoteFolder => '원격 폴더';

  @override
  String get remoteFilePath => '원격 경로';

  @override
  String get copyPath => '경로 복사';

  @override
  String get pathCopied => '경로가 클립보드에 복사되었습니다';

  @override
  String get viewInRemoteFolder => '네트워크 폴더에서 보기';

  @override
  String get remoteServerNotFound => '연결된 미디어 서버를 찾을 수 없습니다';

  @override
  String get visualizerCapDropSpeed => '캡 낙하 속도';

  @override
  String get desktopLyrics => '데스크톱 가사';

  @override
  String get enableDesktopLyrics => '데스크톱 가사 활성화';

  @override
  String get enableDesktopLyricsDescription => '바탕화면에 항상 위에 표시되는 반투명 플로팅 가사 표시';

  @override
  String get desktopLyricsWaylandPinHint =>
      'Wayland 제한으로 인해 창을 자동으로 항상 위에 고정할 수 없습니다. Alt+Space를 눌러 창 메뉴를 열거나, 우클릭 메뉴 또는 시스템 창 설정에서 \'항상 위에 표시\'를 수동으로 활성화하세요.';

  @override
  String get lockDesktopLyrics => '가사 위치 잠금';

  @override
  String get lockDesktopLyricsDescription =>
      '가사 창 위치를 고정하여 드래그를 비활성화합니다. 마우스를 올리면 컨트롤이 표시됩니다';

  @override
  String get desktopLyricsShowTranslation => '번역 / 2줄 가사 표시';

  @override
  String get desktopLyricsShowTranslationDescription =>
      '현재 곡에 번역이 있는 경우 데스크톱 가사에 두 줄로 동시에 표시합니다';

  @override
  String get desktopLyricsShowBackground => '항상 어두운 배경 표시';

  @override
  String get desktopLyricsShowBackgroundDescription =>
      '데스크톱 가사 아래에 반투명 캡슐 배경을 항상 표시하여 밝은 배경화면에서의 가독성을 높입니다';

  @override
  String desktopLyricsFontSize(int size) {
    return '가사 글꼴 크기 ($size px)';
  }

  @override
  String get noTranslationAiPrompt => '현재 곡에 번역이 없습니다. AI를 사용하여 번역을 생성하시겠습니까?';

  @override
  String get noKaraokeAiPrompt =>
      '현재 곡에 단어별 가사가 없습니다. AI를 사용하여 단어별/노래방 가사로 변환하시겠습니까?';

  @override
  String get wordByWordLyricsEnabled => '단어별 가사가 활성화되었습니다';

  @override
  String get wordByWordLyricsDisabled => '단어별 가사가 비활성화되었습니다';

  @override
  String get ignoreSslDescription => '자체 서명 또는 내부 SSL 인증서용';

  @override
  String get copyCoverFailed => '커버 복사 실패';

  @override
  String get folderIsEmpty => '폴더가 비어 있습니다';

  @override
  String get openDesktopLyrics => '데스크톱 가사 열기';

  @override
  String get closeDesktopLyrics => '데스크톱 가사 닫기';

  @override
  String get unlockDesktopLyrics => '데스크톱 가사 잠금 해제 (드래그 가능)';

  @override
  String get lockDesktopLyricsTray => '데스크톱 가사 잠금 (위치 고정)';

  @override
  String get msStoreLaunchFailed =>
      'Microsoft Store를 실행하지 못했습니다. 스토어에서 검색하여 구매해 주세요.';

  @override
  String get storeConnectFailed =>
      '앱 스토어에 연결하여 상품 정보를 가져올 수 없습니다. 네트워크를 확인한 후 다시 시도해 주세요.';

  @override
  String get msStoreSyncSuccess => 'Microsoft Store 구매 및 라이선스 상태가 동기화되었습니다';

  @override
  String get allProFeaturesUnlocked =>
      '현재 버전에서는 교환이 필요하지 않습니다. 모든 Pro 기능이 완전히 잠금 해제되었습니다.';

  @override
  String get cannotConnectToMediaServer =>
      '미디어 라이브러리 서버에 연결할 수 없습니다. 서비스가 실행 중인지 확인하세요.';

  @override
  String get playQueue => '재생 대기열';

  @override
  String get clearPlaybackQueue => '재생 대기열 비우기';

  @override
  String get confirmClearPlaybackQueue => '현재 대기열의 모든 곡을 비우시겠습니까?';

  @override
  String get exitMultiSelect => '다중 선택 종료';

  @override
  String selectedItemsCount(Object count) {
    return '$count개 선택됨';
  }

  @override
  String removeFromQueueWithCount(Object count) {
    return '대기열에서 제거 ($count곡)';
  }

  @override
  String get cancelSelection => '선택 취소';

  @override
  String get multiSelect => '다중 선택';

  @override
  String get create => '생성';

  @override
  String get moreOptions => '추가 옵션';

  @override
  String get detachToStandaloneWindow => '독립 창으로 분리';

  @override
  String get closeDrawer => '서랍 닫기';

  @override
  String get queueEmptyDragHint => '라이브러리, 폴더 또는 재생목록에서\n곡을 이곳으로 드래그할 수 있습니다';

  @override
  String get appendToQueueEnd => '대기열 끝에 추가';

  @override
  String addedSongsToQueueEnd(Object count) {
    return '$count곡을 대기열 끝에 추가했습니다';
  }

  @override
  String playlistSongsCleared(Object name) {
    return '「$name」을(를) 비웠습니다';
  }

  @override
  String playlistDeletedWithName(Object name) {
    return '재생목록 「$name」을(를) 삭제했습니다';
  }

  @override
  String get clearSongs => '곡 비우기';

  @override
  String get playlistEmptyDragHint => '라이브러리에서 곡을 드래그하거나\n로컬 오디오 파일을 직접 드래그하세요';

  @override
  String get standaloneQueueWindowTitle => '재생 대기열 및 재생목록 - Vynody';

  @override
  String get standaloneQueueManagerTitle => '재생 대기열 - Vynody';

  @override
  String get dockBackToMainWindow => '기본 창으로 다시 도킹';

  @override
  String get unpin => '고정 해제';

  @override
  String get playNow => '지금 재생';

  @override
  String get standalonePlaylistDragHint => '로컬 오디오 파일을 직접 드래그하여 추가하세요';

  @override
  String get standaloneQueueDragHint => '라이브러리, 폴더 또는 외부에서 곡을 이곳으로 드래그하세요';

  @override
  String get closeStandaloneQueue => '독립 재생 대기열 닫기';

  @override
  String get collapsePlayQueue => '재생 대기열 접기';

  @override
  String get expandPlayQueue => '재생 대기열 펼치기';

  @override
  String get enableLyricsTranslation => '가사 번역 켜기';

  @override
  String get disableLyricsTranslation => '가사 번역 끄기';

  @override
  String get generateLyricsTranslation => '가사 번역 생성';

  @override
  String get enableWordByWordLyrics => '단어별 가사 켜기';

  @override
  String get disableWordByWordLyrics => '단어별 가사 끄기';

  @override
  String get generateWordByWordLyrics => '단어별 가사 생성';

  @override
  String get lyricsTranslationEnabled => '가사 번역이 켜졌습니다';

  @override
  String get lyricsTranslationDisabled => '가사 번역이 꺼졌습니다';

  @override
  String get enableDescending => '내림차순 활성화';

  @override
  String get currentlyDescending => '현재 내림차순 정렬됨';

  @override
  String get currentlyAscending => '현재 오름차순 정렬됨';

  @override
  String get librarySourceFilterTitle => '라이브러리 소스 필터';

  @override
  String get librarySourceAll => '모든 음악';

  @override
  String get librarySourceAllDescription => '로컬 및 색인된 모든 원격 음악을 포함합니다';

  @override
  String get librarySourceLocalOnly => '로컬 기기만';

  @override
  String get librarySourceLocalOnlyDescription => '이 기기에 저장된 음악만 표시합니다';

  @override
  String get librarySourceIndexedRemote => '색인된 원격 서버';

  @override
  String get visualizerStyle => '스펙트럼 스타일';

  @override
  String get visualizerStyleBars => '클래식 바';

  @override
  String get visualizerStyleSmoothWave => '부드러운 파형';

  @override
  String get visualizerStyleFloatingBars => '플로팅 캡';

  @override
  String get visualizerStyleRadial => '방사형 원형';

  @override
  String get visualizerStyleMatrix => '네온 매트릭스';

  @override
  String get visualizerStyleMirroredWave => '대칭 미러 파형';

  @override
  String get replaceButton => '버튼 변경';

  @override
  String selectedArtistsWithTotalSongs(Object artistCount, Object songCount) {
    return '$artistCount명의 아티스트 선택됨 ($songCount곡)';
  }

  @override
  String get jellyfinAlbum => 'Jellyfin 앨범';

  @override
  String get navidromeAlbum => 'Navidrome 앨범';

  @override
  String get jellyfinArtist => 'Jellyfin 아티스트';

  @override
  String get navidromeArtist => 'Navidrome 아티스트';

  @override
  String get jellyfinPlaylist => 'Jellyfin 재생목록';

  @override
  String get navidromePlaylist => 'Navidrome 재생목록';

  @override
  String get unknownPlaylist => '알 수 없는 재생목록';

  @override
  String get loadingServerPlaylists => '서버 재생목록 로드 중...';

  @override
  String get jellyfinMediaDeletionPermissionHint =>
      ' (Jellyfin 사용자에게 \"미디어 삭제 허용\" 권한이 있는지 확인하세요)';

  @override
  String get trialResetDialogTitle => '체험 기간 재설정 완료';

  @override
  String trialResetDialogSubtitle(Object days) {
    return '$days일간의 Pro 무료 체험이 다시 시작되었습니다';
  }

  @override
  String trialResetDialogMessage(Object days) {
    return '이전 버전의 오류로 인해 $days일간의 Pro 무료 체험 기간이 새로 재설정되었습니다. 모든 프리미엄 기능을 다시 이용하실 수 있습니다. 이용해 주셔서 감사합니다!';
  }

  @override
  String get trialResetDialogButton => '체험 시작';

  @override
  String get eqClippingWarning => '음량이 너무 큽니다. 클리핑(음 왜곡)을 방지하려면 프리앰프 게인을 낮추세요.';

  @override
  String get eqAutoPreamp => '자동 감쇠';

  @override
  String get eqAutoPreampTooltip => '클리핑을 방지하기 위해 프리앰프 게인을 자동으로 낮춥니다';

  @override
  String get lyricsTimelineTitle => '가사 타임라인';

  @override
  String lyricsTimelineSubtitle(int count) {
    return '최대 최근 $count개의 수정 스냅샷을 보관하여 언제든 비교하고 복원할 수 있습니다';
  }

  @override
  String get lyricsTimelineMaxHistoryLabel => '가사 타임라인 기록 한도';

  @override
  String get lyricsTimelineMaxHistoryDescription =>
      '곡당 보관할 최대 수정 내역 버전 수 (최대 50개)';

  @override
  String lyricsTimelineMaxHistoryCountOption(int count) {
    return '$count개';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionDefault(int count) {
    return '$count개 (기본값)';
  }

  @override
  String lyricsTimelineMaxHistoryCountOptionMax(int count) {
    return '$count개 (최대)';
  }

  @override
  String get restoreThisVersion => '이 버전 복원';

  @override
  String get noTimelineHistory => '수정 내역이 없습니다';

  @override
  String get noTimelineHistoryHint =>
      '가사 편집, 타임라인 조정 또는 가사 가져오기 시 수정 스냅샷이 여기에 자동으로 기록됩니다';

  @override
  String get currentVersion => '현재 버전';

  @override
  String get timelineActionManualEdit => '수동 편집';

  @override
  String get timelineActionTimelineAdjust => '타임라인 조정';

  @override
  String get timelineActionOnlineMatch => '온라인 매칭';

  @override
  String get timelineActionImportFile => '파일 가져오기';

  @override
  String get timelineActionAiGenerate => 'AI 생성';

  @override
  String get timelineActionInitial => '초기 가사';

  @override
  String get timelineActionRestore => '버전 롤백';

  @override
  String get lyricsRestoredSuccess => '가사를 성공적으로 복원했습니다';

  @override
  String get genres => '장르';

  @override
  String get viewGenreDetails => '장르 상세 보기';

  @override
  String get copyGenreName => '장르 이름 복사';

  @override
  String selectedGenresWithTotalSongs(Object genreCount, Object songCount) {
    return '$genreCount개 장르 선택됨 ($songCount곡)';
  }

  @override
  String get viewYearDetails => '연도 상세 보기';

  @override
  String get copyYearName => '연도 복사';

  @override
  String get years => '연도';

  @override
  String get unknownYear => '알 수 없는 연도';

  @override
  String selectedYearsWithTotalSongs(Object yearCount, Object songCount) {
    return '$yearCount개 연도 선택됨 ($songCount곡)';
  }

  @override
  String get ratedSongs => '평가됨';

  @override
  String get thisWeekTop => '이번 주 인기곡';

  @override
  String get thisWeekTopSubtitle => '지난 7일 동안 가장 많이 재생된 곡';

  @override
  String get thisWeekTopAlbumsSubtitle => '지난 7일 동안 가장 많이 재생된 앨범';

  @override
  String get timeMachine => '타임머신';

  @override
  String get timeMachineSubtitle => '한동안 듣지 않은 이전 즐겨찾기를 다시 만나보세요';

  @override
  String get timeMachineSongsSubtitle => '한동안 듣지 않은 이전 즐겨찾기 곡을 다시 만나보세요';

  @override
  String get emptyTimeMachineSongs => '다시 돌아볼 이전 즐겨찾기 곡이 아직 없습니다';

  @override
  String get topRated => '최고 평점';

  @override
  String get topRatedSubtitle => '4~5성 컬렉션';

  @override
  String get emptyTimeMachine => '다시 돌아볼 이전 즐겨찾기가 아직 없습니다';

  @override
  String get emptyTopRated => '아직 4~5성 평가를 받은 곡이 없습니다';

  @override
  String get emptyThisWeekTop => '이번 주 재생 기록이 없습니다';

  @override
  String get quickEntries => '빠른 실행';

  @override
  String get viewAll => '모두 보기';

  @override
  String get ratedSongsSubtitle => '라이브러리의 모든 평가된 곡';

  @override
  String get emptyRatedSongs => '아직 평가된 곡이 없습니다';

  @override
  String get sortRating => '평점';

  @override
  String get sortSongTitle => '곡 제목';

  @override
  String get sortArtist => '아티스트';

  @override
  String get sortByName => '이름';

  @override
  String get sortAlbumCount => '앨범 수';

  @override
  String get allStars => '모든 별점';

  @override
  String get homeTab => '라이브러리';

  @override
  String get allPlaylists => '모든 재생목록';

  @override
  String get viewPlaylistDetails => '재생목록 세부정보 보기';

  @override
  String get lastFmSectionTitle => 'Last.fm';

  @override
  String get lastFmSectionDescription => '재생 중인 곡을 Last.fm 계정에 기록합니다.';

  @override
  String get lastFmScrobblingEnabledTitle => '스크로블 사용';

  @override
  String get lastFmScrobblingEnabledDescription =>
      '재생 시간이 기준을 넘으면 자동으로 Last.fm에 기록합니다.';

  @override
  String get lastFmScrobbleRemoteTitle => '원격 라이브러리 포함';

  @override
  String get lastFmScrobbleRemoteDescription =>
      'Subsonic, Jellyfin, WebDAV, SMB의 곡도 기록합니다. 서버에서 이미 Last.fm과 연동되어 있다면 중복 기록이 생깁니다.';

  @override
  String get lastFmAccountTitle => '계정';

  @override
  String get lastFmNotConnected => '연결되지 않음';

  @override
  String lastFmConnectedAs(Object username) {
    return '연결됨: $username';
  }

  @override
  String get lastFmConnect => 'Last.fm 연결';

  @override
  String get lastFmCompleteAuthorization => '인증을 완료했습니다';

  @override
  String get lastFmDisconnect => '연결 해제';

  @override
  String get lastFmAuthorizationPending => '브라우저에서 인증 페이지를 열었습니다.';

  @override
  String get lastFmAuthorizationHint =>
      '브라우저에서 Last.fm에 로그인하고 Vynody를 허용한 뒤 돌아와서 \"인증을 완료했습니다\"를 누르세요.';

  @override
  String get lastFmAuthorizationSuccess => 'Last.fm에 연결되었습니다.';

  @override
  String lastFmAuthorizationFailed(Object message) {
    return '연결 실패: $message';
  }

  @override
  String get lastFmOpenAuthorizationPage => '인증 페이지 다시 열기';

  @override
  String lastFmLastScrobble(Object time) {
    return '마지막 전송 성공: $time';
  }

  @override
  String get lastFmNeverScrobbled => '아직 전송된 기록이 없습니다';

  @override
  String lastFmPendingCount(Object count) {
    return '$count개 전송 대기 중';
  }

  @override
  String get lastFmCredentialsMissing =>
      '이 빌드에는 Last.fm 자격 증명이 없어 스크로블을 사용할 수 없습니다.';

  @override
  String lanSyncLyricsReceived(int added, int updated, int skipped) {
    return '가사 동기화 완료: 추가 $added곡, 업데이트 $updated곡, 건너뜀 $skipped곡';
  }

  @override
  String lanSyncLyricsSent(int count) {
    return '가사 전송 완료: $count곡';
  }

  @override
  String lanSyncLyricsSyncResult(
    int matched,
    int added,
    int updated,
    int skipped,
  ) {
    return '동기화 완료: 일치 $matched곡, 추가 $added곡, 업데이트 $updated곡, 건너뜀 $skipped곡';
  }

  @override
  String lanSyncPlaylistsReceived(int playlists, int songs) {
    return '재생목록 $playlists개, $songs곡을 받았습니다';
  }

  @override
  String lanSyncPlaylistsReceivedPartial(
    int playlists,
    int songs,
    int missing,
  ) {
    return '재생목록 $playlists개, $songs곡을 받았습니다 ($missing곡 일치 없음)';
  }

  @override
  String lanSyncPlaylistsSent(int playlists, int songs) {
    return '재생목록 $playlists개, $songs곡을 보냈습니다';
  }

  @override
  String lanSyncErrorStatus(int status) {
    return '상대 기기에서 오류가 발생했습니다 (HTTP $status)';
  }

  @override
  String get lanSyncErrorTimeout => '연결 시간이 초과되었습니다. 두 기기가 같은 네트워크에 있는지 확인하세요.';

  @override
  String get lanSyncErrorNetwork => '기기에 연결할 수 없습니다';

  @override
  String lanSyncPlaylistsAmbiguous(int count) {
    return '$count곡은 후보가 여러 개여서 가장 가능성 높은 항목을 사용했습니다';
  }

  @override
  String get lanSyncErrorBusy => '이 기기와의 동기화가 아직 진행 중입니다';

  @override
  String get lanSyncErrorSessionExpired => '전송 세션이 만료되었습니다. 다시 시도하세요.';

  @override
  String get lanSyncProgressPreparing => '동기화할 내용을 준비하는 중…';

  @override
  String get lanSyncProgressTransferring => '전송 중';

  @override
  String get lanSyncProgressImporting => '가져오는 중';

  @override
  String get lanSyncProgressIngesting => '라이브러리에 추가하는 중…';

  @override
  String lanSyncProgressCount(int processed, int total) {
    return '$processed/$total';
  }

  @override
  String get lanSyncCancel => '취소';

  @override
  String get lanSyncCancelling => '취소 중…';

  @override
  String get lanSyncCancelled => '동기화를 취소했습니다';

  @override
  String lanSyncSendingTo(String device) {
    return '$device(으)로 보내는 중';
  }

  @override
  String lanSyncReceivingFrom(String device) {
    return '$device에서 받는 중';
  }

  @override
  String get lanSyncResultTitle => '동기화 완료';

  @override
  String get lanSyncResultPlaylists => '재생목록';

  @override
  String get lanSyncResultAdded => '추가';

  @override
  String get lanSyncResultUpdated => '업데이트';

  @override
  String get lanSyncResultSkipped => '건너뜀';

  @override
  String get lanSyncResultMissing => '일치 없음';

  @override
  String get lanSyncResultAmbiguous => '후보 여러 개';

  @override
  String lanSyncResultMoreSamples(int count) {
    return '$count개 더…';
  }

  @override
  String get lanSyncViewDetails => '자세히 보기';

  @override
  String get lanSyncLastSync => '마지막 동기화';

  @override
  String get lanSyncLastSyncNever => '이 기기는 아직 동기화한 적이 없습니다';

  @override
  String get animationsAndEffectsGroup => '애니메이션 및 효과';

  @override
  String get playingIndicatorAnimation => '재생 중 아이콘 애니메이션';

  @override
  String get playingIndicatorAnimationDescription =>
      '끄면 현재 곡에 애니메이션 이퀄라이저 대신 정지된 일시정지/재생 아이콘이 표시됩니다.';

  @override
  String get miniPlayerSpectrum => '미니 플레이어 스펙트럼';

  @override
  String get miniPlayerSpectrumDescription =>
      '끄면 플로팅 독 미니 플레이어 뒤의 FFT 스펙트럼이 숨겨집니다.';

  @override
  String get blurEffect => '반투명 유리 및 블러 효과';

  @override
  String get blurEffectDescription =>
      '독, 대화상자 및 플로팅 시트에 블러 효과를 사용합니다. 끄면 GPU 렌더링 부하가 줄어들고 부드러움이 향상됩니다.';

  @override
  String get lyricsBlurEffect => '가사 블러 효과';

  @override
  String get lyricsBlurEffectDescription =>
      '가사 모드의 비포커스 라인에 가우시안 블러를 적용합니다. 끄면 전개 및 스크롤 프레임 속도가 향상됩니다.';

  @override
  String get searchResultsCurrentFolder => '현재 폴더 및 하위 폴더';

  @override
  String get searchResultsGlobal => '전체 검색 결과';

  @override
  String get searchResultsFolders => '일치하는 폴더';

  @override
  String get searchResultsSongs => '일치하는 노래';

  @override
  String get remoteSearchCachedTitle => '캐시된 항목';

  @override
  String get remoteSearchDeepAction => '원격 서버에서 정밀 검색';

  @override
  String get remoteSearchDeepSearching => '원격 디렉토리 정밀 검색 중...';

  @override
  String get remoteSearchDeepStop => '검색 중지';

  @override
  String get remoteSearchDeepCompleted => '정밀 검색 완료';

  @override
  String get searchFolderHint => '노래 또는 폴더 검색...';

  @override
  String get spatialAudio => '공간 음향';

  @override
  String get spatialAudioOff => '끔';

  @override
  String get spatialAudioConcertHall => '콘서트홀';

  @override
  String get spatialAudioNaturalEcho => '부드러운 에코';

  @override
  String get spatialAudioOffDescription => '공간 잔향 없이 원음 그대로 재생';

  @override
  String get spatialAudioConcertHallDescription => '넓고 입체적인 콘서트홀 사운드 스테이지 구현';

  @override
  String get spatialAudioNaturalEchoDescription =>
      '원음의 디테일을 유지하면서 은은하고 자연스러운 잔향 적용';

  @override
  String get proFeatureUsbAudioExclusiveTitle => 'USB DAC 독점 모드';

  @override
  String get proFeatureUsbAudioExclusiveDesc =>
      'Android 시스템 오디오 리샘플링을 우회하여 외장 USB DAC로 원음 PCM을 직접 출력합니다';

  @override
  String get androidUsbAudioTitle => 'USB 오디오 출력';

  @override
  String get androidUsbAudioDescription =>
      'Android 시스템 믹서를 우회하여 외장 USB DAC로 직접 출력합니다. 독점 모드가 활성화된 동안 다른 앱의 소리는 음소거됩니다.';

  @override
  String get androidUsbExclusiveModeTitle => 'USB 독점 모드';

  @override
  String get androidUsbExclusiveModeDescription =>
      '연결된 USB DAC를 독점 제어하여 비트 퍼펙트 하드웨어 출력을 제공합니다';

  @override
  String get androidUsbDeviceTitle => 'USB 오디오 장치';

  @override
  String get androidUsbNoDeviceDetected =>
      '연결된 USB 오디오 장치가 없습니다. USB DAC를 연결한 후 새로고침하세요.';

  @override
  String get androidUsbRefreshDevices => '장치 새로고침';

  @override
  String get androidUsbExclusiveDetachedNotice =>
      'USB 오디오 장치 연결이 해제되어 시스템 오디오 출력으로 복원되었습니다.';

  @override
  String get androidUsbExclusiveBadgeTooltip =>
      'USB 독점 모드가 활성화되었습니다 (탭하여 오디오 설정 열기)';

  @override
  String get androidUsbExclusiveEffectsDisabledBanner =>
      'USB DAC 독점 모드(비트 퍼펙트)가 활성화되어 음향 효과 및 재생 속도 조절이 비활성화되었습니다.';

  @override
  String get androidUsbExclusiveEffectsDisabledStatus =>
      'USB DAC 독점 모드에서 사용할 수 없음';

  @override
  String get androidUsbExclusiveFadeDisabledHint =>
      'USB DAC 독점 모드에서는 오디오 페이드 효과가 자동으로 비활성화됩니다';

  @override
  String get applyCoverToDirectorySongs => '같은 폴더의 모든 곡에 커버 적용';

  @override
  String applyCoverToDirectoryEligibleHint(Object album, Object count) {
    return '이 폴더의 $count곡이 \"$album\" 앨범으로 일치하며 커버만 업데이트됩니다';
  }

  @override
  String get applyCoverToDirectoryExternalHint =>
      '외부에서 열었거나 라이브러리에 없는 곡에는 사용할 수 없습니다';

  @override
  String get applyCoverToDirectorySingleTrackHint => '같은 폴더에 다른 곡이 없습니다';

  @override
  String get applyCoverToDirectoryAlbumMismatchHint =>
      '같은 폴더의 곡들의 앨범 이름이 다르거나 비어 있어 비활성화되었습니다';

  @override
  String tagCompletionSuccessWithDirectoryCover(Object count) {
    return '태그가 완성되어 저장되었으며 폴더 내 $count곡에 커버를 적용했습니다';
  }

  @override
  String get smbShareLabel => '공유 폴더 / Share (선택 사항)';

  @override
  String get smbShareHint => '예: music (비워 두면 공유 목록 탐색)';

  @override
  String get smbDomainLabel => '작업 그룹 / 도메인 (선택 사항)';

  @override
  String get detectedSharesHint => '다음 공유 폴더가 감지되었습니다 (탭하여 입력):';

  @override
  String get noDirectoriesAddedTitle => '아직 추가된 폴더가 없습니다';

  @override
  String get noDirectoriesAddedDesc =>
      '아직 음악 루트 폴더를 추가하지 않았습니다. 먼저 앱으로 들어가 나중에 추가할까요?';

  @override
  String get exploreAppFirst => '먼저 둘러보기';

  @override
  String get selectFoldersToScan => '스캔할 음악 폴더 선택';

  @override
  String get noRootFoldersSelected => '선택된 루트 폴더가 없습니다';

  @override
  String get tapAddFolderTip => '아래 버튼을 눌러 로컬 음악 폴더를 추가하세요';

  @override
  String get addFolder => '로컬 폴더';

  @override
  String get saveAndScan => '저장 및 스캔';

  @override
  String get filterBySource => '소스별 필터링';

  @override
  String get collapsePlaybackTip => '아래로 당기거나 탭하여 접기';

  @override
  String get collapsePlayback => '재생 화면 접기';

  @override
  String get loadingPlaylistTracks => '재생목록 트랙 불러오는 중...';

  @override
  String get loadingRemoteLibrary => '원격 라이브러리 불러오는 중...';

  @override
  String get noIndexedRemoteFolders => '인덱싱된 원격 폴더가 없습니다';

  @override
  String get noIndexedRemoteFoldersDesc =>
      'SMB / WebDAV 브라우저에서 폴더를 우클릭하거나 다중 선택하여 미디어 라이브러리에 추가할 수 있습니다.';

  @override
  String get miniMode => '미니 모드';

  @override
  String errorLoadingServers(String error) {
    return '서버를 불러오는 중 오류 발생: $error';
  }

  @override
  String userLabel(String username) {
    return '사용자: $username';
  }

  @override
  String get anonymousUser => '익명';

  @override
  String get transcodeBitrateRaw => '원본 (트랜스코딩 안 함)';

  @override
  String get transcodeBitrate320 => '320 kbps (고음질)';

  @override
  String get transcodeBitrate192 => '192 kbps (표준)';

  @override
  String get transcodeBitrate128 => '128 kbps (저대역폭)';

  @override
  String songsFoundCount(int count) {
    return '발견된 곡: $count';
  }

  @override
  String autoDetectedPath(String path) {
    return '자동 감지된 경로: $path';
  }

  @override
  String get directoryNotSelected => '선택되지 않음';

  @override
  String errorWithDetails(String error) {
    return '오류: $error';
  }

  @override
  String get renamePlaylistFailed => '재생목록 이름 변경 실패';

  @override
  String get emptyParen => '(비어 있음)';

  @override
  String lyricsLinesCount(int count) {
    return '$count줄';
  }

  @override
  String timelineOffsetMs(String offset) {
    return '오프셋: ${offset}ms';
  }

  @override
  String get smbConnectedNoShares => '연결에 성공했지만 공유 폴더를 찾을 수 없습니다.';

  @override
  String smbConnectedFoundShares(int count) {
    return '연결 성공! $count개의 공유 폴더를 찾았습니다.';
  }

  @override
  String get loudnessNormalizationGroup => '라우드니스 정규화';

  @override
  String get loudnessNormalizationTitle => '트랙 음량 자동 정규화';

  @override
  String get loudnessNormalizationDescription =>
      'ITU-R BS.1770 / ReplayGain 표준에 따라 트랙별 재생 음량을 자동으로 조절하여 곡 전환 시 음량 차이를 줄입니다.';

  @override
  String get loudnessNormalizationModeLabel => '정규화 모드';

  @override
  String get loudnessModeTrack => '트랙별';

  @override
  String get loudnessModeAlbum => '앨범별';

  @override
  String get loudnessTargetLufsLabel => '목표 라우드니스';

  @override
  String get loudnessClippingProtectionTitle => '트루 피크 클리핑 방지';

  @override
  String get loudnessClippingProtectionDescription =>
      '측정된 트루 피크를 기준으로 양의 게인 상한을 -1.0 dBTP로 제한하여 왜곡을 방지합니다.';

  @override
  String get loudnessMultithreadedAnalysisTitle => '멀티스레드 분석';

  @override
  String get loudnessMultithreadedAnalysisDescription =>
      'CPU 코어 수에 따라 여러 작업 스레드를 자동으로 사용하여 음량 분석 속도를 높입니다. CPU 사용량과 디스크 I/O가 증가할 수 있습니다.';

  @override
  String get loudnessBackfillButton => '누락된 라우드니스 데이터 분석';

  @override
  String get loudnessBackfillStopButton => '분석 중지';

  @override
  String get loudnessBackfillStopping => '중지하는 중...';

  @override
  String loudnessBackfillProgress(int analyzed, int total) {
    return '라우드니스 데이터 준비됨: $analyzed / $total 로컬 트랙';
  }

  @override
  String loudnessBackfillRunningDetail(String name, int completed) {
    return '분석 중: $name ($completed곡 완료)';
  }

  @override
  String loudnessBackfillFailedSummary(int failed) {
    return '파일이 없거나 디코딩할 수 없어 로컬 트랙 $failed곡을 건너뛰었습니다';
  }

  @override
  String loudnessBackfillLastError(String error) {
    return '최근 오류: $error';
  }

  @override
  String loudnessBackfillRetryFailedButton(int count) {
    return '실패한 항목 재시도 ($count)';
  }

  @override
  String get serverTypeMediaLibrary => '미디어 라이브러리';

  @override
  String get serverTypeRemoteDirectory => '원격 디렉터리';

  @override
  String serverTypeMismatchWarning(String detectedType, String selectedType) {
    return '감지된 서버는 $detectedType이지만 현재 $selectedType이(가) 선택되어 있습니다.';
  }

  @override
  String switchToServerType(String type) {
    return '$type(으)로 전환';
  }

  @override
  String cueFilesSectionTitle(int count) {
    return 'CUE 시트 ($count)';
  }

  @override
  String get cueParseAction => '분석';

  @override
  String get cueDialogTitle => 'CUE 분석 및 분할';

  @override
  String get cueTextEncoding => '텍스트 인코딩';

  @override
  String get cueEncodingAuto => '자동 감지';

  @override
  String cueDetectedEncodingHint(String encoding) {
    return '감지됨: $encoding';
  }

  @override
  String get cueSourceAudio => '원본 오디오';

  @override
  String get cueSourceAudioMissing => '일치하는 오디오 파일을 찾을 수 없습니다';

  @override
  String cueSourceAudioFallbackHint(String fileName) {
    return '동일 파일명으로 매칭됨: $fileName';
  }

  @override
  String get cueSelectSourceAudio => '오디오 파일 선택';

  @override
  String cueTracksSelected(int selected, int total) {
    return '$selected / $total개 트랙 선택됨';
  }

  @override
  String get cueSelectAllTracks => '모두 선택';

  @override
  String get cueDeselectAllTracks => '모두 선택 해제';

  @override
  String get cueEditTrackTooltip => '트랙 정보 편집';

  @override
  String get cueCreateAlbumSubfolder => '앨범 하위 폴더 생성';

  @override
  String get cueCopyCoverArt => '앨범 아트워크 유지';

  @override
  String get cueKeepOriginalHint =>
      '원본 CUE 시트와 오디오 파일은 수정되거나 삭제되지 않고 그대로 보존됩니다.';

  @override
  String get cueStartSplit => '분할 시작';

  @override
  String cueSplittingProgress(int current, int total) {
    return '분할 중 $current/$total';
  }

  @override
  String cueSplitCompleted(int count) {
    return '분할 완료: $count개 트랙 내보냄';
  }

  @override
  String cueSplitCompletedWithFailures(int success, int failed) {
    return '$success개 트랙 내보냄, $failed개 실패';
  }

  @override
  String cueSplitCancelled(int count) {
    return '분할 취소됨 ($count개 내보냄)';
  }

  @override
  String get cueNoTracksFound => '이 CUE 시트에서 유효한 오디오 트랙을 찾을 수 없습니다';

  @override
  String get cueLoadFailed => 'CUE 파일을 읽거나 분석하지 못했습니다';

  @override
  String get cueUnknownAlbum => '알 수 없는 앨범';

  @override
  String get cueUnknownArtist => '알 수 없는 아티스트';

  @override
  String get autoCheckUpdatesTitle => '시작 시 업데이트 자동 확인';

  @override
  String get autoCheckUpdatesDescription => '로컬 재생을 방해하지 않고 새 버전을 조용히 확인합니다';

  @override
  String get ignoreThisVersion => '이 버전 무시';

  @override
  String get viewUpdate => '보기';

  @override
  String updateAvailableToast(String version) {
    return '새 버전 v$version 사용 가능';
  }

  @override
  String updateAvailableBannerSubtitle(String currentVersion) {
    return '현재 버전 v$currentVersion. 릴리스 페이지에서 최신 버전을 다운로드할 수 있습니다.';
  }

  @override
  String get includePrereleaseUpdatesTitle => '베타 업데이트 받기';

  @override
  String get includePrereleaseUpdatesDescription =>
      '정식 출시 전의 새 기능을 미리 체험할 수 있으며, 다소 불안정할 수 있습니다.';

  @override
  String get enablePrereleaseDialogTitle => '베타 업데이트 채널 활성화';

  @override
  String get enablePrereleaseDialogContent =>
      '베타 버전에는 아직 검증 중인 새 기능과 변경 사항이 포함되어 있어 예기치 않은 문제가 발생할 수 있습니다. 또한 로컬 데이터베이스 구조가 업그레이드된 경우 이전 안정 버전으로 직접 다운그레이드할 수 없습니다. 베타 업데이트를 받으시겠습니까?';

  @override
  String get enablePrereleaseConfirm => '활성화';

  @override
  String get disablePrereleaseReturnToStableHint =>
      '베타 업데이트가 비활성화되었습니다. 더 높은 버전의 안정 버전이 출시되면 자동으로 안정 채널로 복귀합니다.';

  @override
  String get betaReleaseBadge => '베타';

  @override
  String betaUpdateAvailableToast(String version) {
    return '새 베타 버전 v$version 사용 가능';
  }

  @override
  String discNumberLabel(int number) {
    return '디스크 $number';
  }

  @override
  String discNumberLabelWithTotal(int number, int total) {
    return '디스크 $number/$total';
  }

  @override
  String get cloudBackupSectionTitle => '클라우드 백업';

  @override
  String get cloudBackupDescription => '설정, 가사, 재생목록을 나의 클라우드 폴더에 백업합니다.';

  @override
  String get cloudBackupStatusTitle => '백업 상태';

  @override
  String get cloudBackupNoTargetTitle => '백업 대상이 설정되지 않음';

  @override
  String get cloudBackupNoTargetSubtitle =>
      'WebDAV 또는 SMB 대상을 추가하면 백업을 시작할 수 있습니다.';

  @override
  String cloudBackupLastBackup(String time, String target) {
    return '마지막 백업: $time · $target';
  }

  @override
  String cloudBackupLastSummary(int settings, int lyrics, int playlists) {
    return '설정 $settings개 · 가사 $lyrics개 · 재생목록 $playlists개';
  }

  @override
  String get cloudBackupNeverBackedUp => '현재 대상에 아직 백업이 없습니다';

  @override
  String get cloudBackupBackupNow => '지금 백업';

  @override
  String get cloudBackupAddTarget => '백업 대상 추가';

  @override
  String get cloudBackupScopeTitle => '백업 범위';

  @override
  String get cloudBackupScopeSettings => '설정';

  @override
  String get cloudBackupScopeSettingsDesc =>
      '인터페이스, 재생, 오디오 및 가사 AI 설정; API 키와 계정 비밀번호는 제외';

  @override
  String get cloudBackupScopeLyrics => '가사';

  @override
  String get cloudBackupScopeLyricsDesc => '가사 캐시 및 번역 캐시';

  @override
  String get cloudBackupScopePlaylists => '재생목록';

  @override
  String get cloudBackupScopePlaylistsDesc =>
      '모든 재생목록과 즐겨찾기; 복원 시 메타데이터로 로컬 트랙을 맞춥니다';

  @override
  String cloudBackupSettingsCount(int count) {
    return '$count개';
  }

  @override
  String cloudBackupLyricsCount(int lyrics, int translations) {
    return '가사 $lyrics개 · 번역 $translations개';
  }

  @override
  String cloudBackupPlaylistsCount(int count) {
    return '재생목록 $count개';
  }

  @override
  String get cloudBackupTargetsTitle => '백업 대상';

  @override
  String get cloudBackupNoTargets => '아직 백업 대상이 없습니다';

  @override
  String get cloudBackupActiveTag => '현재';

  @override
  String get cloudBackupTestConnection => '연결 테스트';

  @override
  String get cloudBackupEditTarget => '편집';

  @override
  String get cloudBackupDeleteTarget => '삭제';

  @override
  String get cloudBackupDeleteTargetConfirm =>
      '이 백업 대상을 삭제할까요? 클라우드에 있는 기존 백업 파일은 삭제되지 않습니다.';

  @override
  String get cloudBackupConnectionSuccess => '연결 성공';

  @override
  String cloudBackupConnectionFailed(String error) {
    return '연결 실패: $error';
  }

  @override
  String get cloudBackupTargetTypeWebdav => 'WebDAV';

  @override
  String get cloudBackupTargetTypeSmb => 'SMB';

  @override
  String get cloudBackupTargetTypeGdrive => 'Google Drive';

  @override
  String get cloudBackupTargetTypeBaidu => '바이두 네트디스크';

  @override
  String get cloudBackupComingSoon => '곧 지원 예정';

  @override
  String get cloudBackupChooseType => '백업 대상 유형 선택';

  @override
  String get cloudBackupRestoreTitle => '클라우드에서 복원';

  @override
  String get cloudBackupRestoreDesc => '백업을 선택하고 변경 사항을 미리 보며 충돌을 처리합니다';

  @override
  String get cloudBackupHistoryTitle => '백업 기록';

  @override
  String get cloudBackupHistoryDesc => '최근 백업 결과와 크기를 확인합니다';

  @override
  String get cloudBackupChooseBackup => '복원할 백업 선택';

  @override
  String get cloudBackupRestoreEmpty => '클라우드 폴더에 아직 백업 파일이 없습니다';

  @override
  String get cloudBackupPreviewTitle => '복원 미리보기';

  @override
  String cloudBackupPreviewSource(
    String device,
    String appVersion,
    String time,
  ) {
    return '출처: $device · $appVersion · $time';
  }

  @override
  String cloudBackupPreviewSettings(int count) {
    return '설정: $count개를 기록합니다';
  }

  @override
  String cloudBackupPreviewLyrics(int added, int modified, int unchanged) {
    return '가사: 추가 $added개, 변경 $modified개, 변경 없음 $unchanged개';
  }

  @override
  String cloudBackupPreviewPlaylists(
    int count,
    int matched,
    int missing,
    int ambiguous,
  ) {
    return '재생목록: $count개; 일치하는 곡 $matched개, 미일치 $missing개, 후보 다수 $ambiguous개';
  }

  @override
  String get cloudBackupPreviewNoScope => '이 백업에는 복원할 수 있는 데이터가 없습니다';

  @override
  String get cloudBackupRestoreLyricsPolicy => '가사 충돌 처리';

  @override
  String get cloudBackupLyricsKeepLocal => '기존 로컬 가사 유지';

  @override
  String get cloudBackupLyricsPreferCloud => '백업으로 로컬 가사 덮어쓰기';

  @override
  String get cloudBackupRestorePlaylistPolicy => '동일 이름 재생목록 처리';

  @override
  String get cloudBackupPlaylistMerge => '곡 병합';

  @override
  String get cloudBackupPlaylistOverwrite => '로컬의 동일 이름 재생목록 교체';

  @override
  String get cloudBackupPlaylistCopy => '사본으로 저장';

  @override
  String get cloudBackupRestoreConfirm => '복원 시작';

  @override
  String get cloudBackupCancel => '취소';

  @override
  String get cloudBackupDone => '완료';

  @override
  String get cloudBackupProgressBackup => '백업 중…';

  @override
  String get cloudBackupProgressRestore => '복원 중…';

  @override
  String get cloudBackupProgressList => '클라우드 백업 읽는 중…';

  @override
  String get cloudBackupProgressDownload => '백업을 다운로드하고 분석하는 중…';

  @override
  String cloudBackupBackupSuccess(int settings, int lyrics, int playlists) {
    return '백업 완료: 설정 $settings개, 가사 $lyrics개, 재생목록 $playlists개';
  }

  @override
  String cloudBackupBackupFailed(String error) {
    return '백업 실패: $error';
  }

  @override
  String cloudBackupRestoreFailed(String error) {
    return '복원 실패: $error';
  }

  @override
  String get cloudBackupRestoreDoneTitle => '복원 완료';

  @override
  String cloudBackupRestoreSettingsSummary(int count) {
    return '설정 $count개 기록됨';
  }

  @override
  String cloudBackupRestoreLyricsSummary(
    int added,
    int updated,
    int unchanged,
    int translations,
  ) {
    return '가사: 추가 $added개, 업데이트 $updated개, 변경 없음 $unchanged개, 번역 $translations개 기록';
  }

  @override
  String cloudBackupRestorePlaylistsSummary(
    int created,
    int updated,
    int songsAdded,
    int missing,
    int ambiguous,
  ) {
    return '재생목록: 새로 만들기 $created개, 업데이트 $updated개, 곡 추가 $songsAdded개, 미일치 $missing개, 후보 다수 $ambiguous개';
  }

  @override
  String get cloudBackupRestartNeeded => '일부 설정은 앱을 다시 시작한 뒤 적용됩니다.';

  @override
  String get cloudBackupMissingSamples => '일치하지 않는 곡(예시)';

  @override
  String get cloudBackupAmbiguousSamples => '후보가 여러 개인 곡(예시)';

  @override
  String get cloudBackupNoScopeSelected => '백업 범위를 하나 이상 선택하세요';

  @override
  String get cloudBackupNoTargetSelected => '먼저 백업 대상을 추가하고 선택하세요';

  @override
  String get cloudBackupTargetName => '이름';

  @override
  String get cloudBackupTargetUrl => '서버 주소';

  @override
  String get cloudBackupTargetUsername => '사용자 이름';

  @override
  String get cloudBackupTargetPassword => '비밀번호';

  @override
  String get cloudBackupTargetShare => 'SMB 공유 이름';

  @override
  String get cloudBackupTargetRemoteDir => '원격 디렉터리';

  @override
  String get cloudBackupTargetIgnoreSsl => 'SSL 인증서 오류 무시';

  @override
  String get cloudBackupTargetTest => '연결 테스트';

  @override
  String get cloudBackupTargetSave => '저장';

  @override
  String get cloudBackupTargetRequired => '필수 항목을 입력하세요';

  @override
  String get cloudBackupTargetSaved => '백업 대상이 저장되었습니다';

  @override
  String get cloudBackupTargetDeleted => '백업 대상이 삭제되었습니다';

  @override
  String cloudBackupTargetTestFailed(String error) {
    return '테스트 실패: $error';
  }

  @override
  String cloudBackupRemoteFileSize(String size, String time) {
    return '$size · $time';
  }

  @override
  String get updateNow => '지금 업데이트';

  @override
  String get updateOnExit => '종료할 때 업데이트';

  @override
  String get updateRestartNow => '지금 다시 시작하고 업데이트';

  @override
  String get updateScheduled =>
      'Vynody를 종료할 때 업데이트가 설치됩니다. 트레이로 최소화하면 앱이 계속 실행됩니다.';

  @override
  String get updateUnavailable =>
      '앱에서 업데이트할 수 없습니다. GitHub Releases에서 이 버전을 다운로드하세요.';

  @override
  String get updateReady => '업데이트 다운로드 및 검증이 완료되었습니다.';

  @override
  String get updateNotes => '릴리스 노트';

  @override
  String get updateAttemptFailed =>
      '업데이트하지 못했습니다. 다시 시도하거나 GitHub Releases에서 다운로드하세요.';

  @override
  String get cloudBackupRestoreSourceFallback => '알 수 없는 기기';

  @override
  String get cloudBackupAppVersionUnknown => '알 수 없는 버전';

  @override
  String get cloudBackupTargetEditTitle => '백업 대상 편집';

  @override
  String get cloudBackupTargetAddTitle => '백업 대상 추가';

  @override
  String get cloudBackupNamePlaceholder => '예: 집의 NAS';

  @override
  String get cloudBackupUrlWebdavPlaceholder =>
      '예: http://192.168.1.10:5244/dav';

  @override
  String get cloudBackupUrlSmbPlaceholder =>
      '예: 192.168.1.10 또는 smb://192.168.1.10';

  @override
  String get cloudBackupRemoteDirPlaceholder => '예: /VynodyBackups';

  @override
  String get cloudBackupRestoreSettings => '설정 복원';

  @override
  String get cloudBackupRestoreLyrics => '가사 복원';

  @override
  String get cloudBackupRestorePlaylists => '재생목록 복원';

  @override
  String get cloudBackupDesktopOnly => '현재 데스크톱에서만 지원됩니다';

  @override
  String get cloudBackupNotConfigured => '앱 자격 증명이 설정되지 않았습니다';

  @override
  String get cloudBackupOAuthHint =>
      '\'연결 테스트\'를 누르면 시스템 브라우저가 열려 계정 인증을 진행합니다. 인증 토큰은 이 기기에 암호화되어 저장됩니다. 지금 저장한 뒤 첫 백업이나 복원 시 인증할 수도 있습니다.';

  @override
  String get aiPaletteSettingsGroup => 'AI 색상 팔레트 추천';

  @override
  String get aiPaletteModelTitle => '비전 모델';

  @override
  String get aiPaletteNotConfiguredStatus => '설정되지 않음';

  @override
  String get aiPaletteVisionModelHint =>
      '이미지 이해를 지원하는 멀티모달 모델을 선택하세요. 기존 AI 가사 제공업체 인증 정보를 재사용할 수 있습니다.';

  @override
  String get aiPaletteConfigure => '설정';

  @override
  String get aiPaletteMenuAction => 'AI 팔레트 추천';

  @override
  String get aiPaletteSuggestionTitle => 'AI 팔레트 추천';

  @override
  String get aiPaletteNoCover => '이 트랙에는 사용할 수 있는 아트워크가 없어 팔레트를 생성할 수 없습니다.';

  @override
  String get aiPaletteGenerating => '아트워크의 색상과 구도를 분석하여 다크 및 브라이트 팔레트를 구성하는 중…';

  @override
  String get aiPaletteGenerateFailed => '팔레트 추천 생성에 실패했습니다';

  @override
  String get aiPalettePreviewHint =>
      '아래 옵션을 선택해 배경을 실시간으로 미리 본 뒤, \'팔레트 적용\'을 눌러 저장하세요.';

  @override
  String get aiPaletteMeshLabel => '메시 그라데이션 (4색)';

  @override
  String get aiPaletteBlendedLandscapeLabel => '블렌디드 · 가로';

  @override
  String get aiPaletteBlendedPortraitLabel => '블렌디드 · 세로';

  @override
  String get aiPaletteApplyToSameAlbum => '같은 앨범의 트랙에도 적용';

  @override
  String get aiPaletteApplyScopeLabel => '적용 범위';

  @override
  String get aiPaletteScopeMesh => '다이나믹 메시';

  @override
  String get aiPaletteScopeBlended => '블렌디드 아트워크';

  @override
  String get aiPaletteSchemePanelAction => '색상 구성';

  @override
  String get aiPaletteSchemePanelTitle => '색상 구성';

  @override
  String get aiPaletteSchemePanelHint =>
      '각 배경 모드별로 알고리즘 추출, 사용자 지정 팔레트, 저장된 AI 팔레트를 독립적으로 선택할 수 있습니다.';

  @override
  String get paletteSchemePanelHintNoAi =>
      '배경 모드별로 알고리즘 추출 또는 수동 사용자 지정 배색을 독립적으로 선택할 수 있습니다.';

  @override
  String get aiPaletteAlgorithmSchemeTitle => '알고리즘 팔레트';

  @override
  String get aiPaletteAlgorithmSchemeDesc => '아트워크의 주요 톤과 가장자리 색상에서 자동 추출';

  @override
  String get aiPaletteAiSchemeTitle => 'AI 팔레트';

  @override
  String get aiPaletteNotGeneratedForMode => '이 모드에 대해 생성된 AI 팔레트가 아직 없습니다';

  @override
  String get aiPaletteGenerateNow => '지금 생성';

  @override
  String get aiPaletteSchemeSwitchedSuccess => '색상 구성이 업데이트되었습니다';

  @override
  String get aiPaletteToneDark => '다크';

  @override
  String get aiPaletteToneBright => '브라이트';

  @override
  String get aiPaletteToneDarkGroup => '다크 구성';

  @override
  String get aiPaletteToneBrightGroup => '브라이트 구성';

  @override
  String get aiPalettePrimaryBadge => '기본 추천';

  @override
  String get aiPaletteAlternativeBadge => '대안';

  @override
  String aiPaletteSchemeSwitchedAlbum(int count) {
    return '같은 앨범의 트랙 $count곡의 색상 구성을 업데이트했습니다';
  }

  @override
  String get aiPaletteRegenerate => '다시 생성';

  @override
  String get aiPaletteApply => '팔레트 적용';

  @override
  String get aiPaletteOverwriteConfirmTitle => '기존 AI 팔레트 있음';

  @override
  String get aiPaletteOverwriteConfirmMessage =>
      '이 아트워크에 저장된 AI 팔레트 구성이 이미 있습니다. 다시 생성하여 적용하면 기존 구성이 덮어씌워집니다. 미리 보기 후 취소하면 기존 구성이 유지됩니다.';

  @override
  String get aiPaletteViewExistingAction => '저장된 구성 보기';

  @override
  String get aiPaletteContinueGenerateAction => '계속 생성';

  @override
  String get aiPaletteAppliedSuccess => '선택한 AI 팔레트를 적용했습니다';

  @override
  String aiPaletteAppliedToAlbum(int count) {
    return '선택한 AI 팔레트를 같은 앨범의 트랙 $count곡에 적용했습니다';
  }

  @override
  String get aiPaletteResetToDefault => '기본 팔레트로 복원';

  @override
  String get aiPaletteResetSuccess => '기본 자동 추출 팔레트로 복원했습니다';

  @override
  String get aiPaletteResetFailed => '기본 팔레트로 복원하지 못했습니다. 아트워크 접근 권한을 확인하세요.';

  @override
  String get enableAiPaletteTitle => 'AI 팔레트 추천 사용';

  @override
  String get aiPaletteEnabledDescription =>
      '실험적 기능입니다. 활성화하면 재생 화면 메뉴와 배색 구성 패널에서 비전 모델로 배경 배색을 생성할 수 있습니다. 모델마다 미적 성향 차이가 크며 이미지 분석 호출 비용이 높을 수 있습니다.';

  @override
  String get whatIsAiPaletteTitle => 'AI 팔레트 추천이란?';

  @override
  String get aiPaletteIntroDescription =>
      '자동 색상 추출 결과가 아쉽다면 AI 팔레트 추천을 통해 앨범 아트워크와 가장자리 샘플 색상을 비전 모델에 전송하여, 깊고 몰입감 있는 다크 톤과 밝고 경쾌한 브라이트 톤의 메시 배경 및 가로/세로 블렌디드 아트워크 구성을 한 번에 추천받을 수 있습니다.';

  @override
  String get paletteCustomSchemeTitle => '사용자 지정 팔레트';

  @override
  String get paletteCustomSchemeDesc => '아트워크에서 색상을 추출하거나 HEX 코드를 입력해 지정';

  @override
  String get paletteCustomNotConfigured => '이 모드에 설정된 사용자 지정 팔레트가 없습니다';

  @override
  String get paletteCustomPickAction => '색상 추출';

  @override
  String get paletteCustomEditAction => '편집';

  @override
  String get paletteCustomEditorTitle => '수동 색상 선택기';

  @override
  String get paletteCustomCoverHint => '아트워크의 원하는 위치를 클릭하거나 드래그하여 색상을 추출하세요';

  @override
  String get paletteCustomNoCoverHint =>
      '이 트랙에는 아트워크가 없습니다. HEX 코드를 입력하거나 색상 휠을 사용하세요.';

  @override
  String get paletteCustomHexLabel => '16진수 색상 코드';

  @override
  String get paletteCustomHexInvalid => '6자리 16진수 색상 코드를 입력하세요 (예: #1E293B)';

  @override
  String get paletteCustomColorWheel => '색상 휠';

  @override
  String paletteCustomMeshSlot(int index) {
    return '색상 $index';
  }

  @override
  String get paletteCustomNearColor => '전면 기본색';

  @override
  String get paletteCustomFarColor => '원거리 강조색';

  @override
  String get paletteCustomConfirm => '이 팔레트 사용';

  @override
  String get syncMetadataToDeviceAction => '이 기기로 메타데이터 동기화';

  @override
  String metadataSyncDialogTitle(String deviceName) {
    return '$deviceName(으)로 메타데이터 동기화';
  }

  @override
  String get metadataSyncScopeLyrics => '가사 및 번역';

  @override
  String get metadataSyncScopePalettes => '아트워크 팔레트';

  @override
  String get metadataSyncScopeArtwork => '사용자 지정 아트워크';

  @override
  String get metadataSyncScopeVideoCover => '비디오 커버';

  @override
  String metadataSyncScopeSummary(int count, String size) {
    return '$count개 항목 · 예상 $size';
  }

  @override
  String metadataSyncScopeSummaryWithBlobs(int count, int blobs, String size) {
    return '$count개 항목 · 파일 $blobs개 · 예상 $size';
  }

  @override
  String get metadataSyncEmbeddedArtworkHint => '내장 원본 이미지 추출 포함';

  @override
  String get metadataSyncEstimatedTotal => '예상 전송 용량';

  @override
  String get metadataSyncEstimateFootnote =>
      '예상치는 로컬 후보의 상한값입니다. 실제 전송량은 대상 기기의 트랙 일치, 충돌 해결 및 중복 제거 후 더 작아집니다.';

  @override
  String get metadataSyncLegacyPeerHint =>
      '대상 기기가 구버전 동기화 프로토콜을 사용하여 팔레트, 아트워크 및 비디오 커버 동기화를 지원하지 않습니다. 가사만 동기화하도록 전환되었습니다.';

  @override
  String get metadataSyncStartAction => '동기화 시작';

  @override
  String get incomingMetadataSyncTitle => '메타데이터 동기화 요청';

  @override
  String incomingMetadataSyncFrom(String senderName, int count, String size) {
    return '$senderName에서 메타데이터 동기화를 요청했습니다 ($count개 항목, 예상 최대 $size)';
  }

  @override
  String metadataSyncConflictTitle(String deviceName, int count) {
    return '$deviceName와(과) $count개의 충돌이 있습니다';
  }

  @override
  String get metadataSyncConflictHint =>
      '항목 분류별로 처리 방식을 선택하거나 목록을 펼쳐 개별 선택하세요(선택한 항목은 로컬 데이터로 대상 기기를 덮어씁니다). 각 분류는 독립적으로 적용됩니다.';

  @override
  String metadataSyncConflictSelectedCount(int selected, int total) {
    return '덮어쓰기 $selected/$total';
  }

  @override
  String get metadataSyncStrategySmart => '스마트 병합';

  @override
  String get metadataSyncStrategyOverwriteAll => '모두 덮어쓰기';

  @override
  String get metadataSyncStrategySkipAll => '모두 건너뛰기';

  @override
  String get metadataSyncConflictSenderTime => '로컬';

  @override
  String get metadataSyncConflictLocalTime => '대상';

  @override
  String get metadataSyncConflictAbort => '동기화 중단';

  @override
  String get metadataSyncConflictContinue => '동기화 계속';

  @override
  String lanSyncMetadataReceived(int added, int updated, int skipped) {
    return '메타데이터 수신 완료: 추가 $added, 업데이트 $updated, 건너뜀 $skipped';
  }

  @override
  String lanSyncMetadataSent(int added, int updated, int skipped) {
    return '메타데이터 동기화 완료: 추가 $added, 업데이트 $updated, 건너뜀 $skipped';
  }

  @override
  String get lanSyncResultFailed => '실패';

  @override
  String lanSyncResultFailedCount(int count) {
    return '그중 $count개 항목의 전송 또는 검증 실패';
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
    return '추가 $added · 업데이트 $updated · 건너뜀 $skipped · 일치 없음 $missing · 다중 후보 $ambiguous · 실패 $failed';
  }

  @override
  String get searchSettingsHint => '설정 검색';

  @override
  String get audioTransitionGroup => '재생 전환';

  @override
  String get windowsSectionDescription =>
      '파일 연결 및 시작 메뉴 바로 가기 등 Windows 시스템 통합을 설정합니다.';

  @override
  String get windowsSystemIntegrationGroup => '시스템 통합';

  @override
  String get resetOnboardingConfirmTitle => '온보딩 초기화';

  @override
  String get resetOnboardingConfirmContent =>
      '온보딩 상태를 지우고 즉시 홈 화면으로 돌아가 환영 가이드를 다시 표시할까요?';

  @override
  String get onboardingAndGuideGroup => '가이드 및 도움말';

  @override
  String get storageSectionDescription => '원격 오디오 스트림 캐시와 로컬 파형 캐시를 관리합니다.';

  @override
  String get preloadLyricsAction => '가사 미리 불러오기';

  @override
  String get preloadLyricsShort => '가사 불러오기';

  @override
  String get preloadLyricsDialogTitle => '가사 미리 불러오기';

  @override
  String get preloadingLyrics => '가사 미리 불러오는 중';

  @override
  String get lyricsPreheatLookupPhase => '검색 중';

  @override
  String get lyricsPreheatLookupSource => '로컬 및 온라인 가사 소스';

  @override
  String get preloadLyricsUseAiFallback => '가사가 없으면 AI로 생성';

  @override
  String get preloadLyricsGenerateTranslation => '번역도 함께 생성';

  @override
  String preloadLyricsSummaryTotal(int count) {
    return '총 $count곡';
  }

  @override
  String preloadLyricsSummaryCached(int count) {
    return '캐시됨 $count곡';
  }

  @override
  String preloadLyricsSummaryMissing(int count) {
    return '대기 중 $count곡';
  }

  @override
  String get preloadLyricsSkipHint =>
      '가사 또는 해당 언어 번역이 이미 있는 곡은 자동으로 건너뜁니다. 작업은 백그라운드에서 순차 실행되며 언제든지 취소할 수 있습니다.';

  @override
  String get preloadLyricsAppendQueueHint =>
      '미리 불러오기 작업이 이미 진행 중입니다. 새 곡은 대기열에 추가됩니다.';

  @override
  String get preloadLyricsApiKeyMissingHint => '먼저 가사 설정에서 해당 모델의 API 키를 구성하세요';

  @override
  String get preloadLyricsProRequiredHint => 'AI 기능을 사용하려면 Pro로 업그레이드하세요';

  @override
  String get startPreloadLyrics => '미리 불러오기 시작';

  @override
  String preloadLyricsCompletedSummary(
    int fetched,
    int generated,
    int translated,
    int skipped,
    int failed,
  ) {
    return '가사 미리 불러오기 완료: 가져옴 $fetched, AI 생성 $generated, 번역 $translated, 건너뜀 $skipped, 실패 $failed.';
  }

  @override
  String preloadLyricsCancelledSummary(int processed, int total) {
    return '가사 미리 불러오기가 취소되었습니다($processed / $total곡 처리).';
  }
}
