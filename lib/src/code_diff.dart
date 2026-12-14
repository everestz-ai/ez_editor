part of 'ez_editor.dart';

/// The relationship between the two sides of an aligned diff row.
enum CodeDiffLineType {
  unchanged,
  added,
  removed,
  modified,

  /// The start of a patch hunk. Lines between hunks are not in the result.
  hunk,
}

/// How [CodeDiff] lays out a comparison.
enum CodeDiffLayout {
  /// Original and modified code in two aligned panes.
  split,

  /// One pane, each changed block's removed lines above its added lines.
  unified,
}

/// A row in a side-by-side comparison. Missing sides are alignment gaps.
class CodeDiffLine {
  const new _({
    required this.type,
    this.originalLineNumber,
    this.modifiedLineNumber,
    this.originalText,
    this.modifiedText,
    this.originalChanges = const [],
    this.modifiedChanges = const [],
    this.header,
  });

  final CodeDiffLineType type;
  final int? originalLineNumber;
  final int? modifiedLineNumber;
  final String? originalText;
  final String? modifiedText;

  /// Changed UTF-16 ranges, suitable for use with Flutter text spans.
  final List<TextRange> originalChanges;
  final List<TextRange> modifiedChanges;

  /// The header line of a [CodeDiffLineType.hunk] row, such as
  /// `@@ -1,4 +1,5 @@ main`.
  final String? header;
}

/// An immutable comparison, independent of editor and scroll state.
class CodeDiffResult {
  /// Reads the hunks of a unified diff of one file, as `git diff` prints it.
  /// Each hunk starts with a [CodeDiffLineType.hunk] row; file headers are
  /// skipped. [original] and [modified] hold the lines the hunks show of
  /// each side. Synchronous: run large patches off the UI isolate.
  factory parse(String patch) => _parsePatch(patch);

  new _({
    required this.original,
    required this.modified,
    required List<CodeDiffLine> lines,
  }) : lines = List.unmodifiable(lines);

  /// Calculates a comparison synchronously. Prefer [compute] for large inputs.
  factory compare(String original, String modified) =>
      _compareCode(original, modified);

  /// Compares on a background isolate on native platforms.
  ///
  /// As with Flutter's `compute`, web comparisons run on the current event loop.
  static Future<CodeDiffResult> compute(String original, String modified) =>
      _computeCodeDiff((original: original, modified: modified));

  final String original;
  final String modified;
  final List<CodeDiffLine> lines;

  bool get identical =>
      lines.every((line) => line.type == CodeDiffLineType.unchanged);

  int get addedLineCount => lines
      .where(
        (line) =>
            line.type == CodeDiffLineType.added ||
            line.type == CodeDiffLineType.modified,
      )
      .length;

  int get removedLineCount => lines
      .where(
        (line) =>
            line.type == CodeDiffLineType.removed ||
            line.type == CodeDiffLineType.modified,
      )
      .length;
}

/// Diff-specific colors. Unspecified colors follow the ambient brightness.
class CodeDiffStyle {
  const new({
    this.addedLineColor,
    this.removedLineColor,
    this.addedTextColor,
    this.removedTextColor,
    this.addedIndicatorColor,
    this.removedIndicatorColor,
    this.gapColor,
    this.gapStripeColor,
    this.hunkLineColor,
    this.lineNumberColor,
    this.dividerColor,
  });

  final Color? addedLineColor;
  final Color? removedLineColor;
  final Color? addedTextColor;
  final Color? removedTextColor;
  final Color? addedIndicatorColor;
  final Color? removedIndicatorColor;
  final Color? gapColor;
  final Color? gapStripeColor;
  final Color? hunkLineColor;
  final Color? lineNumberColor;
  final Color? dividerColor;
}

/// A selectable, read-only diff, split with synchronized vertical scrolling
/// or unified in one pane.
///
/// Requires bounded width and height, just like [CodeEditor]. Lines do not wrap,
/// so insertions and deletions remain aligned at every viewport width.
class CodeDiff extends StatefulWidget {
  const new({
    super.key,
    required String this.original,
    required String this.modified,
    this.layout = CodeDiffLayout.split,
    this.editorStyle = const CodeEditorStyle(),
    this.diffStyle = const CodeDiffStyle(),
    this.originalScrollController,
    this.modifiedScrollController,
    this.synchronizeHorizontalScrolling = true,
  }) : result = null;

  /// Uses a comparison already calculated by a caller or background worker.
  const new result({
    super.key,
    required CodeDiffResult this.result,
    this.layout = CodeDiffLayout.split,
    this.editorStyle = const CodeEditorStyle(),
    this.diffStyle = const CodeDiffStyle(),
    this.originalScrollController,
    this.modifiedScrollController,
    this.synchronizeHorizontalScrolling = true,
  }) : original = null,
       modified = null;

  final String? original;
  final String? modified;
  final CodeDiffResult? result;
  final CodeDiffLayout layout;
  final CodeEditorStyle editorStyle;
  final CodeDiffStyle diffStyle;

  /// Caller-owned controllers are never disposed by the diff. The unified
  /// layout scrolls with [modifiedScrollController].
  final CodeScrollController? originalScrollController;
  final CodeScrollController? modifiedScrollController;
  final bool synchronizeHorizontalScrolling;

  @override
  State<CodeDiff> createState() => _CodeDiffState();
}

class _CodeDiffState extends State<CodeDiff> {
  late Future<CodeDiffResult> _comparison;

  @override
  void initState() {
    super.initState();
    _compare();
  }

  @override
  void didUpdateWidget(CodeDiff oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result != widget.result ||
        oldWidget.original != widget.original ||
        oldWidget.modified != widget.modified) {
      _compare();
    }
  }

  void _compare() {
    final result = widget.result;
    _comparison = result != null
        ? SynchronousFuture(result)
        : CodeDiffResult.compute(widget.original!, widget.modified!);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<CodeDiffResult>(
    future: _comparison,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      }
      if (snapshot.hasError) {
        return const Center(child: Text('Unable to compare files.'));
      }
      return _CodeDiffBody(
        result: snapshot.requireData,
        layout: widget.layout,
        editorStyle: widget.editorStyle,
        diffStyle: widget.diffStyle,
        originalScrollController: widget.originalScrollController,
        modifiedScrollController: widget.modifiedScrollController,
        synchronizeHorizontalScrolling: widget.synchronizeHorizontalScrolling,
      );
    },
  );
}
