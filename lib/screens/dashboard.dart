import 'package:apidash_design_system/apidash_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:apidash/providers/providers.dart';
import 'package:apidash/widgets/widgets.dart';
import 'package:apidash/consts.dart';
import 'package:apidash/dashbot/dashbot.dart';
import 'common_widgets/common_widgets.dart';
import 'envvar/environment_page.dart';
import 'home_page/home_page.dart';
import 'history/history_page.dart';
import 'settings_page.dart';
import 'terminal/terminal_page.dart';

class Dashboard extends ConsumerWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final railIdx = ref.watch(navRailIndexStateProvider);
    final isDashBotEnabled = ref.watch(
      settingsProvider.select((value) => value.isDashBotEnabled),
    );
    final isDashBotActive = ref.watch(
      dashbotWindowNotifierProvider.select((value) => value.isActive),
    );
    final isDashBotPopped = ref.watch(
      dashbotWindowNotifierProvider.select((value) => value.isPopped),
    );

    Widget railItem({
      required String label,
      required bool isSelected,
      required VoidCallback onPressed,
      required IconData icon,
      required IconData selectedIcon,
      bool showBadge = false,
    }) {
      final theme = Theme.of(context);
      final paddedIcon = Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(
          isSelected ? selectedIcon : icon,
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.onSurfaceVariant,
        ),
      );

      return Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: Semantics(
          button: true,
          selected: isSelected,
          child: InkWell(
            onTap: onPressed,
            mouseCursor: SystemMouseCursors.click,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 64),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  showBadge ? Badge(child: paddedIcon) : paddedIcon,
                  Text(label, style: theme.textTheme.labelSmall),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: <Widget>[
            Column(
              children: [
                SizedBox(height: kIsMacOS ? 32.0 : 16.0),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    railItem(
                      label: kLabelRequests,
                      isSelected: railIdx == 0,
                      onPressed: () {
                        ref.read(navRailIndexStateProvider.notifier).state = 0;
                      },
                      icon: Icons.auto_awesome_mosaic_outlined,
                      selectedIcon: Icons.auto_awesome_mosaic,
                    ),
                    kVSpacer10,
                    railItem(
                      label: kLabelVariables,
                      isSelected: railIdx == 1,
                      onPressed: () {
                        ref.read(navRailIndexStateProvider.notifier).state = 1;
                      },
                      icon: Icons.laptop_windows_outlined,
                      selectedIcon: Icons.laptop_windows,
                    ),
                    kVSpacer10,
                    railItem(
                      label: kLabelHistory,
                      isSelected: railIdx == 2,
                      onPressed: () {
                        ref.read(navRailIndexStateProvider.notifier).state = 2;
                      },
                      icon: Icons.history_outlined,
                      selectedIcon: Icons.history_rounded,
                    ),
                    kVSpacer10,
                    railItem(
                      label: kLabelLogs,
                      isSelected: railIdx == 3,
                      showBadge:
                          ref.watch(showTerminalBadgeProvider) && railIdx != 3,
                      onPressed: () {
                        ref.read(navRailIndexStateProvider.notifier).state = 3;
                        ref.read(showTerminalBadgeProvider.notifier).state =
                            false;
                      },
                      icon: Icons.terminal_outlined,
                      selectedIcon: Icons.terminal,
                    ),
                  ],
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: NavbarButton(
                          railIdx: railIdx,
                          selectedIcon: Icons.help,
                          icon: Icons.help_outline,
                          label: kLabelAbout,
                          showLabel: false,
                          isCompact: true,
                          onTap: () {
                            showAboutAppDialog(context);
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16.0),
                        child: NavbarButton(
                          railIdx: railIdx,
                          buttonIdx: 4,
                          selectedIcon: Icons.settings,
                          icon: Icons.settings_outlined,
                          label: kLabelSettings,
                          showLabel: false,
                          isCompact: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            VerticalDivider(
              thickness: 1,
              width: 1,
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
            ),
            Expanded(
              child: IndexedStack(
                alignment: AlignmentDirectional.topCenter,
                index: railIdx,
                children: const [
                  HomePage(),
                  EnvironmentPage(),
                  HistoryPage(),
                  TerminalPage(),
                  SettingsPage(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton:
          isDashBotEnabled && !isDashBotActive && isDashBotPopped
          ? FloatingActionButton(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              onPressed: () => showDashbotWindow(context, ref),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 6.0,
                  horizontal: 10,
                ),
                child: DashbotIcons.getDashbotIcon1(),
              ),
            )
          : null,
    );
  }
}
