part of 'ez_editor.dart';

/// Builds a toolbar menu.
typedef ToolbarMenuBuilder = Widget Function({
  required BuildContext context,
  required TextSelectionToolbarAnchors anchors,
  required CodeLineEditingController controller,
  required VoidCallback onDismiss,
  required VoidCallback onRefresh,
});

/// Controls the selection toolbar.
abstract class SelectionToolbarController {
  /// Shows the selection toolbar.
  void show({
    required BuildContext context,
    required CodeLineEditingController controller,
    required TextSelectionToolbarAnchors anchors,
    required LayerLink layerLink,
    required ValueNotifier<bool> visibility,
    Rect? renderRect,
  });

  /// Hides the selection toolbar.
  void hide(BuildContext context);
}

/// A selection toolbar controller for mobile platforms.
abstract class MobileSelectionToolbarController
    implements SelectionToolbarController {
  /// Creates a mobile selection toolbar controller.
  factory({
    required ToolbarMenuBuilder builder,
  }) => _MobileSelectionToolbarController(builder: builder);
}
