import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/utils/pinyin_sort_utils.dart';

void main() {
  group('compareAlphabetically', () {
    test('sorts Chinese titles by pinyin', () {
      final items = ['周杰伦', '晴天', '安静', '七里香'];
      items.sort(compareAlphabetically);

      expect(items, ['安静', '七里香', '晴天', '周杰伦']);
    });

    test('interleaves English and Chinese by alphabet index', () {
      final items = ['别怕', 'Alpha', '安静', 'Beta'];
      items.sort(compareAlphabetically);

      expect(items, ['Alpha', '安静', 'Beta', '别怕']);
    });

    test(
        'places numbers before A-Z, pure symbols/non-latin after A-Z, and obeys natural number order',
        () {
      final items = [
        '晴天',
        '10. 搁浅.flac',
        '2. 七里香.flac',
        '1. 爱在西元前.flac',
        'Alpha',
        '---',
        '[Bonus] 彩蛋.flac',
      ];
      items.sort(compareAlphabetically);

      expect(items, [
        '1. 爱在西元前.flac',
        '2. 七里香.flac',
        '10. 搁浅.flac',
        'Alpha',
        '[Bonus] 彩蛋.flac',
        '晴天',
        '---',
      ]);
    });

    test('strips leading symbols and normalizes case, full-width, and accented Latin',
        () {
      final items = [
        '♪ Music',
        '"a"',
        '《七里香》',
        'Étoile',
        '１００%',
        'beta',
        '★☆★',
      ];
      items.sort(compareAlphabetically);

      expect(items, [
        '１００%',
        '"a"',
        'beta',
        'Étoile',
        '♪ Music',
        '《七里香》',
        '★☆★',
      ]);
    });

    test('handles natural numbers embedded in Chinese names', () {
      final items = ['第10章', '第2章', '第1章'];
      items.sort(compareAlphabetically);

      expect(items, ['第1章', '第2章', '第10章']);
    });
  });
}
