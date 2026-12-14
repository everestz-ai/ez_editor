import 'package:ez_editor/ez_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('CodeFindController getter ', () {
    test('`allMatchSelections`', () async {
      {
        final controller = CodeFindController(
          CodeLineEditingController(),
        );
        expect(controller.allMatchSelections, null);
        controller.close();
      }
      {
        final controller = CodeFindController(
          CodeLineEditingController.fromText('abc'),
          const CodeFindValue(
            option: CodeFindOption(
              pattern: 'a',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
          ),
        );
        expect(controller.allMatchSelections, null);
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(controller.allMatchSelections, const [
          CodeLineSelection(
            baseIndex: 0,
            baseOffset: 0,
            extentIndex: 0,
            extentOffset: 1,
          ),
        ]);
        controller.close();
      }
      {
        final controller = CodeFindController(
          CodeLineEditingController.fromText('abc\nfoo\nbar'),
          const CodeFindValue(
            option: CodeFindOption(
              pattern: 'a',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
          ),
        );
        expect(controller.allMatchSelections, null);
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(controller.allMatchSelections, const [
          CodeLineSelection(
            baseIndex: 0,
            baseOffset: 0,
            extentIndex: 0,
            extentOffset: 1,
          ),
          CodeLineSelection(
            baseIndex: 2,
            baseOffset: 1,
            extentIndex: 2,
            extentOffset: 2,
          ),
        ]);
        controller.close();
      }
      {
        final controller = CodeFindController(
          CodeLineEditingController(
            codeLines: CodeLines.of(const [
              CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
              CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
              CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            ]),
          ),
          const CodeFindValue(
            option: CodeFindOption(
              pattern: 'a',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
          ),
        );
        expect(controller.allMatchSelections, null);
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(controller.allMatchSelections, const [
          CodeLineSelection(
            baseIndex: 0,
            baseOffset: 0,
            extentIndex: 0,
            extentOffset: 1,
          ),
          CodeLineSelection(
            baseIndex: 1,
            baseOffset: 0,
            extentIndex: 1,
            extentOffset: 1,
          ),
          CodeLineSelection(
            baseIndex: 2,
            baseOffset: 0,
            extentIndex: 2,
            extentOffset: 1,
          ),
        ]);
        controller.close();
      }
    });

    test('`currentMatchSelection`', () async {
      {
        final controller = CodeFindController(
          CodeLineEditingController(),
        );
        expect(controller.currentMatchSelection, null);
        controller.close();
      }
      {
        final controller = CodeFindController(
          CodeLineEditingController.fromText('abc'),
          const CodeFindValue(
            option: CodeFindOption(
              pattern: 'a',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
          ),
        );
        expect(controller.currentMatchSelection, null);
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(
          controller.currentMatchSelection,
          const CodeLineSelection(
            baseIndex: 0,
            baseOffset: 0,
            extentIndex: 0,
            extentOffset: 1,
          ),
        );
        controller.close();
      }
      {
        final controller = CodeFindController(
          CodeLineEditingController.fromText('abc\nfoo\nbar'),
          const CodeFindValue(
            option: CodeFindOption(
              pattern: 'a',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
          ),
        );
        expect(controller.currentMatchSelection, null);
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(
          controller.currentMatchSelection,
          const CodeLineSelection(
            baseIndex: 0,
            baseOffset: 0,
            extentIndex: 0,
            extentOffset: 1,
          ),
        );
        controller.nextMatch();
        expect(
          controller.currentMatchSelection,
          const CodeLineSelection(
            baseIndex: 2,
            baseOffset: 1,
            extentIndex: 2,
            extentOffset: 2,
          ),
        );
        controller.close();
      }
      {
        final controller = CodeFindController(
          CodeLineEditingController(
            codeLines: CodeLines.of(const [
              CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
              CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
              CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            ]),
          ),
          const CodeFindValue(
            option: CodeFindOption(
              pattern: 'a',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
          ),
        );
        expect(controller.currentMatchSelection, null);
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(
          controller.currentMatchSelection,
          const CodeLineSelection(
            baseIndex: 0,
            baseOffset: 0,
            extentIndex: 0,
            extentOffset: 1,
          ),
        );
      }
    });
  });

  group('CodeFindController method ', () {
    test('`findMode`', () async {
      {
        final controller = CodeFindController(
          CodeLineEditingController.fromText('abc'),
        );
        expect(controller.value, null);
        controller.findMode();
        expect(
          controller.value,
          const CodeFindValue(
            option: CodeFindOption(
              pattern: '',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
          ),
        );
      }
      {
        final editingController = CodeLineEditingController.fromText('abc');
        editingController.selection = const CodeLineSelection(
          baseIndex: 0,
          baseOffset: 1,
          extentIndex: 0,
          extentOffset: 2,
        );
        final controller = CodeFindController(
          editingController,
        );
        expect(controller.value, null);
        controller.findMode();
        expect(
          controller.value,
          const CodeFindValue(
            option: CodeFindOption(
              pattern: 'b',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
            searching: true,
          ),
        );
        expect(controller.findInputController.text, 'b');
        expect(
          controller.findInputController.selection,
          const TextSelection(baseOffset: 0, extentOffset: 1),
        );
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(
          controller.value,
          CodeFindValue(
            option: const CodeFindOption(
              pattern: 'b',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
            result: CodeFindResult(
              index: 0,
              matches: const [
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 1,
                  extentIndex: 0,
                  extentOffset: 2,
                ),
              ],
              option: const CodeFindOption(
                pattern: 'b',
                caseSensitive: false,
                regex: false,
              ),
              codeLines: CodeLines.of(const [CodeLine('abc')]),
              dirty: false,
            ),
          ),
        );
      }
    });

    test('`replaceMode`', () async {
      {
        final controller = CodeFindController(
          CodeLineEditingController.fromText('abc'),
        );
        expect(controller.value, null);
        controller.replaceMode();
        expect(
          controller.value,
          const CodeFindValue(
            option: CodeFindOption(
              pattern: '',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: true,
          ),
        );
      }
      {
        final editingController = CodeLineEditingController.fromText('abc');
        editingController.selection = const CodeLineSelection(
          baseIndex: 0,
          baseOffset: 1,
          extentIndex: 0,
          extentOffset: 2,
        );
        final controller = CodeFindController(
          editingController,
        );
        expect(controller.value, null);
        controller.replaceMode();
        expect(
          controller.value,
          const CodeFindValue(
            option: CodeFindOption(
              pattern: 'b',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: true,
            searching: true,
          ),
        );
        expect(controller.findInputController.text, 'b');
        expect(
          controller.findInputController.selection,
          const TextSelection(baseOffset: 0, extentOffset: 1),
        );
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(
          controller.value,
          CodeFindValue(
            option: const CodeFindOption(
              pattern: 'b',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: true,
            result: CodeFindResult(
              index: 0,
              matches: const [
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 1,
                  extentIndex: 0,
                  extentOffset: 2,
                ),
              ],
              option: const CodeFindOption(
                pattern: 'b',
                caseSensitive: false,
                regex: false,
              ),
              codeLines: CodeLines.of(const [CodeLine('abc')]),
              dirty: false,
            ),
          ),
        );
      }
    });

    test('`focusOnFindInput`', () {
      final controller = CodeFindController(
        CodeLineEditingController(),
      );
      controller.findInputController.text = 'abc';
      controller.focusOnFindInput();
      expect(
        controller.findInputController.selection,
        const TextSelection(baseOffset: 0, extentOffset: 3),
      );
    });

    test('`focusOnReplaceInput`', () {
      final controller = CodeFindController(
        CodeLineEditingController(),
      );
      controller.replaceInputController.text = 'abc';
      controller.focusOnReplaceInput();
      expect(
        controller.replaceInputController.selection,
        const TextSelection(baseOffset: 0, extentOffset: 3),
      );
    });

    test('`toggleMode`', () {
      final controller = CodeFindController(
        CodeLineEditingController.fromText('abc'),
      );
      controller.findMode();
      expect(controller.value?.replaceMode, false);
      controller.toggleMode();
      expect(controller.value?.replaceMode, true);
      controller.toggleMode();
      expect(controller.value?.replaceMode, false);
      controller.toggleMode();
      expect(controller.value?.replaceMode, true);
    });

    test('`close`', () {
      final controller = CodeFindController(
        CodeLineEditingController.fromText('abc'),
      );
      controller.findMode();
      expect(controller.value != null, true);
      controller.close();
      expect(controller.value != null, false);
      controller.findMode();
      expect(controller.value != null, true);
      controller.close();
      expect(controller.value != null, false);
    });

    test('`toggleRegex`', () {
      final controller = CodeFindController(
        CodeLineEditingController.fromText('abc'),
      );
      controller.findMode();
      expect(controller.value?.option.regex, false);
      controller.toggleRegex();
      expect(controller.value?.option.regex, true);
      controller.toggleRegex();
      expect(controller.value?.option.regex, false);
      controller.toggleRegex();
      expect(controller.value?.option.regex, true);
    });

    test('`toggleCaseSensitive`', () {
      final controller = CodeFindController(
        CodeLineEditingController.fromText('abc'),
      );
      controller.findMode();
      expect(controller.value?.option.caseSensitive, false);
      controller.toggleCaseSensitive();
      expect(controller.value?.option.caseSensitive, true);
      controller.toggleCaseSensitive();
      expect(controller.value?.option.caseSensitive, false);
      controller.toggleCaseSensitive();
      expect(controller.value?.option.caseSensitive, true);
    });

    test('`previousMatch & nextMatch`', () async {
      {
        final controller = CodeFindController(
          CodeLineEditingController.fromText('abcabcabc'),
        );
        controller.findMode();
        controller.findInputController.text = 'a';
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(
          controller.value,
          CodeFindValue(
            option: const CodeFindOption(
              pattern: 'a',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
            result: CodeFindResult(
              index: 0,
              matches: const [
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 0,
                  extentIndex: 0,
                  extentOffset: 1,
                ),
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 3,
                  extentIndex: 0,
                  extentOffset: 4,
                ),
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 6,
                  extentIndex: 0,
                  extentOffset: 7,
                ),
              ],
              option: const CodeFindOption(
                pattern: 'a',
                caseSensitive: false,
                regex: false,
              ),
              codeLines: CodeLines.of(const [CodeLine('abcabcabc')]),
              dirty: false,
            ),
          ),
        );
        controller.previousMatch();
        expect(
          controller.value,
          CodeFindValue(
            option: const CodeFindOption(
              pattern: 'a',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
            result: CodeFindResult(
              index: 2,
              matches: const [
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 0,
                  extentIndex: 0,
                  extentOffset: 1,
                ),
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 3,
                  extentIndex: 0,
                  extentOffset: 4,
                ),
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 6,
                  extentIndex: 0,
                  extentOffset: 7,
                ),
              ],
              option: const CodeFindOption(
                pattern: 'a',
                caseSensitive: false,
                regex: false,
              ),
              codeLines: CodeLines.of(const [CodeLine('abcabcabc')]),
              dirty: false,
            ),
          ),
        );
        controller.previousMatch();
        expect(
          controller.value,
          CodeFindValue(
            option: const CodeFindOption(
              pattern: 'a',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
            result: CodeFindResult(
              index: 1,
              matches: const [
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 0,
                  extentIndex: 0,
                  extentOffset: 1,
                ),
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 3,
                  extentIndex: 0,
                  extentOffset: 4,
                ),
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 6,
                  extentIndex: 0,
                  extentOffset: 7,
                ),
              ],
              option: const CodeFindOption(
                pattern: 'a',
                caseSensitive: false,
                regex: false,
              ),
              codeLines: CodeLines.of(const [CodeLine('abcabcabc')]),
              dirty: false,
            ),
          ),
        );
        controller.nextMatch();
        expect(
          controller.value,
          CodeFindValue(
            option: const CodeFindOption(
              pattern: 'a',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
            result: CodeFindResult(
              index: 2,
              matches: const [
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 0,
                  extentIndex: 0,
                  extentOffset: 1,
                ),
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 3,
                  extentIndex: 0,
                  extentOffset: 4,
                ),
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 6,
                  extentIndex: 0,
                  extentOffset: 7,
                ),
              ],
              option: const CodeFindOption(
                pattern: 'a',
                caseSensitive: false,
                regex: false,
              ),
              codeLines: CodeLines.of(const [CodeLine('abcabcabc')]),
              dirty: false,
            ),
          ),
        );
        controller.nextMatch();
        expect(
          controller.value,
          CodeFindValue(
            option: const CodeFindOption(
              pattern: 'a',
              caseSensitive: false,
              regex: false,
            ),
            replaceMode: false,
            result: CodeFindResult(
              index: 0,
              matches: const [
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 0,
                  extentIndex: 0,
                  extentOffset: 1,
                ),
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 3,
                  extentIndex: 0,
                  extentOffset: 4,
                ),
                CodeLineSelection(
                  baseIndex: 0,
                  baseOffset: 6,
                  extentIndex: 0,
                  extentOffset: 7,
                ),
              ],
              option: const CodeFindOption(
                pattern: 'a',
                caseSensitive: false,
                regex: false,
              ),
              codeLines: CodeLines.of(const [CodeLine('abcabcabc')]),
              dirty: false,
            ),
          ),
        );
      }
      // Test auto expand chubnk
      {
        final editingController = CodeLineEditingController(
          codeLines: CodeLines.of(const [
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
          ]),
        );
        final controller = CodeFindController(
          editingController,
        );
        controller.findMode();
        controller.findInputController.text = 'a';
        await Future<void>.delayed(const Duration(milliseconds: 200));
        expect(
          editingController.codeLines,
          CodeLines.of(const [
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
          ]),
        );
        controller.nextMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [
            CodeLine('abc'),
            CodeLine('foo'),
            CodeLine('bar'),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
          ]),
        );
        controller.nextMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [
            CodeLine('abc'),
            CodeLine('foo'),
            CodeLine('bar'),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
          ]),
        );
        controller.previousMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [
            CodeLine('abc'),
            CodeLine('foo'),
            CodeLine('bar'),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
          ]),
        );
        controller.previousMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [
            CodeLine('abc'),
            CodeLine('foo'),
            CodeLine('bar'),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
          ]),
        );
        controller.previousMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [
            CodeLine('abc'),
            CodeLine('foo'),
            CodeLine('bar'),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc'),
            CodeLine('foo'),
            CodeLine('bar'),
          ]),
        );
      }
    });

    test('`replaceMatch`', () async {
      {
        final editingController = CodeLineEditingController.fromText(
          'abcabcabc',
        );
        final controller = CodeFindController(
          editingController,
        );
        controller.replaceMode();
        controller.findInputController.text = 'a';
        controller.replaceInputController.text = 'b';
        await Future<void>.delayed(const Duration(milliseconds: 200));
        controller.replaceMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [CodeLine('bbcabcabc')]),
        );
        await Future<void>.delayed(const Duration(milliseconds: 200));
        controller.replaceMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [CodeLine('bbcbbcabc')]),
        );
        await Future<void>.delayed(const Duration(milliseconds: 200));
        controller.replaceMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [CodeLine('bbcbbcbbc')]),
        );
      }
      // replace with same text
      {
        final editingController = CodeLineEditingController.fromText(
          'abcabcabc',
        );
        final controller = CodeFindController(
          editingController,
        );
        controller.replaceMode();
        controller.findInputController.text = 'a';
        controller.replaceInputController.text = 'a';
        await Future<void>.delayed(const Duration(milliseconds: 200));
        controller.replaceMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [CodeLine('abcabcabc')]),
        );
        expect(
          editingController.selection,
          const CodeLineSelection.collapsed(index: 0, offset: 1),
        );
        expect(controller.value?.result?.index, 1);
        expect(controller.value?.result?.dirty, false);
        await Future<void>.delayed(const Duration(milliseconds: 200));
        controller.replaceMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [CodeLine('abcabcabc')]),
        );
        expect(
          editingController.selection,
          const CodeLineSelection.collapsed(index: 0, offset: 4),
        );
        expect(controller.value?.result?.index, 2);
        expect(controller.value?.result?.dirty, false);
        await Future<void>.delayed(const Duration(milliseconds: 200));
        controller.replaceMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [CodeLine('abcabcabc')]),
        );
        expect(
          editingController.selection,
          const CodeLineSelection.collapsed(index: 0, offset: 7),
        );
        expect(controller.value?.result?.index, 0);
        expect(controller.value?.result?.dirty, false);
      }
      // Test code line chunks
      {
        final editingController = CodeLineEditingController(
          codeLines: CodeLines.of(const [
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
          ]),
        );
        final controller = CodeFindController(
          editingController,
        );
        controller.replaceMode();
        controller.findInputController.text = 'a';
        controller.replaceInputController.text = 'b';
        await Future<void>.delayed(const Duration(milliseconds: 200));
        controller.replaceMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [
            CodeLine('bbc'),
            CodeLine('foo'),
            CodeLine('bar'),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
          ]),
        );
        await Future<void>.delayed(const Duration(milliseconds: 200));
        controller.replaceMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [
            CodeLine('bbc'),
            CodeLine('foo'),
            CodeLine('bbr'),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
          ]),
        );
        await Future<void>.delayed(const Duration(milliseconds: 200));
        controller.replaceMatch();
        expect(
          editingController.codeLines,
          CodeLines.of(const [
            CodeLine('bbc'),
            CodeLine('foo'),
            CodeLine('bbr'),
            CodeLine('bbc'),
            CodeLine('foo'),
            CodeLine('bar'),
            CodeLine('abc', [CodeLine('foo'), CodeLine('bar')]),
          ]),
        );
      }
    });
  });

  group('CodeEditor ', () {
    testWidgets(
      'ignores notifications from a previous findController after swap',
      (tester) async {
        final editingController = CodeLineEditingController.fromText('abc');
        final oldFindController = CodeFindController(
          editingController,
        );
        final newFindController = CodeFindController(
          editingController,
        );
        var buildCount = 0;
        CodeFindController? lastBuiltController;

        PreferredSizeWidget buildFindWidget(
          BuildContext context,
          CodeFindController controller,
          bool readonly,
        ) {
          buildCount++;
          lastBuiltController = controller;
          return const PreferredSize(
            preferredSize: Size.zero,
            child: SizedBox.shrink(),
          );
        }

        await tester.pumpWidget(
          MaterialApp(
            home: CodeEditor(
              controller: editingController,
              findController: oldFindController,
              findBuilder: buildFindWidget,
              autofocus: false,
            ),
          ),
        );

        expect(lastBuiltController, same(oldFindController));

        await tester.pumpWidget(
          MaterialApp(
            home: CodeEditor(
              controller: editingController,
              findController: newFindController,
              findBuilder: buildFindWidget,
              autofocus: false,
            ),
          ),
        );

        expect(lastBuiltController, same(newFindController));
        final buildCountAfterSwap = buildCount;

        oldFindController.findMode();
        await tester.pump();

        expect(buildCount, buildCountAfterSwap);
        expect(lastBuiltController, same(newFindController));

        newFindController.findMode();
        await tester.pump();

        expect(buildCount, greaterThan(buildCountAfterSwap));
        expect(lastBuiltController, same(newFindController));

        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));

        oldFindController.dispose();
        newFindController.dispose();
        editingController.dispose();
      },
    );

    testWidgets(
      'ignores stale findController notifications after the editor is removed',
      (tester) async {
        final editingController = CodeLineEditingController.fromText('abc');
        final oldFindController = CodeFindController(
          editingController,
        );
        final newFindController = CodeFindController(
          editingController,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: CodeEditor(
              controller: editingController,
              findController: oldFindController,
              autofocus: false,
            ),
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: CodeEditor(
              controller: editingController,
              findController: newFindController,
              autofocus: false,
            ),
          ),
        );

        await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));

        oldFindController.findMode();
        await tester.pump();

        expect(tester.takeException(), isNull);

        oldFindController.dispose();
        newFindController.dispose();
        editingController.dispose();
      },
    );
  });
}
