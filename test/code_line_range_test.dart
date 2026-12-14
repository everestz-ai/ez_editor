import 'package:ez_editor/ez_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('CodeLineRange constructor ', () {
    test('`CodeLineRange()`', () {
      const range = CodeLineRange(index: 1, start: 2, end: 3);
      expect(range.index, 1);
      expect(range.start, 2);
      expect(range.end, 3);
    });

    test('`CodeLineRange.from()`', () {
      final range = CodeLineRange.from(
        index: 1,
        range: const TextRange(start: 2, end: 3),
      );
      expect(range.index, 1);
      expect(range.start, 2);
      expect(range.end, 3);
    });

    test('`CodeLineRange.collapsed()`', () {
      const range = CodeLineRange.collapsed(index: 1, offset: 2);
      expect(range.index, 1);
      expect(range.start, 2);
      expect(range.end, 2);
    });

    test('`CodeLineRange.empty()`', () {
      const range = CodeLineRange.empty();
      expect(range.index, 0);
      expect(range.start, -1);
      expect(range.end, -1);
    });
  });

  group('CodeLineRange method ', () {
    test('`copyWith`', () {
      const range = CodeLineRange(index: 1, start: 2, end: 3);
      expect(range.copyWith(), range);
      expect(
        range.copyWith(index: 0),
        const CodeLineRange(index: 0, start: 2, end: 3),
      );
      expect(
        range.copyWith(start: 0),
        const CodeLineRange(index: 1, start: 0, end: 3),
      );
      expect(
        range.copyWith(end: 0),
        const CodeLineRange(index: 1, start: 2, end: 0),
      );
      expect(
        range.copyWith(index: 0, start: 0, end: 0),
        const CodeLineRange(index: 0, start: 0, end: 0),
      );
    });
  });

  group('CodeLineRange operator ', () {
    test('`==`', () {
      {
        final range1 = CodeLineRange.from(
          index: 1,
          range: const TextRange(start: 2, end: 3),
        );
        final range2 = CodeLineRange.from(
          index: 1,
          range: const TextRange(start: 2, end: 3),
        );
        expect(range1, range2);
      }
      {
        final range1 = CodeLineRange.from(
          index: 1,
          range: const TextRange(start: 2, end: 3),
        );
        final range2 = CodeLineRange.from(
          index: 2,
          range: const TextRange(start: 2, end: 3),
        );
        expect(range1 == range2, false);
      }
    });
  });
}
