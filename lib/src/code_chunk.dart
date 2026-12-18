part of 'ez_editor.dart';

/// Controls code chunk folding for an editor.
class CodeChunkController extends ValueNotifier<List<CodeChunk>> {
  /// Creates a code chunk controller.
  new(CodeLineEditingController controller, this._analyzer) : super(const []) {
    _controller = controller is _CodeLineEditingControllerDelegate
        ? controller.delegate
        : controller;
    _controller.addListener(_onCodeChanged);
    _tasker = _IsolateTasker<_CodeChunkAnalyzePayload, _CodeChunkAnalyzeResult>(
      'CodeChunk',
      _run,
    );
    _shouldNotUpdateChunks = false;
    _runChunkAnalyzeTask();
  }

  late final CodeLineEditingController _controller;
  final CodeChunkAnalyzer _analyzer;

  late final _IsolateTasker<_CodeChunkAnalyzePayload, _CodeChunkAnalyzeResult>
  _tasker;

  late bool _shouldNotUpdateChunks;

  /// Collapses the chunk at the given index.
  void collapse(int index) {
    final chunk = findByIndex(index);
    if (chunk == null) {
      // Not support to collapse
      return;
    }
    if (!chunk.canCollapse) {
      // Has collapsed or nothing to collapse
      return;
    }
    final codeChunks = List<CodeChunk>.of(value)
      ..removeWhere((e) => e.index > chunk.index && e.end < chunk.end);
    // Chunks after the collapsed should adjust the offset
    for (var i = 0; i < codeChunks.length; i++) {
      final e = codeChunks[i];
      if (e.index >= index || e.end >= index) {
        codeChunks[i] = CodeChunk(
          e.index > index ? e.index - chunk.collapseSize : e.index,
          e.end > index ? e.end - chunk.collapseSize : e.end,
        );
      }
    }
    value = codeChunks;
    _shouldNotUpdateChunks = true;
    _controller.collapseChunk(chunk.index, chunk.end);
    _shouldNotUpdateChunks = false;
  }

  /// Expands the chunk at the given index.
  void expand(int index) {
    final codeLine = _controller.codeLines[index];
    if (!codeLine.chunkParent) {
      // Nothing to expand, this should not happen.
      return;
    }
    final codeChunks = List<CodeChunk>.of(value);
    var exists = false;
    for (var i = 0; i < codeChunks.length; i++) {
      final e = codeChunks[i];
      if (e.index >= index || e.end >= index) {
        codeChunks[i] = CodeChunk(
          e.index > index ? e.index + codeLine.chunks.length : e.index,
          e.end > index ? e.end + codeLine.chunks.length : e.end,
        );
      }
      if (e.index == index) {
        exists = true;
      }
    }
    // Add self into the chunks if not exists
    if (!exists) {
      codeChunks
        ..add(CodeChunk(index, index + codeLine.chunks.length + 1))
        ..sort((a, b) => a.index - b.index);
    }
    value = codeChunks;
    _controller.expandChunk(index);
  }

  /// Toggles the state at the given index.
  void toggle(int index) {
    if (_controller.codeLines[index].chunkParent) {
      expand(index);
    } else {
      collapse(index);
    }
  }

  /// Finds the chunk at the given index, if any.
  CodeChunk? findByIndex(int index) {
    for (final chunk in value) {
      if (chunk.index == index) {
        return chunk;
      } else if (chunk.index > index) {
        break;
      }
    }
    return null;
  }

  /// Whether the chunk at the given index can be collapsed.
  bool canCollapse(int index) {
    return findByIndex(index)?.canCollapse ?? false;
  }

  @override
  void dispose() {
    _controller.removeListener(_onCodeChanged);
    _tasker.close();
    super.dispose();
  }

  void _onCodeChanged() {
    if (_shouldNotUpdateChunks) {
      return;
    }
    if (_controller.codeLines.length < 3 && value.isEmpty) {
      value = [];
      return;
    }
    if (_controller.codeLines.equals(_controller.preValue?.codeLines)) {
      return;
    }
    _runChunkAnalyzeTask();
  }

  void _runChunkAnalyzeTask() {
    // Folding is off, so there are no chunks: skip copying every line to the
    // isolate on each edit.
    if (_analyzer is NonCodeChunkAnalyzer) {
      return;
    }
    final codeLines = _controller.codeLines;
    _tasker.run(_CodeChunkAnalyzePayload(_analyzer, codeLines), (result) {
      if (_controller.codeLines.equals(codeLines)) {
        value = result.chunks;
        _expandInvalidCollapsedChunks(result.invalidCollapsedChunkIndexes);
      }
    });
  }

  void _expandInvalidCollapsedChunks(List<int> indexes) {
    // Expand invalid chunks from bottom to top
    for (var i = indexes.length - 1; i >= 0; i--) {
      expand(indexes[i]);
    }
  }

  @pragma('vm:entry-point')
  static _CodeChunkAnalyzeResult _run(_CodeChunkAnalyzePayload payload) {
    final chunks = payload.analyzer.run(payload.codeLines);
    final invalidCollapsedChunkIndexes = <int>[];
    for (var i = 0; i < payload.codeLines.length; i++) {
      if (!payload.codeLines[i].chunkParent) {
        continue;
      }
      final index = chunks.indexWhere((e) => e.index == i);
      if (index < 0 || chunks[index].canCollapse) {
        invalidCollapsedChunkIndexes.add(i);
      }
    }
    return _CodeChunkAnalyzeResult(chunks, invalidCollapsedChunkIndexes);
  }
}

/// A collapsible range of lines in a document.
@immutable
class CodeChunk {
  /// Creates a code chunk.
  const new(this.index, this.end);

  /// The zero-based line index where this chunk starts.
  final int index;

  /// The zero-based line index where this chunk ends.
  final int end;

  /// Whether this chunk can be collapsed.
  bool get canCollapse => collapseSize > 0;

  /// The number of lines hidden when this chunk is collapsed.
  int get collapseSize => end - index - 1;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CodeChunk && other.index == index && other.end == end;
  }

  @override
  int get hashCode => Object.hash(index, end);

  @override
  String toString() {
    return '[$index, $end]';
  }
}

/// Analyzes code lines to find collapsible chunks.
abstract class CodeChunkAnalyzer {
  /// Runs the analyzer on the given code lines.
  List<CodeChunk> run(CodeLines codeLines);
}

/// A chunk analyzer that never produces chunks.
class NonCodeChunkAnalyzer implements CodeChunkAnalyzer {
  /// Creates a non code chunk analyzer.
  const new();

  @override
  List<CodeChunk> run(CodeLines codeLines) => const [];
}

/// The default code chunk analyzer.
class DefaultCodeChunkAnalyzer implements CodeChunkAnalyzer {
  /// Creates a default code chunk analyzer.
  const new();

  static const Map<String, String> _chunkSymbols = {
    '(': ')',
    '[': ']',
    '{': '}',
  };
  static final List<int> _tokens = '"\'()[]{}'.codeUnits;

  @override
  List<CodeChunk> run(CodeLines codeLines) {
    final chunks = <CodeChunk>[];
    final stack = <CodeChunkSymbol>[];
    final chunkSymbols = parse(codeLines);
    for (final symbol in chunkSymbols) {
      if (_chunkSymbols.keys.contains(symbol.value)) {
        stack.add(symbol);
        continue;
      }
      while (stack.isNotEmpty) {
        final pop = stack.removeLast();
        if (_chunkSymbols[pop.value] == symbol.value) {
          if (symbol.index - pop.index >= 1 &&
              chunks.where((e) => e.index == pop.index).isEmpty) {
            chunks.add(CodeChunk(pop.index, symbol.index));
          }
          break;
        }
      }
    }
    // sort by index
    chunks.sort((a, b) => a.index - b.index);
    return chunks;
  }

  /// Parses chunk symbols from the given code lines.
  @visibleForTesting
  List<CodeChunkSymbol> parse(CodeLines codeLines) {
    final symbols = <CodeChunkSymbol>[];
    for (var i = 0; i < codeLines.length; i++) {
      final text = codeLines[i].text.trim();
      if (text.isEmpty) {
        continue;
      }
      symbols.addAll(_parseLine(text, i));
    }
    return symbols;
  }

  List<CodeChunkSymbol> _parseLine(String text, int index) {
    final symbols = <CodeChunkSymbol>[];
    const normal = 0;
    const inQuote = 1;
    const inDoubleQuote = 2;
    var inEscapeQuote = false;
    var inEscapeDoubleQuote = false;
    var state = normal;
    final codeUnits = text.codeUnits;
    for (var i = 0; i < codeUnits.length; i++) {
      if (!_tokens.contains(codeUnits[i])) {
        continue;
      }
      final character = String.fromCharCode(codeUnits[i]);
      if (state == inQuote) {
        if (character == "'" && !isPreEscapeChar(codeUnits, i)) {
          state = normal;
        }
      } else if (state == inDoubleQuote) {
        if (character == '"' && !isPreEscapeChar(codeUnits, i)) {
          state = normal;
        }
      } else {
        if (character == "'") {
          if (inEscapeQuote) {
            if (isPreEscapeChar(codeUnits, i)) {
              inEscapeQuote = false;
            } else {
              // Unbalanced escape quotes
              break;
            }
          } else {
            if (isPreEscapeChar(codeUnits, i)) {
              inEscapeQuote = true;
            } else {
              state = inQuote;
            }
          }
        } else if (character == '"') {
          if (inEscapeDoubleQuote) {
            if (isPreEscapeChar(codeUnits, i)) {
              inEscapeDoubleQuote = false;
            } else {
              // Unbalanced escape double quotes
              break;
            }
          } else {
            if (isPreEscapeChar(codeUnits, i)) {
              inEscapeDoubleQuote = true;
            } else {
              state = inDoubleQuote;
            }
          }
        } else {
          if (!inEscapeQuote && !inEscapeDoubleQuote) {
            symbols.add(CodeChunkSymbol(character, index));
          }
        }
      }
    }
    return symbols;
  }

  /// Whether the character before the given index is an escape character.
  bool isPreEscapeChar(List<int> codeUnits, int index) {
    return index > 0 && codeUnits[index - 1] == r'\'.codeUnits.first;
  }
}

/// A bracket symbol found while parsing code chunks.
@immutable
class CodeChunkSymbol {
  /// Creates a code chunk symbol.
  const new(this.value, this.index);

  /// The bracket character.
  final String value;

  /// The zero-based character index of this symbol.
  final int index;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CodeChunkSymbol &&
        other.value == value &&
        other.index == index;
  }

  @override
  int get hashCode => Object.hash(value, index);

  @override
  String toString() {
    return '$value@$index';
  }
}

class _CodeChunkAnalyzePayload {
  const new(this.analyzer, this.codeLines);

  final CodeChunkAnalyzer analyzer;
  final CodeLines codeLines;
}

class _CodeChunkAnalyzeResult {
  const new(this.chunks, this.invalidCollapsedChunkIndexes);

  final List<CodeChunk> chunks;
  final List<int> invalidCollapsedChunkIndexes;
}
