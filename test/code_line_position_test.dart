import 'package:ez_editor/ez_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('CodeLinePosition constructor ', () {
    test('`CodeLinePosition()`', () {
      const position = CodeLinePosition(
        index: 1,
        offset: 2,
        affinity: TextAffinity.upstream,
      );
      expect(position.index, 1);
      expect(position.offset, 2);
      expect(position.affinity, TextAffinity.upstream);
    });
    test('`CodeLinePosition.from()`', () {
      final position = CodeLinePosition.from(
        index: 1,
        position: const TextPosition(
          offset: 2,
          affinity: TextAffinity.upstream,
        ),
      );
      expect(position.index, 1);
      expect(position.offset, 2);
      expect(position.affinity, TextAffinity.upstream);
    });
  });

  group('CodeLinePosition method ', () {
    test('`copyWith`', () {
      const position = CodeLinePosition(
        index: 1,
        offset: 2,
      );
      expect(position.copyWith(), position);
      expect(
        position.copyWith(index: 0),
        const CodeLinePosition(
          index: 0,
          offset: 2,
        ),
      );
      expect(
        position.copyWith(offset: 0),
        const CodeLinePosition(
          index: 1,
          offset: 0,
        ),
      );
      expect(
        position.copyWith(affinity: TextAffinity.upstream),
        const CodeLinePosition(
          index: 1,
          offset: 2,
          affinity: TextAffinity.upstream,
        ),
      );
      expect(
        position.copyWith(
          index: 0,
          offset: 0,
          affinity: TextAffinity.downstream,
        ),
        const CodeLinePosition(
          index: 0,
          offset: 0,
        ),
      );
    });
  });

  group('CodeLinePosition operator ', () {
    test('`==`', () {
      {
        final position1 = CodeLinePosition.from(
          index: 1,
          position: const TextPosition(
            offset: 2,
            affinity: TextAffinity.upstream,
          ),
        );
        final position2 = CodeLinePosition.from(
          index: 1,
          position: const TextPosition(
            offset: 2,
            affinity: TextAffinity.upstream,
          ),
        );
        expect(position1, position2);
      }
      {
        final position1 = CodeLinePosition.from(
          index: 1,
          position: const TextPosition(
            offset: 1,
            affinity: TextAffinity.upstream,
          ),
        );
        final position2 = CodeLinePosition.from(
          index: 2,
          position: const TextPosition(
            offset: 2,
            affinity: TextAffinity.upstream,
          ),
        );
        expect(position1 == position2, false);
      }
    });
  });
}
