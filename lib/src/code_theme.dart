part of 'ez_editor.dart';

/// The code syntax highlighting theme. We use Re-Highlight as the syntax
/// highlighting rule.
/// Re-Highlight provides some built-in syntax highlighting rules for dozens of
/// programming languages,
/// and many theme styles.
///
/// Please see [Re-Highlight](https://reqable/re-highlight).
@immutable
class CodeHighlightTheme {
  /// Creates a code highlight theme.
  const new({
    required this.language,
    required this.languages,
    required this.theme,
    this.plugins = const [],
  });

  /// The language of the code: a key of [languages].
  final String language;

  /// The language rules the highlighting may use: [language], and any others
  /// its rules switch to by name, such as the script block of an HTML page.
  final Map<String, CodeHighlightThemeMode> languages;

  /// The syntax highlighting style theme.
  final Map<String, TextStyle> theme;

  /// The plugins for syntax highlighting.
  final List<HLPlugin> plugins;

  /// Tokenizes text using the same background engine as [CodeEditor].
  Future<List<List<CodeHighlightToken>>> tokenize(String text) =>
      _CodeHighlightEngine.tokenize(this, text);

  @override
  int get hashCode => Object.hash(language, languages, theme, plugins);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CodeHighlightTheme &&
        other.language == language &&
        mapEquals(other.languages, languages) &&
        mapEquals(other.theme, theme) &&
        listEquals(other.plugins, plugins);
  }
}

/// A run of text with an optional syntax scope from the active grammar.
typedef CodeHighlightToken = ({String text, String? scope});

/// Define language rules and restrictions for highlighting.
///
/// Since the dart stack capacity is relatively small, stack overflow may occur
/// when executing syntax highlighting, so we added some restrictions to disable
/// syntax highlighting.
///
/// The issue see https://github.com/dart-lang/sdk/issues/48425
@immutable
class CodeHighlightThemeMode {
  /// Creates a code highlight theme mode.
  const new({
    required this.mode,
    this.maxSize = 4 * 1024 * 1024,
    this.maxLineLength = 1 * 1024 * 1024,
  });

  /// Syntax highlighting language rule.
  final Mode mode;

  /// If the total text length is higher than this value, syntax highlighting
  /// will not be performed.
  ///
  /// The default value is 4MB.
  final int maxSize;

  /// If the text length of a line is higher than this value, syntax
  /// highlighting
  /// will not be performed.
  ///
  /// The default value is 1MB.
  final int maxLineLength;

  @override
  int get hashCode => Object.hash(mode, maxSize, maxLineLength);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CodeHighlightThemeMode &&
        mode == other.mode &&
        maxSize == other.maxSize &&
        maxLineLength == other.maxLineLength;
  }
}

/// A code highlight theme mode extension.
extension CodeHighlightThemeModeExtension on Mode {
  /// The highlight theme mode represented by this mode.
  CodeHighlightThemeMode get themeMode => CodeHighlightThemeMode(mode: this);
}
