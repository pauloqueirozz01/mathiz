import 'package:flutter_test/flutter_test.dart';
import 'package:mathiz/services/logic_evaluator_service.dart';
import 'package:mathiz/services/logic_parser_service.dart';
import 'package:mathiz/services/truth_table_service.dart';

void main() {
  const values = {'P': true, 'Q': false, 'R': false};

  test('Negation binds to its operand and parentheses override precedence', () {
    expect(LogicEvaluatorService.evaluate('¬P ∧ Q', values), isFalse);
    expect(LogicEvaluatorService.evaluate('¬(P ∧ Q)', values), isTrue);
    expect(LogicEvaluatorService.evaluate('¬¬P', values), isTrue);
    expect(LogicEvaluatorService.evaluate('P ∨ Q ∧ R', values), isTrue);
    expect(LogicEvaluatorService.evaluate('Q → P ↔ R', values), isFalse);
  });

  test('Implication groups to the left', () {
    expect(LogicEvaluatorService.evaluate('Q → P → R', values), isFalse);
  });

  test('Validation and evaluation share the full grammar', () {
    for (final expression in ['(P∧)', 'P(Q)', 'P¬Q', '(P)(Q)', '()', 'P Q']) {
      expect(LogicParserService.validateExpression(expression), isFalse);
      expect(
        () => LogicEvaluatorService.evaluate(expression, values),
        throwsFormatException,
      );
    }

    for (final expression in [
      'P ∧ Q',
      '¬P',
      '(P ∧ Q) → R',
      '(P ↔ Q)',
      '(P ∨ Q) ∧ ¬R',
    ]) {
      expect(LogicParserService.validateExpression(expression), isTrue);
      expect(
        () => LogicEvaluatorService.evaluate(expression, values),
        returnsNormally,
      );
    }
  });

  test('Truth tables allow 256 rows and reject nine variables', () {
    final variables = 'ABCDEFGHI'.split('');
    final rows = TruthTableService.generateTable(variables.take(8).toList());

    expect(rows, hasLength(256));
    expect(rows.first.values, everyElement(isTrue));
    expect(rows.last.values, everyElement(isFalse));
    expect(() => TruthTableService.generateTable(variables), throwsRangeError);
  });
}
