// Run "flutter test tool/generate_previews.dart" from prototype-2 to render
// the README screenshots from the same widgets and fixtures as the demo.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:family_compass/app/family_compass_app.dart';
import 'package:family_compass/prototype/prototype_scenario_controller.dart';
import 'package:family_compass/prototype/prototype_scenario_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Render desktop and mobile examples', (tester) async {
    final controller = PrototypeScenarioController();
    addTearDown(controller.dispose);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() async {
      for (final entry in {
        'DM Sans': 'assets/fonts/DMSans.ttf',
        'Noto Sans Arabic': 'assets/fonts/NotoSansArabic.ttf',
        'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
      }.entries) {
        await (FontLoader(entry.key)..addFont(rootBundle.load(entry.value)))
            .load();
      }
    });
    final root = GlobalKey();
    Future<void> save(String name, {double scale = 2}) async {
      await tester.pumpAndSettle();
      final renderer =
          root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await renderer.toImage(pixelRatio: scale);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('../../docs/assets/$name.png')
            .writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    }

    Future<void> press(String id) async {
      final target = find.byKey(ValueKey(id));
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    tester.view.physicalSize = const Size(1312, 880);
    await tester.pumpWidget(RepaintBoundary(
        key: root,
        child: FamilyCompassApp(guidedDemo: true, controller: controller)));
    await save('guided-demo', scale: 1.5);
    tester.view.physicalSize = const Size(430, 932);
    await tester.pumpAndSettle();
    controller.startStory(PrototypeScenario.dinnerOpportunity);
    await tester.pumpAndSettle();
    for (final id in [
      'chat.turnIntoPlan',
      'chat.reviewPlan',
      'chat.sendPoll',
      'poll.fridayDinner.respond1930',
      'poll.fridayDinner.nudge',
      'poll.fridayDinner.confirm1930'
    ]) {
      await press(id);
    }
    await save('dinner');
    for (final private in [false, true]) {
      controller.startStory(private
          ? PrototypeScenario.reassuranceUnknown
          : PrototypeScenario.reassuranceAtSeven);
      await tester.pumpAndSettle();
      await press('compass.example.whereIsDad');
      await save(private ? 'private' : 'shared');
    }
    controller.reset(PrototypeScenario.dinnerOpportunity);
    await tester.pumpWidget(RepaintBoundary(
        key: root,
        child: FamilyCompassApp(
            key: const ValueKey('ar'),
            guidedDemo: true,
            controller: controller,
            initialLocale: const Locale('ar'),
            initialThemeMode: ThemeMode.dark)));
    await save('arabic');
    expect(tester.takeException(), isNull);
  });
}
