part of 'ez_editor.dart';

/// A code shortcut type.
enum CodeShortcutType {
  /// Selects all content.
  selectAll,

  /// Cuts the selected content.
  cut,

  /// Copies the selected content.
  copy,

  /// Pastes clipboard content.
  paste,

  /// Deletes the selected content.
  delete,

  /// Deletes the character before the cursor.
  backspace,

  /// Undoes the last edit.
  undo,

  /// Redoes the last undone edit.
  redo,

  /// Selects the current line.
  lineSelect,

  /// Deletes the current line.
  lineDelete,

  /// Deletes from the cursor to the end of the line.
  lineDeleteForward,

  /// Deletes from the cursor to the start of the line.
  lineDeleteBackward,

  /// Moves the current line up.
  lineMoveUp,

  /// Moves the current line down.
  lineMoveDown,

  /// Moves the cursor up.
  cursorMoveUp,

  /// Moves the cursor down.
  cursorMoveDown,

  /// Moves the cursor forward.
  cursorMoveForward,

  /// Moves the cursor backward.
  cursorMoveBackward,

  /// Moves the cursor to the start of the line.
  cursorMoveLineStart,

  /// Moves the cursor to the end of the line.
  cursorMoveLineEnd,

  /// Moves the cursor to the start of the document.
  cursorMovePageStart,

  /// Moves the cursor to the end of the document.
  cursorMovePageEnd,

  /// Moves the cursor up one page.
  cursorMovePageUp,

  /// Moves the cursor down one page.
  cursorMovePageDown,

  /// Moves the cursor to the next word boundary.
  cursorMoveWordBoundaryForward,

  /// Moves the cursor to the previous word boundary.
  cursorMoveWordBoundaryBackward,

  /// Extends the selection upward.
  selectionExtendUp,

  /// Extends the selection downward.
  selectionExtendDown,

  /// Extends the selection forward.
  selectionExtendForward,

  /// Extends the selection backward.
  selectionExtendBackward,

  /// Extends the selection to the start of the line.
  selectionExtendLineStart,

  /// Extends the selection to the end of the line.
  selectionExtendLineEnd,

  /// Extends the selection to the start of the document.
  selectionExtendPageStart,

  /// Extends the selection to the end of the document.
  selectionExtendPageEnd,

  /// Extends the selection to the next word boundary.
  selectionExtendWordBoundaryForward,

  /// Extends the selection to the previous word boundary.
  selectionExtendWordBoundaryBackward,

  /// Deletes the word after the cursor.
  wordDeleteForward,

  /// Deletes the word before the cursor.
  wordDeleteBackward,

  /// Indents the selected lines.
  indent,

  /// Outdents the selected lines.
  outdent,

  /// Inserts a new line.
  newLine,

  /// Transposes the characters around the cursor.
  transposeCharacters,

  /// Toggles a single-line comment.
  singleLineComment,

  /// Toggles a multi-line comment.
  multiLineComment,

  /// Opens the find panel.
  find,

  /// Toggles case-sensitive search.
  findToggleMatchCase,

  /// Toggles regular expression search.
  findToggleRegex,

  /// Opens the replace panel.
  replace,

  /// Saves the current content.
  save,

  /// Dismisses the current editor action.
  esc,
}

/// Builds keyboard shortcut activators for a shortcut type.
abstract class CodeShortcutsActivatorsBuilder {
  /// Creates a code shortcuts activators builder.
  const new();

  /// Builds the value for the given input.
  List<ShortcutActivator>? build(CodeShortcutType type);
}

/// The default keyboard shortcut activator builder.
class DefaultCodeShortcutsActivatorsBuilder
    extends CodeShortcutsActivatorsBuilder {
  /// Creates a default code shortcuts activators builder.
  const new();

  @override
  List<ShortcutActivator>? build(CodeShortcutType type) {
    return kIsMacOS
        ? _kDefaultMacCodeShortcutsActivators[type]
        : _kDefaultCommonCodeShortcutsActivators[type];
  }
}

/// An intent that modifies editable code.
abstract class CodeShortcutEditableIntent extends Intent {
  /// Creates a code shortcut editable intent.
  const new();
}

/// An intent for code shortcut select all.
class CodeShortcutSelectAllIntent extends Intent {
  /// Creates a code shortcut select all intent.
  const new();
}

/// An intent for code shortcut copy.
class CodeShortcutCopyIntent extends Intent {
  /// Creates a code shortcut copy intent.
  const new();
}

/// An intent for code shortcut cut.
class CodeShortcutCutIntent extends CodeShortcutEditableIntent {
  /// Creates a code shortcut cut intent.
  const new();
}

/// An intent for code shortcut paste.
class CodeShortcutPasteIntent extends CodeShortcutEditableIntent {
  /// Creates a code shortcut paste intent.
  const new();
}

/// An intent for code shortcut undo.
class CodeShortcutUndoIntent extends CodeShortcutEditableIntent {
  /// Creates a code shortcut undo intent.
  const new();
}

/// An intent for code shortcut redo.
class CodeShortcutRedoIntent extends CodeShortcutEditableIntent {
  /// Creates a code shortcut redo intent.
  const new();
}

/// An intent for code shortcut line select.
class CodeShortcutLineSelectIntent extends Intent {
  /// Creates a code shortcut line select intent.
  const new();
}

/// An intent for shortcut line delete.
class ShortcutLineDeleteIntent extends CodeShortcutEditableIntent {
  /// Creates a shortcut line delete intent.
  const new();
}

/// An intent for shortcut line move.
class ShortcutLineMoveIntent extends CodeShortcutEditableIntent {
  /// Creates a shortcut line move intent.
  const new(this.direction);

  /// The direction of movement.
  final VerticalDirection direction;
}

/// An intent for shortcut line delete direction.
class ShortcutLineDeleteDirectionIntent extends CodeShortcutEditableIntent {
  /// Creates a shortcut line delete direction intent.
  const new(this.forward);

  /// Whether movement is forward.
  final bool forward;
}

/// An intent for code shortcut indent.
class CodeShortcutIndentIntent extends CodeShortcutEditableIntent {
  /// Creates a code shortcut indent intent.
  const new();
}

/// An intent for code shortcut outdent.
class CodeShortcutOutdentIntent extends CodeShortcutEditableIntent {
  /// Creates a code shortcut outdent intent.
  const new();
}

/// An intent for code shortcut comment.
class CodeShortcutCommentIntent extends CodeShortcutEditableIntent {
  /// Creates a code shortcut comment intent.
  const new(this.single);

  /// Whether the action applies to a single line.
  final bool single;
}

/// An intent for code shortcut cursor move.
class CodeShortcutCursorMoveIntent extends Intent {
  /// Creates a code shortcut cursor move intent.
  const new(this.direction);

  /// The direction of movement.
  final AxisDirection direction;
}

/// An intent for code shortcut cursor move line edge.
class CodeShortcutCursorMoveLineEdgeIntent extends Intent {
  /// Creates a code shortcut cursor move line edge intent.
  const new(this.forward);

  /// Whether movement is forward.
  final bool forward;
}

/// An intent for code shortcut cursor move doc edge.
class CodeShortcutCursorMoveDocEdgeIntent extends Intent {
  /// Creates a code shortcut cursor move doc edge intent.
  const new(this.forward);

  /// Whether movement is forward.
  final bool forward;
}

/// An intent for code shortcut cursor move page.
class CodeShortcutCursorMovePageIntent extends Intent {
  /// Creates a code shortcut cursor move page intent.
  const new(this.forward);

  /// Whether movement is forward.
  final bool forward;
}

/// An intent for code shortcut cursor move word boundary.
class CodeShortcutCursorMoveWordBoundaryIntent extends Intent {
  /// Creates a code shortcut cursor move word boundary intent.
  const new(this.forward);

  /// Whether movement is forward.
  final bool forward;
}

/// An intent for code shortcut selection extend.
class CodeShortcutSelectionExtendIntent extends Intent {
  /// Creates a code shortcut selection extend intent.
  const new(this.direction);

  /// The direction of movement.
  final AxisDirection direction;
}

/// An intent for code shortcut selection extend line edge.
class CodeShortcutSelectionExtendLineEdgeIntent extends Intent {
  /// Creates a code shortcut selection extend line edge intent.
  const new(this.forward);

  /// Whether movement is forward.
  final bool forward;
}

/// An intent for code shortcut selection extend page edge.
class CodeShortcutSelectionExtendPageEdgeIntent extends Intent {
  /// Creates a code shortcut selection extend page edge intent.
  const new(this.forward);

  /// Whether movement is forward.
  final bool forward;
}

/// An intent for code shortcut selection extend word boundary.
class CodeShortcutSelectionExtendWordBoundaryIntent extends Intent {
  /// Creates a code shortcut selection extend word boundary intent.
  const new(this.forward);

  /// Whether movement is forward.
  final bool forward;
}

/// An intent for shortcut word delete direction.
class ShortcutWordDeleteDirectionIntent extends CodeShortcutEditableIntent {
  /// Creates a shortcut word delete direction intent.
  const new(this.forward);

  /// Whether movement is forward.
  final bool forward;
}

/// An intent for code shortcut delete.
class CodeShortcutDeleteIntent extends CodeShortcutEditableIntent {
  /// Creates a code shortcut delete intent.
  const new(this.forward);

  /// Whether movement is forward.
  final bool forward;
}

/// An intent for code shortcut new line.
class CodeShortcutNewLineIntent extends CodeShortcutEditableIntent {
  /// Creates a code shortcut new line intent.
  const new();
}

/// An intent for code shortcut transpose characters.
class CodeShortcutTransposeCharactersIntent extends CodeShortcutEditableIntent {
  /// Creates a code shortcut transpose characters intent.
  const new();
}

/// An intent for code shortcut find.
class CodeShortcutFindIntent extends Intent {
  /// Creates a code shortcut find intent.
  const new();
}

/// An intent for code shortcut find toggle match case.
class CodeShortcutFindToggleMatchCaseIntent extends Intent {
  /// Creates a code shortcut find toggle match case intent.
  const new();
}

/// An intent for code shortcut find toggle regex.
class CodeShortcutFindToggleRegexIntent extends Intent {
  /// Creates a code shortcut find toggle regex intent.
  const new();
}

/// An intent for code shortcut replace.
class CodeShortcutReplaceIntent extends CodeShortcutEditableIntent {
  /// Creates a code shortcut replace intent.
  const new();
}

/// An intent for code shortcut save.
class CodeShortcutSaveIntent extends Intent {
  /// Creates a code shortcut save intent.
  const new();
}

/// An intent for code shortcut esc.
class CodeShortcutEscIntent extends Intent {
  /// Creates a code shortcut esc intent.
  const new();
}

/// The default intent for each shortcut type.
const Map<CodeShortcutType, Intent> kCodeShortcutIntents = {
  CodeShortcutType.selectAll: CodeShortcutSelectAllIntent(),
  CodeShortcutType.cut: CodeShortcutCutIntent(),
  CodeShortcutType.copy: CodeShortcutCopyIntent(),
  CodeShortcutType.paste: CodeShortcutPasteIntent(),
  CodeShortcutType.delete: CodeShortcutDeleteIntent(true),
  CodeShortcutType.backspace: CodeShortcutDeleteIntent(false),
  CodeShortcutType.undo: CodeShortcutUndoIntent(),
  CodeShortcutType.redo: CodeShortcutRedoIntent(),
  CodeShortcutType.lineSelect: CodeShortcutLineSelectIntent(),
  CodeShortcutType.lineDelete: ShortcutLineDeleteIntent(),
  CodeShortcutType.lineDeleteForward: ShortcutLineDeleteDirectionIntent(true),
  CodeShortcutType.lineDeleteBackward: ShortcutLineDeleteDirectionIntent(false),
  CodeShortcutType.lineMoveUp: ShortcutLineMoveIntent(VerticalDirection.up),
  CodeShortcutType.lineMoveDown: ShortcutLineMoveIntent(VerticalDirection.down),
  CodeShortcutType.cursorMoveUp: CodeShortcutCursorMoveIntent(AxisDirection.up),
  CodeShortcutType.cursorMoveDown: CodeShortcutCursorMoveIntent(
    AxisDirection.down,
  ),
  CodeShortcutType.cursorMoveForward: CodeShortcutCursorMoveIntent(
    AxisDirection.right,
  ),
  CodeShortcutType.cursorMoveBackward: CodeShortcutCursorMoveIntent(
    AxisDirection.left,
  ),
  CodeShortcutType.cursorMoveLineStart: CodeShortcutCursorMoveLineEdgeIntent(
    false,
  ),
  CodeShortcutType.cursorMoveLineEnd: CodeShortcutCursorMoveLineEdgeIntent(
    true,
  ),
  CodeShortcutType.cursorMovePageStart: CodeShortcutCursorMoveDocEdgeIntent(
    false,
  ),
  CodeShortcutType.cursorMovePageEnd: CodeShortcutCursorMoveDocEdgeIntent(true),
  CodeShortcutType.cursorMovePageUp: CodeShortcutCursorMovePageIntent(false),
  CodeShortcutType.cursorMovePageDown: CodeShortcutCursorMovePageIntent(true),
  CodeShortcutType.cursorMoveWordBoundaryForward:
      CodeShortcutCursorMoveWordBoundaryIntent(true),
  CodeShortcutType.cursorMoveWordBoundaryBackward:
      CodeShortcutCursorMoveWordBoundaryIntent(false),
  CodeShortcutType.selectionExtendUp: CodeShortcutSelectionExtendIntent(
    AxisDirection.up,
  ),
  CodeShortcutType.selectionExtendDown: CodeShortcutSelectionExtendIntent(
    AxisDirection.down,
  ),
  CodeShortcutType.selectionExtendForward: CodeShortcutSelectionExtendIntent(
    AxisDirection.right,
  ),
  CodeShortcutType.selectionExtendBackward: CodeShortcutSelectionExtendIntent(
    AxisDirection.left,
  ),
  CodeShortcutType.selectionExtendLineStart:
      CodeShortcutSelectionExtendLineEdgeIntent(false),
  CodeShortcutType.selectionExtendLineEnd:
      CodeShortcutSelectionExtendLineEdgeIntent(true),
  CodeShortcutType.selectionExtendPageStart:
      CodeShortcutSelectionExtendPageEdgeIntent(false),
  CodeShortcutType.selectionExtendPageEnd:
      CodeShortcutSelectionExtendPageEdgeIntent(true),
  CodeShortcutType.selectionExtendWordBoundaryForward:
      CodeShortcutSelectionExtendWordBoundaryIntent(true),
  CodeShortcutType.selectionExtendWordBoundaryBackward:
      CodeShortcutSelectionExtendWordBoundaryIntent(false),
  CodeShortcutType.wordDeleteForward: ShortcutWordDeleteDirectionIntent(true),
  CodeShortcutType.wordDeleteBackward: ShortcutWordDeleteDirectionIntent(false),
  CodeShortcutType.indent: CodeShortcutIndentIntent(),
  CodeShortcutType.outdent: CodeShortcutOutdentIntent(),
  CodeShortcutType.newLine: CodeShortcutNewLineIntent(),
  CodeShortcutType.transposeCharacters: CodeShortcutTransposeCharactersIntent(),
  CodeShortcutType.singleLineComment: CodeShortcutCommentIntent(true),
  CodeShortcutType.multiLineComment: CodeShortcutCommentIntent(false),
  CodeShortcutType.find: CodeShortcutFindIntent(),
  CodeShortcutType.findToggleMatchCase: CodeShortcutFindToggleMatchCaseIntent(),
  CodeShortcutType.findToggleRegex: CodeShortcutFindToggleRegexIntent(),
  CodeShortcutType.replace: CodeShortcutReplaceIntent(),
  CodeShortcutType.save: CodeShortcutSaveIntent(),
  CodeShortcutType.esc: CodeShortcutEscIntent(),
};

const Map<CodeShortcutType, List<ShortcutActivator>>
_kDefaultMacCodeShortcutsActivators = {
  CodeShortcutType.selectAll: [
    SingleActivator(LogicalKeyboardKey.keyA, meta: true),
  ],
  CodeShortcutType.cut: [SingleActivator(LogicalKeyboardKey.keyX, meta: true)],
  CodeShortcutType.copy: [SingleActivator(LogicalKeyboardKey.keyC, meta: true)],
  CodeShortcutType.paste: [
    SingleActivator(LogicalKeyboardKey.keyV, meta: true),
  ],
  CodeShortcutType.delete: [
    SingleActivator(LogicalKeyboardKey.delete),
    SingleActivator(LogicalKeyboardKey.delete, shift: true),
  ],
  CodeShortcutType.backspace: [
    SingleActivator(LogicalKeyboardKey.backspace),
    SingleActivator(LogicalKeyboardKey.backspace, shift: true),
  ],
  CodeShortcutType.undo: [SingleActivator(LogicalKeyboardKey.keyZ, meta: true)],
  CodeShortcutType.redo: [
    SingleActivator(LogicalKeyboardKey.keyZ, meta: true, shift: true),
  ],
  CodeShortcutType.lineSelect: [
    SingleActivator(LogicalKeyboardKey.keyL, meta: true),
  ],
  CodeShortcutType.lineDelete: [
    SingleActivator(LogicalKeyboardKey.keyD, meta: true),
  ],
  CodeShortcutType.lineDeleteForward: [
    SingleActivator(LogicalKeyboardKey.delete, meta: true),
  ],
  CodeShortcutType.lineDeleteBackward: [
    SingleActivator(LogicalKeyboardKey.backspace, meta: true),
  ],
  CodeShortcutType.lineMoveUp: [
    SingleActivator(LogicalKeyboardKey.arrowUp, alt: true),
  ],
  CodeShortcutType.lineMoveDown: [
    SingleActivator(LogicalKeyboardKey.arrowDown, alt: true),
  ],
  CodeShortcutType.cursorMoveUp: [SingleActivator(LogicalKeyboardKey.arrowUp)],
  CodeShortcutType.cursorMoveDown: [
    SingleActivator(LogicalKeyboardKey.arrowDown),
  ],
  CodeShortcutType.cursorMoveForward: [
    SingleActivator(LogicalKeyboardKey.arrowRight),
  ],
  CodeShortcutType.cursorMoveBackward: [
    SingleActivator(LogicalKeyboardKey.arrowLeft),
  ],
  CodeShortcutType.cursorMoveLineStart: [
    SingleActivator(LogicalKeyboardKey.arrowLeft, meta: true),
    SingleActivator(LogicalKeyboardKey.home),
  ],
  CodeShortcutType.cursorMoveLineEnd: [
    SingleActivator(LogicalKeyboardKey.arrowRight, meta: true),
    SingleActivator(LogicalKeyboardKey.end),
  ],
  CodeShortcutType.cursorMovePageStart: [
    SingleActivator(LogicalKeyboardKey.arrowUp, meta: true),
    SingleActivator(LogicalKeyboardKey.home, control: true),
  ],
  CodeShortcutType.cursorMovePageEnd: [
    SingleActivator(LogicalKeyboardKey.arrowDown, meta: true),
    SingleActivator(LogicalKeyboardKey.end, control: true),
  ],
  CodeShortcutType.cursorMovePageUp: [
    SingleActivator(LogicalKeyboardKey.pageUp),
  ],
  CodeShortcutType.cursorMovePageDown: [
    SingleActivator(LogicalKeyboardKey.pageDown),
  ],
  CodeShortcutType.cursorMoveWordBoundaryBackward: [
    SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true),
  ],
  CodeShortcutType.cursorMoveWordBoundaryForward: [
    SingleActivator(LogicalKeyboardKey.arrowRight, alt: true),
  ],
  CodeShortcutType.selectionExtendUp: [
    SingleActivator(LogicalKeyboardKey.arrowUp, shift: true),
  ],
  CodeShortcutType.selectionExtendDown: [
    SingleActivator(LogicalKeyboardKey.arrowDown, shift: true),
  ],
  CodeShortcutType.selectionExtendForward: [
    SingleActivator(LogicalKeyboardKey.arrowRight, shift: true),
  ],
  CodeShortcutType.selectionExtendBackward: [
    SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true),
  ],
  CodeShortcutType.selectionExtendPageStart: [
    SingleActivator(LogicalKeyboardKey.arrowUp, shift: true, meta: true),
    SingleActivator(LogicalKeyboardKey.home, shift: true, meta: true),
  ],
  CodeShortcutType.selectionExtendPageEnd: [
    SingleActivator(LogicalKeyboardKey.arrowDown, shift: true, meta: true),
    SingleActivator(LogicalKeyboardKey.end, shift: true, meta: true),
  ],
  CodeShortcutType.selectionExtendLineStart: [
    SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true, meta: true),
    SingleActivator(LogicalKeyboardKey.home, shift: true),
  ],
  CodeShortcutType.selectionExtendLineEnd: [
    SingleActivator(LogicalKeyboardKey.arrowRight, shift: true, meta: true),
    SingleActivator(LogicalKeyboardKey.end, shift: true),
  ],
  CodeShortcutType.selectionExtendWordBoundaryForward: [
    SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true, alt: true),
  ],
  CodeShortcutType.selectionExtendWordBoundaryBackward: [
    SingleActivator(LogicalKeyboardKey.arrowRight, shift: true, alt: true),
  ],
  CodeShortcutType.wordDeleteForward: [
    SingleActivator(LogicalKeyboardKey.delete, alt: true),
    SingleActivator(LogicalKeyboardKey.delete, alt: true, shift: true),
    SingleActivator(LogicalKeyboardKey.delete, meta: true, shift: true),
  ],
  CodeShortcutType.wordDeleteBackward: [
    SingleActivator(LogicalKeyboardKey.backspace, alt: true),
    SingleActivator(LogicalKeyboardKey.backspace, alt: true, shift: true),
    SingleActivator(LogicalKeyboardKey.backspace, meta: true, shift: true),
  ],
  CodeShortcutType.indent: [SingleActivator(LogicalKeyboardKey.tab)],
  CodeShortcutType.outdent: [
    SingleActivator(LogicalKeyboardKey.tab, shift: true),
  ],
  CodeShortcutType.newLine: [
    SingleActivator(LogicalKeyboardKey.enter),
    SingleActivator(LogicalKeyboardKey.enter, shift: true),
    SingleActivator(LogicalKeyboardKey.enter, meta: true),
    SingleActivator(LogicalKeyboardKey.enter, meta: true, shift: true),
    SingleActivator(LogicalKeyboardKey.numpadEnter),
    SingleActivator(LogicalKeyboardKey.numpadEnter, shift: true),
    SingleActivator(LogicalKeyboardKey.numpadEnter, meta: true),
    SingleActivator(LogicalKeyboardKey.numpadEnter, meta: true, shift: true),
  ],
  CodeShortcutType.transposeCharacters: [
    SingleActivator(LogicalKeyboardKey.keyT, control: true),
  ],
  CodeShortcutType.singleLineComment: [
    SingleActivator(LogicalKeyboardKey.slash, meta: true),
  ],
  CodeShortcutType.multiLineComment: [
    SingleActivator(LogicalKeyboardKey.slash, meta: true, shift: true),
  ],
  CodeShortcutType.find: [SingleActivator(LogicalKeyboardKey.keyF, meta: true)],
  CodeShortcutType.findToggleMatchCase: [
    SingleActivator(LogicalKeyboardKey.keyC, meta: true, alt: true),
  ],
  CodeShortcutType.findToggleRegex: [
    SingleActivator(LogicalKeyboardKey.keyR, meta: true, alt: true),
  ],
  CodeShortcutType.replace: [
    SingleActivator(LogicalKeyboardKey.keyF, meta: true, alt: true),
  ],
  CodeShortcutType.save: [SingleActivator(LogicalKeyboardKey.keyS, meta: true)],
  CodeShortcutType.esc: [SingleActivator(LogicalKeyboardKey.escape)],
};

const Map<CodeShortcutType, List<ShortcutActivator>>
_kDefaultCommonCodeShortcutsActivators = {
  CodeShortcutType.selectAll: [
    SingleActivator(LogicalKeyboardKey.keyA, control: true),
  ],
  CodeShortcutType.cut: [
    SingleActivator(LogicalKeyboardKey.keyX, control: true),
  ],
  CodeShortcutType.copy: [
    SingleActivator(LogicalKeyboardKey.keyC, control: true),
    SingleActivator(LogicalKeyboardKey.insert, control: true),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad0, shift: true,
    // control: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad0, control: true),
  ],
  CodeShortcutType.paste: [
    SingleActivator(LogicalKeyboardKey.keyV, control: true),
    SingleActivator(LogicalKeyboardKey.insert, shift: true),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad0, shift: true),
  ],
  CodeShortcutType.delete: [
    SingleActivator(LogicalKeyboardKey.delete),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpadDecimal, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpadDecimal),
  ],
  CodeShortcutType.backspace: [SingleActivator(LogicalKeyboardKey.backspace)],
  CodeShortcutType.undo: [
    SingleActivator(LogicalKeyboardKey.keyZ, control: true),
  ],
  CodeShortcutType.redo: [
    SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true),
  ],
  CodeShortcutType.lineSelect: [
    SingleActivator(LogicalKeyboardKey.keyL, control: true),
  ],
  CodeShortcutType.lineDelete: [
    SingleActivator(LogicalKeyboardKey.keyD, control: true),
  ],
  CodeShortcutType.lineDeleteForward: [
    SingleActivator(LogicalKeyboardKey.delete, shift: true),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpadDecimal, shift: true),
  ],
  CodeShortcutType.lineDeleteBackward: [
    SingleActivator(LogicalKeyboardKey.backspace, shift: true),
  ],
  CodeShortcutType.lineMoveUp: [
    SingleActivator(LogicalKeyboardKey.arrowUp, alt: true),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad8, shift: true, alt:
    // true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad8, alt: true),
  ],
  CodeShortcutType.lineMoveDown: [
    SingleActivator(LogicalKeyboardKey.arrowDown, alt: true),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad2, shift: true, alt:
    // true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad2, alt: true),
  ],
  CodeShortcutType.cursorMoveUp: [
    SingleActivator(LogicalKeyboardKey.arrowUp),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad8, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad8),
  ],
  CodeShortcutType.cursorMoveDown: [
    SingleActivator(LogicalKeyboardKey.arrowDown),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad2, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad2)
  ],
  CodeShortcutType.cursorMoveForward: [
    SingleActivator(LogicalKeyboardKey.arrowRight),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad6, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad6)
  ],
  CodeShortcutType.cursorMoveBackward: [
    SingleActivator(LogicalKeyboardKey.arrowLeft),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad4, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad4)
  ],
  CodeShortcutType.cursorMoveLineStart: [
    SingleActivator(LogicalKeyboardKey.home),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad7, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad7)
  ],
  CodeShortcutType.cursorMoveLineEnd: [
    SingleActivator(LogicalKeyboardKey.end),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad1, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad1)
  ],
  CodeShortcutType.cursorMovePageStart: [
    SingleActivator(LogicalKeyboardKey.home, control: true),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad7, shift: true,
    // control: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad7, control: true),
  ],
  CodeShortcutType.cursorMovePageEnd: [
    SingleActivator(LogicalKeyboardKey.end, control: true),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad1, shift: true,
    // control: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad1, control: true),
  ],
  CodeShortcutType.cursorMovePageUp: [
    SingleActivator(LogicalKeyboardKey.pageUp),
  ],
  CodeShortcutType.cursorMovePageDown: [
    SingleActivator(LogicalKeyboardKey.pageDown),
  ],
  CodeShortcutType.cursorMoveWordBoundaryBackward: [
    SingleActivator(LogicalKeyboardKey.arrowLeft, control: true),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad4, shift: true,
    // control: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad4, control: true),
  ],
  CodeShortcutType.cursorMoveWordBoundaryForward: [
    SingleActivator(LogicalKeyboardKey.arrowRight, control: true),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpad6, shift: true,
    // control: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad6, control: true),
  ],
  CodeShortcutType.selectionExtendUp: [
    SingleActivator(LogicalKeyboardKey.arrowUp, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad8, shift: true),
  ],
  CodeShortcutType.selectionExtendDown: [
    SingleActivator(LogicalKeyboardKey.arrowDown, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad2, shift: true),
  ],
  CodeShortcutType.selectionExtendForward: [
    SingleActivator(LogicalKeyboardKey.arrowRight, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad6, shift: true),
  ],
  CodeShortcutType.selectionExtendBackward: [
    SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad4, shift: true),
  ],
  CodeShortcutType.selectionExtendPageStart: [
    SingleActivator(LogicalKeyboardKey.home, shift: true, control: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad7, shift: true,
    // control: true),
  ],
  CodeShortcutType.selectionExtendPageEnd: [
    SingleActivator(LogicalKeyboardKey.end, shift: true, control: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad1, shift: true,
    // control: true),
  ],
  CodeShortcutType.selectionExtendLineStart: [
    SingleActivator(LogicalKeyboardKey.home, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad7, shift: true),
  ],
  CodeShortcutType.selectionExtendLineEnd: [
    SingleActivator(LogicalKeyboardKey.end, shift: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad1, shift: true),
  ],
  CodeShortcutType.selectionExtendWordBoundaryForward: [
    SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true, control: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad4, shift: true,
    // control: true),
  ],
  CodeShortcutType.selectionExtendWordBoundaryBackward: [
    SingleActivator(LogicalKeyboardKey.arrowRight, shift: true, control: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpad6, shift: true,
    // control: true),
  ],
  CodeShortcutType.wordDeleteForward: [
    SingleActivator(LogicalKeyboardKey.delete, control: true),
    // NumLockedSingleActivator(LogicalKeyboardKey.numpadDecimal, shift: true,
    // control: true),
    // NumUnlockedSingleActivator(LogicalKeyboardKey.numpadDecimal, control:
    // true),
  ],
  CodeShortcutType.wordDeleteBackward: [
    SingleActivator(LogicalKeyboardKey.backspace, control: true),
  ],
  CodeShortcutType.indent: [SingleActivator(LogicalKeyboardKey.tab)],
  CodeShortcutType.outdent: [
    SingleActivator(LogicalKeyboardKey.tab, shift: true),
  ],
  CodeShortcutType.newLine: [
    SingleActivator(LogicalKeyboardKey.enter),
    SingleActivator(LogicalKeyboardKey.enter, shift: true),
    SingleActivator(LogicalKeyboardKey.enter, control: true),
    SingleActivator(LogicalKeyboardKey.enter, control: true, shift: true),
    SingleActivator(LogicalKeyboardKey.numpadEnter),
    SingleActivator(LogicalKeyboardKey.numpadEnter, shift: true),
    SingleActivator(LogicalKeyboardKey.numpadEnter, control: true),
    SingleActivator(LogicalKeyboardKey.numpadEnter, control: true, shift: true),
  ],
  CodeShortcutType.transposeCharacters: [
    SingleActivator(LogicalKeyboardKey.keyT, control: true),
  ],
  CodeShortcutType.singleLineComment: [
    SingleActivator(LogicalKeyboardKey.slash, control: true),
  ],
  CodeShortcutType.multiLineComment: [
    SingleActivator(LogicalKeyboardKey.slash, control: true, shift: true),
  ],
  CodeShortcutType.find: [
    SingleActivator(LogicalKeyboardKey.keyF, control: true),
  ],
  CodeShortcutType.findToggleMatchCase: [
    SingleActivator(LogicalKeyboardKey.keyC, control: true, alt: true),
  ],
  CodeShortcutType.findToggleRegex: [
    SingleActivator(LogicalKeyboardKey.keyR, control: true, alt: true),
  ],
  CodeShortcutType.replace: [
    SingleActivator(LogicalKeyboardKey.keyF, control: true, alt: true),
  ],
  CodeShortcutType.save: [
    SingleActivator(LogicalKeyboardKey.keyS, control: true),
  ],
  CodeShortcutType.esc: [SingleActivator(LogicalKeyboardKey.escape)],
};

/// A shortcut activator that only accepts events while Num Lock is on.
class NumLockedSingleActivator extends SingleActivator {
  /// Creates a num locked single activator.
  const new(
    super.trigger, {
    super.control = false,
    super.shift = false,
    super.alt = false,
    super.meta = false,
    super.includeRepeats = true,
  });

  @override
  bool accepts(KeyEvent event, HardwareKeyboard state) {
    // lockModesEnabled is not correctly if the numLock is enabled before the
    // app is started.
    // See https://github.com/flutter/flutter/issues/98377
    return super.accepts(event, state) &&
        state.lockModesEnabled.contains(KeyboardLockMode.numLock);
  }
}

/// A shortcut activator that only accepts events while Num Lock is off.
class NumUnlockedSingleActivator extends SingleActivator {
  /// Creates a num unlocked single activator.
  const new(
    super.trigger, {
    super.control = false,
    super.shift = false,
    super.alt = false,
    super.meta = false,
    super.includeRepeats = true,
  });

  @override
  bool accepts(KeyEvent event, HardwareKeyboard state) {
    // lockModesEnabled is not correctly if the numLock is enabled before the
    // app is started.
    // See https://github.com/flutter/flutter/issues/98377
    return super.accepts(event, state) &&
        !state.lockModesEnabled.contains(KeyboardLockMode.numLock);
  }
}
