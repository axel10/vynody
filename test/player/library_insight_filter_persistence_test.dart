import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vynody/player/audio/audio_riverpod.dart';
import 'package:vynody/player/library/library_insights_service.dart';
import 'package:vynody/player/library/library_overview_providers.dart';
import 'package:vynody/player/settings/settings_service.dart';
import 'package:vynody/widgets/section_type_toggle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  ProviderContainer createContainer(SettingsService settings) {
    final container = ProviderContainer(
      overrides: [
        settingsServiceProvider.overrideWith((ref) => settings),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('手动切换专辑 tab 在三个洞察页各自持久化，reset 与重启后均保留', () async {
    final settings1 = SettingsService(prefs);
    final container1 = createContainer(settings1);

    final providers = [
      mostPlayedFilterProvider,
      recentlyPlayedFilterProvider,
      recentlyAddedFilterProvider,
    ];

    for (final provider in providers) {
      expect(container1.read(provider).type, SectionItemType.songs);
      expect(container1.read(provider).range, LibraryTimeRange.allTime);
    }

    container1
        .read(mostPlayedFilterProvider.notifier)
        .setType(SectionItemType.albums);
    container1
        .read(recentlyPlayedFilterProvider.notifier)
        .setType(SectionItemType.albums);
    container1
        .read(recentlyAddedFilterProvider.notifier)
        .setType(SectionItemType.albums);

    expect(settings1.mostPlayedItemType, SectionItemType.albums);
    expect(settings1.recentlyPlayedItemType, SectionItemType.albums);
    expect(settings1.recentlyAddedItemType, SectionItemType.albums);

    // 修改时间范围后 reset，时间范围应复位，但专辑偏好保留
    for (final provider in providers) {
      container1.read(provider.notifier).setRange(LibraryTimeRange.last7Days);
      container1.read(provider.notifier).reset();
      expect(container1.read(provider).type, SectionItemType.albums);
      expect(container1.read(provider).range, LibraryTimeRange.allTime);
    }

    // 模拟应用重启：用同一份 SharedPreferences 构造新的 SettingsService 与 Container
    final settings2 = SettingsService(await SharedPreferences.getInstance());
    final container2 = createContainer(settings2);

    for (final provider in providers) {
      expect(container2.read(provider).type, SectionItemType.albums);
      expect(container2.read(provider).range, LibraryTimeRange.allTime);
    }

    // 手动切回单曲也会持久化覆盖
    container2
        .read(recentlyAddedFilterProvider.notifier)
        .setType(SectionItemType.songs);
    expect(settings2.recentlyAddedItemType, SectionItemType.songs);
  });

  test('setBoth 仅作当次临时跳转，不覆写用户持久化的默认偏好', () {
    final settings = SettingsService(prefs);
    final container = createContainer(settings);

    // 默认是歌曲，通过仪表盘快捷入口临时切到专辑 + 近7天
    container.read(mostPlayedFilterProvider.notifier).setBoth(
          type: SectionItemType.albums,
          range: LibraryTimeRange.last7Days,
        );
    expect(container.read(mostPlayedFilterProvider).type, SectionItemType.albums);
    expect(settings.mostPlayedItemType, SectionItemType.songs);

    // 退出后复位回用户持久化偏好的歌曲 + 全部时间
    container.read(mostPlayedFilterProvider.notifier).reset();
    expect(container.read(mostPlayedFilterProvider).type, SectionItemType.songs);
    expect(
      container.read(mostPlayedFilterProvider).range,
      LibraryTimeRange.allTime,
    );
  });
}
