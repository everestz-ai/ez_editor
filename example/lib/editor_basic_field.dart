import 'package:ez_editor/ez_editor.dart';
import 'package:material_ui/material_ui.dart';

class BasicField extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return CodeEditor(
      wordWrap: false,
      controller: CodeLineEditingController.fromText(
        '${'Hello Reqable💐👏 ' * 10}\n' * 100,
      ),
    );
  }
}
