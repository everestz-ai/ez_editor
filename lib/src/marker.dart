part of 'ez_editor.dart';

/// A comment anchored to a range of editor lines.
///
/// This is a plain, immutable value for display only: the editor package
/// paints it and shows its card, while ownership, editing state and
/// persistence stay with the caller.
///
/// [startLine] and [endLine] are inclusive, zero-based logical line indexes
/// (counting folded chunk sub-lines), matching the `line` of
/// [CodeLineWidget]. Displayed numbers (see [lines]) are one-based.
@immutable
class CodeComment {
  /// Creates a comment on the lines from [startLine] to [endLine].
  const new({
    required this.startLine,
    required this.endLine,
    required this.text,
  }) : assert(endLine >= startLine, 'endLine must not precede startLine');

  /// The zero-based logical line the comment starts on, inclusive.
  final int startLine;

  /// The zero-based logical line the comment ends on, inclusive.
  final int endLine;

  /// The comment text shown in its card.
  final String text;

  /// The one-based lines shown in the card's title: `'3'`, or `'3–5'` for a
  /// comment spanning several lines.
  String get lines => startLine == endLine
      ? '${startLine + 1}'
      : '${startLine + 1}–${endLine + 1}';

  /// Whether [line] (a zero-based logical line index) is commented on.
  bool containsLine(int line) => line >= startLine && line <= endLine;

  /// Creates a copy of this comment with the given values replaced.
  CodeComment copyWith({int? startLine, int? endLine, String? text}) {
    return CodeComment(
      startLine: startLine ?? this.startLine,
      endLine: endLine ?? this.endLine,
      text: text ?? this.text,
    );
  }

  @override
  int get hashCode => Object.hash(startLine, endLine, text);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CodeComment &&
        other.startLine == startLine &&
        other.endLine == endLine &&
        other.text == text;
  }
}

/// Paints comment markers in an editor gutter.
///
/// On a comment's first line it paints [marker]; on each continuation line
/// of a multi-line comment it paints a vertical bar in `color`. On the line
/// under [pointer] (when that line has no comment) it paints a `button`
/// square around [plus], like GitHub's add-a-comment button.
///
/// [pointer] is the caller's vertical pointer position in the indicator's
/// coordinate space (the same space as [CodeLineRenderParagraph.top]), or
/// null when there is no hover. Tracking the pointer is the caller's job;
/// this painter only draws.
///
/// [marker] and [plus] default to the Material comment and add icons in
/// `button` and white respectively.
class CommentMarkers extends CustomPainter {
  /// Creates a comment marker painter.
  new({
    required this.editor,
    required this.notifier,
    required this.pointer,
    required this.comments,
    required Color color,
    required Color button,
    TextPainter? marker,
    TextPainter? plus,
  }) : _bar = Paint()..color = color,
       _button = Paint()..color = button,
       marker = marker ?? _icon(Icons.mode_comment_outlined, button),
       plus = plus ?? _icon(Icons.add, Colors.white),
       super(repaint: Listenable.merge([notifier, pointer]));

  /// The editor whose shown lines are computed from [notifier].
  final CodeLineEditingController editor;

  /// The shown paragraphs, updated by the editor on layout.
  final CodeIndicatorValueNotifier notifier;

  /// The hovered vertical position, or null when nothing is hovered.
  final ValueListenable<double?> pointer;

  /// The comments to mark.
  final List<CodeComment> comments;

  /// The icon painted on a comment's first line.
  final TextPainter marker;

  /// The icon painted inside the hovered line's `button` square.
  final TextPainter plus;

  final Paint _bar;
  final Paint _button;

  @override
  void paint(Canvas canvas, Size size) {
    final hoverY = pointer.value;
    if (comments.isEmpty && hoverY == null) {
      return;
    }
    if (size.isEmpty) {
      return;
    }
    canvas.clipRect(Offset.zero & size);
    for (final line in _shownLines(editor, notifier.value)) {
      final paragraph = line.paragraph;
      final middle = paragraph.top + paragraph.preferredLineHeight / 2;
      final comment = _commentOn(comments, line);
      if (comment != null) {
        if (comment.startLine < line.first) {
          // A line inside a comment that started above.
          canvas.drawRect(
            Rect.fromLTWH(
              (size.width - 2) / 2,
              paragraph.top,
              2,
              paragraph.height,
            ),
            _bar,
          );
        } else {
          marker.paint(
            canvas,
            Offset(
              (size.width - marker.width) / 2,
              middle - marker.height / 2,
            ),
          );
        }
      } else if (hoverY != null &&
          hoverY >= paragraph.top &&
          hoverY < paragraph.top + paragraph.height) {
        // GitHub's button: a blue square as tall as the line, round a "+".
        final extent = min(size.width, paragraph.preferredLineHeight + 2);
        final buttonRect = Rect.fromCenter(
          center: Offset(size.width / 2, middle),
          width: extent,
          height: extent,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(buttonRect, const Radius.circular(4)),
          _button,
        );
        plus.paint(
          canvas,
          buttonRect.center - Offset(plus.width / 2, plus.height / 2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(CommentMarkers old) =>
      old.editor != editor ||
      old.notifier != notifier ||
      old.pointer != pointer ||
      !listEquals(old.comments, comments) ||
      old.marker != marker ||
      old.plus != plus ||
      old._bar.color != _bar.color ||
      old._button.color != _button.color;
}

/// The comment gutter for an editor's `indicatorBuilder`.
///
/// Paints [comments] with [CommentMarkers]: the comment icon on each
/// comment's first line, a bar on its continuation lines, and an add button
/// on the line under [pointer]. Show each comment's card under its lines
/// with a [CodeLineWidget] holding a [CodeCommentCard]:
///
/// ```dart
/// CodeEditor(
///   indicatorBuilder: (context, controller, chunks, notifier) =>
///       DefaultCodeCommentIndicator(
///         controller: controller,
///         notifier: notifier,
///         comments: comments,
///         pointer: hoverY,
///       ),
///   lineWidgets: [
///     for (final comment in comments)
///       CodeLineWidget(
///         key: ValueKey(comment),
///         line: comment.endLine,
///         child: CodeCommentCard(
///           comment: comment,
///           onEdit: () => edit(comment),
///           onDelete: () => delete(comment),
///         ),
///       ),
///   ],
/// )
/// ```
class DefaultCodeCommentIndicator extends StatelessWidget {
  /// Creates a comment gutter of the given [width].
  const new({
    super.key,
    required this.controller,
    required this.notifier,
    required this.comments,
    required this.pointer,
    this.width = 24,
    this.color,
    this.buttonColor,
  });

  /// The editor whose shown lines are computed from [notifier].
  final CodeLineEditingController controller;

  /// The shown paragraphs, updated by the editor on layout.
  final CodeIndicatorValueNotifier notifier;

  /// The comments to mark.
  final List<CodeComment> comments;

  /// The hovered vertical position, or null when nothing is hovered.
  final ValueListenable<double?> pointer;

  /// The gutter width.
  final double width;

  /// The bar color. Defaults to the theme's primary color.
  final Color? color;

  /// The button color, and the default marker icon color. Defaults to the
  /// theme's primary color.
  final Color? buttonColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final painter = CommentMarkers(
      editor: controller,
      notifier: notifier,
      pointer: pointer,
      comments: comments,
      color: color ?? scheme.primary,
      button: buttonColor ?? scheme.primary,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 0.0;
        return CustomPaint(
          painter: painter,
          size: Size(width, height),
          child: SizedBox(width: width, height: height),
        );
      },
    );
  }
}

/// A comment's card under the lines it is on, with [actions] beside its
/// title.
class CodeCommentFrame extends StatelessWidget {
  /// Creates a comment card frame around [child].
  const new({
    super.key,
    required this.comment,
    required this.child,
    this.actions = const [],
  });

  /// The comment whose lines the title names.
  final CodeComment comment;

  /// The widgets shown beside the title, such as edit and delete buttons.
  final List<Widget> actions;

  /// The card's body.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final title = comment.startLine == comment.endLine ? 'Line' : 'Lines';
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 6),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          border: Border.all(color: colors.outlineVariant),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 6, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.mode_comment_outlined,
                    size: 14,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: '$title ${comment.lines}',
                        children: [
                          TextSpan(
                            text: '  ·  Sent with your next prompt',
                            style: TextStyle(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium,
                    ),
                  ),
                  ...actions,
                ],
              ),
              const SizedBox(height: 6),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// A comment that goes with the next prompt, under the lines it is on.
///
/// The edit and delete buttons are shown only when [onEdit] and [onDelete]
/// are given; editing and deleting stay the caller's job.
class CodeCommentCard extends StatelessWidget {
  /// Creates a comment card.
  const new({
    super.key,
    required this.comment,
    this.onEdit,
    this.onDelete,
  });

  /// The comment to show.
  final CodeComment comment;

  /// Called when the edit button is pressed, if shown.
  final VoidCallback? onEdit;

  /// Called when the delete button is pressed, if shown.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) => CodeCommentFrame(
    comment: comment,
    actions: [
      if (onEdit != null)
        _commentActionButton(Icons.edit_outlined, 'Edit comment', onEdit!),
      if (onDelete != null)
        _commentActionButton(
          Icons.delete_outline,
          'Delete comment',
          onDelete!,
        ),
    ],
    child: Text(
      comment.text,
      style: Theme.of(context).textTheme.bodyMedium,
    ),
  );
}

/// A small icon button for a comment card's actions.
Widget _commentActionButton(
  IconData icon,
  String tooltip,
  VoidCallback onPressed,
) {
  return IconButton(
    icon: Icon(icon, size: 14),
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      minimumSize: const Size(28, 28),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
  );
}

/// One shown paragraph with the logical lines it spans: `first` through
/// `last`, inclusive.
typedef _ShownLine = ({
  CodeLineRenderParagraph paragraph,
  int first,
  int last,
});

/// The shown lines of [value], each with its first logical line number in
/// [editor], counting folded chunk sub-lines like the line-number indicator.
List<_ShownLine> _shownLines(
  CodeLineEditingController editor,
  CodeIndicatorValue? value,
) {
  final paragraphs = value?.paragraphs;
  if (paragraphs == null || paragraphs.isEmpty) {
    return const [];
  }
  final codeLines = editor.codeLines;
  var first = editor.index2lineIndex(paragraphs.first.index);
  if (first < 0) {
    first = 0;
  }
  final lines = <_ShownLine>[];
  for (final paragraph in paragraphs) {
    final count = paragraph.index >= 0 && paragraph.index < codeLines.length
        ? codeLines[paragraph.index].lineCount
        : 1;
    lines.add((paragraph: paragraph, first: first, last: first + count - 1));
    first += count;
  }
  return lines;
}

/// The first comment on [line], if any.
CodeComment? _commentOn(List<CodeComment> comments, _ShownLine line) {
  for (final comment in comments) {
    if (comment.startLine <= line.last && comment.endLine >= line.first) {
      return comment;
    }
  }
  return null;
}

TextPainter _icon(IconData icon, Color color) => TextPainter(
  text: TextSpan(
    text: String.fromCharCode(icon.codePoint),
    style: TextStyle(
      fontFamily: icon.fontFamily,
      package: icon.fontPackage,
      fontSize: 12,
      height: 1,
      color: color,
    ),
  ),
  textDirection: TextDirection.ltr,
)..layout();
