part of 'ez_editor.dart';

class _CodeHighlighter extends ValueNotifier<List<_HighlightResult>> {
  new({
    required this._context,
    required this._controller,
    CodeHighlightTheme? theme,
  }) : _provider = _CodeParagraphProvider(),
       _theme = theme,
       _engine = _CodeHighlightEngine(theme),
       super(const []) {
    _controller.addListener(_onCodesChanged);
    _restore();
  }

  /// Each controller's latest highlighting, so a controller shown again, in a
  /// new editor or the same one, paints highlighted from its first frame and
  /// is highlighted again only if its code changed since.
  static final Expando<_HighlightSnapshot> _snapshots = Expando(
    're_editor highlighting',
  );

  final BuildContext _context;
  final _CodeParagraphProvider _provider;
  final _CodeHighlightEngine _engine;

  CodeLineEditingController _controller;
  CodeHighlightTheme? _theme;

  /// The controller whose highlighting [value] holds.
  CodeLineEditingController? _shown;

  set controller(CodeLineEditingController value) {
    if (_controller == value) {
      return;
    }
    _controller.removeListener(_onCodesChanged);
    _controller = value;
    _controller.addListener(_onCodesChanged);
    _restore();
  }

  set theme(CodeHighlightTheme? value) {
    if (_theme == value) {
      return;
    }
    _theme = value;
    _engine.theme = value;
    _restore();
    // Repaint in the new styles even when the highlighting holds.
    notifyListeners();
  }

  /// The controller the editor was given, under its delegates.
  CodeLineEditingController get _source {
    var controller = _controller;
    while (controller is _CodeLineEditingControllerDelegate) {
      controller = controller.delegate;
    }
    return controller;
  }

  IParagraph build({
    required int index,
    required TextStyle style,
    required double maxWidth,
    int? maxLengthSingleLineRendering,
  }) {
    _provider.updateBaseStyle(style);
    _provider.updateMaxLengthSingleLineRendering(maxLengthSingleLineRendering);
    return _provider.build(
      _controller.buildTextSpan(
        context: _context,
        index: index,
        textSpan: _buildSpan(index, style),
        style: style,
      ),
      maxWidth,
    );
  }

  void clearCache() {
    _provider.clearCache();
  }

  @override
  void dispose() {
    _controller.removeListener(_onCodesChanged);
    _engine.dispose();
    super.dispose();
  }

  TextSpan _buildSpan(int index, TextStyle style) {
    final text = _controller.codeLines[index].text;
    if (index >= value.length) {
      return TextSpan(text: text, style: style);
    }
    final result = value[index];
    if (result.nodes.isEmpty) {
      return TextSpan(text: text, style: style);
    }
    if (result.source == text) {
      return _buildSpanFromNodes(result.nodes, style);
    }
    // Diff the changes and reuse node to avoid style blink.
    final startNodes = <_HighlightNode>[];
    var start = 0;
    var end = text.length;
    for (var i = 0; i < result.nodes.length && start < end; i++) {
      final value = result.nodes[i].value;
      if (text.startsWith(value, start)) {
        startNodes.add(result.nodes[i]);
        start += value.length;
      } else {
        break;
      }
    }
    final endNodes = <_HighlightNode>[];
    for (var i = result.nodes.length - 1; i >= 0 && start < end; i--) {
      final value = result.nodes[i].value;
      if (text.substring(start, end).endsWith(value)) {
        endNodes.insert(0, result.nodes[i]);
        end -= value.length;
      } else {
        break;
      }
    }
    final _HighlightNode? midNode;
    if (startNodes.isEmpty) {
      midNode = _HighlightNode(
        text.substring(start, end),
        result.nodes[0].className,
      );
    } else if (startNodes.length < result.nodes.length) {
      midNode = _HighlightNode(
        text.substring(start, end),
        result.nodes[startNodes.length].className,
      );
    } else if (end > start) {
      midNode = _HighlightNode(
        text.substring(start, end),
        result.nodes.last.className,
      );
    } else {
      midNode = null;
    }
    return _buildSpanFromNodes([...startNodes, ?midNode, ...endNodes], style);
  }

  TextSpan _buildSpanFromNodes(
    List<_HighlightNode> nodes,
    TextStyle baseStyle,
  ) {
    return TextSpan(
      children: nodes
          .map((e) => TextSpan(text: e.value, style: _findStyle(e.className)))
          .toList(),
      style: baseStyle,
    );
  }

  TextStyle? _findStyle(String? className) {
    if (className == null) {
      return null;
    }
    while (true) {
      final style = _theme?.theme[className];
      if (style != null) {
        return style;
      }
      final pieceIndex = className!.indexOf('-');
      if (pieceIndex < 0) {
        break;
      }
      className = className.substring(pieceIndex + 1);
      if (className.isEmpty) {
        break;
      }
    }
    return null;
  }

  void _onCodesChanged() {
    // The editor's delegate now wraps another controller.
    if (!identical(_source, _shown)) {
      _restore();
      return;
    }
    if (_controller.preValue?.codeLines == _controller.codeLines) {
      return;
    }
    _processHighlight();
  }

  /// Shows the controller's last highlighting if it was made with the current
  /// grammar, and highlights the code again unless it is unchanged since.
  void _restore() {
    final source = _source;
    _shown = source;
    final snapshot = _snapshots[source];
    if (snapshot != null && identical(snapshot.grammar, _engine.grammar)) {
      value = snapshot.results;
      if (identical(snapshot.codeLines, source.codeLines)) {
        return;
      }
    } else {
      value = const [];
    }
    _processHighlight();
  }

  void _processHighlight() {
    final source = _source;
    final grammar = _engine.grammar;
    final codeLines = _controller.codeLines;
    _engine.run(codeLines, (result) {
      _snapshots[source] = _HighlightSnapshot(grammar, codeLines, result);
      if (identical(source, _shown) && identical(grammar, _engine.grammar)) {
        value = result;
      }
    });
  }
}

class _CodeHighlightEngine {
  new(CodeHighlightTheme? theme) {
    this.theme = theme;
    _tasker = _IsolateTasker<_HighlightPayload, List<_HighlightResult>>(
      'CodeHighlightEngine',
      _run,
    );
  }

  /// The grammars compiled in the worker isolate, by [_HighlightGrammar.id].
  /// Each is compiled on its first use there and kept, so later highlighting
  /// only tokenizes.
  static final Map<int, Highlight> _compiled = {};

  late final _IsolateTasker<_HighlightPayload, List<_HighlightResult>> _tasker;

  _HighlightGrammar? _grammar;
  int _maxSize = 0;
  int _maxLineLength = 0;

  _HighlightGrammar? get grammar => _grammar;

  set theme(CodeHighlightTheme? value) {
    _grammar = _HighlightGrammar.ofTheme(value);
    if (_grammar == null) {
      return;
    }
    final modes = value!.languages.values;
    _maxSize = modes.map((e) => e.maxSize).reduce(min);
    _maxLineLength = modes.map((e) => e.maxLineLength).reduce(min);
  }

  /// Compiles [theme]'s grammar in the worker isolate, so the first editor
  /// shown with it only tokenizes.
  static Future<void> precompile(CodeHighlightTheme theme) async {
    final grammar = _HighlightGrammar.ofTheme(theme);
    if (grammar == null || grammar.compiled) {
      return;
    }
    await _IsolateTasker._shared(
      _run,
    ).compute(grammar.request(CodeLines.empty(), maxSize: 0, maxLineLength: 0));
    grammar.compiled = true;
  }

  static Future<List<List<CodeHighlightToken>>> tokenize(
    CodeHighlightTheme theme,
    String text,
  ) async {
    final grammar = _HighlightGrammar.ofTheme(theme);
    if (grammar == null) {
      return [
        for (final String line in text.split('\n')) [(text: line, scope: null)],
      ];
    }
    final modes = theme.languages.values;
    final results = await _IsolateTasker._shared(_run).compute(
      grammar.request(
        CodeLines.fromText(text),
        maxSize: modes.map((e) => e.maxSize).reduce(min),
        maxLineLength: modes.map((e) => e.maxLineLength).reduce(min),
      ),
    );
    grammar.compiled = true;
    return [
      for (final _HighlightResult line in results)
        [
          for (final node in line.nodes)
            (text: node.value, scope: node.className),
        ],
    ];
  }

  void dispose() {
    _tasker.close();
  }

  void run(CodeLines codes, IsolateCallback<List<_HighlightResult>> callback) {
    final grammar = _grammar;
    if (grammar == null) {
      callback(const []);
      return;
    }
    _tasker.run(
      grammar.request(codes, maxSize: _maxSize, maxLineLength: _maxLineLength),
      (result) {
        grammar.compiled = true;
        callback(result);
      },
    );
  }

  @pragma('vm:entry-point')
  static List<_HighlightResult> _run(_HighlightPayload payload) {
    final highlight = _compiled.putIfAbsent(payload.grammar, () {
      final highlight = Highlight()..registerLanguages(payload.languages);
      for (final plugin in payload.plugins) {
        highlight.addPlugin(plugin);
      }
      return highlight;
    });
    final codeLines = payload.codes;
    // Evalaute performance
    var canHighlight = true;
    var total = 0;
    for (var i = 0; i < codeLines.length; i++) {
      final length = codeLines[i].length;
      if (length > payload.maxLineLength || total > payload.maxSize) {
        canHighlight = false;
        break;
      }
      total += length;
    }
    final code = codeLines.asString(TextLineBreak.lf, false);
    final result = canHighlight
        ? highlight.highlight(code: code, language: payload.language)
        : highlight.justTextHighlightResult(code);
    final renderer = _HighlightLineRenderer();
    result.render(renderer);
    return renderer.lineResults;
  }
}

/// The language, the language rules and plugins to highlight with. Editors
/// given the same ones share a grammar, which the worker isolate compiles once
/// and keeps.
class _HighlightGrammar {
  new _(this.id, this.language, this.languages, this.plugins);

  factory of(
    Map<String, CodeHighlightThemeMode> modes,
    List<HLPlugin> plugins,
    String language,
  ) {
    for (final grammar in _all) {
      if (grammar._matches(modes, plugins, language)) {
        return grammar;
      }
    }
    final grammar = _HighlightGrammar._(
      _all.length,
      language,
      modes.map((key, value) => MapEntry(key, value.mode)),
      List.unmodifiable(plugins),
    );
    _all.add(grammar);
    return grammar;
  }

  static final List<_HighlightGrammar> _all = [];

  final int id;
  final String language;
  final Map<String, Mode> languages;
  final List<HLPlugin> plugins;

  /// Whether the worker isolate has compiled this grammar and keeps it, so
  /// requests need not carry its rules.
  bool compiled = false;

  /// The grammar [theme] highlights with, or null when it has no rules.
  static _HighlightGrammar? ofTheme(CodeHighlightTheme? theme) {
    final modes = theme?.languages;
    // An empty language map means there is nothing to highlight, which is not
    // a reason to fail: reducing its empty size limits would throw.
    if (theme == null || modes == null || modes.isEmpty) {
      return null;
    }
    assert(modes.containsKey(theme.language), 'No ${theme.language} rules.');
    return _HighlightGrammar.of(modes, theme.plugins, theme.language);
  }

  bool _matches(
    Map<String, CodeHighlightThemeMode> modes,
    List<HLPlugin> plugins,
    String language,
  ) =>
      this.language == language &&
      languages.length == modes.length &&
      modes.entries.every(
        (entry) => identical(languages[entry.key], entry.value.mode),
      ) &&
      listEquals(this.plugins, plugins);

  /// A request to highlight [codes]. Copying rules to the worker costs the
  /// UI isolate, so they are sent only until the worker has compiled them.
  _HighlightPayload request(
    CodeLines codes, {
    required int maxSize,
    required int maxLineLength,
  }) => _HighlightPayload(
    grammar: id,
    language: language,
    languages: compiled ? const {} : languages,
    plugins: compiled ? const [] : plugins,
    codes: codes,
    maxSize: maxSize,
    maxLineLength: maxLineLength,
  );
}

/// A controller's highlighting: [results] for [codeLines] in [grammar].
class _HighlightSnapshot {
  const new(this.grammar, this.codeLines, this.results);

  final _HighlightGrammar? grammar;
  final CodeLines codeLines;
  final List<_HighlightResult> results;
}

class _HighlightPayload {
  const new({
    required this.grammar,
    required this.language,
    required this.languages,
    required this.plugins,
    required this.codes,
    required this.maxSize,
    required this.maxLineLength,
  });

  /// The worker compiles [languages] and [plugins] only for a grammar it has
  /// not seen, and otherwise reuses its compiled copy.
  final int grammar;
  final String language;
  final Map<String, Mode> languages;
  final List<HLPlugin> plugins;
  final CodeLines codes;
  final int maxSize;
  final int maxLineLength;
}

class _HighlightResult {
  new(this.nodes);

  final List<_HighlightNode> nodes;

  String get source => nodes.map((e) => e.value).join();
}

class _HighlightNode {
  const new(this.value, [this.className]);

  final String? className;
  final String value;
}

class _HighlightLineRenderer implements HighlightRenderer {
  new() : lineResults = [_HighlightResult([])], classNames = [];
  final List<_HighlightResult> lineResults;
  final List<String?> classNames;

  @override
  void addText(String text) {
    final className = classNames.isEmpty ? null : classNames.last;
    final lines = text.split(TextLineBreak.lf.value);
    lineResults.last.nodes.add(_HighlightNode(lines.first, className));
    if (lines.length > 1) {
      for (var i = 1; i < lines.length; i++) {
        lineResults.add(
          _HighlightResult([_HighlightNode(lines[i], className)]),
        );
      }
    }
  }

  @override
  void openNode(DataNode node) {
    final className = classNames.isEmpty ? null : classNames.last;
    String? newClassName;
    if (className == null || node.scope == null) {
      newClassName = node.scope;
    } else {
      newClassName = '$className-${node.scope!}';
    }
    newClassName = newClassName?.split('.')[0];
    classNames.add(newClassName);
  }

  @override
  void closeNode(DataNode node) {
    if (classNames.isNotEmpty) {
      classNames.removeLast();
    }
  }
}
