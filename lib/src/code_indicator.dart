part of 'ez_editor.dart';

const int _kDefaultMinNumberCount = 3;
const Size _kDefaultChunkIndicatorSize = Size(7, 7);

/// A notifier that holds the current code indicator value.
typedef CodeIndicatorValueNotifier = ValueNotifier<CodeIndicatorValue?>;

/// Builds a code indicator widget.
typedef CodeIndicatorBuilder = Widget Function(
  BuildContext context,
  CodeLineEditingController editingController,
  CodeChunkController chunkController,
  CodeIndicatorValueNotifier notifier,
);

/// The render values used by code indicators.
@immutable
class CodeIndicatorValue {
  /// Creates a code indicator value.
  const new({required this.paragraphs, this.focusedIndex = -1});

  /// The rendered paragraphs used by the indicator.
  final List<CodeLineRenderParagraph> paragraphs;

  /// The index of the focused paragraph, or -1 if none.
  final int focusedIndex;

  @override
  int get hashCode => Object.hashAll([paragraphs, focusedIndex]);

  @override
  bool operator ==(Object other) {
    if (other is! CodeIndicatorValue) {
      return false;
    }
    return listEquals(other.paragraphs, paragraphs) &&
        other.focusedIndex == focusedIndex;
  }

  /// Creates a copy with the specified fields replaced.
  CodeIndicatorValue copyWith({
    List<CodeLineRenderParagraph>? paragraphs,
    int? focusedIndex,
  }) {
    return CodeIndicatorValue(
      paragraphs: paragraphs ?? this.paragraphs,
      focusedIndex: focusedIndex ?? this.focusedIndex,
    );
  }
}

/// The default line number indicator.
class DefaultCodeLineNumber extends LeafRenderObjectWidget {
  /// Creates a default code line number.
  const new({
    super.key,
    required this.notifier,
    required this.controller,
    this.textStyle,
    this.focusedTextStyle,
    this.minNumberCount,
    this.customLineIndex2Text,
  });

  /// The controller used by this widget.
  final CodeLineEditingController controller;

  /// The notifier for indicator updates.
  final CodeIndicatorValueNotifier notifier;

  /// The text style used to paint line numbers.
  final TextStyle? textStyle;

  /// The text style used for the focused line number.
  final TextStyle? focusedTextStyle;

  /// The minimum number of digits to reserve space for.
  final int? minNumberCount;

  /// An optional callback that formats a zero-based line index.
  final String Function(int lineIndex)? customLineIndex2Text;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      CodeLineNumberRenderObject(
        controller: controller,
        notifier: notifier,
        textStyle: textStyle ?? _useCodeTextStyle(context, false),
        focusedTextStyle: focusedTextStyle ?? _useCodeTextStyle(context, true),
        minNumberCount: minNumberCount ?? _kDefaultMinNumberCount,
        custonLineIndex2Text: customLineIndex2Text,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant CodeLineNumberRenderObject renderObject,
  ) {
    renderObject
      ..controller = controller
      ..notifier = notifier
      ..textStyle = textStyle ?? _useCodeTextStyle(context, false)
      ..focusedTextStyle = focusedTextStyle ?? _useCodeTextStyle(context, true)
      ..minNumberCount = minNumberCount ?? _kDefaultMinNumberCount;
    super.updateRenderObject(context, renderObject);
  }

  TextStyle _useCodeTextStyle(BuildContext context, bool focused) {
    final editor = context.findAncestorWidgetOfExactType<_CodeEditable>();
    assert(editor != null, 'Must be a descendant of CodeEditor');
    return editor!.textStyle.copyWith(
      color: focused ? null : editor.textStyle.color?.withAlpha(128),
    );
  }
}

/// The default code chunk indicator.
class DefaultCodeChunkIndicator extends LeafRenderObjectWidget {
  /// Creates a default code chunk indicator.
  const new({
    super.key,
    required this.width,
    required this.controller,
    required this.notifier,
    this.painter,
    this.collapseIndicatorVisible = true,
    this.expandIndicatorVisible = true,
  });

  /// The width of the indicator.
  final double width;

  /// The controller used by this widget.
  final CodeChunkController controller;

  /// The notifier for indicator updates.
  final CodeIndicatorValueNotifier notifier;

  /// The painter used to draw the indicators.
  final CodeChunkIndicatorPainter? painter;

  /// Whether the collapse indicator is visible.
  final bool collapseIndicatorVisible;

  /// Whether the expand indicator is visible.
  final bool expandIndicatorVisible;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      CodeChunkIndicatorRenderObject(
        width: width,
        controller: controller,
        notifier: notifier,
        painter:
            painter ??
            DefaultCodeChunkIndicatorPainter(color: _useCodeTextColor(context)),
        collapseIndicatorVisible: collapseIndicatorVisible,
        expandIndicatorVisible: expandIndicatorVisible,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant CodeChunkIndicatorRenderObject renderObject,
  ) {
    renderObject
      ..width = width
      ..controller = controller
      ..notifier = notifier
      ..painter =
          painter ??
          DefaultCodeChunkIndicatorPainter(color: _useCodeTextColor(context))
      ..collapseIndicatorVisible = collapseIndicatorVisible
      ..expandIndicatorVisible = expandIndicatorVisible;
    super.updateRenderObject(context, renderObject);
  }

  Color? _useCodeTextColor(BuildContext context) {
    final editor = context.findAncestorWidgetOfExactType<_CodeEditable>();
    assert(editor != null, 'Must be a descendant of CodeEditor');
    return editor!.textStyle.color?.withAlpha(128);
  }
}

/// Paints collapse and expand indicators for code chunks.
abstract class CodeChunkIndicatorPainter {
  /// Paints the collapse indicator.
  void paintCollapseIndicator(Canvas canvas, Size container);

  /// Paints the expand indicator.
  void paintExpandIndicator(Canvas canvas, Size container);
}

/// The default painter for code chunk indicators.
class DefaultCodeChunkIndicatorPainter implements CodeChunkIndicatorPainter {
  /// Creates a default code chunk indicator painter.
  new({
    this.color,
    this.size = _kDefaultChunkIndicatorSize,
  }) {
    _paint = Paint();
    if (color != null) {
      _paint.color = color!;
    }
  }

  /// The color used to paint the indicator.
  final Color? color;

  /// The size of the indicator.
  final Size size;

  late final Paint _paint;

  @override
  void paintCollapseIndicator(Canvas canvas, Size container) {
    if (color == null || color == Colors.transparent || container.isEmpty) {
      return;
    }
    final path = Path()
      ..moveTo(
        (container.width - size.width) / 2,
        (container.height - size.height) / 2,
      )
      ..lineTo(
        (container.width + size.width) / 2,
        (container.height - size.height) / 2,
      )
      ..lineTo(container.width / 2, (container.height + size.height) / 2)
      ..lineTo(
        (container.width - size.width) / 2,
        (container.height - size.height) / 2,
      );
    canvas.drawPath(path, _paint);
  }

  @override
  void paintExpandIndicator(Canvas canvas, Size container) {
    if (color == null || color == Colors.transparent || container.isEmpty) {
      return;
    }
    final path = Path()
      ..moveTo(
        (container.width - size.width) / 2,
        (container.height - size.height) / 2,
      )
      ..lineTo((container.width + size.width) / 2, container.height / 2)
      ..lineTo(
        (container.width - size.width) / 2,
        (container.height + size.height) / 2,
      )
      ..lineTo(
        (container.width - size.width) / 2,
        (container.height - size.height) / 2,
      );
    canvas.drawPath(path, _paint);
  }
}
