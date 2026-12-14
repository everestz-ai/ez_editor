import 'dart:math';

import 'package:ez_editor/ez_editor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unchanged lines keep their original numbers', () {
    final diff = CodeDiffResult.compare('one\ntwo\nthree', 'one\ntwo\nthree');
    expect(diff.identical, isTrue);
    expect(diff.addedLineCount, 0);
    expect(diff.removedLineCount, 0);
    expect(diff.lines.map((line) => line.originalLineNumber), [1, 2, 3]);
    expect(diff.lines.map((line) => line.modifiedLineNumber), [1, 2, 3]);
  });

  test('insertions align with gaps without changing subsequent numbers', () {
    final diff = CodeDiffResult.compare('one\nthree', 'one\ntwo\nthree');
    expect(diff.lines.map((line) => line.type), [
      CodeDiffLineType.unchanged,
      CodeDiffLineType.added,
      CodeDiffLineType.unchanged,
    ]);
    expect(diff.lines[1].originalText, isNull);
    expect(diff.lines[1].modifiedLineNumber, 2);
    expect(diff.lines.last.originalLineNumber, 2);
    expect(diff.lines.last.modifiedLineNumber, 3);
    expect((diff.addedLineCount, diff.removedLineCount), (1, 0));
  });

  test('deletions are symmetric with insertions', () {
    final diff = CodeDiffResult.compare('one\ntwo\nthree', 'one\nthree');
    expect(diff.lines[1].type, CodeDiffLineType.removed);
    expect(diff.lines[1].originalLineNumber, 2);
    expect(diff.lines[1].modifiedText, isNull);
    expect((diff.addedLineCount, diff.removedLineCount), (0, 1));
  });

  test('unequal replacement blocks are paired and padded', () {
    final diff = CodeDiffResult.compare(
      'begin\nold\nend',
      'begin\nnew\nextra\nend',
    );
    expect(diff.lines.map((line) => line.type), [
      CodeDiffLineType.unchanged,
      CodeDiffLineType.modified,
      CodeDiffLineType.added,
      CodeDiffLineType.unchanged,
    ]);
    expect(diff.lines[1].originalChanges, [const TextRange(start: 0, end: 3)]);
    expect(diff.lines[1].modifiedChanges, [const TextRange(start: 0, end: 3)]);
    expect((diff.addedLineCount, diff.removedLineCount), (2, 1));
  });

  test('inline ranges identify separated changes', () {
    final line = CodeDiffResult.compare(
      'const count = 10; return old;',
      'const count = 20; return new;',
    ).lines.single;
    expect(
      line.originalChanges.map((range) => range.textInside(line.originalText!)),
      ['10', 'old'],
    );
    expect(
      line.modifiedChanges.map((range) => range.textInside(line.modifiedText!)),
      ['20', 'new'],
    );
  });

  test('inline ranges cover whole words, not their changed letters', () {
    final line = CodeDiffResult.compare(
      'const Allocator = std.heap.page_allocator;',
      'const GeneralPurposeAllocator = std.heap.GeneralPurposeAllocator;',
    ).lines.single;
    expect(
      line.originalChanges.map((range) => range.textInside(line.originalText!)),
      ['Allocator', 'page_allocator'],
    );
    expect(
      line.modifiedChanges.map((range) => range.textInside(line.modifiedText!)),
      ['GeneralPurposeAllocator', 'GeneralPurposeAllocator'],
    );
  });

  test('inline ranges never split surrogate pairs or combining graphemes', () {
    final line = CodeDiffResult.compare(
      'value = 👩‍💻; cafe\u0301',
      'value = 👨‍💻; cafe',
    ).lines.single;
    expect(line.originalChanges.first.textInside(line.originalText!), '👩‍💻');
    expect(line.modifiedChanges.first.textInside(line.modifiedText!), '👨‍💻');
    expect(
      line.originalChanges.last.textInside(line.originalText!),
      'cafe\u0301',
    );
    expect(line.modifiedChanges.last.textInside(line.modifiedText!), 'cafe');
  });

  test('empty inputs do not invent lines', () {
    expect(CodeDiffResult.compare('', '').lines, isEmpty);
    expect(CodeDiffResult.compare('', 'one').lines.single.originalText, isNull);
    expect(CodeDiffResult.compare('one', '').lines.single.modifiedText, isNull);
  });

  test('normalizes line endings but retains terminal newline differences', () {
    expect(
      CodeDiffResult.compare('one\r\ntwo\r\n', 'one\ntwo\n').identical,
      isTrue,
    );
    final diff = CodeDiffResult.compare('one', 'one\n');
    expect(diff.identical, isFalse);
    expect(diff.lines.last.modifiedText, '');
    expect(diff.lines.last.originalText, isNull);
  });

  test('result collections are immutable', () {
    final diff = CodeDiffResult.compare('old', 'new');
    expect(diff.lines.clear, throwsUnsupportedError);
    expect(
      () => diff.lines.single.originalChanges.clear(),
      throwsUnsupportedError,
    );
  });

  test('unrelated large inputs remain bounded and reconstruct correctly', () {
    final original = List.generate(1500, (i) => 'old $i').join('\n');
    final modified = List.generate(1500, (i) => 'new $i').join('\n');
    final diff = CodeDiffResult.compare(original, modified);
    expect(diff.lines.length, 1500);
    expect((diff.addedLineCount, diff.removedLineCount), (1500, 1500));
    _expectReconstruction(diff);
  });

  test('long changed lines use a bounded full-range highlight', () {
    final oldText = 'a' * 25000;
    final newText = 'b' * 25000;
    final line = CodeDiffResult.compare(oldText, newText).lines.single;
    expect(line.originalChanges, [TextRange(start: 0, end: oldText.length)]);
    expect(line.modifiedChanges, [TextRange(start: 0, end: newText.length)]);
    expect(line.originalChanges.clear, throwsUnsupportedError);
  });

  test('randomized small diffs are minimal and reconstruct both inputs', () {
    final random = Random(41);
    for (var sample = 0; sample < 500; sample++) {
      final original = List.generate(
        random.nextInt(10),
        (_) => 'line ${random.nextInt(5)}',
      );
      final modified = List.generate(
        random.nextInt(10),
        (_) => 'line ${random.nextInt(5)}',
      );
      final diff = CodeDiffResult.compare(
        original.join('\n'),
        modified.join('\n'),
      );
      _expectReconstruction(diff);
      expect(
        diff.addedLineCount + diff.removedLineCount,
        original.length + modified.length - 2 * _lcs(original, modified),
        reason: 'sample $sample',
      );
    }
  });

  test('parses patch hunks with their line numbers', () {
    final diff = CodeDiffResult.parse(r'''
diff --git a/main.dart b/main.dart
index 1111111..2222222 100644
--- a/main.dart
+++ b/main.dart
@@ -1,3 +1,4 @@ void main() {
 one
-two
+deux
+extra
 three
@@ -10,2 +11 @@
 ten
-eleven
\ No newline at end of file''');
    expect(diff.lines.map((line) => line.type), [
      CodeDiffLineType.hunk,
      CodeDiffLineType.unchanged,
      CodeDiffLineType.modified,
      CodeDiffLineType.added,
      CodeDiffLineType.unchanged,
      CodeDiffLineType.hunk,
      CodeDiffLineType.unchanged,
      CodeDiffLineType.removed,
    ]);
    expect(diff.lines.first.header, '@@ -1,3 +1,4 @@ void main() {');
    final numbers = diff.lines.map(
      (line) => (line.originalLineNumber, line.modifiedLineNumber),
    );
    expect(numbers, [
      (null, null),
      (1, 1),
      (2, 2),
      (null, 3),
      (3, 4),
      (null, null),
      (10, 11),
      (11, null),
    ]);
    expect((diff.addedLineCount, diff.removedLineCount), (2, 2));
    _expectReconstruction(diff);
  });

  test('a patch without hunks has no rows', () {
    final diff = CodeDiffResult.parse(
      'diff --git a/a.png b/a.png\nBinary files a/a.png and b/a.png differ',
    );
    expect(diff.lines, isEmpty);
  });

  test('background comparison matches the synchronous model', () async {
    final diff = await CodeDiffResult.compute('one\nold\nend', 'one\nnew\nend');
    expect(diff.lines[1].type, CodeDiffLineType.modified);
    _expectReconstruction(diff);
  });
}

void _expectReconstruction(CodeDiffResult diff) {
  final original = diff.lines
      .where((line) => line.originalText != null)
      .map((line) => line.originalText!)
      .join('\n');
  final modified = diff.lines
      .where((line) => line.modifiedText != null)
      .map((line) => line.modifiedText!)
      .join('\n');
  expect(original, diff.original.replaceAll('\r\n', '\n'));
  expect(modified, diff.modified.replaceAll('\r\n', '\n'));
  for (final line in diff.lines.where(
    (line) => line.type == CodeDiffLineType.unchanged,
  )) {
    expect(line.originalText, line.modifiedText);
  }
}

int _lcs(List<String> left, List<String> right) {
  final previous = List.filled(right.length + 1, 0);
  for (final value in left) {
    var diagonal = 0;
    for (var j = 1; j <= right.length; j++) {
      final saved = previous[j];
      previous[j] = value == right[j - 1]
          ? diagonal + 1
          : max(previous[j], previous[j - 1]);
      diagonal = saved;
    }
  }
  return previous.last;
}
