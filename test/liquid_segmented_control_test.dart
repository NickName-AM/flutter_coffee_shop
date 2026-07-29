import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/widgets/liquid_segmented_control.dart';
import 'package:flutter_test/flutter_test.dart';

/// The thumb is the only Positioned inside the control.
Rect _thumb(WidgetTester tester) {
  final finder = find.descendant(
    of: find.byType(LiquidSegmentedControl),
    matching: find.byType(Positioned),
  );
  return tester.getRect(finder.first);
}

Future<void> _pump(WidgetTester tester, ValueNotifier<int> selected) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 300,
            child: ValueListenableBuilder<int>(
              valueListenable: selected,
              builder: (context, index, _) => LiquidSegmentedControl(
                options: const ['Hot', 'Iced'],
                selectedIndex: index,
                onSelected: (next) => selected.value = next,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The lag curve peaks near these points, so sample the shape there rather
/// than at fixed millisecond marks that break whenever the timing is tuned.
const _peakStretch = 0.23;
const _peakSqueeze = 0.77;

Duration _fraction(double t) => LiquidSegmentedControl.duration * t;

void main() {
  testWidgets('the thumb settles over the newly selected option', (
    tester,
  ) async {
    final selected = ValueNotifier(0);
    addTearDown(selected.dispose);
    await _pump(tester, selected);

    final atRest = _thumb(tester);
    await tester.tap(find.text('Iced'));
    await tester.pumpAndSettle();

    final moved = _thumb(tester);
    expect(moved.left, greaterThan(atRest.left));
    // Same shape as where it started, just one segment over.
    expect(moved.width, closeTo(atRest.width, 0.5));
    expect(moved.center.dx, closeTo(tester.getCenter(find.text('Iced')).dx, 1));
  });

  testWidgets('the thumb stretches on the way across, then squeezes back', (
    tester,
  ) async {
    final selected = ValueNotifier(0);
    addTearDown(selected.dispose);
    await _pump(tester, selected);

    final restingWidth = _thumb(tester).width;

    await tester.tap(find.text('Iced'));
    await tester.pump();

    // Early on, the leading edge has outrun the trailing one.
    await tester.pump(_fraction(_peakStretch));
    final stretched = _thumb(tester).width;
    expect(
      stretched,
      greaterThan(restingWidth),
      reason: 'the pill should elongate while travelling',
    );

    // On arrival the trailing edge overshoots, pinching the pill narrower
    // than it rests before it reforms.
    await tester.pump(_fraction(_peakSqueeze - _peakStretch));
    final squeezed = _thumb(tester).width;
    expect(
      squeezed,
      lessThan(restingWidth),
      reason: 'the pill should compress against the wall before settling',
    );

    await tester.pumpAndSettle();
    expect(_thumb(tester).width, closeTo(restingWidth, 0.5));
  });

  testWidgets('travelling back leftwards squeezes too', (tester) async {
    final selected = ValueNotifier(1);
    addTearDown(selected.dispose);
    await _pump(tester, selected);

    final restingWidth = _thumb(tester).width;

    await tester.tap(find.text('Hot'));
    await tester.pump();
    await tester.pump(_fraction(_peakStretch));
    expect(_thumb(tester).width, greaterThan(restingWidth));

    await tester.pump(_fraction(_peakSqueeze - _peakStretch));
    expect(_thumb(tester).width, lessThan(restingWidth));

    await tester.pumpAndSettle();
    final settled = _thumb(tester);
    expect(settled.width, closeTo(restingWidth, 0.5));
    expect(settled.center.dx, closeTo(tester.getCenter(find.text('Hot')).dx, 1));
  });
}
