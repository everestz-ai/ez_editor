import 'dart:ui' as ui;

import 'package:ez_editor/ez_editor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('CodeComment', () {
    test('lines are one-based', () {
      expect(
        const CodeComment(startLine: 2, endLine: 2, text: 'one').lines,
        '3',
      );
      expect(
        const CodeComment(startLine: 2, endLine: 4, text: 'many').lines,
        '3–5',
      );
    });

    test('containsLine is inclusive at both ends', () {
      const comment = CodeComment(startLine: 2, endLine: 4, text: 'x');
      expect(comment.containsLine(1), isFalse);
      expect(comment.containsLine(2), isTrue);
      expect(comment.containsLine(4), isTrue);
      expect(comment.containsLine(5), isFalse);
    });

    test('equality and copyWith', () {
      const comment = CodeComment(startLine: 0, endLine: 1, text: 'x');
      expect(comment, const CodeComment(startLine: 0, endLine: 1, text: 'x'));
      expect(
        comment.copyWith(text: 'y'),
        const CodeComment(startLine: 0, endLine: 1, text: 'y'),
      );
      expect(comment.copyWith().hashCode, comment.hashCode);
    });

    test('endLine before startLine asserts', () {
      expect(
        () => CodeComment(startLine: 2, endLine: 1, text: 'x'),
        throwsAssertionError,
      );
    });
  });

  group('CommentMarkers painting', () {
    late CodeLineEditingController controller;
    late ValueNotifier<double?> pointer;

    setUp(() {
      controller = CodeLineEditingController.fromText('a\nb\nc\nd');
      pointer = ValueNotifier<double?>(null);
    });

    tearDown(() {
      controller.dispose();
      pointer.dispose();
    });

    CodeIndicatorValueNotifier notifierWithLines() {
      return CodeIndicatorValueNotifier(
        CodeIndicatorValue(
          paragraphs: [
            for (var i = 0; i < 4; i++)
              CodeLineRenderParagraph(
                index: i,
                paragraph: const _FakeParagraph(20, 20),
                offset: Offset(0, 20.0 * i),
                chunkParent: false,
                chunkLongText: false,
              ),
          ],
        ),
      );
    }

    CommentMarkers painterFor(
      CodeIndicatorValueNotifier notifier, {
      List<CodeComment> comments = const [],
    }) {
      return CommentMarkers(
        editor: controller,
        notifier: notifier,
        pointer: pointer,
        comments: comments,
        color: const Color(0xFF0000FF),
        button: const Color(0xFFFF0000),
      );
    }

    void paint(CommentMarkers painter) {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      painter.paint(canvas, const Size(24, 100));
      recorder.endRecording().dispose();
    }

    test('paints nothing without comments, hover or paragraphs', () {
      final notifier = notifierWithLines();
      addTearDown(notifier.dispose);
      expect(() => paint(painterFor(notifier)), returnsNormally);

      final empty = CodeIndicatorValueNotifier(null);
      addTearDown(empty.dispose);
      expect(
        () => paint(
          painterFor(
            empty,
            comments: const [
              CodeComment(startLine: 0, endLine: 0, text: 'x'),
            ],
          ),
        ),
        returnsNormally,
      );
    });

    test('paints markers, continuation bars and the hover button', () {
      final notifier = notifierWithLines();
      addTearDown(notifier.dispose);
      pointer.value = 25; // Hovering line 1, which has no comment.
      expect(
        () => paint(
          painterFor(
            notifier,
            comments: const [
              CodeComment(startLine: 0, endLine: 0, text: 'first'),
              CodeComment(startLine: 2, endLine: 3, text: 'span'),
            ],
          ),
        ),
        returnsNormally,
      );
    });

    test('paints with caller-supplied marker and plus painters', () {
      TextPainter icon(String character) => TextPainter(
        text: TextSpan(
          text: character,
          style: const TextStyle(fontSize: 12, height: 1),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final notifier = notifierWithLines();
      addTearDown(notifier.dispose);
      pointer.value = 45; // Hovering line 2, inside the span below.
      final painter = CommentMarkers(
        editor: controller,
        notifier: notifier,
        pointer: pointer,
        comments: const [
          CodeComment(startLine: 2, endLine: 3, text: 'span'),
        ],
        marker: icon('c'),
        plus: icon('+'),
        color: const Color(0xFF0000FF),
        button: const Color(0xFFFF0000),
      );
      expect(() => paint(painter), returnsNormally);
    });
  });

  group('comment card widgets', () {
    testWidgets('card without callbacks shows no action buttons', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CodeCommentCard(
            comment: CodeComment(startLine: 0, endLine: 0, text: 'plain'),
          ),
        ),
      );
      expect(find.text('plain'), findsOneWidget);
      expect(find.byTooltip('Edit comment'), findsNothing);
      expect(find.byTooltip('Delete comment'), findsNothing);
    });

    testWidgets('card buttons call back, and the gutter paints', (
      tester,
    ) async {
      final controller = CodeLineEditingController.fromText(
        'zero\none\ntwo\nthree\nfour',
      );
      addTearDown(controller.dispose);
      final pointer = ValueNotifier<double?>(null);
      addTearDown(pointer.dispose);
      const comments = [
        CodeComment(startLine: 1, endLine: 1, text: 'look here'),
        CodeComment(startLine: 2, endLine: 3, text: 'spanning'),
      ];
      var edits = 0;
      var deletes = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 300,
              child: CodeEditor(
                controller: controller,
                autofocus: false,
                padding: EdgeInsets.zero,
                indicatorBuilder: (context, editing, chunks, notifier) {
                  return DefaultCodeCommentIndicator(
                    controller: editing,
                    notifier: notifier,
                    comments: comments,
                    pointer: pointer,
                  );
                },
                lineWidgets: [
                  CodeLineWidget(
                    key: const ValueKey('card'),
                    line: 1,
                    child: CodeCommentCard(
                      comment: comments.first,
                      onEdit: () => edits++,
                      onDelete: () => deletes++,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byWidgetPredicate(
          (widget) => widget is CustomPaint && widget.painter is CommentMarkers,
        ),
        findsOneWidget,
      );
      expect(find.text('look here'), findsOneWidget);
      expect(find.textContaining('Line 2'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit comment'));
      await tester.pump();
      expect(edits, 1);

      await tester.tap(find.byTooltip('Delete comment'));
      await tester.pump();
      expect(deletes, 1);
    }, variant: _desktop);
  });
}

/// The editor is for desktop apps only.
final _desktop = TargetPlatformVariant.desktop();

/// A minimal paragraph for painting tests: only its metrics matter.
class _FakeParagraph implements IParagraph {
  const new(this._height, this._preferredLineHeight);

  final double _height;
  final double _preferredLineHeight;

  @override
  double get width => 100;

  @override
  double get height => _height;

  @override
  double get preferredLineHeight => _preferredLineHeight;

  @override
  bool get trucated => false;

  @override
  int get length => 1;

  @override
  int get lineCount => 1;

  @override
  void draw(Canvas canvas, Offset offset) {}

  @override
  TextPosition getPosition(Offset offset) => const TextPosition(offset: 0);

  @override
  TextRange getWord(Offset offset) => TextRange.empty;

  @override
  InlineSpan? getSpanForPosition(TextPosition position) => null;

  @override
  TextRange getRangeForSpan(InlineSpan span) => TextRange.empty;

  @override
  TextRange getLineBoundary(TextPosition position) => TextRange.empty;

  @override
  Offset? getOffset(TextPosition position) => null;

  @override
  List<Rect> getRangeRects(TextRange range) => const [];
}
