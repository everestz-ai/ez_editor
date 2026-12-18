part of 'ez_editor.dart';

/// Builds the find and replace panel.
typedef CodeFindBuilder = PreferredSizeWidget Function(
  BuildContext context,
  CodeFindController controller,
  bool readonly,
);

/// The current value of the find panel.
@immutable
class CodeFindValue {
  /// Creates a code find value.
  const new({
    required this.option,
    required this.replaceMode,
    this.result,
    this.searching = false,
  });

  /// Creates an empty value.
  const new empty()
    : this(
        option: const CodeFindOption(
          pattern: '',
          caseSensitive: false,
          regex: false,
        ),
        replaceMode: false,
      );

  /// The options used for the search.
  final CodeFindOption option;

  /// Switches the panel to replace mode.
  final bool replaceMode;

  /// The current search result, if any.
  final CodeFindResult? result;

  /// Whether a search is in progress.
  final bool searching;

  /// Creates a copy with the specified fields replaced.
  CodeFindValue copyWith({
    required CodeFindResult? result,
    CodeFindOption? option,
    bool? replaceMode,
    bool? searching,
  }) {
    return CodeFindValue(
      option: option ?? this.option,
      replaceMode: replaceMode ?? this.replaceMode,
      result: result,
      searching: searching ?? this.searching,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CodeFindValue &&
        other.option == option &&
        other.replaceMode == replaceMode &&
        other.result == result &&
        other.searching == searching;
  }

  @override
  int get hashCode => Object.hash(option, replaceMode, result, searching);

  @override
  String toString() {
    return '{option: $option replaceMode: $replaceMode '
        'result: $result searching:$searching}';
  }
}

/// The options used to search code.
@immutable
class CodeFindOption {
  /// Creates a code find option.
  const new({
    required this.pattern,
    required this.caseSensitive,
    required this.regex,
  });

  /// The text or regular expression to search for.
  final String pattern;

  /// Whether matching is case sensitive.
  final bool caseSensitive;

  /// Whether the pattern is a regular expression.
  final bool regex;

  /// Creates a copy with the specified fields replaced.
  CodeFindOption copyWith({String? pattern, bool? caseSensitive, bool? regex}) {
    return CodeFindOption(
      pattern: pattern ?? this.pattern,
      caseSensitive: caseSensitive ?? this.caseSensitive,
      regex: regex ?? this.regex,
    );
  }

  /// The compiled regular expression, if the pattern is valid.
  RegExp? get regExp {
    if (regex) {
      try {
        return RegExp(pattern, caseSensitive: caseSensitive);
      } on FormatException {
        return null;
      }
    } else {
      return RegExp(RegExp.escape(pattern), caseSensitive: caseSensitive);
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CodeFindOption &&
        other.pattern == pattern &&
        other.caseSensitive == caseSensitive &&
        other.regex == regex;
  }

  @override
  int get hashCode => Object.hash(pattern, caseSensitive, regex);

  @override
  String toString() {
    return '{pattern: $pattern caseSensitive: $caseSensitive regex: $regex}';
  }
}

/// The result of a code search.
@immutable
class CodeFindResult {
  /// Creates a code find result.
  const new({
    required this.index,
    required this.matches,
    required this.option,
    required this.codeLines,
    required this.dirty,
  });

  /// The index of the currently selected match, or -1 if there is none.
  final int index;

  /// The matches found by the search.
  final List<CodeLineSelection> matches;

  /// The options used for the search.
  final CodeFindOption option;

  /// The code lines being searched.
  final CodeLines codeLines;

  /// Whether this segment has changed since it was last rendered.
  final bool dirty;

  /// The previous search result.
  CodeFindResult get previous =>
      copyWith(index: index == 0 ? matches.length - 1 : index - 1);

  /// The next search result.
  CodeFindResult get next =>
      copyWith(index: index == matches.length - 1 ? 0 : index + 1);

  /// The currently selected match, if any.
  CodeLineSelection? get currentMatch => index == -1 ? null : matches[index];

  /// Creates a copy with the specified fields replaced.
  CodeFindResult copyWith({
    int? index,
    List<CodeLineSelection>? matches,
    CodeFindOption? option,
    CodeLines? codeLines,
    bool? dirty,
  }) {
    return CodeFindResult(
      index: index ?? this.index,
      matches: matches ?? this.matches,
      option: option ?? this.option,
      codeLines: codeLines ?? this.codeLines,
      dirty: dirty ?? this.dirty,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is CodeFindResult &&
        other.index == index &&
        listEquals(other.matches, matches) &&
        other.option == option &&
        other.codeLines.equals(codeLines) &&
        other.dirty == dirty;
  }

  @override
  int get hashCode => Object.hash(index, matches, option, codeLines, dirty);
}

/// Controls the find and replace panel.
abstract class CodeFindController extends ValueNotifier<CodeFindValue?> {
  /// Creates a code find controller.
  factory(
    CodeLineEditingController controller, [
    CodeFindValue? value,
  ]) => _CodeFindControllerImpl(controller, value);

  /// The controller for the find input.
  TextEditingController get findInputController;

  /// The controller for the replace input.
  TextEditingController get replaceInputController;

  /// The focus node for the find input.
  FocusNode get findInputFocusNode;

  /// The focus node for the replace input.
  FocusNode get replaceInputFocusNode;

  /// Selections for every match, if any.
  List<CodeLineSelection>? get allMatchSelections;

  /// A selection for the current match, if any.
  CodeLineSelection? get currentMatchSelection;

  /// Switches the panel to find mode.
  void findMode();

  /// Switches the panel to replace mode.
  void replaceMode();

  /// Moves focus to the find input.
  void focusOnFindInput();

  /// Moves focus to the replace input.
  void focusOnReplaceInput();

  /// Toggles between find and replace modes.
  void toggleMode();

  /// Closes the find panel.
  void close();

  /// Toggles regular expression matching.
  void toggleRegex();

  /// Toggles case-sensitive matching.
  void toggleCaseSensitive();

  /// Selects the previous match.
  void previousMatch();

  /// Selects the next match.
  void nextMatch();

  /// Replaces the current match.
  void replaceMatch();

  /// Replaces every match.
  void replaceAllMatches();

  /// Converts a search match to a code line selection.
  CodeLineSelection? convertMatchToSelection(CodeLineSelection match);
}
