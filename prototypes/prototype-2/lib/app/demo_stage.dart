import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../l10n/l10n.dart';
import '../prototype/prototype_scenario_controller.dart';
import '../prototype/prototype_scenario_state.dart';

/// A guide outside the app's own Navigator, so sheets stay inside the device.
/// Narrow screens use the same app surface with the demo menu in its header.
class DemoStage extends StatelessWidget {
  const DemoStage({
    super.key,
    required this.controller,
    required this.onStart,
    required this.toggleTheme,
    required this.toggleLocale,
    required this.child,
  });

  final PrototypeScenarioController controller;
  final ValueChanged<PrototypeScenario?> onStart;
  final VoidCallback toggleTheme;
  final VoidCallback toggleLocale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context);
    if (screen.size.width < 926 || screen.size.height < 580) return child;
    final width = math.min(434.0, screen.size.width * .414);
    final height = math.min(872.0, screen.size.height - 68);
    return Material(
      color: const Color(0xff082c30),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(.62, -.28),
            radius: .98,
            colors: [Color(0xff205d5c), Color(0xff0d393e), Color(0xff082429)],
          ),
        ),
        child: CustomPaint(
          painter: const _Routes(),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1184),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: SizedBox(
                          width: 470,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(vertical: 26),
                            child: ListenableBuilder(
                              listenable: controller,
                              builder: (context, _) => _Guide(
                                scenario: controller.state.scenario,
                                onStart: onStart,
                                toggleTheme: toggleTheme,
                                toggleLocale: toggleLocale,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: screen.size.width < 1020 ? 36 : 64),
                      Container(
                        width: width + 16,
                        height: height + 16,
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: const Color(0xff102327),
                          border: Border.all(color: const Color(0xff578281)),
                          borderRadius: BorderRadius.circular(42),
                          boxShadow: const [
                            BoxShadow(
                                color: Color(0x6300060f),
                                blurRadius: 64,
                                offset: Offset(6, 30))
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(34),
                          child: MediaQuery(
                            data: screen.copyWith(
                                size: Size(width, height),
                                padding: EdgeInsets.zero,
                                viewPadding: EdgeInsets.zero),
                            child: Semantics(
                                container: true,
                                explicitChildNodes: true,
                                child: child),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Guide extends StatelessWidget {
  const _Guide(
      {required this.scenario,
      required this.onStart,
      required this.toggleTheme,
      required this.toggleLocale});
  final PrototypeScenario scenario;
  final ValueChanged<PrototypeScenario?> onStart;
  final VoidCallback toggleTheme;
  final VoidCallback toggleLocale;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final dark = Theme.of(context).brightness == Brightness.dark;
    String tr(String en, String arabic) => ar ? arabic : en;
    final compact = MediaQuery.sizeOf(context).height < 760;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(children: [
          const BrandMark(size: 46),
          const SizedBox(width: 14),
          Flexible(
              child: Text(context.l10n.appName,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.5))),
        ]),
        SizedBox(height: compact ? 20 : 38),
        Text(
            tr('When can everyone make dinner?',
                'متى يناسب الجميع أن نتعشّى معًا؟'),
            style: TextStyle(
                fontWeight: FontWeight.w700,
                color: const Color(0xfff5fcf6),
                fontSize: compact ? 39 : 49,
                height: ar ? 1.36 : 1.08,
                letterSpacing: ar ? 0 : -1.75)),
        const SizedBox(height: 16),
        Text(
            tr('Turn a family chat into a plan. Check who’s on the way using only the updates they chose to share.',
                'حوّل محادثة العائلة إلى خطة، وتابع من في الطريق عبر التحديثات التي اختاروا مشاركتها.'),
            style: const TextStyle(
                color: Color(0xffc0d9d5), fontSize: 17, height: 1.5)),
        SizedBox(height: compact ? 20 : 32),
        _Story(
          key: const Key('demo.dinner'),
          icon: Icons.restaurant_rounded,
          label: tr('Plan Friday dinner', 'خطط لعشاء الجمعة'),
          detail: tr('Open the chat and turn Mom’s message into a poll.',
              'افتح الدردشة وحوّل رسالة الأم إلى تصويت.'),
          selected: scenario == PrototypeScenario.dinnerOpportunity ||
              scenario == PrototypeScenario.dinnerPollOpen,
          onPressed: () => onStart(PrototypeScenario.dinnerOpportunity),
        ),
        const SizedBox(height: 10),
        _Story(
          key: const Key('demo.shared'),
          icon: Icons.schedule_rounded,
          label: tr('Check Dad’s arrival time', 'تحقق من وقت وصول الأب'),
          detail: tr('Ask Compass and check when Dad shared his update.',
              'اسأل البوصلة وتحقق من وقت مشاركة التحديث.'),
          selected: scenario == PrototypeScenario.reassuranceAtSeven,
          onPressed: () => onStart(PrototypeScenario.reassuranceAtSeven),
        ),
        const SizedBox(height: 10),
        _Story(
          key: const Key('demo.private'),
          icon: Icons.lock_outline_rounded,
          label: tr('Try the same question without an update',
              'جرّب السؤال نفسه من دون تحديث'),
          detail: tr('See how Compass responds when it has no answer.',
              'شاهد كيف تجيب البوصلة عند غياب المعلومات.'),
          selected: scenario == PrototypeScenario.reassuranceUnknown,
          onPressed: () => onStart(PrototypeScenario.reassuranceUnknown),
        ),
        SizedBox(height: compact ? 14 : 24),
        Wrap(spacing: 4, runSpacing: 4, children: [
          _Tool(
              key: const Key('demo.reset'),
              icon: Icons.refresh_rounded,
              label: tr('Reset', 'إعادة الضبط'),
              onTap: () => onStart(null)),
          _Tool(
              key: const Key('demo.theme'),
              icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              label: dark ? tr('Light mode', 'فاتح') : tr('Dark mode', 'داكن'),
              onTap: toggleTheme),
          _Tool(
              key: const Key('demo.locale'),
              icon: Icons.translate_rounded,
              label: tr('العربية', 'English'),
              onTap: toggleLocale)
        ]),
        const SizedBox(height: 10),
        Text(
            tr('Interactive prototype with a fictional family. Selecting a story starts it over. No account, GPS or messages to real people.',
                'نموذج تفاعلي لعائلة افتراضية. اختيار قصة يعيدها إلى البداية. لا حسابات أو تتبع للموقع أو رسائل حقيقية.'),
            style: const TextStyle(
                fontSize: 13.5, height: 1.5, color: Color(0xffb6ceca)))
      ],
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool(
      {super.key,
      required this.icon,
      required this.label,
      required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => TextButton.icon(
        style: TextButton.styleFrom(
            foregroundColor: const Color(0xffdef6ed),
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 10)),
        onPressed: onTap,
        icon: Icon(icon, size: 19),
        label: Text(label),
      );
}

class _Story extends StatefulWidget {
  const _Story(
      {super.key,
      required this.icon,
      required this.label,
      required this.detail,
      required this.selected,
      required this.onPressed});
  final IconData icon;
  final String label, detail;
  final bool selected;
  final VoidCallback onPressed;
  @override
  State<_Story> createState() => _StoryState();
}

class _StoryState extends State<_Story> {
  bool hovered = false;
  bool focused = false;
  @override
  Widget build(BuildContext context) {
    final active = hovered || focused;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final selected = widget.selected;
    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: active
              ? const Color(0xff275852)
              : selected
                  ? const Color(0xff1c4b48)
                  : const Color(0x75112f35),
          border: Border.all(
              color: focused
                  ? Colors.white
                  : selected
                      ? const Color(0xff8fdec4)
                      : active
                          ? const Color(0xff7baea4)
                          : const Color(0xff426561),
              width: 1.25),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onHover: (v) => setState(() => hovered = v),
              onFocusChange: (v) => setState(() => focused = v),
              onTap: widget.onPressed,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                child: Row(children: [
                  Icon(widget.icon,
                      size: 24,
                      color: selected
                          ? const Color(0xffffc087)
                          : const Color(0xffafe6d1)),
                  const SizedBox(width: 16),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(widget.label,
                            style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                height: 1.32)),
                        const SizedBox(height: 3),
                        Text(widget.detail,
                            style: const TextStyle(
                                fontSize: 13.5,
                                color: Color(0xffc4dcd8),
                                height: 1.4)),
                      ])),
                  const SizedBox(width: 12),
                  AnimatedSlide(
                      offset: active
                          ? Offset(
                              Directionality.of(context) == TextDirection.ltr
                                  ? 0.15
                                  : -0.15,
                              0)
                          : Offset.zero,
                      duration: duration,
                      child: const Icon(Icons.arrow_forward_rounded,
                          size: 20, color: Color(0xffcce7db)))
                ]),
              ),
            )),
      ),
    );
  }
}

/// Faint compass rings behind the demo. They contain no app state.
class _Routes extends CustomPainter {
  const _Routes();
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * .736, size.height * .466);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color(0x1676daba);
    final radius = size.longestSide * .32;
    for (final fraction in [.69, .87, 1.03, 1.18]) {
      canvas.drawCircle(center, radius * fraction, paint);
    }
    for (int i = 0; i < 120; i++) {
      final p = Offset.fromDirection(math.pi * i / 60);
      canvas.drawLine(center + p * (radius * 1.03),
          center + p * (1.03 * radius - (i % 5 == 0 ? 13 : 5)), paint);
    }
    paint
      ..style = PaintingStyle.fill
      ..color = const Color(0x80f0bb84);
    for (final i in [.2, 2.7, 3.67, 5.21]) {
      canvas.drawCircle(
          center + Offset.fromDirection(i, radius * 1.18), 3.5, paint);
    }
  }

  @override
  bool shouldRepaint(_Routes oldDelegate) => false;
}
