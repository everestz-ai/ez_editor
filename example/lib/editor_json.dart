import 'dart:async';

import 'package:ez_editor/ez_editor.dart';
import 'package:ez_editor_example/find.dart';
import 'package:ez_editor_example/menu.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:re_highlight/languages/json.dart';
import 'package:re_highlight/styles/atom-one-light.dart';

class JsonEditor extends StatefulWidget {
  const new({super.key});

  @override
  State<StatefulWidget> createState() => _JsonEditorState();
}

class _JsonEditorState extends State<JsonEditor> {
  final CodeLineEditingController _controller = CodeLineEditingController();

  @override
  void initState() {
    unawaited(
      rootBundle.loadString('assets/code.json').then((value) {
        _controller.text = value;
      }),
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return CodeEditor(
      style: CodeEditorStyle(
        codeTheme: CodeHighlightTheme(
          language: 'json',
          languages: {'json': CodeHighlightThemeMode(mode: langJson)},
          theme: atomOneLightTheme,
        ),
      ),
      controller: _controller,
      wordWrap: false,
      indicatorBuilder:
          (context, editingController, chunkController, notifier) {
            return Row(
              children: [
                DefaultCodeLineNumber(
                  controller: editingController,
                  notifier: notifier,
                ),
                DefaultCodeChunkIndicator(
                  width: 20,
                  controller: chunkController,
                  notifier: notifier,
                ),
              ],
            );
          },
      findBuilder: (context, controller, readOnly) =>
          CodeFindPanelView(controller: controller, readOnly: readOnly),
      toolbarController: const ContextMenuControllerImpl(),
      leadingDivider: Container(width: 1, color: Colors.blue),
    );
  }
}
