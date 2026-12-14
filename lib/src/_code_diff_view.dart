part of 'ez_editor.dart';

class _CodeDiffBody extends StatefulWidget {
  const new({
    required this.result,
    required this.layout,
    required this.editorStyle,
    required this.diffStyle,
    required this.originalScrollController,
    required this.modifiedScrollController,
    required this.synchronizeHorizontalScrolling,
  });

  final CodeDiffResult result;
  final CodeDiffLayout layout;
  final CodeEditorStyle editorStyle;
  final CodeDiffStyle diffStyle;
  final CodeScrollController? originalScrollController;
  final CodeScrollController? modifiedScrollController;
  final bool synchronizeHorizontalScrolling;

  @override
  State<_CodeDiffBody> createState() => _CodeDiffBodyState();
}

class _CodeDiffBodyState extends State<_CodeDiffBody> {
  late CodeScrollController _original;
  late CodeScrollController _modified;
  bool _synchronizing = false;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  void _attach() {
    _original = widget.originalScrollController ?? CodeScrollController();
    _modified = widget.modifiedScrollController ?? CodeScrollController();
    assert(
      !identical(_original, _modified),
      'Each pane needs its own controller.',
    );
    assert(
      !identical(_original.verticalScroller, _modified.verticalScroller),
      'Vertical scroll controllers must not be shared between panes.',
    );
    assert(
      !identical(_original.horizontalScroller, _modified.horizontalScroller),
      'Horizontal scroll controllers must not be shared between panes.',
    );
    _original.verticalScroller.addListener(_originalVertical);
    _modified.verticalScroller.addListener(_modifiedVertical);
    _original.horizontalScroller.addListener(_originalHorizontal);
    _modified.horizontalScroller.addListener(_modifiedHorizontal);
  }

  void _detach(CodeScrollController? original, CodeScrollController? modified) {
    _original.verticalScroller.removeListener(_originalVertical);
    _modified.verticalScroller.removeListener(_modifiedVertical);
    _original.horizontalScroller.removeListener(_originalHorizontal);
    _modified.horizontalScroller.removeListener(_modifiedHorizontal);
    if (original == null) _original.dispose();
    if (modified == null) _modified.dispose();
  }

  @override
  void didUpdateWidget(_CodeDiffBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.originalScrollController != widget.originalScrollController ||
        oldWidget.modifiedScrollController != widget.modifiedScrollController) {
      _detach(
        oldWidget.originalScrollController,
        oldWidget.modifiedScrollController,
      );
      _attach();
    }
    _scheduleSync();
  }

  void _originalVertical() =>
      _sync(_original.verticalScroller, _modified.verticalScroller);
  void _modifiedVertical() =>
      _sync(_modified.verticalScroller, _original.verticalScroller);
  void _originalHorizontal() {
    if (widget.synchronizeHorizontalScrolling) {
      _sync(_original.horizontalScroller, _modified.horizontalScroller);
    }
  }

  void _modifiedHorizontal() {
    if (widget.synchronizeHorizontalScrolling) {
      _sync(_modified.horizontalScroller, _original.horizontalScroller);
    }
  }

  void _sync(ScrollController source, ScrollController target) {
    if (_synchronizing ||
        !source.hasClients ||
        !target.hasClients ||
        !source.position.hasContentDimensions ||
        !target.position.hasContentDimensions) {
      return;
    }
    final pixels = source.offset.clamp(
      target.position.minScrollExtent,
      target.position.maxScrollExtent,
    );
    if ((target.offset - pixels).abs() < 0.01) return;
    _synchronizing = true;
    try {
      target.jumpTo(pixels);
    } finally {
      _synchronizing = false;
    }
  }

  void _scheduleSync() {
    if (_scheduled) return;
    _scheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) return;
      _originalVertical();
      _originalHorizontal();
    });
  }

  @override
  void dispose() {
    _detach(widget.originalScrollController, widget.modifiedScrollController);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _CodeDiffColors(widget.diffStyle, theme);
    Widget pane(_CodeDiffSide side, CodeScrollController controller) =>
        _CodeDiffPane(
          key: ValueKey(side),
          result: widget.result,
          side: side,
          style: widget.editorStyle,
          colors: colors,
          scrollController: controller,
        );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: widget.editorStyle.backgroundColor ?? theme.colorScheme.surface,
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: (notification) {
            _scheduleSync();
            return false;
          },
          child: switch (widget.layout) {
            CodeDiffLayout.unified => pane(_CodeDiffSide.unified, _modified),
            CodeDiffLayout.split => Row(
              children: [
                Expanded(child: pane(_CodeDiffSide.original, _original)),
                SizedBox(width: 1, child: ColoredBox(color: colors.divider)),
                Expanded(child: pane(_CodeDiffSide.modified, _modified)),
              ],
            ),
          },
        ),
      ),
    );
  }
}

/// What a pane shows of each row: one side, or both sides in sequence.
enum _CodeDiffSide { original, modified, unified }

/// A line of a pane: `row` seen from its original or its modified side.
typedef _CodeDiffPaneLine = ({CodeDiffLine row, bool original});

/// Null for an alignment gap or a hunk header.
String? _paneText(_CodeDiffPaneLine line) =>
    line.original ? line.row.originalText : line.row.modifiedText;

List<_CodeDiffPaneLine> _paneLines(
  List<CodeDiffLine> rows,
  _CodeDiffSide side,
) => switch (side) {
  _CodeDiffSide.original => [
    for (final row in rows) (row: row, original: true),
  ],
  _CodeDiffSide.modified => [
    for (final row in rows) (row: row, original: false),
  ],
  _CodeDiffSide.unified => _unifiedLines(rows),
};

/// Each block of changed rows as all its removed lines, then all its added
/// lines, as `git diff` prints them.
List<_CodeDiffPaneLine> _unifiedLines(List<CodeDiffLine> rows) {
  final lines = <_CodeDiffPaneLine>[];
  final added = <_CodeDiffPaneLine>[];
  for (final row in rows) {
    switch (row.type) {
      case CodeDiffLineType.unchanged || CodeDiffLineType.hunk:
        lines
          ..addAll(added)
          ..add((row: row, original: false));
        added.clear();
      case CodeDiffLineType.added ||
          CodeDiffLineType.removed ||
          CodeDiffLineType.modified:
        if (row.originalText != null) lines.add((row: row, original: true));
        if (row.modifiedText != null) added.add((row: row, original: false));
    }
  }
  return lines..addAll(added);
}

/// The highest line number of either side; numbers only grow along [rows].
int _lastLineNumber(List<CodeDiffLine> rows) {
  int? original;
  int? modified;
  for (
    var i = rows.length - 1;
    i >= 0 && (original == null || modified == null);
    i--
  ) {
    original ??= rows[i].originalLineNumber;
    modified ??= rows[i].modifiedLineNumber;
  }
  return max(original ?? 0, modified ?? 0);
}

class _CodeDiffPane extends StatefulWidget {
  const new({
    super.key,
    required this.result,
    required this.side,
    required this.style,
    required this.colors,
    required this.scrollController,
  });

  final CodeDiffResult result;
  final _CodeDiffSide side;
  final CodeEditorStyle style;
  final _CodeDiffColors colors;
  final CodeScrollController scrollController;

  @override
  State<_CodeDiffPane> createState() => _CodeDiffPaneState();
}

class _CodeDiffPaneState extends State<_CodeDiffPane> {
  static const _padding = EdgeInsets.fromLTRB(10, 8, 12, 8);

  late List<_CodeDiffPaneLine> _lines;
  late final _CodeDiffEditingController _controller;
  final CodeIndicatorValueNotifier _paragraphs = ValueNotifier(null);
  CodeIndicatorValueNotifier? _editorParagraphs;

  @override
  void initState() {
    super.initState();
    _lines = _paneLines(widget.result.lines, widget.side);
    _controller = _CodeDiffEditingController(_lines, _lineBreak());
  }

  /// The line break copied text uses: the one of the side shown.
  String _lineBreak() {
    final source = widget.side == _CodeDiffSide.original
        ? widget.result.original
        : widget.result.modified;
    return source.contains('\r\n') ? '\r\n' : '\n';
  }

  @override
  void didUpdateWidget(_CodeDiffPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.result != oldWidget.result || widget.side != oldWidget.side) {
      _lines = _paneLines(widget.result.lines, widget.side);
      _controller.update(_lines, _lineBreak());
    }
  }

  void _bindParagraphs(CodeIndicatorValueNotifier notifier) {
    if (_editorParagraphs == notifier) return;
    _editorParagraphs?.removeListener(_updateParagraphs);
    _editorParagraphs = notifier;
    notifier.addListener(_updateParagraphs);
    _updateParagraphs();
  }

  void _updateParagraphs() => _paragraphs.value = _editorParagraphs?.value;

  @override
  void dispose() {
    _editorParagraphs?.removeListener(_updateParagraphs);
    _paragraphs.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final numberStyle = TextStyle(
      fontSize: style.fontSize ?? _kDefaultTextSize,
      fontFamily: style.fontFamily ?? 'monospace',
      fontFamilyFallback: style.fontFamilyFallback,
      height: style.fontHeight ?? _kDefaultFontHeight,
      color: widget.colors.lineNumber,
    );
    final measure = TextPainter(
      text: TextSpan(
        text: '9' * max(2, '${_lastLineNumber(widget.result.lines)}'.length),
        style: numberStyle,
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final numberWidth = measure.width;
    measure.dispose();
    // Unified panes number both sides, in two columns.
    final gutterWidth = widget.side == _CodeDiffSide.unified
        ? 2 * numberWidth + 36
        : numberWidth + 24;
    return Semantics(
      label: switch (widget.side) {
        _CodeDiffSide.original => 'Original code',
        _CodeDiffSide.modified => 'Modified code',
        _CodeDiffSide.unified => 'Code changes',
      },
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _CodeDiffPainter(
            lines: _lines,
            side: widget.side,
            paragraphs: _paragraphs,
            colors: widget.colors,
            numberWidth: numberWidth,
            gutterWidth: gutterWidth,
            codeLeft: gutterWidth + _padding.left,
            numberStyle: numberStyle,
          ),
          child: CodeEditor(
            controller: _controller,
            scrollController: widget.scrollController,
            readOnly: true,
            showCursorWhenReadOnly: false,
            autofocus: false,
            wordWrap: false,
            chunkAnalyzer: const NonCodeChunkAnalyzer(),
            clipBehavior: Clip.hardEdge,
            padding: _padding,
            style: CodeEditorStyle(
              fontSize: style.fontSize,
              fontFamily: style.fontFamily ?? 'monospace',
              fontFamilyFallback: style.fontFamilyFallback,
              fontHeight: style.fontHeight,
              textColor: style.textColor,
              backgroundColor: Colors.transparent,
              indicatorBackgroundColor: Colors.transparent,
              selectionColor: style.selectionColor,
              highlightColor: style.highlightColor,
              cursorColor: style.cursorColor,
              cursorLineColor: Colors.transparent,
              codeTheme: style.codeTheme,
            ),
            indicatorBuilder: (context, controller, chunks, notifier) {
              _bindParagraphs(notifier);
              return SizedBox(width: gutterWidth);
            },
          ),
        ),
      ),
    );
  }
}

class _CodeDiffEditingController extends CodeLineEditingControllerDelegate {
  new(
    List<_CodeDiffPaneLine> lines,
    String sourceLineBreak,
  ) : _lines = lines,
      _sourceLineBreak = sourceLineBreak,
      super(delegate: CodeLineEditingController()) {
    update(lines, sourceLineBreak);
  }

  List<_CodeDiffPaneLine> _lines;
  String _sourceLineBreak;

  void update(List<_CodeDiffPaneLine> lines, String sourceLineBreak) {
    _lines = lines;
    _sourceLineBreak = sourceLineBreak;
    final aligned = CodeLines.of([
      for (final line in lines) CodeLine(_paneText(line) ?? ''),
    ]);
    value = CodeLineEditingValue(
      codeLines: aligned.isEmpty ? _kInitialCodeLines : aligned,
    );
  }

  @override
  String get selectedText {
    final range = selection;
    return [
      for (
        var i = range.startIndex;
        i <= range.endIndex && i < _lines.length;
        i++
      )
        if (_paneText(_lines[i]) case final text?)
          text.substring(
            i == range.startIndex ? range.startOffset.clamp(0, text.length) : 0,
            i == range.endIndex
                ? range.endOffset.clamp(0, text.length)
                : text.length,
          ),
    ].join(_sourceLineBreak);
  }

  @override
  Future<void> copy() {
    if (!selection.isCollapsed) {
      return Clipboard.setData(ClipboardData(text: selectedText));
    }
    final index = selection.extentIndex;
    final text = index < _lines.length ? _paneText(_lines[index]) : null;
    if (text == null) return Future.value();
    return Clipboard.setData(ClipboardData(text: text + _sourceLineBreak));
  }
}
