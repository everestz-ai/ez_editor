part of 'ez_editor.dart';

typedef CodeScrollbarBuilder = Widget Function(
  BuildContext context,
  Widget child,
  ScrollableDetails details,
);

class CodeScrollController {
  new({
    ScrollController? verticalScroller,
    ScrollController? horizontalScroller,
  }) : _ownsVerticalScroller = verticalScroller == null,
       _ownsHorizontalScroller = horizontalScroller == null,
       verticalScroller = verticalScroller ?? ScrollController(),
       horizontalScroller = horizontalScroller ?? ScrollController();

  final ScrollController verticalScroller;
  final ScrollController horizontalScroller;
  final bool _ownsVerticalScroller;
  final bool _ownsHorizontalScroller;

  GlobalKey? _editorKey;

  void makeCenterIfInvisible(CodeLinePosition position) {
    _render?.makePositionCenterIfInvisible(position);
  }

  void makeVisible(CodeLinePosition position) {
    _render?.makePositionVisible(position);
  }

  void bindEditor(GlobalKey key) {
    _editorKey = key;
  }

  _CodeFieldRender? get _render => _editorKey?.render;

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
