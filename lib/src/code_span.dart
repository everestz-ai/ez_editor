part of 'ez_editor.dart';

/// A callback invoked when a pointer enters a text span.
typedef PointerEnterEventWithRectListener = void Function(
  PointerEnterEvent event,
  int id,
  List<Rect> rects,
);

/// A callback invoked when a pointer exits a text span.
typedef PointerExitEventWithRectListener = void Function(
  PointerExitEvent event,
  int id,
  List<Rect> rects,
);

/// A text span that reports pointer enter and exit events.
@immutable
class MouseTrackerAnnotationTextSpan extends TextSpan {
  /// Creates a mouse tracker annotation text span.
  const new({
    super.text,
    super.children,
    super.style,
    super.recognizer,
    super.mouseCursor,
    super.semanticsLabel,
    super.locale,
    super.spellOut,
    required this.onEnterWithRect,
    required this.onExitWithRect,
  });

  /// Called when the pointer enters this span.
  final PointerEnterEventWithRectListener onEnterWithRect;

  /// Called when the pointer exits this span.
  final PointerExitEventWithRectListener onExitWithRect;
}
