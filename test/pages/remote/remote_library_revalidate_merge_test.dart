import 'package:flutter_test/flutter_test.dart';
import 'package:vynody/pages/remote/remote_library_page.dart';

void main() {
  group('mergeRevalidatedPage', () {
    test('第一页未满时直接丢弃旧缓存多余条目，避免重复残留', () {
      final existing = [
        {'id': 'a', 'title': 'A'},
        {'id': 'b', 'title': 'B'},
        {'id': 'c', 'title': 'C'},
        {'id': 'a', 'title': 'A-dup'},
        {'id': 'b', 'title': 'B-dup'},
      ];
      final fresh = [
        {'id': 'b', 'title': 'B'},
        {'id': 'a', 'title': 'A'},
      ];

      final merged = mergeRevalidatedPage<Map<String, dynamic>>(
        existing: existing,
        freshFirstPage: fresh,
        pageSize: 500,
        keyOf: (item) => item['id']?.toString() ?? '',
      );

      expect(merged, equals(fresh));
    });

    test('对 freshFirstPage 本身按非空 key 保序去重', () {
      final fresh = [
        {'id': 'a', 'title': 'A1'},
        {'id': 'b', 'title': 'B'},
        {'id': 'a', 'title': 'A2'},
        {'id': '', 'title': 'NoId1'},
        {'id': '', 'title': 'NoId2'},
      ];

      final merged = mergeRevalidatedPage<Map<String, dynamic>>(
        existing: const [],
        freshFirstPage: fresh,
        pageSize: 500,
        keyOf: (item) => item['id']?.toString() ?? '',
      );

      expect(
        merged.map((e) => e['title']).toList(),
        equals(['A1', 'B', 'NoId1', 'NoId2']),
      );
    });

    test('第一页已满时保留后续页并按 key 去重', () {
      final existing = [
        {'id': '1'},
        {'id': '2'},
        {'id': '2'}, // 与 fresh 第二项重复，应被过滤
        {'id': '3'},
        {'id': '3'}, // 后续页内重复，应被过滤
        {'id': '4'},
      ];
      final fresh = [
        {'id': '2'},
        {'id': '1'},
      ];

      final merged = mergeRevalidatedPage<Map<String, dynamic>>(
        existing: existing,
        freshFirstPage: fresh,
        pageSize: 2,
        keyOf: (item) => item['id']?.toString() ?? '',
      );

      expect(
        merged.map((e) => e['id']).toList(),
        equals(['2', '1', '3', '4']),
      );
    });
  });
}
