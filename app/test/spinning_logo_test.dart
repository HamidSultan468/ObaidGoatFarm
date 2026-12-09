import 'package:app/core/widgets/spinning_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _turns(WidgetTester tester) => tester.widget<RotationTransition>(find.descendant(of: find.byType(SpinningLogo), matching: find.byType(RotationTransition))).turns.value;

Widget _app({bool reduceMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: const Scaffold(body: Center(child: SpinningLogo(child: ColoredBox(color: Colors.green)))),
  ),
);

void main() {
  testWidgets('the logo keeps turning round', (tester) async {
    await tester.pumpWidget(_app());
    final start = _turns(tester);
    await tester.pump(const Duration(seconds: 4));
    expect(_turns(tester), greaterThan(start));
    expect(find.byType(ClipOval), findsOneWidget); // round, like the emblem
  });

  testWidgets('it stands still when the device asks to remove animations', (tester) async {
    await tester.pumpWidget(_app(reduceMotion: true));
    final start = _turns(tester);
    await tester.pump(const Duration(seconds: 4));
    expect(_turns(tester), start);
  });
}
