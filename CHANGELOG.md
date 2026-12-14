## 0.1.0

Fork release based on Re-Editor 0.10.0 by Reqable
(https://pub.dev/packages/re_editor), published under the name `ez_editor`.
See NOTICE for the full attribution and delta list.

### Added

- `CodeDiff` widget: side-by-side and unified diff views, with
  `CodeDiffResult.compare` / `compute` / `parse` for unified patches.
  Diff computation runs in an isolate with bounded input.
- `CodeLineWidget`: overlay widgets anchored to individual editor lines.
- `CodeEditor.preload()` and `CodeHighlightTheme.tokenize()`.
- PageUp/PageDown cursor movement; Insert as copy/paste in selection mode.

### Changed (breaking vs upstream 0.10.0)

- Package renamed `re_editor` → `ez_editor`
  (`package:ez_editor/ez_editor.dart`).
- `CodeHighlightTheme` now requires a `language:` argument naming the
  primary grammar of the highlighted text.
- Several shortcut defaults remapped (line-delete and word-boundary
  motions moved to new modifiers; duplicate Ctrl+Home/End bindings dropped).
- Requires Dart `^3.14.0` and Flutter `>=3.44.0` (official
  `cupertino_ui` / `material_ui` split packages).

### Fixed

- `deleteForward()` removes an empty bracket pair around the cursor
  (restores the behavior asserted by the upstream test suite).
- Delegate listener leak when elements are rebound; drag-timer null guards.
- Internally created scroll controllers are disposed; caller-supplied
  controllers are left untouched.
