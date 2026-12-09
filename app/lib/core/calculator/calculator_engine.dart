/// Pure arithmetic engine behind the Calculator screen's button grid — the
/// classic "current display / pending operator / stored operand" state
/// machine used by every basic calculator. Kept free of widgets so it is
/// unit-testable on its own (see calculator_engine_test.dart).
library;

class CalculatorEngine {
  String display = '0';
  String expression = '';

  double? _stored;
  String? _pendingOp;
  bool _resetOnNextDigit = false;

  void inputDigit(String digit) {
    if (_resetOnNextDigit || display == '0') {
      display = digit == '.' ? '0.' : digit;
      _resetOnNextDigit = false;
      return;
    }
    if (digit == '.' && display.contains('.')) return;
    if (display.replaceAll('-', '').length >= 15) return;
    display += digit;
  }

  void inputOperator(String op) {
    if (_pendingOp != null && !_resetOnNextDigit) {
      _applyPending();
    } else {
      _stored = double.tryParse(display);
    }
    _pendingOp = op;
    expression = '${_trim(_stored ?? 0)} $op';
    _resetOnNextDigit = true;
  }

  /// Contextual, like a real calculator: with a pending op it takes a
  /// percentage OF the stored operand (`200 + 10% -> 20`); standalone it
  /// just divides the current value by 100.
  void percent() {
    final current = double.tryParse(display) ?? 0;
    final value = (_pendingOp != null && _stored != null) ? _stored! * current / 100 : current / 100;
    display = _trim(value);
    _resetOnNextDigit = true;
  }

  void toggleSign() {
    if (display == '0') return;
    display = display.startsWith('-') ? display.substring(1) : '-$display';
  }

  void backspace() {
    if (_resetOnNextDigit) return;
    final bareLength = display.startsWith('-') ? display.length - 1 : display.length;
    display = bareLength <= 1 ? '0' : display.substring(0, display.length - 1);
  }

  void clear() {
    display = '0';
    expression = '';
    _stored = null;
    _pendingOp = null;
    _resetOnNextDigit = false;
  }

  void equals() {
    if (_pendingOp == null) return;
    _applyPending();
    expression = '';
    _pendingOp = null;
    _resetOnNextDigit = true;
  }

  void _applyPending() {
    final current = double.tryParse(display) ?? 0;
    final stored = _stored ?? 0;
    final result = switch (_pendingOp) {
      '+' => stored + current,
      '−' => stored - current,
      '×' => stored * current,
      '÷' => current == 0 ? double.nan : stored / current,
      _ => current,
    };
    _stored = result.isNaN ? 0 : result;
    display = _trim(result);
  }

  static String _trim(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == value.truncateToDouble() && value.abs() < 1e15) {
      return value.truncateToDouble().toStringAsFixed(0);
    }
    var text = value.toStringAsPrecision(12);
    if (text.contains('.')) {
      text = text.replaceFirst(RegExp(r'0+$'), '');
      text = text.replaceFirst(RegExp(r'\.$'), '');
    }
    if (text.contains('e')) return value.toStringAsExponential(4);
    return text;
  }
}
