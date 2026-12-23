// Passes the parent gate the way a grown-up does: hold for 3 seconds, then
// answer the sum written in words.
import 'package:flutter_test/flutter_test.dart';
import 'package:madaniyyah/design/components/parent_gate.dart';
import 'package:madaniyyah/l10n/app_localizations.dart';

Future<void> holdGateKey(WidgetTester tester, Duration d) async {
  final g = await tester.startGesture(tester.getCenter(find.byKey(ParentGate.keyButton)));
  await tester.pump(); // the ring's clock starts on the first frame
  await tester.pump(d);
  await g.up();
  await tester.pump();
}

Future<void> passGate(WidgetTester tester) async {
  await holdGateKey(tester, ParentGate.holdTime + const Duration(milliseconds: 100));
  final gate = tester.state<ParentGateState>(find.byType(ParentGate));
  final t = L10n.of(tester.element(find.byType(ParentGate)));
  final (a, b) = gate.question!;
  for (final d in '${a + b}'.split('')) {
    await tester.tap(find.byKey(ParentGate.digitKey(int.parse(d))));
    await tester.pump();
  }
  await tester.tap(find.text(t.actionOk));
  await tester.pumpAndSettle();
}
