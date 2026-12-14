# ez_editor

An embeddable code-view widget for Flutter, for viewing code and making
**minor changes inside your app** — with syntax highlighting, a
side-by-side/unified diff view, and per-line widgets.

![Syntax-highlighted code view in ez_editor](docs/code_editor.png)

*Code view with syntax highlighting, line numbers, and folding — shown
read-only, as an ADE would preview a file.*

Its main use case is an **Agent Development Environment (ADE)** in the
style of tools like **t3code**: an agent proposes a change, you review
the diff, tweak a line or two if needed, then accept or reject — without
leaving the ADE for a full IDE.

`ez_editor` is a fork of Reqable's
[Re-Editor](https://pub.dev/packages/re_editor) `0.10.0`, extended with the
features listed below. The upstream MIT license is preserved in
[LICENSE](LICENSE); see [NOTICE](NOTICE) for attribution and the full list of
changes in this fork.

Unlike Flutter's default `TextField`, `ez_editor` is built for multi-line
text: two-way scrolling, syntax highlighting, code folding, input hints and
auto-completion, search and replace, custom context menus, and large-text
handling — without wrapping `TextField`.

## Where to use it

Use `ez_editor` as the code surface *inside* an app — to view, compare,
and lightly edit code — rather than as a standalone, full code editor.

### Primary use: ADE / agentic coding UIs (like t3code)

1. **Agent proposes a change** — an edit from a tool call, a rewritten
   file, or a `git diff` patch.
2. **Review it** — render it with `CodeDiff`, side by side or unified,
   so additions and removals are obvious before anything is applied.
3. **Minor change, if needed** — open the proposed code in `CodeEditor`
   and fix a line, rename a value, or adjust a config before accepting.
   No need to switch to a separate IDE for a one-line fix.
4. **Accept or reject** from the surrounding ADE UI; `ez_editor` owns
   only the viewing/editing surface.

| Surface in your ADE or app | Widget | Setup |
| --- | --- | --- |
| Agent-proposed edit awaiting approval | `CodeDiff` | Split or unified layout, read-only |
| File the agent opened or created | `CodeEditor` | `readOnly: true` |
| Suggested code the user tweaks before applying | `CodeEditor` | Editable, driven by your controller |
| Warning, note, or action anchored to a changed line | `CodeEditor` + `CodeLineWidget` | Overlay above a specific line |

It also fits other embedded code surfaces: read-only file previews,
PR/patch review screens and dialogs, code blocks and tool output in an
AI chat pane, and lightweight config or JSON snippet editing.

**Not a full IDE.** `ez_editor` deliberately stays a widget: pair it
with your ADE's agent, chat, and terminal, and use a full editor
(VS Code, an IDE, …) to author a whole project. Reach for `ez_editor`
when the job is to *view, diff, and tweak* — not to replace that editor.

## Installation

```yaml
dependencies:
  ez_editor: ^0.1.0
```

Requires Dart `^3.14.0` and Flutter `>=3.44.0`.

## Quick start

Preview a file or an agent's suggested code (drop `readOnly` to allow
minor edits before applying it):

```dart
import 'package:ez_editor/ez_editor.dart';

Widget build(BuildContext context) {
  return CodeEditor(
    controller: CodeLineEditingController.fromText(source),
    readOnly: true,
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
  layout: CodeDiffLayout.split, // or CodeDiffLayout.unified
  editorStyle: CodeEditorStyle(
    codeTheme: CodeHighlightTheme(
      language: 'dart',
      languages: {'dart': CodeHighlightThemeMode(mode: langDart)},
      theme: monokaiTheme,
    ),
  ),
);
```

![Side-by-side diff review in ez_editor](docs/diff_split.png)

*Split diff review — original (left) against the proposed change (right),
with synchronized scrolling. This is the view an ADE shows before an
agent's edit is applied.*

![Unified diff review in ez_editor](docs/diff_single.png)

*Unified diff review — removed lines above added lines in a single pane,
for narrower panels.*

Use `CodeDiffResult.compare`, `CodeDiffResult.compute`, or
`CodeDiffResult.parse` (unified patches, e.g. `git diff` output from an
agent) when you need the diff data without the widget — or pass a
precomputed result to `CodeDiff.result`.

### Line widgets

`CodeLineWidget` overlays render objects (fields, buttons, annotations) in
the gap above a specific editor line, with gap-aware layout in the field —
e.g. an inline note or action on the line an agent just changed.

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
