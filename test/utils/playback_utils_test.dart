import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/utils/app_icons.dart';
import 'package:vynody/utils/playback_utils.dart';

void main() {
  group('getVolumeIcon', () {
    test('returns volume off icon when isMuted is true', () {
      final expected = AppIcons.pick(AppIcons.volumeMute, Icons.volume_off);
      expect(getVolumeIcon(100, isMuted: true), expected);
      expect(getVolumeIcon(50, isMuted: true), expected);
      expect(getVolumeIcon(0, isMuted: true), expected);
    });

    test('returns correct volume icons when unmuted', () {
      expect(
        getVolumeIcon(0, isMuted: false),
        AppIcons.pick(AppIcons.volumeNone, Icons.volume_mute),
      );
      expect(
        getVolumeIcon(50, isMuted: false),
        AppIcons.pick(AppIcons.volumeLow, Icons.volume_down),
      );
      expect(
        getVolumeIcon(80, isMuted: false),
        AppIcons.pick(AppIcons.volumeHigh, Icons.volume_up),
      );
    });
  });
}
