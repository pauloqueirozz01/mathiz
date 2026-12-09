typedef ParsedExpression = bool Function(Map<String, bool> values);

class LogicParserService {
  static List<String> extractVariables(String expression) {
    final regex = RegExp(r'[A-Z]');

    final variables = regex
        .allMatches(expression)
        .map((e) => e.group(0)!)
        .toSet()
        .toList();

    variables.sort();

    return variables;
  }

  static bool validateExpression(String expression) =>
      parse(expression) != null;

  static ParsedExpression? parse(String expression) {
    final parser = _ExpressionParser(expression.replaceAll(RegExp(r'\s'), ''));
    try {
      final result = parser.parseExpression();
      return parser.atEnd ? result : null;
    } on FormatException {
      return null;
    }
  }
}

class _ExpressionParser {
  // Binary operators of equal precedence associate to the left.
  static const _precedence = {'↔': 1, '→': 2, '∨': 3, '∧': 4};
  static final _variable = RegExp(r'^[A-Z]$');

  final String expression;
  int _position = 0;

  _ExpressionParser(this.expression);

  bool get atEnd => _position == expression.length;
  String get _current => atEnd ? '' : expression[_position];

  ParsedExpression parseExpression([int minimumPrecedence = 1]) {
    var result = _parseOperand();
    while ((_precedence[_current] ?? 0) >= minimumPrecedence) {
      final operator = expression[_position++];
      final left = result;
      final right = parseExpression(_precedence[operator]! + 1);
      result = switch (operator) {
        '↔' => (values) => left(values) == right(values),
        '→' => (values) => !left(values) || right(values),
        '∨' => (values) => left(values) || right(values),
        '∧' => (values) => left(values) && right(values),
        _ => throw StateError('Operador desconhecido: $operator'),
      };
    }
    return result;
  }

  ParsedExpression _parseOperand() {
    final token = _current;
    if (_variable.hasMatch(token)) {
      _position++;
      return (values) => values[token] ?? false;
    }
    if (token == '¬') {
      _position++;
      final operand = _parseOperand();
      return (values) => !operand(values);
    }
    if (token == '(') {
      _position++;
      final operand = parseExpression();
      if (_current == ')') {
        _position++;
        return operand;
      }
    }
    throw FormatException('Expressão inválida', expression, _position);
  }
}
