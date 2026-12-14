---
name: ez-editor
description: >-
  Embed the ez_editor Flutter package for code viewing, minor edits, and
  diff review: CodeEditor, CodeDiff (side-by-side or unified),
  CodeLineWidget overlays, syntax highlighting via CodeHighlightTheme,
  search/replace, autocomplete, and shortcuts. Use whenever integrating
  or maintaining ez_editor, building a code surface for an Agent
  Development Environment (ADE) like t3code, reviewing agent-proposed
  changes or git diff patches, or replacing a plain TextField with a
  multi-line code view — even if the user only says "show a diff" or
  "let the user tweak the suggested code".
---

# ez_editor — Skills Guide

Guide for coding agents integrating or maintaining `ez_editor` (package in
this repo's root; folder may still be named `re_editor`). Fork of Reqable's
Re-Editor 0.10.0 — keep `LICENSE`/`NOTICE` attribution intact.

## Purpose

Multi-line text/code editor widget for Flutter (use instead of `TextField`
for code), plus a side-by-side/unified diff view and per-line overlay
widgets. Syntax highlighting via Re-Highlight.

Its main use case is an Agent Development Environment (ADE) like t3code:
an agent proposes a change, the user reviews it in `CodeDiff`, makes a
minor tweak in `CodeEditor` if needed, then accepts or rejects. Treat it
as an embeddable code-view/minor-edit surface inside an app — not as a
standalone full IDE/code editor.

## Requirements

- Dart `^3.14.0`, Flutter `>=3.44.0`.
- Imports use the official split packages (`package:material_ui`,
  `package:cupertino_ui`) — on current Flutter, `flutter/material.dart` /
  `flutter/cupertino.dart` are deprecated. Do not "simplify" them back.

## Installation

```yaml
dependencies:
  ez_editor: ^0.1.0
```

```dart
import 'package:ez_editor/ez_editor.dart';
```

## Core APIs

- `CodeEditor` — the widget. Drive it with a `CodeLineEditingController`
  (like `TextField`'s controller): `CodeLineEditingController.fromText(...)`.
- `CodeScrollController` — two-way scroll control when `wordWrap: false`.
- `CodeFindController` + `CodeFindBuilder` — search/replace UI surface.
- `CodeAutocomplete` + `DefaultCodeAutocompletePromptsBuilder` — hints.
- `chunkAnalyzer`: `DefaultCodeChunkAnalyzer()` (auto `{}` folding) or
  `NonCodeChunkAnalyzer()` (no folding).
- Shortcuts: customize via `shortcutsActivatorsBuilder` /
  `shortcutOverrideActions`; defaults are `DefaultCodeShortcutsActivatorsBuilder`.
  Several defaults were remapped vs upstream — check `CHANGELOG.md` before
  assuming upstream key bindings. PageUp/PageDown movement and Insert
  copy/paste are supported.

## Syntax highlighting (breaking-change alert)

`CodeHighlightTheme` **requires** `language:` — the primary grammar key:

```dart
CodeHighlightTheme(
  language: 'dart',
  languages: {'dart': CodeHighlightThemeMode(mode: langDart)},
  theme: monokaiTheme,
)
```

Use `CodeEditor.preload()` to warm grammars, and
`CodeHighlightTheme.tokenize(text)` for non-widget tokenization.
Pass the theme via `CodeEditorStyle(codeTheme: …)`.

## Diff view

```dart
CodeDiff(
  original: oldCode,
  modified: newCode,
  layout: CodeDiffLayout.split, // or .unified
  editorStyle: CodeEditorStyle(/* … */),
)
```

Headless data: `CodeDiffResult.compare(a, b)` (sync; prefer for small
inputs), `CodeDiffResult.compute(a, b)` (background isolate; web runs on
the event loop), `CodeDiffResult.parse(unifiedPatch)` for `git diff`
output. Rows are `CodeDiffLine` (type/originalText/modifiedText, changed
UTF-16 ranges, hunk headers).

## Line widgets

`CodeLineWidget(key: …, line: …, child: …)` renders *under* a zero-based
text line, pushing following lines down. Pass via
`CodeEditor(lineWidgets: […])`. Keys must be unique per editor. Line widgets
sit outside editor focus/selection/shortcuts — they keep their own taps and
keys (fields/buttons inside them work independently).

## Controller behavior worth knowing

- `deleteForward()` with the cursor between an empty bracket pair
  (`{}`, `[]`, `()`) deletes **both** characters.
- Selection: `CodeLineSelection.collapsed(index:…, offset:…)` /
  `.zero()`; offsets are UTF-16 code-unit offsets within a line.
- Folding: lines have chunks; collapsed chunk parents hide their chunk lines.

## Examples in this repo

- `example/` — full demo app (tabs: Basic Field, Json Editor, Auto Complete,
  Large Text, Diff View): `cd example && flutter pub get && flutter run`.
- `example/lib/code_diff_preview.dart` — reusable `CodeDiffDemo(brightness:)`
  widget + `@Preview` entry points.
- `test/` — 185 tests (upstream suite restored + fork feature tests).

## Verify

```bash
flutter pub get
dart format .
flutter analyze
flutter test
cd example && flutter pub get && flutter analyze
```

## Attribution

Fork of Re-Editor 0.10.0 by Reqable (MIT). Do not remove or alter the
copyright notices in `LICENSE`/`NOTICE`; document further changes in
`CHANGELOG.md`.
