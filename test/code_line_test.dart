import 'package:ez_editor/ez_editor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CodeLine getter ', () {
    test('`length`', () {
      {
        const codeLine = CodeLine.empty;
        expect(codeLine.length, 0);
      }
      {
        const codeLine = CodeLine('abc');
        expect(codeLine.length, 3);
      }
      {
        const codeLine = CodeLine('abc', [
          CodeLine('foo'),
          CodeLine('bar'),
        ]);
        expect(codeLine.length, 3);
      }
    });

    test('`chunkParent`', () {
      {
        const codeLine = CodeLine('abc');
        expect(codeLine.chunkParent, false);
      }
      {
        const codeLine = CodeLine('abc', [
          CodeLine('foo'),
          CodeLine('bar'),
        ]);
        expect(codeLine.chunkParent, true);
      }
    });

    test('`lineCount`', () {
      {
        const codeLine = CodeLine.empty;
        expect(codeLine.lineCount, 1);
      }
      {
        const codeLine = CodeLine('abc');
        expect(codeLine.lineCount, 1);
      }
      {
        const codeLine = CodeLine('abc', [
          CodeLine('foo'),
          CodeLine('bar'),
        ]);
        expect(codeLine.lineCount, 3);
      }
      {
        const codeLine = CodeLine('abc', [
          CodeLine('foo', [
            CodeLine('inner', [
              CodeLine('inner1'),
              CodeLine('inner2'),
              CodeLine('inner3'),
            ]),
          ]),
          CodeLine('bar', [
            CodeLine('inner', [
              CodeLine('inner4'),
              CodeLine('inner5'),
              CodeLine('inner6'),
              CodeLine('inner7'),
            ]),
          ]),
        ]);
        expect(codeLine.lineCount, 12);
      }
    });

    test('`charCount`', () {
      {
        const codeLine = CodeLine.empty;
        expect(codeLine.charCount, 0);
      }
      {
        const codeLine = CodeLine('abc');
        expect(codeLine.charCount, 3);
      }
      {
        const codeLine = CodeLine('abc', [
          CodeLine('foo'),
          CodeLine('bar'),
        ]);
        expect(codeLine.charCount, 9);
      }
      {
        const codeLine = CodeLine('abc', [
          CodeLine('foo', [
            CodeLine('inner', [
              CodeLine('inner1'),
              CodeLine('inner2'),
              CodeLine('inner3'),
            ]),
          ]),
          CodeLine('bar', [
            CodeLine('inner', [
              CodeLine('inner4'),
              CodeLine('inner5'),
              CodeLine('inner6'),
              CodeLine('inner7'),
            ]),
          ]),
        ]);
        expect(codeLine.charCount, 61);
      }
    });
  });

  group('CodeLine method ', () {
    test('`toString()`', () {
      {
        const codeLine = CodeLine('abc');
        expect(codeLine.toString(), 'abc');
      }
      {
        const codeLine = CodeLine('abc', [
          CodeLine('foo'),
          CodeLine('bar'),
        ]);
        expect(codeLine.toString(), 'abc');
      }
    });

    test('`asString()`', () {
      {
        const codeLine = CodeLine('abc');
        expect(codeLine.asString(0, TextLineBreak.lf), 'abc');
        expect(codeLine.asString(1, TextLineBreak.lf), 'bc');
        expect(codeLine.asString(3, TextLineBreak.lf), '');
      }
      {
        const codeLine = CodeLine('abc', [
          CodeLine('foo'),
          CodeLine('bar'),
        ]);
        expect(codeLine.asString(0, TextLineBreak.lf), 'abc\nfoo\nbar');
        expect(codeLine.asString(0, TextLineBreak.crlf), 'abc\r\nfoo\r\nbar');
        expect(codeLine.asString(1, TextLineBreak.lf), 'bc\nfoo\nbar');
        expect(codeLine.asString(3, TextLineBreak.lf), '\nfoo\nbar');
      }
      {
        const codeLine = CodeLine('abc', [
          CodeLine('foo'),
          CodeLine('bar'),
          CodeLine('123', [CodeLine('foo'), CodeLine('bar')]),
        ]);
        expect(
          codeLine.asString(0, TextLineBreak.lf),
          'abc\nfoo\nbar\n123\nfoo\nbar',
        );
      }
    });

    test('`flat()`', () {
      {
        const codeLine = CodeLine('abc');
        expect(codeLine.flat(), const ['abc']);
      }
      {
        const codeLine = CodeLine('abc', [
          CodeLine('foo'),
          CodeLine('bar'),
        ]);
        expect(codeLine.flat(), const ['abc', 'foo', 'bar']);
      }
      {
        const codeLine = CodeLine('abc', [
          CodeLine('foo'),
          CodeLine('bar'),
          CodeLine('123', [CodeLine('foo'), CodeLine('bar')]),
        ]);
        expect(codeLine.flat(), const [
          'abc',
          'foo',
          'bar',
          '123',
          'foo',
          'bar',
        ]);
      }
    });

    test('`copyWith()`', () {
      {
        const codeLine = CodeLine('abc');
        expect(codeLine.copyWith(), codeLine);
      }
      {
        const codeLine = CodeLine('abc', [
          CodeLine('foo'),
          CodeLine('bar'),
        ]);
        expect(codeLine.copyWith(), codeLine);
      }
      {
        final codeLine = const CodeLine('abc', [
          CodeLine('foo'),
          CodeLine('bar'),
        ]).copyWith(text: '123');
        expect(codeLine.text, '123');
        expect(codeLine.chunks, const [CodeLine('foo'), CodeLine('bar')]);
      }
      {
        final codeLine = const CodeLine('abc', [
          CodeLine('foo'),
          CodeLine('bar'),
        ]).copyWith(text: '123', chunks: const []);
        expect(codeLine.text, '123');
        expect(codeLine.chunks, const []);
      }
    });
  });

  group('CodeLine operator ', () {
    test('`==`', () {
      {
        final codeLine1 = CodeLine('abc' * 1);
        final codeLine2 = CodeLine('abc' * 1);
        expect(codeLine1, codeLine2);
      }
      {
        final codeLine1 = CodeLine('abc' * 1, [
          CodeLine('foo' * 1),
          CodeLine('bar' * 1),
        ]);
        final codeLine2 = CodeLine('abc' * 1, [
          CodeLine('foo' * 1),
          CodeLine('bar' * 1),
        ]);
        expect(codeLine1, codeLine2);
      }
      {
        final codeLine1 = CodeLine('abc' * 1, [
          const CodeLine('foo'),
          const CodeLine('bar'),
        ]);
        final codeLine2 = CodeLine('abc' * 2, [
          const CodeLine('foo'),
          const CodeLine('bar'),
        ]);
        expect(codeLine1 == codeLine2, false);
      }
      {
        final codeLine1 = CodeLine('abc' * 1, [
          CodeLine('foo' * 1),
          CodeLine('bar' * 1),
        ]);
        final codeLine2 = CodeLine('abc' * 1, [
          CodeLine('foo' * 2),
          CodeLine('bar' * 2),
        ]);
        expect(codeLine1 == codeLine2, false);
      }
    });
  });
}
