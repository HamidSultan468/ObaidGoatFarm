import 'package:flutter/material.dart';
import '../../../core/calculator/calculator_engine.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_3d.dart';
import '../../../core/widgets/chawli_page.dart';

/// A standard four-function calculator — a general-purpose utility tool, not
/// part of the double-entry accounting engine, so plain double arithmetic
/// (via [CalculatorEngine]) is appropriate here.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _engine = CalculatorEngine();

  void _press(VoidCallback action) => setState(action);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChawliPageHeader(title: context.l10n.navCalculator),
          const SizedBox(height: 16),
          // Digits and the keypad keep their familiar left-to-right layout in
          // every language (7-8-9 on the top row), exactly like a handheld
          // calculator — only the screen's title follows the language.
          Directionality(textDirection: TextDirection.ltr, child: _Display(expression: _engine.expression, value: _engine.display)),
          const SizedBox(height: 16),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Directionality(textDirection: TextDirection.ltr, child: _ButtonGrid(engine: _engine, onPressed: _press)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Display extends StatelessWidget {
  const _Display({required this.expression, required this.value});
  final String expression;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // A Card (not a plain Container) so this picks up the same per-theme
    // card shape/elevation as every other surface — including the Luxury
    // Black & Gold theme's outlined gold border, which a bare Container
    // would silently miss.
    return Card(
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              height: 20,
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  expression,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                // The engine reports a failed calculation (e.g. divide by zero)
                // as the sentinel 'Error'; the words shown are localized here.
                value == 'Error' ? context.l10n.calcError : value,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ButtonGrid extends StatelessWidget {
  const _ButtonGrid({required this.engine, required this.onPressed});
  final CalculatorEngine engine;
  final void Function(VoidCallback) onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget row(List<_CalcButton> buttons) => Expanded(
      child: Row(children: [for (final b in buttons) Expanded(child: Padding(padding: const EdgeInsets.all(6), child: Center(child: AspectRatio(aspectRatio: 1, child: b))))]),
    );

    return Column(
      children: [
        row([
          _CalcButton.action(l10n.calcClear, onTap: () => onPressed(engine.clear)),
          _CalcButton.action('⌫', onTap: () => onPressed(engine.backspace)),
          _CalcButton.action('%', onTap: () => onPressed(engine.percent)),
          _CalcButton.operatorButton('÷', onTap: () => onPressed(() => engine.inputOperator('÷'))),
        ]),
        row([
          _CalcButton.digit('7', onTap: () => onPressed(() => engine.inputDigit('7'))),
          _CalcButton.digit('8', onTap: () => onPressed(() => engine.inputDigit('8'))),
          _CalcButton.digit('9', onTap: () => onPressed(() => engine.inputDigit('9'))),
          _CalcButton.operatorButton('×', onTap: () => onPressed(() => engine.inputOperator('×'))),
        ]),
        row([
          _CalcButton.digit('4', onTap: () => onPressed(() => engine.inputDigit('4'))),
          _CalcButton.digit('5', onTap: () => onPressed(() => engine.inputDigit('5'))),
          _CalcButton.digit('6', onTap: () => onPressed(() => engine.inputDigit('6'))),
          _CalcButton.operatorButton('−', onTap: () => onPressed(() => engine.inputOperator('−'))),
        ]),
        row([
          _CalcButton.digit('1', onTap: () => onPressed(() => engine.inputDigit('1'))),
          _CalcButton.digit('2', onTap: () => onPressed(() => engine.inputDigit('2'))),
          _CalcButton.digit('3', onTap: () => onPressed(() => engine.inputDigit('3'))),
          _CalcButton.operatorButton('+', onTap: () => onPressed(() => engine.inputOperator('+'))),
        ]),
        row([
          _CalcButton.action('±', onTap: () => onPressed(engine.toggleSign)),
          _CalcButton.digit('0', onTap: () => onPressed(() => engine.inputDigit('0'))),
          _CalcButton.digit('.', onTap: () => onPressed(() => engine.inputDigit('.'))),
          _CalcButton.equals(onTap: () => onPressed(engine.equals)),
        ]),
      ],
    );
  }
}

enum _CalcButtonKind { digit, operatorKind, action, equalsKind }

class _CalcButton extends StatelessWidget {
  const _CalcButton(this.label, {required this.onTap, required this.kind});
  final String label;
  final VoidCallback onTap;
  final _CalcButtonKind kind;

  factory _CalcButton.digit(String label, {required VoidCallback onTap}) => _CalcButton(label, onTap: onTap, kind: _CalcButtonKind.digit);
  factory _CalcButton.operatorButton(String label, {required VoidCallback onTap}) =>
      _CalcButton(label, onTap: onTap, kind: _CalcButtonKind.operatorKind);
  factory _CalcButton.action(String label, {required VoidCallback onTap}) => _CalcButton(label, onTap: onTap, kind: _CalcButtonKind.action);
  factory _CalcButton.equals({required VoidCallback onTap}) => _CalcButton('=', onTap: onTap, kind: _CalcButtonKind.equalsKind);

  @override
  Widget build(BuildContext context) {
    // Raised 3D keys as on the dashboard: digits on dark leather-tone keys,
    // operators and "=" on gold; actions (C, ⌫, %) dark with gold text.
    final gold = kind == _CalcButtonKind.operatorKind || kind == _CalcButtonKind.equalsKind;
    final fg = gold ? ChawliColors.onGold : (kind == _CalcButtonKind.action ? ChawliColors.goldHi : ChawliColors.text);
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        return Center(
          child: Chawli3D(
            gold: gold,
            radius: side / 2,
            width: side,
            height: side,
            onTap: onTap,
            semanticLabel: label,
            child: Center(child: Text(label, style: TextStyle(color: fg, fontSize: 22, fontWeight: FontWeight.w700))),
          ),
        );
      },
    );
  }
}
