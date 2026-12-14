import 'package:ez_editor/ez_editor.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:re_highlight/languages/dart.dart';
import 'package:re_highlight/styles/monokai.dart';

void main() {
  testWidgets('uses two aligned, selectable, read-only editors', (
    tester,
  ) async {
    final diff = CodeDiffResult.compare('one\nthree', 'one\ntwo\nthree');
    await tester.pumpWidget(_host(CodeDiff.result(result: diff)));
    final editors = tester
        .widgetList<CodeEditor>(find.byType(CodeEditor))
        .toList();
    expect(editors, hasLength(2));
    for (final editor in editors) {
      expect(editor.readOnly, isTrue);
      expect(editor.wordWrap, isFalse);
      expect(editor.showCursorWhenReadOnly, isFalse);
      expect(editor.autofocus, isFalse);
    }
    expect(editors.first.controller!.text, 'one\n\nthree');
    expect(editors.last.controller!.text, 'one\ntwo\nthree');
    expect(find.bySemanticsLabel('Original code'), findsOneWidget);
    expect(find.bySemanticsLabel('Modified code'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('unified layout lists each block removed lines first', (
    tester,
  ) async {
    final diff = CodeDiffResult.compare(
      'same\nold one\nold two\nend',
      'same\nnew one\nnew two\nend',
    );
    await tester.pumpWidget(
      _host(CodeDiff.result(result: diff, layout: CodeDiffLayout.unified)),
    );
    final editor = tester.widget<CodeEditor>(find.byType(CodeEditor));
    expect(
      editor.controller!.text,
      'same\nold one\nold two\nnew one\nnew two\nend',
    );
    expect(find.bySemanticsLabel('Code changes'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switches layouts of parsed hunks in place', (tester) async {
    final diff = CodeDiffResult.parse(
      '@@ -1,2 +1,2 @@ main\n same\n-old\n+new',
    );
    Future<List<String>> shown(CodeDiffLayout layout) async {
      await tester.pumpWidget(
        _host(CodeDiff.result(result: diff, layout: layout)),
      );
      await tester.pumpAndSettle();
      return [
        for (final editor in tester.widgetList<CodeEditor>(
          find.byType(CodeEditor),
        ))
          editor.controller!.text,
      ];
    }

    expect(await shown(CodeDiffLayout.split), ['\nsame\nold', '\nsame\nnew']);
    expect(await shown(CodeDiffLayout.unified), ['\nsame\nold\nnew']);
    expect(await shown(CodeDiffLayout.split), ['\nsame\nold', '\nsame\nnew']);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('copy excludes visual gaps and retains real empty lines', (
    tester,
  ) async {
    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard =
              (call.arguments as Map<Object?, Object?>)['text']! as String;
        }
        return null;
      },
    );
    final diff = CodeDiffResult.compare(
      'one\r\n\r\nthree',
      'one\r\n\r\ntwo\r\nthree',
    );
    await tester.pumpWidget(_host(CodeDiff.result(result: diff)));
    final controller = tester
        .widgetList<CodeEditor>(find.byType(CodeEditor))
        .first
        .controller!;
    controller.selectAll();
    expect(controller.selectedText, 'one\r\n\r\nthree');
    await controller.copy();
    expect(clipboard, 'one\r\n\r\nthree');

    controller.selection = const CodeLineSelection(
      baseIndex: 3,
      baseOffset: 3,
      extentIndex: 0,
      extentOffset: 1,
    );
    await controller.copy();
    expect(clipboard, 'ne\r\n\r\nthr');
    controller.selection = const CodeLineSelection.collapsed(
      index: 2,
      offset: 0,
    );
    clipboard = null;
    await controller.copy();
    expect(clipboard, isNull, reason: 'Copying a gap must not invent text.');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('scrolls both panes vertically and optionally horizontally', (
    tester,
  ) async {
    final original = CodeScrollController();
    final modified = CodeScrollController();
    addTearDown(original.dispose);
    addTearDown(modified.dispose);
    final source = List.generate(100, (i) => '$i ${'code ' * 60}').join('\n');
    final diff = CodeDiffResult.compare(source, source);
    Widget view(bool locked) => _host(
      CodeDiff.result(
        result: diff,
        originalScrollController: original,
        modifiedScrollController: modified,
        synchronizeHorizontalScrolling: locked,
      ),
    );
    await tester.pumpWidget(view(true));
    original.verticalScroller.jumpTo(150);
    await tester.pump();
    expect(modified.verticalScroller.offset, original.verticalScroller.offset);
    modified.verticalScroller.jumpTo(300);
    await tester.pump();
    expect(original.verticalScroller.offset, modified.verticalScroller.offset);
    original.horizontalScroller.jumpTo(100);
    await tester.pump();
    expect(modified.horizontalScroller.offset, 100);

    await tester.pumpWidget(view(false));
    original.horizontalScroller.jumpTo(160);
    await tester.pump();
    expect(modified.horizontalScroller.offset, 100);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(original.verticalScroller.hasClients, isFalse);
    expect(
      () => original.verticalScroller.addListener(_listener),
      returnsNormally,
    );
    original.verticalScroller.removeListener(_listener);
  });

  testWidgets('replaces caller controllers and handles shorter documents', (
    tester,
  ) async {
    final first = CodeScrollController();
    final second = CodeScrollController();
    final replacement = CodeScrollController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    addTearDown(replacement.dispose);
    final long = List.generate(100, (i) => 'line $i').join('\n');
    await tester.pumpWidget(
      _host(
        CodeDiff.result(
          result: CodeDiffResult.compare(long, long),
          originalScrollController: first,
          modifiedScrollController: second,
        ),
      ),
    );
    first.verticalScroller.jumpTo(800);
    for (final editor in tester.widgetList<CodeEditor>(
      find.byType(CodeEditor),
    )) {
      editor.controller!.selection = const CodeLineSelection.collapsed(
        index: 90,
        offset: 4,
      );
    }
    await tester.pump();
    await tester.pumpWidget(
      _host(
        CodeDiff.result(
          result: CodeDiffResult.compare('old', 'new'),
          originalScrollController: replacement,
          modifiedScrollController: second,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(first.verticalScroller.hasClients, isFalse);
    expect(replacement.verticalScroller.offset, 0);
    expect(second.verticalScroller.offset, 0);
    final editors = tester.widgetList<CodeEditor>(find.byType(CodeEditor));
    expect(editors.first.controller!.text, 'old');
    expect(editors.last.controller!.text, 'new');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final dark in [false, true]) {
    testWidgets(
      'paints change backgrounds and stripes in ${dark ? 'dark' : 'light'} mode',
      (tester) async {
        final boundary = GlobalKey();
        const removed = Color(0xff8b0000);
        const added = Color(0xff008b00);
        const removedLine = Color(0xff330000);
        const addedLine = Color(0xff003300);
        await tester.pumpWidget(
          _host(
            RepaintBoundary(
              key: boundary,
              child: CodeDiff.result(
                result: CodeDiffResult.compare(
                  'same\nold\nend',
                  'same\nnew\nextra\nend',
                ),
                editorStyle: const CodeEditorStyle(
                  fontSize: 14,
                  fontHeight: 1.5,
                ),
                diffStyle: const CodeDiffStyle(
                  removedIndicatorColor: removed,
                  addedIndicatorColor: added,
                  removedLineColor: removedLine,
                  addedLineColor: addedLine,
                ),
              ),
            ),
            dark: dark,
          ),
        );
        await tester.pump();
        final render =
            boundary.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = (await tester.runAsync(render.toImage))!;
        final pixels = await tester.runAsync(
          image.toByteData,
        );
        Color pixel(int x, int y) {
          final offset = (y * image.width + x) * 4;
          return Color.fromARGB(
            pixels!.getUint8(offset + 3),
            pixels.getUint8(offset),
            pixels.getUint8(offset + 1),
            pixels.getUint8(offset + 2),
          );
        }

        expect(pixel(1, 38), removed);
        expect(pixel(5, 38), removedLine);
        expect(pixel(402, 38), added);
        expect(pixel(406, 38), addedLine);
        image.dispose();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('fits a narrow viewport without wrapping or overflowing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        CodeDiff.result(
          result: CodeDiffResult.compare('old ' * 100, 'new ' * 100),
        ),
        width: 180,
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(CodeEditor), findsNWidgets(2));
  });

  testWidgets('empty comparison mounts and unmounts cleanly', (tester) async {
    await tester.pumpWidget(
      _host(CodeDiff.result(result: CodeDiffResult.compare('', ''))),
    );
    expect(find.byType(CodeEditor), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets('passes the same syntax theme to both native editor renderers', (
    tester,
  ) async {
    final theme = CodeHighlightTheme(
      language: 'dart',
      languages: {'dart': CodeHighlightThemeMode(mode: langDart)},
      theme: monokaiTheme,
    );
    await tester.pumpWidget(
      _host(
        CodeDiff.result(
          result: CodeDiffResult.compare('final old = 1;', 'final value = 2;'),
          editorStyle: CodeEditorStyle(codeTheme: theme),
        ),
      ),
    );
    for (final editor in tester.widgetList<CodeEditor>(
      find.byType(CodeEditor),
    )) {
      expect(editor.style!.codeTheme, same(theme));
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

void _listener() {}

Widget _host(Widget child, {bool dark = false, double width = 800}) =>
    MaterialApp(
      theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, height: 320, child: child),
      ),
    );
