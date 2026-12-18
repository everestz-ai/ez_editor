part of 'ez_editor.dart';

/// The relationship between the two sides of an aligned diff row.
enum CodeDiffLineType {
  /// The line is unchanged.
  unchanged,

  /// The line was added.
  added,

  /// The line was removed.
  removed,

  /// The line was modified.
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

  /// The type of this diff line.
  final CodeDiffLineType type;

  /// The one-based line number in the original text.
  final int? originalLineNumber;

  /// The one-based line number in the modified text.
  final int? modifiedLineNumber;

  /// The text on the original side, if present.
  final String? originalText;

  /// The text on the modified side, if present.
  final String? modifiedText;

  /// Changed UTF-16 ranges, suitable for use with Flutter text spans.
  final List<TextRange> originalChanges;

  /// The changed ranges in the modified text.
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
  /// As with Flutter's `compute`, web comparisons run on the current event
  /// loop.
  static Future<CodeDiffResult> compute(String original, String modified) =>
      _computeCodeDiff((original: original, modified: modified));

  /// The original text.
  final String original;

  /// The modified text.
  final String modified;

  /// The aligned diff lines.
  final List<CodeDiffLine> lines;

  /// Whether the original and modified text are identical.
  bool get identical =>
      lines.every((line) => line.type == CodeDiffLineType.unchanged);

  /// The number of added or modified lines.
  int get addedLineCount => lines
      .where(
        (line) =>
            line.type == CodeDiffLineType.added ||
            line.type == CodeDiffLineType.modified,
      )
      .length;

  /// The number of removed or modified lines.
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
  /// Creates a code diff style.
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

  /// The added line color.
  final Color? addedLineColor;

  /// The removed line color.
  final Color? removedLineColor;

  /// The added text color.
  final Color? addedTextColor;

  /// The removed text color.
  final Color? removedTextColor;

  /// The added indicator color.
  final Color? addedIndicatorColor;

  /// The removed indicator color.
  final Color? removedIndicatorColor;

  /// The gap color.
  final Color? gapColor;

  /// The gap stripe color.
  final Color? gapStripeColor;

  /// The hunk line color.
  final Color? hunkLineColor;

  /// The line number color.
  final Color? lineNumberColor;

  /// The divider color.
  final Color? dividerColor;
}

/// A selectable, read-only diff, split with synchronized vertical scrolling
/// or unified in one pane.
///
/// Requires bounded width and height, just like [CodeEditor]. Lines do not
/// wrap,
/// so insertions and deletions remain aligned at every viewport width.
class CodeDiff extends StatefulWidget {
  /// Creates a code diff.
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

  /// The original text.
  final String? original;

  /// The modified text.
  final String? modified;

  /// A precomputed comparison to display, if one was provided.
  final CodeDiffResult? result;

  /// How the diff is laid out.
  final CodeDiffLayout layout;

  /// The style applied to the editor content.
  final CodeEditorStyle editorStyle;

  /// The diff-specific colors.
  final CodeDiffStyle diffStyle;

  /// Caller-owned controllers are never disposed by the diff. The unified
  /// layout scrolls with [modifiedScrollController].
  final CodeScrollController? originalScrollController;

  /// The scroll controller for the modified side.
  final CodeScrollController? modifiedScrollController;

  /// Whether horizontal scrolling is synchronized between both sides.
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
