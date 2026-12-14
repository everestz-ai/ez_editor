# ez_editor

A lightweight text and code editor widget for Flutter, with syntax
highlighting, a side-by-side/unified diff view, and per-line widgets.

`ez_editor` is a fork of Reqable's
[Re-Editor](https://pub.dev/packages/re_editor) `0.10.0`, extended with the
features listed below. The upstream MIT license is preserved in
[LICENSE](LICENSE); see [NOTICE](NOTICE) for attribution and the full list of
changes in this fork.

Unlike Flutter's default `TextField`, `ez_editor` is built for multi-line
text: two-way scrolling, syntax highlighting, code folding, input hints and
auto-completion, search and replace, custom context menus, and large-text
handling — without wrapping `TextField`.

## Installation

```yaml
dependencies:
  ez_editor: ^0.1.0
```

Requires Dart `^3.14.0` and Flutter `>=3.44.0`.

## Quick start

```dart
import 'package:ez_editor/ez_editor.dart';

Widget build(BuildContext context) {
  return CodeEditor(
    controller: CodeLineEditingController.fromText('Hello, world!'),
  );
}
```

Like `TextField`, `CodeEditor` is driven by a
`CodeLineEditingController`. Run the included `example/` app for interactive
demos of all features below.

## Features

- Two-way horizontal and vertical scrolling; word-wrap and read-only modes
- Syntax highlighting via Re-Highlight (nearly a hundred languages), with
  `CodeEditor.preload()` and `CodeHighlightTheme.tokenize()`
- Content collapsing/expanding, line numbers, focus-line styling
- Input hints and auto-completion (`CodeAutocomplete`)
- Search and replace (`CodeFindController`)
- Custom context-menu builder and shortcut-key definitions
- Smart input: bracket pairs, indentation, and outdent handling

### Diff view

`CodeDiff` renders two texts side by side (or unified) with synchronized
scrolling. Compute the result yourself or let the widget do it in an isolate:

```dart
CodeDiff(
  original: oldCode,
  modified: newCode,
  editorStyle: CodeEditorStyle(
    codeTheme: CodeHighlightTheme(
      language: 'dart',
      languages: {'dart': CodeHighlightThemeMode(mode: langDart)},
      theme: monokaiTheme,
    ),
  ),
);
```

Use `CodeDiffResult.compare`, `CodeDiffResult.compute`, or
`CodeDiffResult.parse` (unified patches) when you need the diff data without
the widget.

### Line widgets

`CodeLineWidget` overlays render objects (fields, buttons, annotations) in
the gap above a specific editor line, with gap-aware layout in the field.

## Changes vs upstream Re-Editor 0.10.0

Breaking changes — see [CHANGELOG.md](CHANGELOG.md) for migration notes:

- Package renamed to `ez_editor`.
- `CodeHighlightTheme` requires `language:`.
- Several shortcut defaults remapped; PageUp/PageDown and Insert
  copy/paste added.
- Requires Flutter `>=3.44.0` (official `cupertino_ui` / `material_ui`
  split packages).

Additions: `CodeDiff` diff view, `CodeLineWidget` overlays, highlight
preload/tokenize with grammar caching, isolate tasker rewrite, and
`deleteForward()` empty-pair deletion.

## License

MIT. Based on Re-Editor by Reqable — see [LICENSE](LICENSE) and
[NOTICE](NOTICE).
