part of 'ez_editor.dart';

/// Builds a scrollbar for the editor.
typedef CodeScrollbarBuilder = Widget Function(
  BuildContext context,
  Widget child,
  ScrollableDetails details,
);

/// Controls the vertical and horizontal editor scrollbars.
class CodeScrollController {
  /// Creates a code scroll controller.
  new({
    ScrollController? verticalScroller,
    ScrollController? horizontalScroller,
  }) : _ownsVerticalScroller = verticalScroller == null,
       _ownsHorizontalScroller = horizontalScroller == null,
       verticalScroller = verticalScroller ?? ScrollController(),
       horizontalScroller = horizontalScroller ?? ScrollController();

  /// The controller for vertical scrolling.
  final ScrollController verticalScroller;

  /// The controller for horizontal scrolling.
  final ScrollController horizontalScroller;
  final bool _ownsVerticalScroller;
  final bool _ownsHorizontalScroller;

  GlobalKey? _editorKey;

  /// Centers the given position if it is not visible.
  void makeCenterIfInvisible(CodeLinePosition position) {
    _render?.makePositionCenterIfInvisible(position);
  }

  /// Scrolls the editor to make the given position visible.
  void makeVisible(CodeLinePosition position) {
    _render?.makePositionVisible(position);
  }

  set editorKey(GlobalKey key) {
    _editorKey = key;
  }

  _CodeFieldRender? get _render => _editorKey?.render;

  /// Releases the resources held by this object.
  void dispose() {
    _editorKey = null;
    // Only dispose controllers we allocated; caller-owned instances stay alive.
    if (_ownsVerticalScroller) {
      verticalScroller.dispose();
    }
    if (_ownsHorizontalScroller) {
      horizontalScroller.dispose();
    }
  }
}
