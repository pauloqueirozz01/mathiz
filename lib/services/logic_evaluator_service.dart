import 'logic_parser_service.dart';

class LogicEvaluatorService {
  static bool evaluate(String expression, Map<String, bool> values) {
    final parsed = LogicParserService.parse(expression);
    if (parsed == null) {
      throw FormatException('Expressão inválida', expression);
    }
    return parsed(values);
  }
}
