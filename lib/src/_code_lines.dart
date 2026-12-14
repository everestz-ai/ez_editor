part of 'ez_editor.dart';

// Caches the folded line count in _lineCount, refreshed whenever the segment
// is mutated through length/add/[]=, so this subclass is mutable by design.
// ignore: must_be_immutable
class _CodeLineSegmentQuckLineCount extends CodeLineSegment {
  new({
    required super.codeLines,
    required super.dirty,
  }) {
    _lineCount = super.lineCount;
  }

  late int _lineCount;

  @override
  int get lineCount => _lineCount;

  @override
  set length(int newLength) {
    super.length = newLength;
    _lineCount = super.lineCount;
  }

  @override
  void add(CodeLine element) {
    super.add(element);
    _lineCount = super.lineCount;
  }

  @override
  void operator []=(int index, CodeLine value) {
    super[index] = value;
    _lineCount = super.lineCount;
  }
}
