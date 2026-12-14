part of 'ez_editor.dart';

typedef _CodeDiffRequest = ({String original, String modified});

Future<CodeDiffResult> _computeCodeDiff(_CodeDiffRequest request) =>
    compute(_runCodeDiff, request, debugLabel: 're_editor diff');

CodeDiffResult _runCodeDiff(_CodeDiffRequest request) =>
    _compareCode(request.original, request.modified);

enum _DiffOperation { equal, remove, add }

List<String> _diffLines(String text) =>
    text.isEmpty ? const [] : text.split(RegExp(r'\r\n|\r|\n'));

CodeDiffResult _compareCode(String original, String modified) {
  final before = _diffLines(original);
  final after = _diffLines(modified);
  final operations = _diffSequence(before, after);
  final rows = <CodeDiffLine>[];
  var left = 0;
  var right = 0;
  var position = 0;
  while (position < operations.length) {
    if (operations[position] == _DiffOperation.equal) {
      rows.add(
        CodeDiffLine._(
          type: CodeDiffLineType.unchanged,
          originalLineNumber: left + 1,
          modifiedLineNumber: right + 1,
          originalText: before[left++],
          modifiedText: after[right++],
        ),
      );
      position++;
      continue;
    }
    final removed = <_DiffSource>[];
    final added = <_DiffSource>[];
    while (position < operations.length &&
        operations[position] != _DiffOperation.equal) {
      if (operations[position++] == _DiffOperation.remove) {
        removed.add((left + 1, before[left++]));
      } else {
        added.add((right + 1, after[right++]));
      }
    }
    _addChanges(rows, removed, added);
  }
  return CodeDiffResult._(original: original, modified: modified, lines: rows);
}

/// A line of one side: its number and its text.
typedef _DiffSource = (int, String);

/// Pairs a block of [removed] lines with the [added] lines replacing it: each
/// pair is a modified row, the rest are removed or added rows. Empties both.
void _addChanges(
  List<CodeDiffLine> rows,
  List<_DiffSource> removed,
  List<_DiffSource> added,
) {
  for (var i = 0; i < max(removed.length, added.length); i++) {
    final (oldNumber, oldText) = i < removed.length ? removed[i] : (null, null);
    final (newNumber, newText) = i < added.length ? added[i] : (null, null);
    final changes = oldText != null && newText != null
        ? _diffText(oldText, newText)
        : (original: const <TextRange>[], modified: const <TextRange>[]);
    rows.add(
      CodeDiffLine._(
        type: oldText == null
            ? CodeDiffLineType.added
            : newText == null
            ? CodeDiffLineType.removed
            : CodeDiffLineType.modified,
        originalLineNumber: oldNumber,
        modifiedLineNumber: newNumber,
        originalText: oldText,
        modifiedText: newText,
        originalChanges: changes.original,
        modifiedChanges: changes.modified,
      ),
    );
  }
  removed.clear();
  added.clear();
}

final _hunkHeader = RegExp(r'^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@');

CodeDiffResult _parsePatch(String patch) {
  final rows = <CodeDiffLine>[];
  final original = <String>[];
  final modified = <String>[];
  final removed = <_DiffSource>[];
  final added = <_DiffSource>[];
  var left = 0;
  var right = 0;
  // Lines still to come of each side of the current hunk. Header lines such
  // as `--- a/file` look like content, so only these counts tell them apart.
  var oldCount = 0;
  var newCount = 0;
  for (var line in patch.split('\n')) {
    if (line.endsWith('\r')) line = line.substring(0, line.length - 1);
    if (line.startsWith('@@')) {
      final header = _hunkHeader.firstMatch(line);
      if (header == null) continue;
      _addChanges(rows, removed, added);
      left = int.parse(header[1]!);
      oldCount = int.parse(header[2] ?? '1');
      right = int.parse(header[3]!);
      newCount = int.parse(header[4] ?? '1');
      rows.add(CodeDiffLine._(type: CodeDiffLineType.hunk, header: line));
      continue;
    }
    if (oldCount <= 0 && newCount <= 0) continue;
    final text = line.isEmpty ? '' : line.substring(1);
    // Any other line, such as `\ No newline at end of file`, belongs to
    // neither side.
    switch (line.isEmpty ? ' ' : line[0]) {
      case '-':
        removed.add((left++, text));
        original.add(text);
        oldCount--;
      case '+':
        added.add((right++, text));
        modified.add(text);
        newCount--;
      case ' ':
        _addChanges(rows, removed, added);
        rows.add(
          CodeDiffLine._(
            type: CodeDiffLineType.unchanged,
            originalLineNumber: left++,
            modifiedLineNumber: right++,
            originalText: text,
            modifiedText: text,
          ),
        );
        original.add(text);
        modified.add(text);
        oldCount--;
        newCount--;
    }
  }
  _addChanges(rows, removed, added);
  return CodeDiffResult._(
    original: original.join('\n'),
    modified: modified.join('\n'),
    lines: rows,
  );
}

/// Bounded Myers diff. Unrelated, pathological inputs fall back to a replace
/// block rather than allocating a quadratic trace or monopolizing a worker.
List<_DiffOperation> _diffSequence<T>(List<T> before, List<T> after) {
  var prefix = 0;
  while (prefix < before.length &&
      prefix < after.length &&
      before[prefix] == after[prefix]) {
    prefix++;
  }
  var suffix = 0;
  while (suffix < before.length - prefix &&
      suffix < after.length - prefix &&
      before[before.length - suffix - 1] == after[after.length - suffix - 1]) {
    suffix++;
  }
  final n = before.length - prefix - suffix;
  final m = after.length - prefix - suffix;
  List<_DiffOperation> replace() => [
    ...List.filled(n, _DiffOperation.remove),
    ...List.filled(m, _DiffOperation.add),
  ];
  List<_DiffOperation> middle;
  if (n == 0 || m == 0) {
    middle = replace();
  } else {
    final frontier = <int, int>{1: 0};
    final trace = <Map<int, int>>[];
    var cells = 0;
    var work = 0;
    middle = [];
    search:
    for (var distance = 0; distance <= n + m; distance++) {
      cells += frontier.length;
      if (cells > 250000 || work > 1000000) {
        middle = replace();
        break;
      }
      trace.add(Map.of(frontier));
      for (var diagonal = -distance; diagonal <= distance; diagonal += 2) {
        work++;
        var x =
            diagonal == -distance ||
                (diagonal != distance &&
                    (frontier[diagonal - 1] ?? 0) <
                        (frontier[diagonal + 1] ?? 0))
            ? frontier[diagonal + 1] ?? 0
            : (frontier[diagonal - 1] ?? 0) + 1;
        var y = x - diagonal;
        while (x < n && y < m && before[prefix + x] == after[prefix + y]) {
          x++;
          y++;
          work++;
        }
        frontier[diagonal] = x;
        if (x >= n && y >= m) {
          middle = _backtrackDiff(trace, n, m);
          break search;
        }
      }
    }
  }
  return [
    ...List.filled(prefix, _DiffOperation.equal),
    ...middle,
    ...List.filled(suffix, _DiffOperation.equal),
  ];
}

List<_DiffOperation> _backtrackDiff(List<Map<int, int>> trace, int x, int y) {
  final reversed = <_DiffOperation>[];
  var currentX = x;
  var currentY = y;
  for (var distance = trace.length - 1; distance >= 0; distance--) {
    final frontier = trace[distance];
    final diagonal = currentX - currentY;
    final previousDiagonal =
        diagonal == -distance ||
            (diagonal != distance &&
                (frontier[diagonal - 1] ?? 0) < (frontier[diagonal + 1] ?? 0))
        ? diagonal + 1
        : diagonal - 1;
    final previousX = frontier[previousDiagonal] ?? 0;
    final previousY = previousX - previousDiagonal;
    while (currentX > previousX && currentY > previousY) {
      reversed.add(_DiffOperation.equal);
      currentX--;
      currentY--;
    }
    if (distance == 0) break;
    if (currentX == previousX) {
      reversed.add(_DiffOperation.add);
      currentY--;
    } else {
      reversed.add(_DiffOperation.remove);
      currentX--;
    }
  }
  return reversed.reversed.toList();
}

enum _TokenKind { word, space }

final _wordStart = RegExp(r'^[\p{L}\p{N}_]', unicode: true);
final _spaceStart = RegExp(r'^\s');

/// Words, runs of whitespace, and each other grapheme on its own, so inline
/// changes cover whole identifiers and numbers, not scattered letters.
List<String> _diffTokens(String text) {
  final tokens = <String>[];
  var start = 0;
  var offset = 0;
  _TokenKind? kind;
  for (final grapheme in text.characters) {
    final next = _wordStart.hasMatch(grapheme)
        ? _TokenKind.word
        : _spaceStart.hasMatch(grapheme)
        ? _TokenKind.space
        : null;
    if (next == null || next != kind) {
      if (offset > start) tokens.add(text.substring(start, offset));
      start = offset;
    }
    kind = next;
    offset += grapheme.length;
  }
  if (offset > start) tokens.add(text.substring(start, offset));
  return tokens;
}

({List<TextRange> original, List<TextRange> modified}) _diffText(
  String original,
  String modified,
) {
  if (original.length > 20000 || modified.length > 20000) {
    return (
      original: List.unmodifiable([
        if (original.isNotEmpty) TextRange(start: 0, end: original.length),
      ]),
      modified: List.unmodifiable([
        if (modified.isNotEmpty) TextRange(start: 0, end: modified.length),
      ]),
    );
  }
  final before = _diffTokens(original);
  final after = _diffTokens(modified);
  final operations = _diffSequence(before, after);
  final oldRanges = <TextRange>[];
  final newRanges = <TextRange>[];
  var left = 0;
  var right = 0;
  var oldOffset = 0;
  var newOffset = 0;
  void addRange(List<TextRange> ranges, int start, int end) {
    if (ranges.isNotEmpty && ranges.last.end == start) {
      ranges[ranges.length - 1] = TextRange(start: ranges.last.start, end: end);
    } else {
      ranges.add(TextRange(start: start, end: end));
    }
  }

  for (final operation in operations) {
    switch (operation) {
      case _DiffOperation.equal:
        oldOffset += before[left++].length;
        newOffset += after[right++].length;
      case _DiffOperation.remove:
        final end = oldOffset + before[left++].length;
        addRange(oldRanges, oldOffset, end);
        oldOffset = end;
      case _DiffOperation.add:
        final end = newOffset + after[right++].length;
        addRange(newRanges, newOffset, end);
        newOffset = end;
    }
  }
  return (
    original: List.unmodifiable(oldRanges),
    modified: List.unmodifiable(newRanges),
  );
}
