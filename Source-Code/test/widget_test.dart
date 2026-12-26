import 'package:flutter_test/flutter_test.dart';
import 'package:safora/app.dart';
import 'package:safora/services/safora_storage.dart';
import 'package:safora/state/safora_controller.dart';
import 'package:safora/widgets/safora_logo.dart';

void main() {
  testWidgets('Splash screen displays logo, tagline, and transitions to Login',
      (WidgetTester tester) async {
    final controller = SaforaController(storage: InMemorySaforaStorage());
    await controller.load();

    await tester.pumpWidget(SaforaApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 1800));

    expect(find.byType(SaforaLogo), findsOneWidget);
    expect(find.text('SAFORA'), findsOneWidget);
    expect(find.text('Stay prepared, stay safe'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    expect(find.text('Safora Safety Management'), findsOneWidget);
    expect(find.text('Demo Admin'), findsOneWidget);
    expect(find.text('Demo User'), findsOneWidget);
  });

  testWidgets('Admin login renders Dashboard and navigates across all tabs',
      (WidgetTester tester) async {
    final controller = SaforaController(storage: InMemorySaforaStorage());
    await controller.load();
    controller.login(email: 'admin@safora.app', password: 'Admin@123');

    await tester.pumpWidget(
      SaforaApp(controller: controller, showSplash: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Safora'), findsOneWidget);
    expect(find.text('Interactive Progress & Task Charts'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);

    await tester.tap(find.text('Projects').last);
    await tester.pumpAndSettle();
    expect(find.text('Projects & Action Plans'), findsOneWidget);

    await tester.tap(find.text('Safety Ops').last);
    await tester.pumpAndSettle();
    expect(find.text('Safety Operations'), findsOneWidget);

    await tester.tap(find.text('Readiness').last);
    await tester.pumpAndSettle();
    expect(find.text('Safety Progress'), findsOneWidget);

    await tester.tap(find.text('Guides').last);
    await tester.pumpAndSettle();
    expect(find.text('Survival Guides'), findsOneWidget);

    await tester.tap(find.text('SOS').last);
    await tester.pumpAndSettle();
    expect(find.text('Emergency SOS'), findsOneWidget);

    await tester.tap(find.text('Admin').last);
    await tester.pumpAndSettle();
    expect(find.text('Admin Console'), findsOneWidget);
  });

  testWidgets('Standard User login hides Admin tab (RBAC)',
      (WidgetTester tester) async {
    final controller = SaforaController(storage: InMemorySaforaStorage());
    await controller.load();
    controller.login(email: 'user@safora.app', password: 'User@123');

    await tester.pumpWidget(
      SaforaApp(controller: controller, showSplash: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('Safora'), findsOneWidget);
    expect(find.text('Admin'), findsNothing);
  });
}
