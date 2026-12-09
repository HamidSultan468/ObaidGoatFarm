import 'package:flutter_test/flutter_test.dart';
import 'package:app/core/calculator/calculator_engine.dart';

void main() {
  group('CalculatorEngine', () {
    test('starts at 0', () {
      expect(CalculatorEngine().display, '0');
    });

    test('typing digits builds the display, replacing the leading zero', () {
      final engine = CalculatorEngine()
        ..inputDigit('1')
        ..inputDigit('2')
        ..inputDigit('3');
      expect(engine.display, '123');
    });

    test('a leading decimal point becomes 0.', () {
      final engine = CalculatorEngine()..inputDigit('.');
      expect(engine.display, '0.');
    });

    test('a second decimal point in the same number is ignored', () {
      final engine = CalculatorEngine()
        ..inputDigit('1')
        ..inputDigit('.')
        ..inputDigit('5')
        ..inputDigit('.')
        ..inputDigit('2');
      expect(engine.display, '1.52');
    });

    test('addition', () {
      final engine = CalculatorEngine()
        ..inputDigit('1')
        ..inputDigit('2')
        ..inputOperator('+')
        ..inputDigit('8')
        ..equals();
      expect(engine.display, '20');
    });

    test('subtraction can go negative', () {
      final engine = CalculatorEngine()
        ..inputDigit('5')
        ..inputOperator('−')
        ..inputDigit('9')
        ..equals();
      expect(engine.display, '-4');
    });

    test('multiplication', () {
      final engine = CalculatorEngine()
        ..inputDigit('6')
        ..inputOperator('×')
        ..inputDigit('7')
        ..equals();
      expect(engine.display, '42');
    });

    test('division keeps decimals and trims trailing zeros', () {
      final engine = CalculatorEngine()
        ..inputDigit('5')
        ..inputOperator('÷')
        ..inputDigit('2')
        ..equals();
      expect(engine.display, '2.5');
    });

    test('dividing by zero shows Error instead of crashing', () {
      final engine = CalculatorEngine()
        ..inputDigit('9')
        ..inputOperator('÷')
        ..inputDigit('0')
        ..equals();
      expect(engine.display, 'Error');
    });

    test('chaining operators applies the pending one first (6+4x2=20)', () {
      final engine = CalculatorEngine()
        ..inputDigit('6')
        ..inputOperator('+')
        ..inputDigit('4')
        ..inputOperator('×')
        ..inputDigit('2')
        ..equals();
      expect(engine.display, '20');
    });

    test('changing the operator before typing the next number does not double-apply it', () {
      final engine = CalculatorEngine()
        ..inputDigit('5')
        ..inputOperator('+')
        ..inputOperator('×')
        ..inputDigit('3')
        ..equals();
      expect(engine.display, '15');
    });

    test('percent of a pending operand (200 + 10% -> 220)', () {
      final engine = CalculatorEngine()
        ..inputDigit('2')
        ..inputDigit('0')
        ..inputDigit('0')
        ..inputOperator('+')
        ..inputDigit('1')
        ..inputDigit('0')
        ..percent()
        ..equals();
      expect(engine.display, '220');
    });

    test('standalone percent divides by 100', () {
      final engine = CalculatorEngine()
        ..inputDigit('5')
        ..inputDigit('0')
        ..percent();
      expect(engine.display, '0.5');
    });

    test('toggleSign flips the current number', () {
      final engine = CalculatorEngine()..inputDigit('7')..toggleSign();
      expect(engine.display, '-7');
      engine.toggleSign();
      expect(engine.display, '7');
    });

    test('toggleSign on zero does nothing', () {
      final engine = CalculatorEngine()..toggleSign();
      expect(engine.display, '0');
    });

    test('backspace removes the last digit, then resets to 0', () {
      final engine = CalculatorEngine()
        ..inputDigit('1')
        ..inputDigit('2')
        ..backspace();
      expect(engine.display, '1');
      engine.backspace();
      expect(engine.display, '0');
    });

    test('clear resets the display and any pending operation', () {
      final engine = CalculatorEngine()
        ..inputDigit('9')
        ..inputOperator('+')
        ..inputDigit('1')
        ..clear();
      expect(engine.display, '0');
      expect(engine.expression, '');
    });

    test('equals with no pending operator is a no-op', () {
      final engine = CalculatorEngine()
        ..inputDigit('4')
        ..equals();
      expect(engine.display, '4');
    });

    test('starting a new number after "=" begins fresh instead of appending', () {
      final engine = CalculatorEngine()
        ..inputDigit('2')
        ..inputOperator('+')
        ..inputDigit('3')
        ..equals()
        ..inputDigit('9');
      expect(engine.display, '9');
    });
  });
}
