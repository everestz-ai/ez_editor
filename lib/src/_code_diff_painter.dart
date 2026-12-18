part of 'ez_editor.dart';

class _CodeDiffColors {
  new(CodeDiffStyle style, ThemeData theme) {
    final dark = theme.brightness == Brightness.dark;
    addedLine =
        style.addedLineColor ??
        (dark ? const Color(0xff172f22) : const Color(0xffe6f4ea));
    removedLine =
        style.removedLineColor ??
        (dark ? const Color(0xff391c1c) : const Color(0xffffe9e9));
    addedText =
        style.addedTextColor ??
        (dark ? const Color(0xff285c38) : const Color(0xffb6e4c3));
    removedText =
        style.removedTextColor ??
        (dark ? const Color(0xff77342d) : const Color(0xffffc4c0));
    addedIndicator = style.addedIndicatorColor ?? const Color(0xff00bd7d);
    removedIndicator = style.removedIndicatorColor ?? const Color(0xffee5454);
    gap =
        style.gapColor ?? theme.colorScheme.onSurface.withValues(alpha: 0.025);
    gapStripe =
        style.gapStripeColor ??
        theme.colorScheme.onSurface.withValues(alpha: dark ? 0.09 : 0.06);
    hunkLine =
        style.hunkLineColor ??
        theme.colorScheme.onSurface.withValues(alpha: 0.05);
    lineNumber =
        style.lineNumberColor ??
        theme.colorScheme.onSurface.withValues(alpha: 0.5);
    divider =
        style.dividerColor ??
        theme.colorScheme.onSurface.withValues(alpha: 0.12);
  }

  late final Color addedLine;
  late final Color removedLine;
  late final Color addedText;
  late final Color removedText;
  late final Color addedIndicator;
  late final Color removedIndicator;
  late final Color gap;
  late final Color gapStripe;
  late final Color hunkLine;
  late final Color lineNumber;
  late final Color divider;
}

class _CodeDiffPainter extends CustomPainter {
  new({
    required this.lines,
    required this.side,
    required this.paragraphs,
    required this.colors,
    required this.numberWidth,
    required this.gutterWidth,
    required this.codeLeft,
    required this.numberStyle,
  }) : super(repaint: paragraphs);

  final List<_CodeDiffPaneLine> lines;
  final _CodeDiffSide side;
  final CodeIndicatorValueNotifier paragraphs;
  final _CodeDiffColors colors;
  final double numberWidth;
  final double gutterWidth;

  /// Where code starts, past the gutter and the editor's padding.
  final double codeLeft;
  final TextStyle numberStyle;

  @override
  void paint(Canvas canvas, Size size) {
    final visible = paragraphs.value?.paragraphs;
    if (visible == null) return;
    final fill = Paint();
    final label = TextPainter(textDirection: TextDirection.ltr);
    TextPainter layout(String text, Color color) => label
      ..text = TextSpan(
        text: text,
        style: numberStyle.copyWith(color: color),
      )
      ..layout();
    void paintNumber(int number, Color color, double right, double top) {
      layout('$number', color);
      label.paint(canvas, Offset(right - label.width, top));
    }

    final unified = side == _CodeDiffSide.unified;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    for (final paragraph in visible) {
      if (paragraph.index >= lines.length) continue;
      final line = lines[paragraph.index];
      final (:row, :original) = line;
      final bounds = Rect.fromLTWH(
        0,
        paragraph.top,
        size.width,
        paragraph.height,
      );
      if (row.type == CodeDiffLineType.hunk) {
        canvas.drawRect(bounds, fill..color = colors.hunkLine);
        // Split panes show the header once, on the original side.
        if (side != _CodeDiffSide.modified) {
          layout(
            row.header!,
            colors.lineNumber,
          ).paint(canvas, Offset(codeLeft, paragraph.top));
        }
        continue;
      }
      final changed = row.type != CodeDiffLineType.unchanged;
      final tint = original ? colors.removedIndicator : colors.addedIndicator;
      if (_paneText(line) == null) {
        final gap = Rect.fromLTRB(
          gutterWidth,
          bounds.top,
          size.width,
          bounds.bottom,
        );
        canvas.drawRect(gap, fill..color = colors.gap);
        _paintGap(canvas, gap);
      } else if (changed) {
        canvas
          ..drawRect(
            bounds,
            fill..color = original ? colors.removedLine : colors.addedLine,
          )
          ..drawRect(
            Rect.fromLTWH(0, bounds.top, 3, bounds.height),
            fill..color = tint,
          );
        final ranges = original ? row.originalChanges : row.modifiedChanges;
        canvas
          ..save()
          ..clipRect(Rect.fromLTRB(gutterWidth, 0, size.width, size.height));
        for (final range in ranges) {
          for (final rect in paragraph.getRangeRects(range)) {
            canvas.drawRect(
              rect.shift(
                Offset(gutterWidth + paragraph.offset.dx, paragraph.top),
              ),
              fill..color = original ? colors.removedText : colors.addedText,
            );
          }
        }
        canvas.restore();
      }
      final color = changed ? tint : colors.lineNumber;
      // A unified pane numbers unchanged lines on both sides, in two columns.
      final both = unified && !changed;
      if (original || both ? row.originalLineNumber : null case final n?) {
        final right = unified
            ? gutterWidth - 22 - numberWidth
            : gutterWidth - 10;
        paintNumber(n, color, right, paragraph.top);
      }
      if (!original || both ? row.modifiedLineNumber : null case final n?) {
        paintNumber(n, color, gutterWidth - 10, paragraph.top);
      }
    }
    canvas
      ..drawLine(
        Offset(gutterWidth - 1, 0),
        Offset(gutterWidth - 1, size.height),
        fill..color = colors.divider,
      )
      ..restore();
    label.dispose();
  }

  void _paintGap(Canvas canvas, Rect gap) {
    canvas
      ..save()
      ..clipRect(gap);
    final paint = Paint()
      ..color = colors.gapStripe
      ..strokeWidth = 1;
    // Anchor stripes to the row, not the viewport, so they move with the code.
    for (var x = gap.left - gap.height; x < gap.right; x += 6) {
      canvas.drawLine(
        Offset(x, gap.bottom),
        Offset(x + gap.height, gap.top),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CodeDiffPainter oldDelegate) =>
      lines != oldDelegate.lines ||
      side != oldDelegate.side ||
      paragraphs != oldDelegate.paragraphs ||
      colors != oldDelegate.colors ||
      numberWidth != oldDelegate.numberWidth ||
      gutterWidth != oldDelegate.gutterWidth ||
      codeLeft != oldDelegate.codeLeft ||
      numberStyle != oldDelegate.numberStyle;
}
