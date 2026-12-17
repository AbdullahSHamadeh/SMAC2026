import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app/family_compass_app.dart';
import 'prototype/prototype_scenario_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final app = FamilyCompassApp(
    controller: PrototypeScenarioController(),
    guidedDemo: kIsWeb,
  );
  runApp(kIsWeb ? _BrowserStartup(child: app) : app);
}

/// Browser focus can arrive before the guide or its buttons have a size.
/// Let Flutter compute reading order only once the first frame is laid out.
class _BrowserStartup extends StatefulWidget {
  const _BrowserStartup({required this.child});
  final Widget child;
  @override
  State<_BrowserStartup> createState() => _BrowserStartupState();
}

class _BrowserStartupState extends State<_BrowserStartup> {
  bool ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => ready = true);
    });
  }

  @override
  Widget build(BuildContext context) =>
      ExcludeFocus(excluding: !ready, child: widget.child);
}
