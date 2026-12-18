part of 'ez_editor.dart';

/// Formats comments in editable code.
abstract class CodeCommentFormatter {
  /// Formats the given editing value.
  CodeLineEditingValue format(
    CodeLineEditingValue value,
    String indent,
    bool single,
  );
}

/// The default code comment formatter.
abstract class DefaultCodeCommentFormatter implements CodeCommentFormatter {
  /// Creates a default code comment formatter.
  factory({
    String? singleLinePrefix,
    String? multiLinePrefix,
    String? multiLineSuffix,
  }) => _DefaultCodeCommentFormatter(
    singleLinePrefix: singleLinePrefix,
    multiLinePrefix: multiLinePrefix,
    multiLineSuffix: multiLineSuffix,
  );
}
