import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import '../features/chat/chat_screen.dart';
import '../features/compass/compass_screen.dart';
import '../features/family/family_menu_screen.dart';
import '../features/today/today_screen.dart';
import '../features/together/together_screen.dart';
import '../l10n/l10n.dart';
import '../prototype/prototype_scenario_controller.dart';
import '../prototype/prototype_scenario_state.dart';

class FamilyCompassShell extends StatelessWidget {
  const FamilyCompassShell({
    super.key,
    required this.controller,
    required this.onToggleLanguage,
    required this.onToggleTheme,
    required this.onPreviewOnboarding,
  });

  final PrototypeScenarioController controller;
  final VoidCallback onToggleLanguage;
  final VoidCallback onToggleTheme;
  final VoidCallback onPreviewOnboarding;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final selected = controller.state.ui.selectedTab.clamp(0, 3);
        final ar = Localizations.localeOf(context).languageCode == 'ar';
        return LayoutBuilder(
          builder: (context, constraints) {
            final compactHeight =
                constraints.maxHeight < FamilyCompassBreakpoints.compactHeight;
            final useBottomNavigation = compactHeight ||
                constraints.maxWidth < FamilyCompassBreakpoints.compactWidth;
            final destinations = _destinations(context);
            final colors = FamilyCompassSemanticColors.of(context);
            final content = _TabEntrance(
                key: ValueKey(controller.revision),
                tab: selected,
                child: IndexedStack(
                  index: selected,
                  children: [
                    TodayScreen(
                      key: const PageStorageKey('screen.today'),
                      controller: controller,
                      onOpenChat: () => controller.selectTab(1),
                      onOpenCompass: () => controller.selectTab(2),
                      onOpenTogether: () => controller.selectTab(3),
                    ),
                    ChatScreen(
                      key: const PageStorageKey('screen.chat'),
                      controller: controller,
                    ),
                    CompassScreen(
                      key: const PageStorageKey('screen.compass'),
                      controller: controller,
                    ),
                    TogetherScreen(
                      key: const PageStorageKey('screen.together'),
                      controller: controller,
                    ),
                  ],
                ));

            return PageAtmosphere(
              child: Scaffold(
                backgroundColor: Colors.transparent,
                appBar: AppBar(
                  toolbarHeight: compactHeight ? 56 : 72,
                  titleSpacing: FamilyCompassSpacing.md,
                  title: Semantics(
                    button: true,
                    hint: ar ? 'اختر قصة تجريبية' : 'Choose a demo story',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      key: const Key('demo.menu'),
                      onTap: () => _showScenarioPicker(context),
                      onLongPress: () => _showScenarioPicker(context),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BrandMark(size: compactHeight ? 34 : 40),
                          const SizedBox(width: FamilyCompassSpacing.sm),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  context.l10n.appName,
                                  style: TextStyle(
                                      fontSize:
                                          constraints.maxWidth < 365 ? 17 : 20,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: ar ? 0 : -.5),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (!compactHeight)
                                  Text(
                                    ar ? 'قصص تجريبية' : 'Demo stories',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down_rounded,
                              size: 20),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    IconButton(
                      key: const Key('family.menu'),
                      tooltip: 'Family and profile',
                      onPressed: () => _openFamilyMenu(context),
                      icon: const MemberAvatar(
                        initials: 'AH',
                        memberId: 'abdullah',
                        radius: 18,
                      ),
                    ),
                    const SizedBox(width: FamilyCompassSpacing.xs),
                  ],
                ),
                body: useBottomNavigation
                    ? content
                    : Row(
                        children: [
                          NavigationRail(
                            selectedIndex: selected,
                            onDestinationSelected: controller.selectTab,
                            labelType: NavigationRailLabelType.all,
                            destinations: [
                              for (final destination in destinations)
                                NavigationRailDestination(
                                  icon: KeyedSubtree(
                                    key: destination.key,
                                    child: Icon(destination.icon),
                                  ),
                                  selectedIcon: Icon(destination.selectedIcon),
                                  label: Text(destination.label),
                                ),
                            ],
                          ),
                          VerticalDivider(
                            width: 1,
                            color: Theme.of(context)
                                .colorScheme
                                .outlineVariant
                                .withValues(alpha: 0.6),
                          ),
                          Expanded(child: content),
                        ],
                      ),
                bottomNavigationBar: useBottomNavigation
                    ? DecoratedBox(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          boxShadow: colors.barShadows,
                        ),
                        child: NavigationBar(
                          selectedIndex: selected,
                          onDestinationSelected: controller.selectTab,
                          destinations: [
                            for (final destination in destinations)
                              NavigationDestination(
                                key: destination.key,
                                icon: Icon(destination.icon),
                                selectedIcon: Icon(destination.selectedIcon),
                                label: destination.label,
                              ),
                          ],
                        ),
                      )
                    : null,
              ),
            );
          },
        );
      },
    );
  }

  List<_ShellDestination> _destinations(BuildContext context) => [
        _ShellDestination(
          key: const Key('nav.today'),
          label: context.l10n.tabToday,
          icon: Icons.wb_sunny_outlined,
          selectedIcon: Icons.wb_sunny_rounded,
        ),
        _ShellDestination(
          key: const Key('nav.chat'),
          label: context.l10n.tabChat,
          icon: Icons.chat_bubble_outline_rounded,
          selectedIcon: Icons.chat_bubble_rounded,
        ),
        _ShellDestination(
          key: const Key('nav.compass'),
          label: context.l10n.tabCompass,
          icon: Icons.auto_awesome_outlined,
          selectedIcon: Icons.auto_awesome_rounded,
        ),
        _ShellDestination(
          key: const Key('nav.together'),
          label: context.l10n.tabTogether,
          icon: Icons.diversity_3_outlined,
          selectedIcon: Icons.diversity_3_rounded,
        ),
      ];

  Future<void> _openFamilyMenu(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => FamilyMenuScreen(
          controller: controller,
          onToggleLanguage: onToggleLanguage,
          onToggleTheme: onToggleTheme,
          onPreviewOnboarding: onPreviewOnboarding,
        ),
      ),
    );
  }

  Future<void> _showScenarioPicker(BuildContext context) async {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final selection = await showModalBottomSheet<PrototypeScenario>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            FamilyCompassSpacing.md,
            0,
            FamilyCompassSpacing.md,
            FamilyCompassSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ar ? 'قصص تجريبية' : 'Demo stories',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: FamilyCompassSpacing.xs),
              Text(
                ar
                    ? 'اختر قصة لإعادة ضبط العرض مع عائلة افتراضية. لا يتم إرسال رسائل حقيقية أو تتبع الموقع.'
                    : 'Choose a story to restart with a fictional family. No messages are sent and no locations are tracked.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: FamilyCompassSpacing.md),
              for (final scenario in PrototypeScenario.values)
                Padding(
                  padding: const EdgeInsets.only(
                    bottom: FamilyCompassSpacing.xs,
                  ),
                  child: SoftCard(
                    padding: EdgeInsets.zero,
                    onTap: () => Navigator.pop(context, scenario),
                    child: ListTile(
                      leading: IconWell(
                        icon: _scenarioIcon(scenario),
                        size: 40,
                      ),
                      key: ValueKey('story.${scenario.name}'),
                      title: Text(_scenarioLabel(scenario, ar)),
                      trailing: scenario == controller.state.scenario
                          ? Icon(
                              Icons.check_circle_rounded,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (selection != null && context.mounted) controller.startStory(selection);
  }

  static String _scenarioLabel(PrototypeScenario scenario, bool ar) => ar
      ? switch (scenario) {
          PrototypeScenario.dinnerOpportunity => 'خطط لعشاء الجمعة',
          PrototypeScenario.dinnerPollOpen => 'صوّت على موعد العشاء',
          PrototypeScenario.reassuranceAtSeven => 'تحقق من وقت وصول الأب',
          PrototypeScenario.reassuranceUnknown => 'جرّب السؤال من دون تحديث',
          PrototypeScenario.todayEmpty => 'يوم بلا خطط',
          PrototypeScenario.offlineCached => 'معلومات محفوظة من دون اتصال',
          PrototypeScenario.aiUnavailable => 'البوصلة غير متاحة',
          PrototypeScenario.sharingPaused => 'إيقاف المشاركة مؤقتًا',
          PrototypeScenario.notificationDenied => 'الإشعارات غير مسموحة',
        }
      : switch (scenario) {
          PrototypeScenario.dinnerOpportunity => 'Plan Friday dinner',
          PrototypeScenario.dinnerPollOpen => 'Vote on a dinner time',
          PrototypeScenario.reassuranceAtSeven => 'Check Dad’s arrival time',
          PrototypeScenario.reassuranceUnknown =>
            'Try the same question without an update',
          PrototypeScenario.todayEmpty => 'A day without plans',
          PrototypeScenario.offlineCached => 'Offline with cached content',
          PrototypeScenario.aiUnavailable => 'Compass unavailable',
          PrototypeScenario.sharingPaused => 'Sharing paused',
          PrototypeScenario.notificationDenied => 'Notifications denied',
        };

  static IconData _scenarioIcon(PrototypeScenario scenario) =>
      switch (scenario) {
        PrototypeScenario.dinnerOpportunity => Icons.lightbulb_outline_rounded,
        PrototypeScenario.dinnerPollOpen => Icons.how_to_vote_outlined,
        PrototypeScenario.reassuranceAtSeven => Icons.schedule_rounded,
        PrototypeScenario.reassuranceUnknown => Icons.help_outline_rounded,
        PrototypeScenario.todayEmpty => Icons.inbox_outlined,
        PrototypeScenario.offlineCached => Icons.cloud_off_outlined,
        PrototypeScenario.aiUnavailable => Icons.auto_awesome_outlined,
        PrototypeScenario.sharingPaused => Icons.pause_circle_outline_rounded,
        PrototypeScenario.notificationDenied =>
          Icons.notifications_off_outlined,
      };
}

class _ShellDestination {
  const _ShellDestination({
    required this.key,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final Key key;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Animate only the visible surface. The IndexedStack remains mounted so
/// switching tabs does not clear drafts or scroll positions.
class _TabEntrance extends StatefulWidget {
  const _TabEntrance({super.key, required this.tab, required this.child});
  final int tab;
  final Widget child;
  @override
  State<_TabEntrance> createState() => _TabEntranceState();
}

class _TabEntranceState extends State<_TabEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
      vsync: this, value: 1, duration: const Duration(milliseconds: 230));
  late final Animation<double> _curve =
      _animation.drive(CurveTween(curve: Curves.easeOutCubic));
  @override
  void didUpdateWidget(_TabEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tab != oldWidget.tab &&
        !MediaQuery.disableAnimationsOf(context)) {
      _animation.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position:
          Tween(begin: const Offset(0, .022), end: Offset.zero).animate(_curve),
      child: FadeTransition(
          opacity: Tween(begin: .55, end: 1.0).animate(_curve),
          child: widget.child),
    );
  }
}
