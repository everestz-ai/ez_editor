part of 'ez_editor.dart';

class _CodeField extends SingleChildRenderObjectWidget {
  new({
    super.key,
    required this.verticalViewport,
    required this.horizontalViewport,
    required this.verticalScrollbarWidth,
    required this.horizontalScrollbarHeight,
    required this.codes,
    required this.selection,
    required this.highlightSelections,
    required this.textStyle,
    required this.hasFocus,
    required this.highlighter,
    required this.showCursorNotifier,
    required this.floatingCursorNotifier,
    required this.onRenderParagraphsChanged,
    required this.selectionColor,
    required this.highlightColor,
    required this.cursorColor,
    required this.cursorWidth,
    required this.padding,
    required this.readOnly,
    required this.startHandleLayerLink,
    required this.endHandleLayerLink,
    required this.lineWidgets,
    Color? floatingCursorColor,
    this.cursorLineColor,
    this.chunkIndicatorColor,
    double? floatingCursorWidth,
    this.maxLengthSingleLineRendering,
  }) : assert(codes.isNotEmpty, 'codes must not be empty'),
       floatingCursorColor = floatingCursorColor ?? cursorColor,
       floatingCursorWidth = floatingCursorWidth ?? cursorWidth;

  final ViewportOffset verticalViewport;
  final ViewportOffset? horizontalViewport;
  final double verticalScrollbarWidth;
  final double horizontalScrollbarHeight;
  final CodeLines codes;
  final CodeLineSelection selection;
  final List<CodeLineSelection>? highlightSelections;
  final TextStyle textStyle;
  final bool hasFocus;
  final _CodeHighlighter highlighter;
  final ValueNotifier<bool> showCursorNotifier;
  final ValueNotifier<_FloatingCursorState> floatingCursorNotifier;
  final ValueChanged<List<CodeLineRenderParagraph>> onRenderParagraphsChanged;
  final Color selectionColor;
  final Color highlightColor;
  final Color cursorColor;
  final Color floatingCursorColor;
  final Color? cursorLineColor;
  final Color? chunkIndicatorColor;
  final double cursorWidth;
  final double floatingCursorWidth;
  final EdgeInsetsGeometry padding;
  final bool readOnly;
  final int? maxLengthSingleLineRendering;
  final LayerLink startHandleLayerLink;
  final LayerLink endHandleLayerLink;
  final _CodeLineWidgetsLink lineWidgets;

  @override
  RenderObject createRenderObject(BuildContext context) => _CodeFieldRender(
    verticalViewport: verticalViewport,
    horizontalViewport: horizontalViewport,
    verticalScrollbarWidth: verticalScrollbarWidth,
    horizontalScrollbarHeight: horizontalScrollbarHeight,
    codes: codes,
    selection: selection,
    highlightSelections: highlightSelections,
    textStyle: textStyle,
    hasFocus: hasFocus,
    highlighter: highlighter,
    showCursorNotifier: showCursorNotifier,
    floatingCursorNotifier: floatingCursorNotifier,
    onRenderParagraphsChanged: onRenderParagraphsChanged,
    selectionColor: selectionColor,
    highlightColor: highlightColor,
    cursorColor: cursorColor,
    floatingCursorColor: floatingCursorColor,
    cursorLineColor: cursorLineColor,
    chunkIndicatorColor: chunkIndicatorColor,
    cursorWidth: cursorWidth,
    floatingCursorWidth: floatingCursorWidth,
    padding: padding,
    readOnly: readOnly,
    maxLengthSingleLineRendering: maxLengthSingleLineRendering,
    startHandleLayerLink: startHandleLayerLink,
    endHandleLayerLink: endHandleLayerLink,
    lineWidgets: lineWidgets,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _CodeFieldRender renderObject,
  ) {
    renderObject
      ..verticalViewport = verticalViewport
      ..horizontalViewport = horizontalViewport
      ..verticalScrollbarWidth = verticalScrollbarWidth
      ..horizontalScrollbarHeight = horizontalScrollbarHeight
      ..codes = codes
      ..selection = selection
      ..highlightSelections = highlightSelections
      ..textStyle = textStyle
      ..hasFocus = hasFocus
      ..highlighter = highlighter
      ..showCursorNotifier = showCursorNotifier
      ..floatingCursorNotifier = floatingCursorNotifier
      ..onRenderParagraphsChanged = onRenderParagraphsChanged
      ..selectionColor = selectionColor
      ..highlightColor = highlightColor
      ..cursorColor = cursorColor
      ..floatingCursorColor = floatingCursorColor
      ..cursorLineColor = cursorLineColor
      ..chunkIndicatorColor = chunkIndicatorColor
      ..cursorWidth = cursorWidth
      ..floatingCursorWidth = floatingCursorWidth
      ..padding = padding
      ..readOnly = readOnly
      ..maxLengthSingleLineRendering = maxLengthSingleLineRendering
      ..startHandleLayerLink = startHandleLayerLink
      ..endHandleLayerLink = endHandleLayerLink
      ..lineWidgets = lineWidgets;
  }
}

/// The duration used to animate a position to the center of the editor.
const Duration positionCenteringDuration = Duration(milliseconds: 300);

class _CodeFieldRender extends RenderBox implements MouseTrackerAnnotation {
  new({
    required this._verticalViewport,
    required this._horizontalViewport,
    required this._verticalScrollbarWidth,
    required this._horizontalScrollbarHeight,
    required this._codes,
    required this._selection,
    required List<CodeLineSelection>? highlightSelections,
    required this._textStyle,
    required this._hasFocus,
    required this._highlighter,
    required this._showCursorNotifier,
    required this._floatingCursorNotifier,
    required this._onRenderParagraphsChanged,
    required Color selectionColor,
    required Color highlightColor,
    required Color cursorColor,
    required Color floatingCursorColor,
    required double cursorWidth,
    required double floatingCursorWidth,
    required this._padding,
    required this._readOnly,
    required this._startHandleLayerLink,
    required this._endHandleLayerLink,
    required this._lineWidgets,
    Color? cursorLineColor,
    this._chunkIndicatorColor,
    this._maxLengthSingleLineRendering,
  }) : _paint = Paint(),
       _displayParagraphs = [],
       _chunkIndicators = [],
       _cursor = SystemMouseCursors.text {
    _backgroundRender = _CodeFieldExtraRender(
      painters: [
        _CodeCursorLinePainter(cursorLineColor, _selection),
        _CodeFieldSelectionPainter(selectionColor, _selection),
        _CodeFieldHighlightPainter(
          highlightColor,
          highlightSelections ?? const [],
        ),
      ],
    );
    adoptChild(_backgroundRender);
    _foregroundRender = _CodeFieldExtraRender(
      painters: [
        _CodeFieldCursorPainter(
          position: _selection.extent,
          color: cursorColor,
          width: cursorWidth,
          height: 0,
          visible: _showCursorNotifier.value,
        ),
        _CodeFieldFloatingCursorPainter(
          position: _floatingCursorNotifier.value,
          color: floatingCursorColor,
          width: floatingCursorWidth,
          height: 0,
        ),
      ],
    );
    adoptChild(_foregroundRender);
    _calculatePreferredLineHeight();
  }

  ViewportOffset _verticalViewport;
  ViewportOffset? _horizontalViewport;
  double _verticalScrollbarWidth;
  double _horizontalScrollbarHeight;
  CodeLines _codes;
  CodeLineSelection _selection;
  TextStyle _textStyle;
  bool _hasFocus;
  _CodeHighlighter _highlighter;
  ValueNotifier<bool> _showCursorNotifier;
  ValueNotifier<_FloatingCursorState> _floatingCursorNotifier;
  ValueChanged<List<CodeLineRenderParagraph>> _onRenderParagraphsChanged;
  EdgeInsetsGeometry _padding;
  bool _readOnly;
  int? _maxLengthSingleLineRendering;
  Color? _chunkIndicatorColor;

  double? _horizontalViewportSize;
  double? _verticalViewportSize;
  MouseCursor _cursor;

  final Paint _paint;
  final List<CodeLineRenderParagraph> _displayParagraphs;
  final List<_CodeChunkIndicator> _chunkIndicators;
  late final _CodeFieldExtraRender _foregroundRender;
  late final _CodeFieldExtraRender _backgroundRender;
  late double _preferredLineHeight;
  _CodeLineWidgetsLink _lineWidgets;

  /// The room left under lines for line widgets, by line index, and those
  /// indexes in order.
  Map<int, double> _gaps = const {};
  List<int> _gapIndexes = const [];

  set verticalViewport(ViewportOffset value) {
    if (_verticalViewport == value) {
      return;
    }
    if (attached) {
      _verticalViewport.removeListener(markNeedsLayout);
    }
    _verticalViewport = value;
    if (attached) {
      markNeedsLayout();
      _verticalViewport.addListener(markNeedsLayout);
    }
  }

  set horizontalViewport(ViewportOffset? value) {
    if (_horizontalViewport == value) {
      return;
    }
    if (attached) {
      _horizontalViewport?.removeListener(markNeedsLayout);
    }
    _horizontalViewport = value;
    if (attached) {
      markNeedsLayout();
      _horizontalViewport?.addListener(markNeedsLayout);
    }
  }

  set verticalScrollbarWidth(double value) {
    if (_verticalScrollbarWidth == value) {
      return;
    }
    _verticalScrollbarWidth = value;
    markNeedsLayout();
  }

  set horizontalScrollbarHeight(double value) {
    if (_horizontalScrollbarHeight == value) {
      return;
    }
    _horizontalScrollbarHeight = value;
    markNeedsLayout();
  }

  set codes(CodeLines value) {
    if (_codes.equals(value)) {
      return;
    }
    _codes = value;
    markNeedsLayout();
  }

  set selection(CodeLineSelection value) {
    if (_selection == value) {
      return;
    }
    _selection = value;
    _backgroundRender.find<_CodeCursorLinePainter>().selection = value;
    _backgroundRender.find<_CodeFieldSelectionPainter>().selection = value;
    _foregroundRender.find<_CodeFieldCursorPainter>().position = value.extent;
    if (kIsAndroid || kIsIOS) {
      _foregroundRender.find<_CodeFieldCursorPainter>().willDraw =
          _selection.isCollapsed;
    }
    markNeedsLayout();
  }

  set highlightSelections(List<CodeLineSelection>? value) {
    _backgroundRender.find<_CodeFieldHighlightPainter>().selections =
        value ?? const [];
  }

  set textStyle(TextStyle value) {
    if (_textStyle == value) {
      return;
    }
    final comparison = _textStyle.compareTo(value);
    _textStyle = value;
    if (comparison.index >= RenderComparison.layout.index) {
      _calculatePreferredLineHeight();
      markNeedsLayout();
    } else {
      markNeedsPaint();
    }
  }

  TextStyle get textStyle => _textStyle;

  bool get hasFocus => _hasFocus;

  set hasFocus(bool value) {
    if (_hasFocus == value) {
      return;
    }
    _hasFocus = value;
    markNeedsPaint();
  }

  set highlighter(_CodeHighlighter value) {
    if (_highlighter == value) {
      return;
    }
    if (attached) {
      _highlighter.removeListener(markNeedsLayout);
    }
    _highlighter = value;
    if (attached) {
      markNeedsLayout();
      _highlighter.addListener(markNeedsLayout);
    }
  }

  set showCursorNotifier(ValueNotifier<bool> value) {
    if (_showCursorNotifier == value) {
      return;
    }
    if (attached) {
      _showCursorNotifier.removeListener(_onCursorVisibleChanged);
    }
    _showCursorNotifier = value;
    if (attached) {
      _onCursorVisibleChanged();
      _showCursorNotifier.addListener(_onCursorVisibleChanged);
    }
  }

  set floatingCursorNotifier(ValueNotifier<_FloatingCursorState> value) {
    if (_floatingCursorNotifier == value) {
      return;
    }
    if (attached) {
      _floatingCursorNotifier.removeListener(_onFloatingCursorChanged);
    }
    _floatingCursorNotifier = value;
    if (attached) {
      _onFloatingCursorChanged();
      _floatingCursorNotifier.addListener(_onFloatingCursorChanged);
    }
  }

  set lineWidgets(_CodeLineWidgetsLink value) {
    if (_lineWidgets == value) {
      return;
    }
    if (attached) {
      _lineWidgets.removeListener(markNeedsLayout);
      value.addListener(markNeedsLayout);
    }
    _lineWidgets = value;
    markNeedsLayout();
  }

  set onRenderParagraphsChanged(
    ValueChanged<List<CodeLineRenderParagraph>> value,
  ) {
    if (_onRenderParagraphsChanged == value) {
      return;
    }
    _onRenderParagraphsChanged = value;
  }

  set selectionColor(Color value) {
    _backgroundRender.find<_CodeFieldSelectionPainter>().color = value;
  }

  set highlightColor(Color value) {
    _backgroundRender.find<_CodeFieldHighlightPainter>().color = value;
  }

  set cursorColor(Color value) {
    _foregroundRender.find<_CodeFieldCursorPainter>().color = value;
  }

  set floatingCursorColor(Color value) {
    _foregroundRender.find<_CodeFieldFloatingCursorPainter>().color = value;
  }

  set cursorLineColor(Color? value) {
    _backgroundRender.find<_CodeCursorLinePainter>().color = value;
  }

  set chunkIndicatorColor(Color? value) {
    if (_chunkIndicatorColor == value) {
      return;
    }
    _chunkIndicatorColor = value;
    markNeedsPaint();
  }

  set cursorWidth(double value) {
    _foregroundRender.find<_CodeFieldCursorPainter>().width = value;
  }

  set floatingCursorWidth(double value) {
    _foregroundRender.find<_CodeFieldFloatingCursorPainter>().width = value;
  }

  double get cursorWidth {
    return _foregroundRender.find<_CodeFieldCursorPainter>().width;
  }

  double get floatingCursorWidth {
    return _foregroundRender.find<_CodeFieldFloatingCursorPainter>().width;
  }

  double get floatingCursorHeight {
    return _foregroundRender.find<_CodeFieldFloatingCursorPainter>().height;
  }

  ValueNotifier<bool> get showCursorNotifier => _showCursorNotifier;

  /// The [LayerLink] of start selection handle.
  ///
  /// [RenderEditable] is responsible for calculating the [Offset] of this
  /// [LayerLink], which will be used as [CompositedTransformTarget] of start
  /// handle.
  LayerLink get startHandleLayerLink => _startHandleLayerLink;
  LayerLink _startHandleLayerLink;
  set startHandleLayerLink(LayerLink value) {
    if (_startHandleLayerLink == value) {
      return;
    }
    _startHandleLayerLink = value;
    markNeedsPaint();
  }

  /// The [LayerLink] of end selection handle.
  ///
  /// [RenderEditable] is responsible for calculating the [Offset] of this
  /// [LayerLink], which will be used as [CompositedTransformTarget] of end
  /// handle.
  LayerLink get endHandleLayerLink => _endHandleLayerLink;
  LayerLink _endHandleLayerLink;
  set endHandleLayerLink(LayerLink value) {
    if (_endHandleLayerLink == value) {
      return;
    }
    _endHandleLayerLink = value;
    markNeedsPaint();
  }

  /// Track whether position of the start of the selected text is within the
  /// viewport.
  ///
  /// For example, if the text contains "Hello World", and the user selects
  /// "Hello", then scrolls so only "World" is visible, this will become false.
  /// If the user scrolls back so that the "H" is visible again, this will
  /// become true.
  ///
  /// This bool indicates whether the text is scrolled so that the handle is
  /// inside the text field viewport, as opposed to whether it is actually
  /// visible on the screen.
  ValueListenable<bool> get selectionStartInViewport =>
      _selectionStartInViewport;
  final ValueNotifier<bool> _selectionStartInViewport = ValueNotifier<bool>(
    true,
  );

  /// Track whether position of the end of the selected text is within the
  /// viewport.
  ///
  /// For example, if the text contains "Hello World", and the user selects
  /// "World", then scrolls so only "Hello" is visible, this will become
  /// 'false'. If the user scrolls back so that the "d" is visible again, this
  /// will become 'true'.
  ///
  /// This bool indicates whether the text is scrolled so that the handle is
  /// inside the text field viewport, as opposed to whether it is actually
  /// visible on the screen.
  ValueListenable<bool> get selectionEndInViewport => _selectionEndInViewport;
  final ValueNotifier<bool> _selectionEndInViewport = ValueNotifier<bool>(true);

  double get lineHeight => _preferredLineHeight;

  EdgeInsetsGeometry get padding => _padding;

  double get paddingLeft => _padding.resolve(TextDirection.ltr).left;

  double get paddingTop => _padding.resolve(TextDirection.ltr).top;

  double get paddingRight => _padding.resolve(TextDirection.ltr).right;

  double get paddingBottom => _padding.resolve(TextDirection.ltr).bottom;

  set padding(EdgeInsetsGeometry value) {
    if (_padding == value) {
      return;
    }
    final offset =
        value.resolve(TextDirection.ltr).top -
        _padding.resolve(TextDirection.ltr).top;
    if (_verticalViewport.pixels > 0) {
      if (_verticalViewport.pixels + offset < 0) {
        _verticalViewport.correctBy(0);
      } else {
        _verticalViewport.correctBy(offset);
      }
    }
    _padding = value;
    markNeedsLayout();
  }

  set readOnly(bool value) {
    if (_readOnly == value) {
      return;
    }
    _readOnly = value;
    markNeedsPaint();
  }

  int? get maxLengthSingleLineRendering => _maxLengthSingleLineRendering;

  set maxLengthSingleLineRendering(int? value) {
    if (_maxLengthSingleLineRendering == value) {
      return;
    }
    _maxLengthSingleLineRendering = value;
    markNeedsLayout();
  }

  List<CodeLineRenderParagraph> get displayParagraphs => _displayParagraphs;

  Offset get paintOffset =>
      Offset(_horizontalViewport?.pixels ?? 0, _verticalViewport.pixels);

  CodeLineRenderParagraph? findDisplayParagraphByLineIndex(int index) {
    for (final paragraph in _displayParagraphs) {
      if (paragraph.index == index) {
        return paragraph;
      }
    }
    return null;
  }

  CodeLineSelection? setPositionAt({required Offset position}) {
    final localPosition = globalToLocal(position);
    if (!isValidPointer(localPosition)) {
      return null;
    }
    final result = calculateTextPosition(localPosition);
    if (result == null) {
      return null;
    }
    return CodeLineSelection.fromPosition(position: result);
  }

  CodeLineSelection? extendPositionTo({
    required CodeLineSelection oldSelection,
    required Offset position,
    CodeLineSelection? anchor,
    bool allowOverflow = false,
  }) {
    final localPosition = globalToLocal(position);
    if (!allowOverflow && !isValidPointer(localPosition)) {
      return null;
    }
    final result = calculateTextPosition(
      Offset(
        min(size.width, max(0, localPosition.dx)),
        min(
          size.height - _preferredLineHeight / 2,
          max(_preferredLineHeight / 2, localPosition.dy),
        ),
      ),
    );
    if (result == null) {
      return null;
    }
    if (anchor != null) {
      if (result.isBefore(anchor.start)) {
        return CodeLineSelection.fromPosition(position: result).copyWith(
          baseIndex: anchor.end.index,
          baseOffset: anchor.end.offset,
          baseAffinity: anchor.end.affinity,
        );
      }
      if (result.isAfter(anchor.end)) {
        return CodeLineSelection.fromPosition(position: result).copyWith(
          baseIndex: anchor.start.index,
          baseOffset: anchor.start.offset,
          baseAffinity: anchor.start.affinity,
        );
      }
      return anchor;
    }
    return oldSelection.copyWith(
      extentIndex: result.index,
      extentOffset: result.offset,
      extentAffinity: result.affinity,
    );
  }

  CodeLineRange? selectWord({required Offset position}) {
    final localPosition = globalToLocal(position);
    if (!isValidPointer(localPosition)) {
      return null;
    }
    return _selectWord(localPosition);
  }

  /// Scrolls vertically without leaving the scrollable range.
  ///
  /// Landing outside it is not harmless: the offset is then out of range, the
  /// physics start a spring simulation to bring it back, and the reader sees a
  /// bounce where the caller merely asked to show a line.
  void _jumpVerticallyTo(double offset) {
    final maxOffset = _verticalViewportSize;
    _verticalViewport.jumpTo(
      maxOffset == null ? max(0, offset) : min(max(0, offset), maxOffset),
    );
  }

  void makePositionVisible(CodeLinePosition position, [int tryCount = 0]) {
    final offset = calculateTextPositionViewportOffset(position);
    if (offset == null) {
      if (_displayParagraphs.isNotEmpty) {
        // The distance to a line below the viewport is counted from the last
        // displayed line rather than the first: counting from `first` overshot
        // by a whole screen.
        final first = _displayParagraphs.first;
        if (position.index < first.index) {
          _jumpVerticallyTo(
            first.top - _estimatedDistance(position.index, first.index),
          );
        }
        final last = _displayParagraphs.last;
        if (position.index > last.index) {
          _jumpVerticallyTo(
            last.bottom -
                size.height +
                _estimatedDistance(last.index + 1, position.index) +
                _preferredLineHeight,
          );
        }
      }
      if (tryCount < 10) {
        SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
          // Check whether the viewport is still valid.
          final viewport = _verticalViewport;
          if (viewport is ScrollPosition &&
              viewport.context.notificationContext == null) {
            return;
          }
          makePositionVisible(position, tryCount + 1);
        });
      }
      return;
    }
    if (offset.dy < 0) {
      _jumpVerticallyTo(_verticalViewport.pixels + offset.dy);
    } else if (offset.dy > size.height - _preferredLineHeight) {
      _jumpVerticallyTo(
        _verticalViewport.pixels +
            offset.dy -
            (size.height - _preferredLineHeight),
      );
    }
    if (_horizontalViewport != null) {
      if (offset.dx < 0) {
        _horizontalViewport!.jumpTo(_horizontalViewport!.pixels + offset.dx);
      } else if (offset.dx > size.width - _preferredLineHeight) {
        _horizontalViewport!.jumpTo(
          _horizontalViewport!.pixels +
              offset.dx -
              (size.width - _preferredLineHeight),
        );
      }
    }
  }

  void makePositionCenterIfInvisible(
    CodeLinePosition position, {
    int tryCount = 0,
    bool animated = false,
  }) {
    void scrollViewport(ViewportOffset viewport, num target) {
      if (animated) {
        viewport.animateTo(
          target.toDouble(),
          duration: positionCenteringDuration,
          curve: Curves.decelerate,
        );
      } else {
        viewport.jumpTo(target.toDouble());
      }
    }

    final offset = calculateTextPositionViewportOffset(position);
    if (offset == null) {
      if (_displayParagraphs.isNotEmpty) {
        final first = _displayParagraphs.first;
        if (position.index < first.index) {
          final double target = max(
            0,
            first.top -
                _estimatedDistance(position.index, first.index) -
                size.height / 2,
          );
          scrollViewport(_verticalViewport, target);
        }
        final last = _displayParagraphs.last;
        if (position.index > last.index) {
          final double target = min(
            _verticalViewportSize!,
            last.bottom +
                size.height / 2 +
                _preferredLineHeight * (position.index - first.index),
          );
          scrollViewport(_verticalViewport, target);
        }
      }
      if (tryCount < 10) {
        SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
          // Check whether the viewport is still valid.
          final viewport = _verticalViewport;
          if (viewport is ScrollPosition &&
              viewport.context.notificationContext == null) {
            return;
          }
          makePositionCenterIfInvisible(position, tryCount: tryCount + 1);
        });
      }
      return;
    }
    if (offset.dy < paddingTop) {
      final double target = max(
        0,
        _verticalViewport.pixels + offset.dy - size.height / 2,
      );
      scrollViewport(_verticalViewport, target);
    } else if (offset.dy > size.height - _preferredLineHeight - paddingBottom) {
      final double target = min(
        _verticalViewportSize!,
        _verticalViewport.pixels +
            offset.dy +
            _preferredLineHeight -
            size.height / 2,
      );
      scrollViewport(_verticalViewport, target);
    }

    if (_horizontalViewport != null) {
      if (offset.dx < 0) {
        final target = max(
          0,
          _horizontalViewport!.pixels + offset.dx - size.width / 2,
        );
        scrollViewport(_horizontalViewport!, target);
      } else if (offset.dx > size.width - _preferredLineHeight) {
        final target = min(
          _horizontalViewportSize!,
          _horizontalViewport!.pixels +
              offset.dx +
              _preferredLineHeight -
              size.width / 2,
        );
        scrollViewport(_horizontalViewport!, target);
      }
    }
  }

  void forceRepaint() {
    _highlighter.clearCache();
    _displayParagraphs.clear();
    _updateDisplayRenderParagraphs();
    markNeedsPaint();
  }

  void autoScrollWhenDragging(Offset dragPosition) {
    final offset = globalToLocal(dragPosition);
    final unit = _preferredLineHeight;
    if (_verticalViewportSize != null) {
      if (offset.dy < unit) {
        _alignTopEdge(offset: _verticalViewport.pixels - unit);
      } else if (offset.dy > size.height - unit) {
        _alignBottomEdge(offset: _verticalViewport.pixels + unit);
      }
    }
    if (_horizontalViewport != null && _horizontalViewportSize != null) {
      if (offset.dx < unit) {
        _horizontalViewport!.jumpTo(max(0, _horizontalViewport!.pixels - unit));
      } else if (offset.dx > size.width - unit) {
        _horizontalViewport!.jumpTo(
          min(_horizontalViewport!.pixels + unit, _horizontalViewportSize!),
        );
      }
    }
  }

  void autoScrollWhenDraggingFloatingCursor(Offset offset) {
    final unit = _preferredLineHeight;
    if (_verticalViewportSize != null) {
      if (offset.dy == paintBounds.top + paddingTop) {
        _alignTopEdge(offset: _verticalViewport.pixels - unit);
      } else if (offset.dy ==
          paintBounds.bottom - paddingBottom - floatingCursorHeight) {
        _alignBottomEdge(offset: _verticalViewport.pixels + unit);
      }
    }
    if (_horizontalViewport != null && _horizontalViewportSize != null) {
      if (offset.dx < unit) {
        _horizontalViewport!.jumpTo(max(0, _horizontalViewport!.pixels - unit));
      } else if (offset.dx > size.width - unit) {
        _horizontalViewport!.jumpTo(
          min(_horizontalViewport!.pixels + unit, _horizontalViewportSize!),
        );
      }
    }
  }

  int chunkIndicatorHitIndex(Offset position) {
    final localPosition = globalToLocal(position);
    if (!isValidPointer(localPosition)) {
      return -1;
    }
    final index = _chunkIndicators.indexWhere(
      (chunk) => chunk.canExpand && chunk.region.contains(localPosition),
    );
    if (index < 0) {
      return -1;
    }
    return _chunkIndicators[index].index;
  }

  CodeLinePosition? getUpPosition(CodeLinePosition position) {
    final paragraph = findDisplayParagraphByLineIndex(
      position.index,
    );
    if (paragraph == null) {
      return null;
    }
    final offset = paragraph.getOffset(position.textPosition);
    if (offset == null) {
      return null;
    }
    if (offset.dy > 0) {
      return paragraph.getPosition(
        offset - Offset(0, paragraph.preferredLineHeight),
      );
    }
    // The up position is not in this code line
    var upParagraph = findDisplayParagraphByLineIndex(
      position.index - 1,
    )?.paragraph;
    if (upParagraph == null) {
      if (position.index > 0) {
        upParagraph = _buildParagraph(position.index - 1);
      } else {
        return null;
      }
    }
    return CodeLinePosition.from(
      index: position.index - 1,
      position: upParagraph.getPosition(
        Offset(offset.dx, upParagraph.height - upParagraph.preferredLineHeight),
      ),
    );
  }

  CodeLinePosition? getDownPosition(CodeLinePosition position) {
    final paragraph = findDisplayParagraphByLineIndex(
      position.index,
    );
    if (paragraph == null) {
      return null;
    }
    final offset = paragraph.getOffset(position.textPosition);
    if (offset == null) {
      return null;
    }
    if (offset.dy < paragraph.height - paragraph.preferredLineHeight) {
      return paragraph.getPosition(
        offset + Offset(0, paragraph.preferredLineHeight),
      );
    }
    // The up position is not in this code line
    var downParagraph = findDisplayParagraphByLineIndex(
      position.index + 1,
    )?.paragraph;
    if (downParagraph == null) {
      if (position.index < _codes.length - 1) {
        downParagraph = _buildParagraph(position.index + 1);
      } else {
        return null;
      }
    }
    return CodeLinePosition.from(
      index: position.index + 1,
      position: downParagraph.getPosition(Offset(offset.dx, 0)),
    );
  }

  @override
  MouseCursor get cursor => _cursor;

  @override
  PointerEnterEventListener? get onEnter => null;

  @override
  PointerExitEventListener? get onExit => null;

  @override
  bool get validForMouseTracker => true;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    var hitTarget = false;
    if (size.contains(position)) {
      result.add(BoxHitTestEntry(this, position));
      final paragraph = _findDisplayRenderParagraph(
        position + paintOffset,
      );
      final span = paragraph?.getSpanForPosition(
        position - paragraph.offset + paintOffset,
      );
      if (span is MouseTrackerAnnotationTextSpan) {
        result.add(
          HitTestEntry(
            _MouseTrackerAnnotationTextSpan(
              id: paragraph!.index,
              rects: paragraph
                  .getRangeRects(paragraph.getRangeForSpan(span))
                  .map((rect) {
                    return Rect.fromPoints(
                      localToGlobal(
                        rect.topLeft + paragraph.offset - paintOffset,
                      ),
                      localToGlobal(
                        rect.bottomRight + paragraph.offset - paintOffset,
                      ),
                    );
                  })
                  .toList(),
              span: span,
            ),
          ),
        );
      } else if (span is HitTestTarget) {
        result.add(HitTestEntry(span! as HitTestTarget));
      }
      if (_chunkIndicators
          .where((chunk) => chunk.canExpand && chunk.region.contains(position))
          .isNotEmpty) {
        _cursor = SystemMouseCursors.click;
      } else if (span is TextSpan && span.mouseCursor != MouseCursor.defer) {
        _cursor = span.mouseCursor;
      } else {
        _cursor = SystemMouseCursors.text;
      }
      hitTarget = true;
    }
    return hitTarget;
  }

  @override
  bool hitTestSelf(Offset position) => true;

  @override
  void attach(covariant PipelineOwner owner) {
    super.attach(owner);
    _foregroundRender.attach(owner);
    _backgroundRender.attach(owner);
    _verticalViewport.addListener(markNeedsLayout);
    _horizontalViewport?.addListener(markNeedsPaint);
    _highlighter.addListener(markNeedsLayout);
    _lineWidgets.addListener(markNeedsLayout);
    _showCursorNotifier.addListener(_onCursorVisibleChanged);
    _floatingCursorNotifier.addListener(_onFloatingCursorChanged);
  }

  @override
  void detach() {
    _verticalViewport.removeListener(markNeedsLayout);
    _horizontalViewport?.removeListener(markNeedsPaint);
    _highlighter.removeListener(markNeedsLayout);
    _lineWidgets.removeListener(markNeedsLayout);
    _showCursorNotifier.removeListener(_onCursorVisibleChanged);
    _floatingCursorNotifier.removeListener(_onFloatingCursorChanged);
    super.detach();
    _foregroundRender.detach();
    _backgroundRender.detach();
  }

  @override
  void redepthChildren() {
    redepthChild(_foregroundRender);
    redepthChild(_backgroundRender);
    super.redepthChildren();
  }

  @override
  void visitChildren(RenderObjectVisitor visitor) {
    visitor(_foregroundRender);
    visitor(_backgroundRender);
    super.visitChildren(visitor);
  }

  @override
  void markNeedsPaint() {
    super.markNeedsPaint();
    _chunkIndicators.clear();
    _backgroundRender.markNeedsPaint();
    _foregroundRender.markNeedsPaint();
  }

  @override
  void performLayout() {
    // _Trace.begin('CodeField performLayout');
    assert(
      constraints.maxWidth > 0 && constraints.maxWidth != double.infinity,
      '_CodeField should have an explicit width.',
    );
    assert(
      constraints.maxHeight > 0 && constraints.maxHeight != double.infinity,
      '_CodeField should have an explicit height.',
    );
    size = Size(constraints.maxWidth, constraints.maxHeight);
    _foregroundRender.layout(constraints);
    _backgroundRender.layout(constraints);
    if (_horizontalViewport != null) {
      _horizontalViewport!.applyViewportDimension(size.width);
    }
    _verticalViewport.applyViewportDimension(size.height);
    _updateGaps();
    _updateDisplayRenderParagraphs();
    // _Trace.end('CodeField performLayout');
  }

  /// Maps the room line widgets take under lines of the text to the lines
  /// shown. A line folded away gives its room to the fold's first line.
  void _updateGaps() {
    final gaps = <int, double>{};
    _lineWidgets.heights.forEach((line, height) {
      final index = _codes.lineIndex2Index(line).index;
      if (index >= 0) {
        gaps[index] = (gaps[index] ?? 0) + height;
      }
    });
    _gaps = gaps;
    _gapIndexes = gaps.keys.toList()..sort();
  }

  /// The estimated distance from the top of the line at [from] to the top of
  /// the line at [to]: a line height for each line, plus the room under it.
  double _estimatedDistance(int from, int to) {
    var distance = (to - from) * _preferredLineHeight;
    for (final index in _gapIndexes) {
      if (index >= to) {
        break;
      }
      if (index >= from) {
        distance += _gaps[index]!;
      }
    }
    return distance;
  }

  /// The line whose estimated extent, with the room under it, holds [y],
  /// measured from the top of the first line.
  int _estimatedIndexAt(double y) {
    double gaps = 0;
    for (final index in _gapIndexes) {
      final gapTop = (index + 1) * _preferredLineHeight + gaps;
      if (y < gapTop) {
        break;
      }
      final gap = _gaps[index]!;
      if (y < gapTop + gap) {
        return index;
      }
      gaps += gap;
    }
    return ((y - gaps) / _preferredLineHeight).floor();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    // _Trace.begin('CodeField paint');
    context.paintChild(_backgroundRender, offset);

    final canvas = context.canvas
      ..save()
      ..clipRect(
        Rect.fromLTWH(offset.dx, offset.dy, size.width, size.height),
      );
    _drawText(canvas, offset);
    canvas.restore();

    _updateSelectionExtentsVisibility(offset);

    context.paintChild(_foregroundRender, offset);

    final startHandlePosition = calculateTextPositionViewportOffset(
      _selection.start,
    );
    if (startHandlePosition != null) {
      _drawHandleLayer(
        context,
        _startHandleLayerLink,
        startHandlePosition,
        offset + Offset(0, _preferredLineHeight),
      );
    }
    final endHandlePosition = calculateTextPositionViewportOffset(
      _selection.end,
    );
    if (endHandlePosition != null) {
      _drawHandleLayer(
        context,
        _endHandleLayerLink,
        endHandlePosition,
        offset + Offset(0, _preferredLineHeight),
      );
    }
    // _Trace.end('CodeField paint');
  }

  @override
  void dispose() {
    _foregroundRender.dispose();
    _backgroundRender.dispose();
    super.dispose();
  }

  CodeLinePosition? calculateTextPosition(Offset localPosition) {
    final offset = localPosition + paintOffset;
    final target = _findDisplayRenderParagraph(
      offset,
      true,
    );
    if (target == null) {
      return null;
    }
    return target.getPosition(offset - target.offset);
  }

  Offset? calculateTextPositionViewportOffset(CodeLinePosition position) {
    final paragraph = findDisplayParagraphByLineIndex(
      position.index,
    );
    if (paragraph == null) {
      return null;
    }
    final offset = paragraph.getOffset(position);
    if (offset == null) {
      return null;
    }
    return offset + paragraph.offset - paintOffset;
  }

  Offset? calculateTextPositionScreenOffset(
    CodeLinePosition position,
    bool rightBottom,
  ) {
    final offset = calculateTextPositionViewportOffset(position);
    if (offset != null) {
      return localToGlobal(
        rightBottom ? offset + Offset(0, _preferredLineHeight) : offset,
      );
    }
    return null;
  }

  /// Bounds the number of layout cycles, the way `RenderViewport` does with
  /// `_maxLayoutCycles`.
  static const int _kMaxLayoutCycles = 10;

  /// [cycle] counts how many times this layout has already restarted itself.
  ///
  /// Laying out may correct the scroll offset, and a corrected offset asks for
  /// another layout. That recursion had no limit and did not always converge:
  /// `applyContentDimensions` below starts a ballistic activity when the offset
  /// is out of range, the activity moves the offset again, and the next cycle
  /// sees the same mismatch. The application froze hard — the stack was
  /// thousands of frames of this method.
  ///
  /// The estimate that drives it cannot be exact in principle: the height of
  /// the lines outside the viewport is guessed as one grid line each, while a
  /// wrapped line takes more. So the loop needs a bound rather than a better
  /// guess. Stopping early costs at most one imprecise frame: the next layout
  /// starts from the corrected offset and settles.
  void _updateDisplayRenderParagraphs([int cycle = 0]) {
    if (cycle > _kMaxLayoutCycles) {
      return;
    }
    final double effectiveWidth;
    if (_horizontalViewport == null) {
      effectiveWidth = constraints.maxWidth - _padding.horizontal;
    } else {
      effectiveWidth = double.infinity;
    }
    final target = _verticalViewport.pixels;
    if (_displayParagraphs.isEmpty) {
      // Move the scroll offset to zero
      final int startIndex;
      if (target <= paddingTop) {
        startIndex = 0;
      } else {
        startIndex = min(
          _estimatedIndexAt(target - paddingTop),
          _codes.length - 1,
        );
      }
      _displayParagraphs.addAll(
        _buildDisplayRenderParagraphs(startIndex, effectiveWidth),
      );
    } else {
      if (_codes.length <= _displayParagraphs.first.index) {
        _displayParagraphs.clear();
        _updateDisplayRenderParagraphs(cycle + 1);
        return;
      }
      if (target < _displayParagraphs.first.top) {
        var startIndex = 0;
        double delta = 0;
        var offset = _displayParagraphs.first.top;
        for (var i = _displayParagraphs.first.index - 1; i >= 0; i--) {
          final paragraph = _buildParagraph(i, effectiveWidth);
          delta += paragraph.height - _preferredLineHeight;
          offset -= paragraph.height + (_gaps[i] ?? 0);
          if (target >= offset) {
            startIndex = i;
            break;
          }
        }
        _verticalViewport.correctBy(delta);
        _displayParagraphs.clear();
        _displayParagraphs.addAll(
          _buildDisplayRenderParagraphs(startIndex, effectiveWidth),
        );
      } else if (target > _displayParagraphs.last.bottom) {
        final int startIndex;
        if (target <= paddingTop) {
          startIndex = 0;
        } else {
          startIndex = min(
            _estimatedIndexAt(target - paddingTop),
            _codes.length - 1,
          );
        }
        _displayParagraphs.clear();
        _displayParagraphs.addAll(
          _buildDisplayRenderParagraphs(startIndex, effectiveWidth),
        );
      } else {
        var startIndex = -1;
        double delta = 0;
        for (final paragraph in _displayParagraphs) {
          if (target <= paragraph.bottom) {
            startIndex = paragraph.index;
            break;
          }
          delta += paragraph.paragraph.height - _preferredLineHeight;
        }
        assert(startIndex >= 0, 'startIndex must have been found');
        _verticalViewport.correctBy(-delta);
        _displayParagraphs.clear();
        _displayParagraphs.addAll(
          _buildDisplayRenderParagraphs(startIndex, effectiveWidth),
        );
      }
    }
    // The codes length maybe changed, this will make the displayParagraphs
    // empty.
    if (_displayParagraphs.isEmpty) {
      _updateDisplayRenderParagraphs(cycle + 1);
      return;
    }
    final totalHeight =
        _displayParagraphs.last.bottom +
        _estimatedDistance(_displayParagraphs.last.index + 1, _codes.length) +
        paddingBottom;
    _verticalViewportSize = max(0, totalHeight - size.height);
    if (_verticalViewport.pixels > _verticalViewportSize!) {
      _verticalViewport.correctBy(
        _verticalViewportSize! - _verticalViewport.pixels,
      );
    }
    _verticalViewport.applyContentDimensions(0, _verticalViewportSize!);
    if (_horizontalViewport != null) {
      final maxWidth = _displayParagraphs.map((e) => e.width).reduce(max);
      _horizontalViewportSize = max(
        0,
        maxWidth + _padding.horizontal - size.width,
      );
      _horizontalViewport!.applyContentDimensions(0, _horizontalViewportSize!);
    }
    // applyContentDimensions will change the _verticalViewport.pixels, we
    // should
    // rebuild — but only while there is something above to build.
    //
    // The gap at the top also appears when the offset is simply out of range, a
    // hair above the first line, left by physics that have not settled yet.
    // Rebuilding cannot close that gap: line 0 is already the first one shown.
    // Layout then asked for layout, and the ballistic activity that would have
    // pulled the offset back to zero was restarted by every frame and never got
    // to run. The offset stayed a fraction of a point above the top and the
    // editor shuddered there for as long as the file was open.
    if (_displayParagraphs.first.index > 0 &&
        _displayParagraphs.first.offset.dy >
            _verticalViewport.pixels + paddingTop) {
      _updateDisplayRenderParagraphs(cycle + 1);
      return;
    }

    _onRenderParagraphsChanged(
      _displayParagraphs
          .map(
            (e) => e.copyWith(
              offset: Offset(
                e.offset.dx - (_horizontalViewport?.pixels ?? 0),
                e.offset.dy - _verticalViewport.pixels,
              ),
            ),
          )
          .toList(),
    );
    _lineWidgets.onTextLaidOut?.call();
  }

  void _drawText(Canvas canvas, Offset offset) {
    if (_displayParagraphs.isEmpty) {
      return;
    }
    canvas
      ..save()
      ..translate(offset.dx, offset.dy);
    for (final paragraph in _displayParagraphs) {
      final drawOffset = paragraph.offset - paintOffset;
      paragraph.draw(canvas, drawOffset);
      _drawChunkIndicatorIfNeeded(canvas, paragraph, drawOffset);
    }
    canvas.restore();
  }

  void _drawChunkIndicatorIfNeeded(
    Canvas canvas,
    CodeLineRenderParagraph paragraph,
    Offset offset,
  ) {
    if (!paragraph.chunkParent && !paragraph.chunkLongText) {
      return;
    }
    final chunkIndicatorColor =
        _chunkIndicatorColor ?? _textStyle.color?.withAlpha(128);
    if (chunkIndicatorColor == null ||
        chunkIndicatorColor == Colors.transparent) {
      return;
    }
    final end = paragraph.getOffset(
      TextPosition(offset: paragraph.length),
    );
    if (end == null) {
      return;
    }
    final region = _drawChunkIndicator(
      canvas,
      chunkIndicatorColor,
      offset + end,
    );
    _chunkIndicators.add(
      _CodeChunkIndicator(region, paragraph.index, paragraph.chunkParent),
    );
  }

  Rect _drawChunkIndicator(Canvas canvas, Color color, Offset offset) {
    _paint.color = color;
    final dy = _preferredLineHeight / 2 + 1;
    const double radius = 1;
    const double start = 3;
    const double interval = 3;
    canvas
      ..drawCircle(offset + Offset(start, dy), radius, _paint)
      ..drawCircle(offset + Offset(start + interval, dy), radius, _paint)
      ..drawCircle(
        offset + Offset(start + interval * 2, dy),
        radius,
        _paint,
      );
    return Rect.fromLTWH(
      offset.dx + start - radius,
      offset.dy,
      start + interval * 2 + radius,
      _preferredLineHeight,
    );
  }

  void _drawHandleLayer(
    PaintingContext context,
    LayerLink layer,
    Offset position,
    Offset offset,
  ) {
    final point = Offset(
      clampDouble(position.dx, 0, size.width),
      clampDouble(position.dy, 0, size.height),
    );
    context.pushLayer(
      LeaderLayer(link: layer, offset: point + offset),
      super.paint,
      Offset.zero,
    );
  }

  void _updateSelectionExtentsVisibility(Offset effectiveOffset) {
    if (!kIsAndroid && !kIsIOS) {
      return;
    }
    final visibleRegion = Offset.zero & size;
    // Check if the selection is visible with an approximation because a
    // difference between rounded and unrounded values causes the caret to be
    // reported as having a slightly (< 0.5) negative y offset. This rounding
    // happens in paragraph.cc's layout and TextPainter's
    // _applyFloatingPointHack. Ideally, the rounding mismatch will be fixed and
    // this can be changed to be a strict check instead of an approximation.
    const visibleRegionSlop = 0.5;
    final startOffset = calculateTextPositionViewportOffset(
      _selection.start,
    );
    if (startOffset == null) {
      _selectionStartInViewport.value = false;
    } else {
      _selectionStartInViewport.value = visibleRegion
          .inflate(visibleRegionSlop)
          .contains(startOffset);
    }
    final endOffset = calculateTextPositionViewportOffset(
      _selection.end,
    );
    if (endOffset == null) {
      _selectionEndInViewport.value = false;
    } else {
      _selectionEndInViewport.value = visibleRegion
          .inflate(visibleRegionSlop)
          .contains(
            endOffset.dy < 0
                ? endOffset
                : endOffset + Offset(0, _preferredLineHeight),
          );
    }
  }

  void _calculatePreferredLineHeight() {
    final painter = TextPainter(textDirection: TextDirection.ltr)
      ..text = TextSpan(text: '0', style: _textStyle);
    _preferredLineHeight = painter.preferredLineHeight;
    _foregroundRender.find<_CodeFieldCursorPainter>().height =
        painter.preferredLineHeight;
    _foregroundRender.find<_CodeFieldFloatingCursorPainter>().height =
        painter.preferredLineHeight;
  }

  void _onCursorVisibleChanged() {
    _foregroundRender.find<_CodeFieldCursorPainter>().visible =
        _showCursorNotifier.value;
  }

  void _onFloatingCursorChanged() {
    _foregroundRender.find<_CodeFieldFloatingCursorPainter>().position =
        _floatingCursorNotifier.value;
  }

  bool isValidPointer(Offset localPosition) {
    if (localPosition.dx <= 0 ||
        localPosition.dx >= size.width - _verticalScrollbarWidth) {
      return false;
    }
    if (localPosition.dy <= 0) {
      return false;
    }
    if (localPosition.dy >=
        size.height -
            ((_horizontalViewportSize ?? -1) <= 0
                ? 0
                : _horizontalScrollbarHeight)) {
      return false;
    }
    return true;
  }

  bool isValidPointer2(Offset globalPosition) {
    final localPosition = globalToLocal(globalPosition);
    return isValidPointer(localPosition);
  }

  CodeLineRange? _selectWord(Offset localPosition) {
    final offset = localPosition + paintOffset;
    final target = _findDisplayRenderParagraph(offset);
    if (target == null) {
      return null;
    }
    final range = target.getWord(offset - target.offset);
    if (range.isCollapsed) {
      return null;
    }
    return range;
  }

  CodeLineRenderParagraph? _findDisplayRenderParagraph(
    Offset offset, [
    bool canOverflow = false,
  ]) {
    for (final paragraph in _displayParagraphs) {
      if (paragraph.inVerticalRange(offset)) {
        return paragraph;
      }
    }
    if (canOverflow && _displayParagraphs.isNotEmpty) {
      final top = _displayParagraphs.first;
      if (offset.dy <= top.bottom) {
        return top;
      }
      final bottom = _displayParagraphs.last;
      if (offset.dy >= bottom.top) {
        return bottom;
      }
    }
    return null;
  }

  void _alignTopEdge({double? offset}) {
    final position = offset ?? _verticalViewport.pixels;
    if (position < paddingTop) {
      _verticalViewport.jumpTo(max(position, 0));
    } else {
      final scroll =
          position ~/ _preferredLineHeight * _preferredLineHeight + paddingTop;
      if (scroll < _verticalViewport.pixels) {
        _verticalViewport.jumpTo(scroll);
      }
    }
  }

  void _alignBottomEdge({double? offset}) {
    final viewportMax = _verticalViewportSize;
    if (viewportMax == null) {
      return;
    }
    final position = offset ?? _verticalViewport.pixels;
    if (position > viewportMax - paddingBottom) {
      _verticalViewport.jumpTo(min(position, viewportMax));
    } else {
      final delta =
          (size.height / _preferredLineHeight).ceil() * _preferredLineHeight -
          size.height;
      final scroll =
          position ~/ _preferredLineHeight * _preferredLineHeight +
          delta +
          paddingTop;
      if (scroll > _verticalViewport.pixels) {
        _verticalViewport.jumpTo(min(scroll, viewportMax));
      }
    }
  }

  List<CodeLineRenderParagraph> _buildDisplayRenderParagraphs(
    int startIndex,
    double maxWidth,
  ) {
    var offset = _estimatedDistance(0, startIndex);
    final paragraphs = <CodeLineRenderParagraph>[];
    for (var i = startIndex; i < _codes.length; i++) {
      final paragraph = _buildParagraph(i, maxWidth);
      final gap = _gaps[i] ?? 0;
      _displayParagraphs.add(
        CodeLineRenderParagraph(
          index: i,
          paragraph: paragraph,
          offset: Offset(paddingLeft, offset + paddingTop),
          chunkParent: _codes[i].chunkParent,
          chunkLongText: paragraph.trucated,
          gap: gap,
        ),
      );
      offset += paragraph.height + gap;
      if (offset + paddingTop >= _verticalViewport.pixels + size.height) {
        break;
      }
    }
    return paragraphs;
  }

  IParagraph _buildParagraph(int index, [double? maxWidth]) {
    return _highlighter.build(
      index: index,
      style: _textStyle,
      maxWidth:
          maxWidth ??
          (_horizontalViewport == null
              ? size.width - padding.horizontal
              : double.infinity),
      maxLengthSingleLineRendering: _maxLengthSingleLineRendering,
    );
  }
}

class _CodeChunkIndicator {
  const new(this.region, this.index, this.canExpand);

  final Rect region;
  final int index;
  final bool canExpand;
}

abstract class _CodeFieldExtraPainter extends ChangeNotifier {
  void paint(Canvas canvas, Size size, _CodeFieldRender render);
}

class _CodeFieldExtraRender extends RenderBox {
  new({required this.painters});

  final List<_CodeFieldExtraPainter> painters;

  @override
  _CodeFieldRender? get parent => super.parent as _CodeFieldRender?;

  @override
  bool get isRepaintBoundary => true;

  @override
  bool get sizedByParent => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    final parent = this.parent;
    assert(parent != null, 'parent must not be null');
    // _Trace.begin('CodeField ExtraRender');
    final canvas = context.canvas
      ..save()
      ..clipRect(
        Rect.fromLTWH(offset.dx, offset.dy, size.width, size.height),
      );
    for (final painter in painters) {
      painter.paint(context.canvas, size, parent!);
    }
    canvas.restore();
    // _Trace.end('CodeField ExtraRender');
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    for (final painter in painters) {
      painter.addListener(markNeedsPaint);
    }
  }

  @override
  void detach() {
    for (final painter in painters) {
      painter.removeListener(markNeedsPaint);
    }
    super.detach();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  T find<T extends _CodeFieldExtraPainter>() {
    T? result;
    for (final painter in painters) {
      if (painter is T) {
        result = painter;
        break;
      }
    }
    assert(result != null, 'Failed to find $T');
    return result!;
  }
}

class _CodeCursorLinePainter extends _CodeFieldExtraPainter {
  new(this._color, this._selection) : _paint = Paint() {
    _paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
  }

  final Paint _paint;
  Color? _color;
  CodeLineSelection _selection;

  set color(Color? value) {
    if (_color == value) {
      return;
    }
    _color = value;
    notifyListeners();
  }

  set selection(CodeLineSelection value) {
    if (_selection == value) {
      return;
    }
    _selection = value;
    notifyListeners();
  }

  @override
  void paint(Canvas canvas, Size size, _CodeFieldRender render) {
    if (_color == null || _color == Colors.transparent || _color!.a == 0) {
      return;
    }
    if (!_selection.isCollapsed) {
      return;
    }
    final paragraph = render.findDisplayParagraphByLineIndex(
      _selection.extentIndex,
    );
    if (paragraph == null) {
      return;
    }
    var offset = paragraph.getOffset(_selection.extent);
    if (offset == null) {
      return;
    }
    offset += paragraph.offset - render.paintOffset;
    if (offset.dy + paragraph.preferredLineHeight < 0 ||
        offset.dy >= size.height) {
      return;
    }
    _paint.color = _color!;
    canvas
      ..drawLine(
        Offset(0, offset.dy),
        Offset(size.width, offset.dy),
        _paint,
      )
      ..drawLine(
        Offset(0, offset.dy + paragraph.preferredLineHeight),
        Offset(size.width, offset.dy + paragraph.preferredLineHeight),
        _paint,
      );
  }
}

abstract class _CodeFieldSelectionsPainter extends _CodeFieldExtraPainter {
  new(this._color, this._selections) : _paint = Paint();

  static const Offset _newLinePadding = Offset(5, 0);

  final Paint _paint;
  Color _color;
  List<CodeLineSelection> _selections;

  set color(Color value) {
    if (_color == value) {
      return;
    }
    _color = value;
    notifyListeners();
  }

  set selections(List<CodeLineSelection> value) {
    if (listEquals(_selections, value)) {
      return;
    }
    _selections = value;
    notifyListeners();
  }

  @override
  void paint(Canvas canvas, Size size, _CodeFieldRender render) {
    if (_color == Colors.transparent || _color.a == 0) {
      return;
    }
    final paragraphs = render.displayParagraphs;
    if (paragraphs.isEmpty) {
      return;
    }
    for (final selection in _selections) {
      if (selection.isCollapsed) {
        continue;
      }
      int startIndex;
      int endIndex;
      for (final paragraph in paragraphs) {
        final start = selection.start;
        final end = selection.end;
        if (paragraph.index < start.index || paragraph.index > end.index) {
          continue;
        }
        if (paragraph.index == start.index) {
          startIndex = start.offset;
        } else {
          startIndex = 0;
        }
        if (paragraph.index == end.index) {
          endIndex = end.offset;
        } else {
          endIndex = paragraph.length;
        }
        final List<Rect> rects;
        if (startIndex == endIndex) {
          final offset = paragraph.getOffset(
            TextPosition(offset: startIndex),
          );
          if (offset == null) {
            rects = const [];
          } else {
            rects = [
              Rect.fromLTWH(
                offset.dx,
                offset.dy,
                0,
                paragraph.preferredLineHeight,
              ),
            ];
          }
        } else {
          rects = paragraph.getRangeRects(
            TextRange(start: startIndex, end: endIndex),
          );
        }
        if (rects.isEmpty) {
          continue;
        }
        for (final rect in rects) {
          if (rect == rects.last && paragraph.index < end.index) {
            _drawRect(
              canvas,
              Rect.fromPoints(rect.topLeft, rect.bottomRight + _newLinePadding),
              paragraph.offset - render.paintOffset,
            );
          } else if (!rect.isEmpty) {
            _drawRect(canvas, rect, paragraph.offset - render.paintOffset);
          }
        }
      }
    }
  }

  void _drawRect(Canvas canvas, Rect rect, Offset offset) {
    _paint.color = _color;
    canvas.drawRect(
      Rect.fromPoints(rect.topLeft + offset, rect.bottomRight + offset),
      _paint,
    );
  }
}

class _CodeFieldSelectionPainter extends _CodeFieldSelectionsPainter {
  new(Color color, CodeLineSelection selection) : super(color, [selection]);

  set selection(CodeLineSelection value) {
    selections = [value];
  }
}

class _CodeFieldHighlightPainter extends _CodeFieldSelectionsPainter {
  new(super._color, super._selections);
}

class _CodeFieldCursorPainter extends _CodeFieldExtraPainter {
  new({
    required this._position,
    required this._color,
    required this._width,
    required this._height,
    required this._visible,
  }) : _willDraw = true,
       _paint = Paint();

  final Paint _paint;
  CodeLinePosition _position;
  Color _color;
  double _width;
  double _height;
  bool _visible;
  bool _willDraw;

  set position(CodeLinePosition value) {
    if (_position == value) {
      return;
    }
    _position = value;
    notifyListeners();
  }

  set color(Color value) {
    if (_color == value) {
      return;
    }
    _color = value;
    notifyListeners();
  }

  double get width => _width;

  set width(double value) {
    if (_width == value) {
      return;
    }
    _width = value;
    notifyListeners();
  }

  set height(double value) {
    if (_height == value) {
      return;
    }
    _height = value;
    notifyListeners();
  }

  set visible(bool value) {
    if (_visible == value) {
      return;
    }
    _visible = value;
    notifyListeners();
  }

  set willDraw(bool value) {
    if (_willDraw == value) {
      return;
    }
    _willDraw = value;
    notifyListeners();
  }

  @override
  void paint(Canvas canvas, Size size, _CodeFieldRender render) {
    if (!_visible ||
        !_willDraw ||
        _color == Colors.transparent ||
        _color.a == 0) {
      return;
    }
    final paragraph = render.findDisplayParagraphByLineIndex(_position.index);
    if (paragraph == null) {
      return;
    }
    var offset = paragraph.getOffset(_position);
    if (offset == null) {
      return;
    }
    offset += paragraph.offset - render.paintOffset;
    if (offset.dx + _width < 0 ||
        offset.dx >= size.width ||
        offset.dy + _height < 0 ||
        offset.dy >= size.height) {
      return;
    }
    _drawCaret(canvas, offset, size);
  }

  void _drawCaret(Canvas canvas, Offset offset, Size size) {
    _paint.color = _color;
    canvas.drawRRect(
      RRect.fromRectXY(
        Rect.fromLTWH(offset.dx - _width / 2, offset.dy, _width, _height),
        _width / 2,
        _width / 2,
      ),
      _paint,
    );
  }
}

class _CodeFieldFloatingCursorPainter extends _CodeFieldExtraPainter {
  new({
    required this._position,
    required this._color,
    required this._width,
    required this._height,
  }) : _paint = Paint();

  final Paint _paint;
  _FloatingCursorState _position;
  Color _color;
  double _width;
  double _height;

  set position(_FloatingCursorState value) {
    if (_position == value) {
      return;
    }
    _position = value;
    notifyListeners();
  }

  set color(Color value) {
    if (_color == value) {
      return;
    }
    _color = value;
    notifyListeners();
  }

  double get width => _width;

  set width(double value) {
    if (_width == value) {
      return;
    }
    _width = value;
    notifyListeners();
  }

  double get height => _height;

  set height(double value) {
    if (_height == value) {
      return;
    }
    _height = value;
    notifyListeners();
  }

  @override
  void paint(Canvas canvas, Size size, _CodeFieldRender render) {
    if (!_position.isActive() ||
        _color == Colors.transparent ||
        _color.a == 0) {
      return;
    }
    _drawFloatingCaret(canvas, _position.floatingCursorOffset!, size);
    if (_position.previewCursorOffset != null) {
      _drawPreviewCursor(canvas, _position.previewCursorOffset!, size);
    }
  }

  void _drawFloatingCaret(Canvas canvas, Offset offset, Size size) {
    final caretRect = RRect.fromRectXY(
      Rect.fromLTWH(offset.dx - _width / 2, offset.dy, _width, _height),
      _width / 2,
      _width / 2,
    );
    final path = Path()..addRRect(caretRect);

    canvas.drawShadow(path, Colors.black, 4, true);

    _paint.color = _color;
    canvas.drawRRect(
      RRect.fromRectXY(
        Rect.fromLTWH(offset.dx - _width / 2, offset.dy, _width, _height),
        _width / 2,
        _width / 2,
      ),
      _paint,
    );
  }

  void _drawPreviewCursor(Canvas canvas, Offset offset, Size size) {
    _paint.color = _color.withAlpha(150);
    canvas.drawRRect(
      RRect.fromRectXY(
        Rect.fromLTWH(offset.dx - _width / 2, offset.dy, _width, _height),
        _width / 2,
        _width / 2,
      ),
      _paint,
    );
  }
}

extension _GlobalKeyExtension on GlobalKey {
  _CodeFieldRender? get render {
    final context = currentContext;
    if (context is! RenderObjectElement || !context.mounted) {
      return null;
    }

    final render = context.renderObject;
    if (render is! _CodeFieldRender || !render.attached || !render.hasSize) {
      return null;
    }

    return render;
  }
}
