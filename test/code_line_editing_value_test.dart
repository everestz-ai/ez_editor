import 'dart:ui';

import 'package:ez_editor/ez_editor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CodeLineEditingValue constructor ', () {
    test('`CodeLineEditingValue()`', () {
      {
        final value = CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('abc')]),
        );
        expect(value.codeLines, CodeLines.of(const [CodeLine('abc')]));
        expect(value.selection, const CodeLineSelection.zero());
        expect(value.composing, TextRange.empty);
      }
      {
        final value = CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('abc')]),
          selection: const CodeLineSelection.collapsed(index: 0, offset: 1),
          composing: const TextRange(start: 1, end: 2),
        );
        expect(value.codeLines, CodeLines.of(const [CodeLine('abc')]));
        expect(
          value.selection,
          const CodeLineSelection.collapsed(index: 0, offset: 1),
        );
        expect(value.composing, const TextRange(start: 1, end: 2));
      }
    });

    test('`CodeLineEditingValue.empty()`', () {
      const value = CodeLineEditingValue.empty();
      expect(value.codeLines, CodeLines.of(const [CodeLine.empty]));
      expect(value.selection, const CodeLineSelection.zero());
      expect(value.composing, TextRange.empty);
    });
  });

  group('CodeLineEditingValue method ', () {
    test('`copyWith()`', () {
      final value = CodeLineEditingValue(
        codeLines: CodeLines.of(const [CodeLine('abc')]),
        selection: const CodeLineSelection.collapsed(index: 0, offset: 1),
        composing: const TextRange(start: 1, end: 2),
      );
      expect(value.copyWith(), value);
      expect(
        value.copyWith(
          codeLines: CodeLines.of(const [CodeLine('foo'), CodeLine('bar')]),
        ),
        CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('foo'), CodeLine('bar')]),
          selection: const CodeLineSelection.collapsed(index: 0, offset: 1),
          composing: const TextRange(start: 1, end: 2),
        ),
      );
      expect(
        value.copyWith(
          selection: const CodeLineSelection.collapsed(index: 0, offset: 2),
        ),
        CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('abc')]),
          selection: const CodeLineSelection.collapsed(index: 0, offset: 2),
          composing: const TextRange(start: 1, end: 2),
        ),
      );
      expect(
        value.copyWith(composing: const TextRange(start: 2, end: 3)),
        CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('abc')]),
          selection: const CodeLineSelection.collapsed(index: 0, offset: 1),
          composing: const TextRange(start: 2, end: 3),
        ),
      );
    });
  });

  group('CodeLineEditingValue operator ', () {
    test('`==`', () {
      {
        final value1 = CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('abc')]),
          composing: const TextRange(start: 0, end: 0),
        );
        final value2 = CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('abc')]),
          composing: const TextRange(start: 0, end: 0),
        );
        expect(value1, value2);
      }
      {
        final value1 = CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('abc')]),
          composing: const TextRange(start: 0, end: 0),
        );
        final value2 = CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('foobar')]),
          composing: const TextRange(start: 0, end: 0),
        );
        expect(value1 != value2, true);
      }
      {
        final value1 = CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('abc')]),
          composing: const TextRange(start: 0, end: 0),
        );
        final value2 = CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('abc')]),
          selection: const CodeLineSelection.collapsed(index: 0, offset: 1),
          composing: const TextRange(start: 0, end: 0),
        );
        expect(value1 != value2, true);
      }
      {
        final value1 = CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('abc')]),
          composing: const TextRange(start: 0, end: 0),
        );
        final value2 = CodeLineEditingValue(
          codeLines: CodeLines.of(const [CodeLine('abc')]),
          composing: const TextRange(start: 1, end: 0),
        );
        expect(value1 != value2, true);
      }
    });
  });
}
