import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../l10n/l10n.dart';
import '../prototype/prototype_scenario_controller.dart';
import '../prototype/prototype_scenario_state.dart';
import 'demo_stage.dart';
import 'family_compass_shell.dart';

class FamilyCompassApp extends StatefulWidget {
  const FamilyCompassApp({
    super.key,
    required this.controller,
    this.initialLocale = const Locale('en'),
    this.initialThemeMode = ThemeMode.light,
    this.startInOnboarding = false,
    this.guidedDemo = false,
  });

  final PrototypeScenarioController controller;
  final Locale initialLocale;
  final ThemeMode initialThemeMode;
  final bool startInOnboarding;
  final bool guidedDemo;

  @override
  State<FamilyCompassApp> createState() => _FamilyCompassAppState();
}

class _FamilyCompassAppState extends State<FamilyCompassApp> {
  final _navigator = GlobalKey<NavigatorState>();
  late Locale _locale;
  late ThemeMode _themeMode;
  late bool _showOnboarding;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale;
    _themeMode = widget.initialThemeMode;
    _showOnboarding = widget.startInOnboarding;
  }

  void _start(PrototypeScenario? scenario) {
    _navigator.currentState?.popUntil((route) => route.isFirst);
    if (_showOnboarding) setState(() => _showOnboarding = false);
    widget.controller.startStory(scenario);
  }

  void _toggleLanguage() {
    setState(() {
      _locale = Locale(_locale.languageCode == 'ar' ? 'en' : 'ar');
    });
  }

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigator,
      builder: widget.guidedDemo
          ? (context, child) => DemoStage(
                controller: widget.controller,
                onStart: _start,
                toggleTheme: _toggleTheme,
                toggleLocale: _toggleLanguage,
                child: child!,
              )
          : null,
      title: 'Family Compass',
      theme: FamilyCompassTheme.light,
      darkTheme: FamilyCompassTheme.dark,
      themeMode: _themeMode,
      locale: _locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: _showOnboarding
          ? OnboardingScreen(
              onComplete: () => setState(() => _showOnboarding = false),
            )
          : FamilyCompassShell(
              controller: widget.controller,
              onToggleLanguage: _toggleLanguage,
              onToggleTheme: _toggleTheme,
              onPreviewOnboarding: () {
                setState(() => _showOnboarding = true);
              },
            ),
    );
  }
}
