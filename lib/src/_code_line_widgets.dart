part of 'ez_editor.dart';

/// Joins an editor's text, which leaves room under lines for the editor's
/// line widgets, to the layer that shows them there.
class _CodeLineWidgetsLink extends ChangeNotifier {
  Map<int, double> _heights = const {};

  /// The room each line of the text leaves under it, by zero-based line.
  Map<int, double> get heights => _heights;

  set heights(Map<int, double> value) {
    if (mapEquals(_heights, value)) {
      return;
    }
    _heights = value;
    notifyListeners();
  }

  /// Called each time the text lays its lines out, so the layer follows.
  VoidCallback? onTextLaidOut;
}

/// Shows an editor's line widgets in the room its text leaves under their
/// lines. It sits over the editor rather than in it, outside the editor's
/// focus, shortcuts and selection gestures.
class _CodeLineWidgetsLayer extends MultiChildRenderObjectWidget {
  new({
    required this.editorKey,
    required this.link,
    required this.padding,
    required List<CodeLineWidget> widgets,
  }) : lines = [for (final CodeLineWidget widget in widgets) widget.line],
       super(
         children: [
           for (final CodeLineWidget widget in widgets)
             KeyedSubtree(key: widget.key, child: widget.child),
         ],
       );

  final GlobalKey editorKey;
  final _CodeLineWidgetsLink link;

  /// Insets the widgets from the layer's sides, to the editor's margin and
  /// clear of its vertical scrollbar.
  final EdgeInsets padding;
  final List<int> lines;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _CodeLineWidgetsRender(
        editorKey: editorKey,
        link: link,
        padding: padding,
        lines: lines,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _CodeLineWidgetsRender renderObject,
  ) {
    renderObject
      ..editorKey = editorKey
      ..link = link
      ..padding = padding
      ..lines = lines;
  }
}

class _CodeLineWidgetParentData extends ContainerBoxParentData<RenderBox> {
  /// Whether the widget's line is shown, with its room left under it.
  bool shown = false;
}

class _CodeLineWidgetsRender extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CodeLineWidgetParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CodeLineWidgetParentData> {
  new({
    required this._editorKey,
    required this._link,
    required this._padding,
    required this._lines,
  });

  GlobalKey _editorKey;
  _CodeLineWidgetsLink _link;
  EdgeInsets _padding;
  List<int> _lines;

  /// The heights measured by the last layout, by line.
  Map<int, double> _measured = const {};
  bool _reporting = false;

  /// The text's viewport, which the widgets were last painted within.
  Rect _clip = Rect.zero;

  set editorKey(GlobalKey value) {
    if (_editorKey == value) {
      return;
    }
    _editorKey = value;
    markNeedsPaint();
  }

  set link(_CodeLineWidgetsLink value) {
    if (_link == value) {
      return;
    }
    if (attached) {
      _unlink();
      value.onTextLaidOut = markNeedsPaint;
    }
    _link = value;
    _measured = const {};
    markNeedsLayout();
  }

  set padding(EdgeInsets value) {
    if (_padding == value) {
      return;
    }
    _padding = value;
    markNeedsLayout();
  }

  set lines(List<int> value) {
    if (listEquals(_lines, value)) {
      return;
    }
    _lines = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CodeLineWidgetParentData) {
      child.parentData = _CodeLineWidgetParentData();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _link.onTextLaidOut = markNeedsPaint;
  }

  @override
  void detach() {
    _unlink();
    super.detach();
  }

  void _unlink() {
    if (_link.onTextLaidOut == markNeedsPaint) {
      _link.onTextLaidOut = null;
    }
  }

  @override
  void performLayout() {
    size = constraints.biggest;
    final childConstraints = BoxConstraints.tightFor(
      width: max(0, size.width - _padding.horizontal),
    );
    final heights = <int, double>{};
    var child = firstChild;
    for (var i = 0; child != null; i++) {
      child.layout(childConstraints, parentUsesSize: true);
      heights[_lines[i]] = (heights[_lines[i]] ?? 0) + child.size.height;
      child = childAfter(child);
    }
    _measured = heights;
    _report();
  }

  /// Places each widget under its line's text, as the text was just laid
  /// out, and shows those whose line is shown with room for them. Widgets on
  /// one line stack in order. Returns whether any widget moved, showed or hid.
  bool _place() {
    final text = _editorKey.render;
    final origin = text != null && text.attached && text.hasSize
        ? MatrixUtils.transformPoint(text.getTransformTo(this), Offset.zero)
        : null;
    _clip = text == null || origin == null
        ? Rect.zero
        : Rect.fromLTRB(
            _padding.left,
            max(0, origin.dy),
            size.width - _padding.right,
            min(size.height, origin.dy + text.size.height),
          );
    final stacked = <int, double>{};
    var changed = false;
    var child = firstChild;
    for (var i = 0; child != null; i++, child = childAfter(child)) {
      final data = child.parentData! as _CodeLineWidgetParentData;
      final index = text == null
          ? -1
          : text._codes.lineIndex2Index(_lines[i]).index;
      final paragraph = index < 0 || _clip.isEmpty
          ? null
          : text!.findDisplayParagraphByLineIndex(index);
      final above = stacked[index] ?? 0;
      stacked[index] = above + child.size.height;
      final shown =
          paragraph != null &&
          paragraph.gap + precisionErrorTolerance >= stacked[index]!;
      final position = shown
          ? Offset(
              _padding.left,
              origin!.dy +
                  paragraph.top +
                  paragraph.height -
                  text!.paintOffset.dy +
                  above,
            )
          : data.offset;
      changed = changed || shown != data.shown || position != data.offset;
      data
        ..shown = shown
        ..offset = position;
    }
    return changed;
  }

  /// Hands the measured heights to the text after this frame, which has laid
  /// its lines out already. Until then, a widget without room is not shown.
  void _report() {
    if (_reporting || mapEquals(_measured, _link.heights)) {
      return;
    }
    _reporting = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _reporting = false;
      if (attached) {
        _link.heights = _measured;
      }
    });
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_place()) {
      markNeedsSemanticsUpdate();
    }
    if (_clip.isEmpty) {
      return;
    }
    context.pushClipRect(needsCompositing, offset, _clip, (context, offset) {
      for (var child = firstChild; child != null; child = childAfter(child)) {
        final data = child.parentData! as _CodeLineWidgetParentData;
        if (data.shown) {
          context.paintChild(child, offset + data.offset);
        }
      }
    });
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (!_clip.contains(position)) {
      return false;
    }
    for (var child = lastChild; child != null; child = childBefore(child)) {
      final data = child.parentData! as _CodeLineWidgetParentData;
      if (data.shown &&
          result.addWithPaintOffset(
            offset: data.offset,
            position: position,
            hitTest: (result, transformed) =>
                child!.hitTest(result, position: transformed),
          )) {
        return true;
      }
    }
    return false;
  }

  /// Scrolls the text so that [rect] of [descendant], such as the caret of a
  /// field in a line widget, shows.
  @override
  void showOnScreen({
    RenderObject? descendant,
    Rect? rect,
    Duration duration = Duration.zero,
    Curve curve = Curves.ease,
  }) {
    final text = _editorKey.render;
    if (descendant != null && text != null && !_clip.isEmpty) {
      final target = MatrixUtils.transformRect(
        descendant.getTransformTo(this),
        rect ?? descendant.paintBounds,
      );
      final delta = target.bottom > _clip.bottom
          ? target.bottom - _clip.bottom
          : target.top < _clip.top
          ? target.top - _clip.top
          : 0;
      if (delta != 0) {
        text._jumpVerticallyTo(text._verticalViewport.pixels + delta);
      }
    }
    super.showOnScreen(
      descendant: descendant,
      rect: rect,
      duration: duration,
      curve: curve,
    );
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if ((child.parentData! as _CodeLineWidgetParentData).shown) {
        visitor(child);
      }
    }
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final offset = (child.parentData! as _CodeLineWidgetParentData).offset;
    transform.translateByDouble(offset.dx, offset.dy, 0, 1);
  }
}
