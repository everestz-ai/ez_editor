import 'package:ez_editor/ez_editor.dart';
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';
import 'package:re_highlight/languages/dart.dart';
import 'package:re_highlight/styles/monokai.dart';

@Preview(name: 'Split diff · dark', size: Size(1100, 360))
Widget codeDiffDarkPreview() => MaterialApp(
  theme: ThemeData(brightness: Brightness.dark),
  home: const CodeDiffDemo(brightness: Brightness.dark),
);

@Preview(name: 'Split diff · light', size: Size(1100, 360))
Widget codeDiffLightPreview() => MaterialApp(
  theme: ThemeData(brightness: Brightness.light),
  home: const CodeDiffDemo(brightness: Brightness.light),
);

/// Side-by-side diff demo used by the example app and widget previews.
class CodeDiffDemo extends StatelessWidget {
  const new({super.key, required this.brightness});

  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    return CodeDiff(
      original: _original,
      modified: _modified,
      editorStyle: CodeEditorStyle(
        fontFamily: 'monospace',
        fontSize: 14,
        fontHeight: 1.6,
        backgroundColor: brightness == Brightness.dark
            ? const Color(0xff0b0b0b)
            : null,
        codeTheme: brightness == Brightness.dark
            ? CodeHighlightTheme(
                language: 'dart',
                languages: {'dart': CodeHighlightThemeMode(mode: langDart)},
                theme: monokaiTheme,
              )
            : null,
      ),
    );
  }
}

const _original = '''
import 'dart:io';

void main() {
  final message = 'Hello, world!';
  stdout.writeln(message);

  final values = <int>[1, 2, 3];
  print(values);
}''';

const _modified = '''
import 'dart:io';

void main() {
  final message = 'Welcome to the editor!';
  final started = DateTime.now();
  stdout.writeln(message);

  final values = <int>[1, 2, 3];
  values.add(42);
  print(values);
  print(DateTime.now().difference(started));
}''';
