import 'package:flutter_test/flutter_test.dart';
import 'package:safora/app.dart';
import 'package:safora/services/safora_storage.dart';
import 'package:safora/state/safora_controller.dart';

void main() {
  testWidgets('Safora renders Home dashboard and navigates across tabs',
      (WidgetTester tester) async {
    final controller = SaforaController(storage: InMemorySaforaStorage());
    await controller.load();

    await tester.pumpWidget(SaforaApp(controller: controller));
    await tester.pumpAndSettle();

    // Home dashboard renders cleanly.
    expect(find.text('Safora'), findsOneWidget);
    expect(find.text('Readiness Breakdown'), findsOneWidget);

    // Navigate to Progress tab.
    await tester.tap(find.text('Progress').last);
    await tester.pumpAndSettle();
    expect(find.text('Safety Progress'), findsOneWidget);
    expect(find.text('Preparedness Checklist'), findsOneWidget);

    // Navigate to Alerts tab.
    await tester.tap(find.text('Alerts').last);
    await tester.pumpAndSettle();
    expect(find.text('Alerts & Reports'), findsOneWidget);

    // Navigate to Guides tab.
    await tester.tap(find.text('Guides').last);
    await tester.pumpAndSettle();
    expect(find.text('Survival Guides'), findsOneWidget);
    expect(find.text('Earthquake Safety'), findsOneWidget);

    // Navigate to SOS tab.
    await tester.tap(find.text('SOS').last);
    await tester.pumpAndSettle();
    expect(find.text('Emergency SOS'), findsOneWidget);
    expect(find.text('Emergency Helplines'), findsOneWidget);
  });
}
