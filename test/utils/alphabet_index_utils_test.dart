import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/utils/alphabet_index_utils.dart';

void main() {
  group('extractAlphabetIndex', () {
    test('extracts uppercase ASCII letters', () {
      expect(extractAlphabetIndex('apple'), 'A');
      expect(extractAlphabetIndex('Zebra'), 'Z');
      expect(extractAlphabetIndex('  beta'), 'B');
    });

    test('extracts pinyin initial for Chinese characters', () {
      expect(extractAlphabetIndex('周杰伦'), 'Z');
      expect(extractAlphabetIndex('晴天'), 'Q');
      expect(extractAlphabetIndex('爱'), 'A');
    });

    test('extracts 0 for leading ASCII digits', () {
      expect(extractAlphabetIndex('1989'), '0');
      expect(extractAlphabetIndex('007'), '0');
      expect(extractAlphabetIndex(' 99'), '0');
    });

    test('falls back to # for symbols and empty strings', () {
      expect(extractAlphabetIndex('!Hello'), '#');
      expect(extractAlphabetIndex('[Bonus]'), '#');
      expect(extractAlphabetIndex('   '), '#');
      expect(extractAlphabetIndex(''), '#');
    });
  });

  group('compareAlphabetically', () {
    test('sorts numbers first, then A-Z/pinyin, and puts # last', () {
      final items = ['周杰伦', '!Bonus', '1989', 'Apple', '晴天', 'Bob', '艾伦'];
      items.sort(compareAlphabetically);

      expect(items, ['1989', '艾伦', 'Apple', 'Bob', '晴天', '周杰伦', '!Bonus']);
    });
  });

  group('buildAlphabetIndexMap', () {
    test('records first index for each extracted initial', () {
      final items = ['99', 'Apple', '爱', 'Bob', '周杰伦', '张学友', '!Bonus'];
      final map = buildAlphabetIndexMap(items, (item) => item);

      expect(map, {
        '0': 0,
        'A': 1,
        'B': 3,
        'Z': 4,
        '#': 6,
      });
    });
  });
}
