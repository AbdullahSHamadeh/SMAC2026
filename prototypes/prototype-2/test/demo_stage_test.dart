import 'package:family_compass/app/family_compass_app.dart';
import 'package:family_compass/prototype/prototype_scenario_controller.dart';
import 'package:family_compass/prototype/prototype_scenario_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<PrototypeScenarioController> openDemo(
  WidgetTester tester, {
  Size size = const Size(1320, 900),
  Locale locale = const Locale('en'),
}) async {
  final controller = PrototypeScenarioController();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    controller.dispose();
  });
  await tester.pumpWidget(FamilyCompassApp(
      controller: controller, guidedDemo: true, initialLocale: locale));
  await tester.pumpAndSettle();
  return controller;
}

Future<void> tap(WidgetTester tester, String id) async {
  final button = find.byKey(ValueKey(id));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Desktop stories show the actual tabs and reset the family state',
      (tester) async {
    final controller = await openDemo(tester);
    await tap(tester, 'demo.dinner');
    expect(controller.state.ui.selectedTab, 1);
    expect(find.byKey(const Key('chat.turnIntoPlan')), findsOneWidget);
    await tap(tester, 'demo.shared');
    expect(controller.state.ui.selectedTab, 2);
    await tap(tester, 'compass.example.whereIsDad');
    expect(find.text('Shared by Dad'), findsOneWidget);
    await tap(tester, 'demo.private');
    await tap(tester, 'compass.example.whereIsDad');
    expect(find.text('No recent update'), findsOneWidget);
    expect(find.text('Shared by Dad'), findsNothing);
    await tap(tester, 'demo.private');
    expect(find.byKey(const Key('compass.answer')), findsNothing);
    await tap(tester, 'demo.reset');
    expect(controller.state.ui.selectedTab, 0);
    expect(controller.state.scenario, PrototypeScenario.dinnerOpportunity);
    expect(tester.takeException(), isNull);
  });
  testWidgets('The guide restarts even when a nested route is open',
      (tester) async {
    await openDemo(tester);
    await tap(tester, 'family.menu');
    expect(find.byKey(const Key('family.mySharing')), findsOneWidget);
    await tap(tester, 'demo.dinner');
    expect(find.byKey(const Key('family.mySharing')), findsNothing);
    expect(find.byKey(const Key('chat.turnIntoPlan')), findsOneWidget);
  });
  testWidgets('Small phone can choose a story and open its tab',
      (tester) async {
    final controller = await openDemo(tester, size: const Size(320, 640));
    expect(find.byKey(const Key('demo.dinner')), findsNothing);
    await tap(tester, 'demo.menu');
    await tap(tester, 'story.dinnerPollOpen');
    expect(controller.state.scenario, PrototypeScenario.dinnerPollOpen);
    expect(controller.state.ui.selectedTab, 1);
    expect(tester.takeException(), isNull);
  });
  testWidgets('Today shows the scheduled time before and after a plan change',
      (tester) async {
    final controller = await openDemo(tester);
    controller.reset(PrototypeScenario.reassuranceAtSeven);
    await tester.pumpAndSettle();
    expect(find.text('Friday at 7:00 PM'), findsOneWidget);
    controller.draftPlanChange();
    controller.applyPlanChange();
    await tester.pumpAndSettle();
    expect(find.text('Friday at 7:30 PM'), findsOneWidget);
  });
  testWidgets(
      'Arabic guide, theme toggle and phone layout preserve the selected tab',
      (tester) async {
    final controller = await openDemo(tester, size: const Size(936, 680));
    await tap(tester, 'demo.theme');
    await tap(tester, 'demo.locale');
    expect(find.text('خطط لعشاء الجمعة'), findsOneWidget);
    await tap(tester, 'demo.shared');
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(controller.state.ui.selectedTab, 2);
    expect(find.byKey(const Key('compass.example.whereIsDad')), findsOneWidget);
    expect(Theme.of(tester.element(find.byType(NavigationBar))).brightness,
        Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('An unrelated question never produces Dad’s status',
      (tester) async {
    await openDemo(tester);
    await tap(tester, 'demo.shared');
    await tester.enterText(
        find.byKey(const Key('compass.composer.input')), 'How is Mom?');
    await tap(tester, 'compass.composer.send');
    expect(find.textContaining('This demo only has a sample update'),
        findsOneWidget);
    expect(find.text('Shared by Dad'), findsNothing);
  });
}
