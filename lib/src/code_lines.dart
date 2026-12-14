part of 'ez_editor.dart';

const int _kCodeLineSegamentDefaultSize = 256;

@immutable
class CodeLines {
  const new(this.segments);

  factory empty() {
    return CodeLines.of(const []);
  }

  factory fromText(String text) {
    return text.codeLines;
  }

  factory from(CodeLines codeLines) {
    final segments = <CodeLineSegment>[];
    for (final segment in codeLines.segments) {
      if (segment.isEmpty) {
        continue;
      }
      segments.add(segment.copyWith(dirty: true));
    }
    return CodeLines(segments);
  }

  factory of(Iterable<CodeLine> elements) {
    final segments = <CodeLineSegment>[];
    var count = 0;
    for (var i = 0; i < elements.length; i++) {
      if (count == 0) {
        // The new segment is filled by add() below, so its list cannot be const.
        // ignore: prefer_const_literals_to_create_immutables
        segments.add(CodeLineSegment.of(codeLines: []));
      }
      segments.last.add(elements.elementAt(i));
      count++;
      if (count >= _kCodeLineSegamentDefaultSize) {
        count = 0;
      }
    }
    return CodeLines(segments);
  }

  final List<CodeLineSegment> segments;

  CodeLine get first => segments.first.first;

  CodeLine get last => segments.last.last;

  int get length => segments.fold(
    0,
    (previousValue, element) => previousValue + element.length,
  );

  bool get isEmpty => segments.isEmpty || length == 0;

  bool get isNotEmpty => !isEmpty;

  int get lineCount => segments.fold(
    0,
    (previousValue, element) => previousValue + element.lineCount,
  );

  CodeLine operator [](int index) {
    var offset = 0;
    for (final segment in segments) {
      if (index - offset >= segment.length) {
        offset += segment.length;
      } else {
        return segment[index - offset];
      }
    }
    throw RangeError.range(index, 0, length - 1);
  }

  void operator []=(int index, CodeLine value) {
    var offset = 0;
    for (var i = 0; i < segments.length; i++) {
      var segment = segments[i];
      if (index - offset >= segment.length) {
        offset += segment.length;
      } else {
        if (segment.dirty) {
          segment = segment.clone();
          segments[i] = segment;
        }
        segment[index - offset] = value;
        return;
      }
    }
    throw RangeError.range(index, 0, length - 1);
  }

  void add(CodeLine value) {
    if (isEmpty || segments.last.length >= _kCodeLineSegamentDefaultSize) {
      segments.add(CodeLineSegment.of(codeLines: [value]));
    } else {
      var segment = segments.last;
      if (segment.dirty) {
        segment = segment.clone();
        segments.last = segment;
      }
      segment.add(value);
    }
  }

  void addAll(Iterable<CodeLine> iterable) {
    if (isEmpty) {
      segments.addAll(CodeLines.of(iterable).segments);
      return;
    }
    final segment = segments.last;
    int count;
    if (segment.length >= _kCodeLineSegamentDefaultSize) {
      count = 0;
    } else {
      count = segment.length;
      if (segment.dirty) {
        segments.last = segment.clone();
      }
    }
    for (var i = 0; i < iterable.length; i++) {
      if (count == 0) {
        // The new segment is filled by add() below, so its list cannot be const.
        // ignore: prefer_const_literals_to_create_immutables
        segments.add(CodeLineSegment.of(codeLines: []));
      }
      segments.last.add(iterable.elementAt(i));
      count++;
      if (count >= _kCodeLineSegamentDefaultSize) {
        count = 0;
      }
    }
  }

  void addFrom(CodeLines codeLines, int start, [int? end]) {
    final sub = codeLines.sublines(start, end);
    if (sub.isEmpty) {
      return;
    }
    if (isEmpty) {
      segments.addAll(sub.segments);
      return;
    }
    final appendSegments = sub.segments;
    for (var i = 0; i < appendSegments.length; i++) {
      var tail = segments.last;
      final appendSegment = appendSegments[i];
      if (tail.length + appendSegment.length <= _kCodeLineSegamentDefaultSize) {
        if (tail.dirty) {
          tail = tail.clone();
          segments.last = tail;
        }
        tail.addAll(appendSegment);
      } else {
        segments.add(appendSegment);
      }
    }
  }

  bool equals(CodeLines? codeLines) {
    if (codeLines == null) {
      return false;
    }
    // Quick comparation
    if (isEmpty && codeLines.isEmpty) {
      return true;
    }
    if (isEmpty && codeLines.isNotEmpty) {
      return false;
    }
    if (isNotEmpty && codeLines.isEmpty) {
      return false;
    }
    if (first != codeLines.first) {
      return false;
    }
    if (last != codeLines.last) {
      return false;
    }
    final length1 = length;
    final length2 = codeLines.length;
    if (length1 != length2) {
      return false;
    }
    final int minSegmentLength = min(
      segments.length,
      codeLines.segments.length,
    );
    var offset = 0;
    for (var i = 0; i < minSegmentLength; i++) {
      if (segments[i].length != codeLines.segments[i].length) {
        break;
      }
      if (!listEquals(segments[i].codeLines, codeLines.segments[i].codeLines)) {
        return false;
      }
      offset += segments[i].length;
    }
    // The worst is the distributions are different, we should compare them one by one
    for (var i = offset; i < length1; i++) {
      if (this[i] != codeLines[i]) {
        return false;
      }
    }
    return true;
  }

  CodeLines sublines(int start, [int? end]) {
    end ??= length;
    if (end > length) {
      throw RangeError.range(end, 0, length - 1);
    }
    if (start > end) {
      throw RangeError('start $start should be less than end $end');
    }
    if (start == end) {
      return CodeLines.empty();
    }
    final newSegments = <CodeLineSegment>[];
    var offset = 0;
    for (final segment in segments) {
      if (start - offset >= segment.length) {
        offset += segment.length;
        continue;
      }
      if (start <= offset) {
        if (end - offset >= segment.length) {
          newSegments.add(segment.copyWith(dirty: true));
          offset += segment.length;
          continue;
        } else {
          if (end > offset) {
            newSegments.add(segment.clone(0, end - offset));
          }
          break;
        }
      } else {
        if (end - offset >= segment.length) {
          newSegments.add(segment.clone(start - offset, segment.length));
          offset += segment.length;
          continue;
        } else {
          newSegments.add(segment.clone(start - offset, end - offset));
          break;
        }
      }
    }
    return CodeLines(newSegments);
  }

  void clear() {
    segments.clear();
  }

  String asString(TextLineBreak lineBreak, [bool expandChunks = true]) {
    final sb = StringBuffer();
    final length = this.length;
    var count = 0;
    for (final segment in segments) {
      for (final codeLine in segment.codeLines) {
        count++;
        if (expandChunks) {
          sb.write(codeLine.asString(0, lineBreak));
        } else {
          sb.write(codeLine.text);
        }
        if (count != length) {
          sb.write(lineBreak.value);
        }
      }
    }
    return sb.toString();
  }

  int index2lineIndex(int index) {
    if (index < 0 || index >= length) {
      return -1;
    }
    var lineIndex = 0;
    var offset = 0;
    for (final segment in segments) {
      if (index - offset >= segment.length) {
        offset += segment.length;
        lineIndex += segment.lineCount;
      } else {
        for (var j = 0; j < index - offset; j++) {
          lineIndex += segment[j].lineCount;
        }
        break;
      }
    }
    return lineIndex;
  }

  CodeLineIndex lineIndex2Index(int lineIndex) {
    if (lineIndex < 0) {
      return const CodeLineIndex(-1, -1);
    }
    var remainingLineIndex = lineIndex;
    // Find the segment first
    var segmentIndex = -1;
    var lineCount = 0;
    for (var i = 0, start = 0; i < segments.length; i++) {
      final end = start + segments[i].lineCount;
      if (remainingLineIndex >= start && remainingLineIndex < end) {
        segmentIndex = i;
        remainingLineIndex -= start;
        break;
      }
      start = end;
      lineCount += segments[i].length;
    }
    if (segmentIndex < 0) {
      return const CodeLineIndex(-1, -1);
    }
    // Find the index in the segment
    final codeLines = segments[segmentIndex].codeLines;
    var index = -1;
    var start = 0;
    for (var i = 0; i < codeLines.length; i++) {
      final end = start + codeLines[i].lineCount;
      if (remainingLineIndex >= start && remainingLineIndex < end) {
        index = i;
        start++;
        break;
      }
      start = end;
    }
    if (index == -1) {
      return const CodeLineIndex(-1, -1);
    }
    // Find the index in the chunk
    var chunkIndex = -1;
    final chunks = codeLines[index].chunks;
    for (var i = 0; i < chunks.length; i++) {
      final end = start + chunks[i].lineCount;
      if (remainingLineIndex >= start && remainingLineIndex < end) {
        chunkIndex = i;
        break;
      }
      start = end;
    }
    return CodeLineIndex(index + lineCount, chunkIndex);
  }

  List<CodeLine> toList() {
    final codeLines = <CodeLine>[];
    for (final segment in segments) {
      codeLines.addAll(segment.codeLines);
    }
    return codeLines;
  }

  @override
  int get hashCode => segments.hashCode;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CodeLines && listEquals(other.segments, segments);
  }

  @override
  String toString() {
    return '[ ${segments.join(',')} ]';
  }
}

@immutable
class CodeLineSegment with ListMixin<CodeLine> {
  const new({required this.codeLines, this.dirty = false});

  factory of({
    required List<CodeLine> codeLines,
    bool dirty = false,
  }) => _CodeLineSegmentQuckLineCount(codeLines: codeLines, dirty: dirty);

  final List<CodeLine> codeLines;
  final bool dirty;

  @override
  int get length => codeLines.length;

  int get lineCount => codeLines.fold(
    0,
    (previousValue, element) => previousValue + element.lineCount,
  );

  @override
  CodeLine operator [](int index) {
    return codeLines[index];
  }

  @override
  void operator []=(int index, CodeLine value) {
    if (dirty) {
      // Not support write operation
      throw UnimplementedError();
    } else {
      codeLines[index] = value;
    }
  }

  @override
  set length(int newLength) {
    if (dirty) {
      // Not support write operation
      throw UnimplementedError();
    } else {
      codeLines.length = newLength;
    }
  }

  @override
  void add(CodeLine element) {
    if (dirty) {
      // Not support write operation
      throw UnimplementedError();
    } else {
      codeLines.add(element);
    }
  }

  CodeLineSegment clone([int start = 0, int? end]) =>
      CodeLineSegment.of(codeLines: codeLines.sublist(start, end));

  CodeLineSegment copyWith({List<CodeLine>? codeLines, bool? dirty}) {
    return CodeLineSegment.of(
      codeLines: codeLines ?? this.codeLines,
      dirty: dirty ?? this.dirty,
    );
  }

  @override
  int get hashCode => Object.hash(codeLines, lineCount, dirty);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CodeLineSegment &&
        listEquals(other.codeLines, codeLines) &&
        other.lineCount == lineCount &&
        other.dirty == dirty;
  }

  @override
  String toString() {
    return '[ ${join(',')} ]';
  }
}
