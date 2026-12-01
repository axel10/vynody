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

    test('falls back to # for numbers, symbols, and empty strings', () {
      expect(extractAlphabetIndex('1989'), '#');
      expect(extractAlphabetIndex('!Hello'), '#');
      expect(extractAlphabetIndex('   '), '#');
      expect(extractAlphabetIndex(''), '#');
    });
  });

  group('compareAlphabetically', () {
    test('sorts Chinese and English together by pinyin/alphabet and puts # last',
        () {
      final items = ['周杰伦', '1989', 'Apple', '晴天', 'Bob', '艾伦'];
      items.sort(compareAlphabetically);

      expect(items, ['艾伦', 'Apple', 'Bob', '晴天', '周杰伦', '1989']);
    });
  });

  group('buildAlphabetIndexMap', () {
    test('records first index for each extracted initial', () {
      final items = ['Apple', '爱', 'Bob', '周杰伦', '张学友', '99'];
      final map = buildAlphabetIndexMap(items, (item) => item);

      expect(map, {
        'A': 0,
        'B': 2,
        'Z': 3,
        '#': 5,
      });
    });
  });
}
