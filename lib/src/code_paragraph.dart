part of 'ez_editor.dart';

/// An interface for a laid-out paragraph of text.
abstract class IParagraph {
  /// The width of the indicator.
  double get width;

  /// The height of the paragraph.
  double get height;

  /// The preferred line height of the paragraph.
  double get preferredLineHeight;

  /// Whether the paragraph was truncated.
  bool get trucated;

  /// The length of the text.
  int get length;

  /// The number of lines.
  int get lineCount;

  /// Paints the paragraph at the given offset.
  void draw(Canvas canvas, Offset offset);

  /// Returns the text position closest to the given offset.
  TextPosition getPosition(Offset offset);

  /// Returns the word range at the given offset.
  TextRange getWord(Offset offset);

  /// Returns the span at the given text position.
  InlineSpan? getSpanForPosition(TextPosition position);

  /// Returns the text range for the given span.
  TextRange getRangeForSpan(InlineSpan span);

  /// Returns the line boundary at the given position.
  TextRange getLineBoundary(TextPosition position);

  /// Returns the offset for the given text position.
  Offset? getOffset(TextPosition position);

  /// Returns the rectangles covering the given text range.
  List<Rect> getRangeRects(TextRange range);
}
