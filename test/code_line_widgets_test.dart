import 'package:ez_editor/ez_editor.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late CodeLineEditingController controller;
  late CodeIndicatorValueNotifier lines;

  setUp(() {
    controller = CodeLineEditingController.fromText('zero\none\ntwo\nthree');
  });

  tearDown(() => controller.dispose());

  Future<void> show(
    WidgetTester tester, {
    List<CodeLineWidget> widgets = const [],
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 300,
            child: CodeEditor(
              controller: controller,
              autofocus: false,
              wordWrap: false,
              padding: EdgeInsets.zero,
              indicatorBuilder: (context, editing, chunks, notifier) {
                lines = notifier;
                return const SizedBox(key: ValueKey('gutter'), width: 20);
              },
              lineWidgets: widgets,
            ),
          ),
        ),
      ),
    );
    // The text takes the widgets' room one frame after they are measured.
    await tester.pumpAndSettle();
  }

  CodeLineRenderParagraph line(int index) =>
      lines.value!.paragraphs.firstWhere((line) => line.index == index);

  CodeLineWidget note(
    int line, {
    String? name,
    VoidCallback? onTap,
    Widget? child,
  }) => CodeLineWidget(
    key: ValueKey(name ?? 'note $line'),
    line: line,
    child: SizedBox(
      height: 40,
      child:
          child ??
          GestureDetector(onTap: onTap, child: Text(name ?? 'note $line')),
    ),
  );

  testWidgets('a line widget shows under its line and moves later lines down', (
    tester,
  ) async {
    await show(tester);
    final height = line(1).height;
    expect(line(2).top - line(1).top, height);

    await show(tester, widgets: [note(1)]);
    expect(line(1).gap, 40);
    expect(line(2).top - line(1).top, height + 40);
    final top = tester.getTopLeft(find.byKey(const ValueKey('gutter'))).dy;
    expect(
      tester.getTopLeft(find.text('note 1')).dy,
      top + line(1).top + height,
    );

    await show(tester);
    expect(find.text('note 1'), findsNothing);
    expect(line(2).top - line(1).top, height);
  }, variant: _desktop);

  testWidgets('line widgets on one line stack in order under it', (
    tester,
  ) async {
    await show(
      tester,
      widgets: [
        note(2, name: 'first'),
        note(2),
        note(0),
      ],
    );
    expect(line(0).gap, 40);
    expect(line(2).gap, 80);
    expect(
      tester.getTopLeft(find.text('note 2')).dy -
          tester.getTopLeft(find.text('first')).dy,
      40,
    );
  }, variant: _desktop);

  testWidgets('a line widget past the end of the text shows nothing', (
    tester,
  ) async {
    await show(tester, widgets: [note(9)]);
    expect(find.text('note 9').hitTestable(), findsNothing);
    expect(find.bySemanticsLabel('note 9'), findsNothing);
    expect(lines.value!.paragraphs.every((line) => line.gap == 0), isTrue);
  }, variant: _desktop);

  testWidgets('a folded line gives its widget to the fold', (tester) async {
    controller.text = 'void main() {\n  call();\n}\nend';
    await show(tester, widgets: [note(1)]);
    expect(line(1).gap, 40);

    controller.collapseChunk(0, 2);
    await tester.pumpAndSettle();
    expect(line(0).gap, 40);
    expect(find.text('note 1').hitTestable(), findsOneWidget);
  }, variant: _desktop);

  testWidgets('a line widget keeps its taps and keys from the editor', (
    tester,
  ) async {
    var taps = 0;
    final field = TextEditingController();
    addTearDown(field.dispose);
    await show(
      tester,
      widgets: [
        note(0, onTap: () => taps++),
        note(
          2,
          child: Material(child: TextField(controller: field)),
        ),
      ],
    );
    final selection = controller.selection;
    await tester.tap(find.text('note 0'));
    await tester.pump();
    expect(taps, 1);
    expect(controller.selection, selection);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'context');
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(controller.text, 'zero\none\ntwo\nthree');
    expect(field.text, 'contex');
    // Tab moved the focus on to the editor, whose caret now blinks.
    await tester.pumpWidget(const SizedBox.shrink());
  }, variant: _desktop);

  testWidgets('a field focused in a line widget scrolls into view', (
    tester,
  ) async {
    controller.text = List.generate(60, (line) => 'line $line').join('\n');
    final focus = FocusNode();
    addTearDown(focus.dispose);
    // Under the last line that shows, so the field starts below the bottom.
    await show(tester);
    final last = lines.value!.paragraphs
        .lastWhere((line) => line.bottom <= 300)
        .index;
    await show(
      tester,
      widgets: [
        note(
          last,
          child: Material(child: TextField(focusNode: focus)),
        ),
      ],
    );
    expect(find.byType(TextField).hitTestable(), findsNothing);

    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  }, variant: _desktop);
}

/// The editor is for desktop apps only.
final _desktop = TargetPlatformVariant.desktop();
