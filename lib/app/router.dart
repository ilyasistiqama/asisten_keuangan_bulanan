import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../state/providers.dart';
import '../ui/actions.dart';
import '../ui/bottom_bar.dart';
import '../ui/responsive.dart';
import '../ui/screens/backup_screen.dart';
import '../ui/screens/destinations_screen.dart';
import '../ui/screens/envelope_detail_screen.dart';
import '../ui/screens/envelopes_screen.dart';
import '../ui/screens/history_screen.dart';
import '../ui/screens/home_screen.dart';
import '../ui/screens/payday_screen.dart';
import '../ui/screens/plan_screen.dart';
import '../ui/screens/reports_screen.dart';
import '../ui/screens/settings_screen.dart';

/// Tabs live in a [StatefulShellRoute]; detail screens open full-screen on the root navigator.
GoRouter createRouter() {
  final rootKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _TabShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (c, s) => const ResponsiveFrame(child: HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (c, s) => const ResponsiveFrame(child: HistoryScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reports',
                builder: (c, s) => const ResponsiveFrame(child: ReportsScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (c, s) => const ResponsiveFrame(child: SettingsScreen()),
                routes: [
                  GoRoute(
                    path: 'envelopes',
                    parentNavigatorKey: rootKey,
                    builder: (c, s) => const ResponsiveFrame(child: EnvelopesScreen()),
                  ),
                  GoRoute(
                    path: 'plan',
                    parentNavigatorKey: rootKey,
                    builder: (c, s) => const ResponsiveFrame(child: PlanScreen()),
                  ),
                  GoRoute(
                    path: 'destinations',
                    parentNavigatorKey: rootKey,
                    builder: (c, s) => const ResponsiveFrame(child: DestinationsScreen()),
                  ),
                  GoRoute(
                    path: 'backup',
                    parentNavigatorKey: rootKey,
                    builder: (c, s) => const ResponsiveFrame(child: BackupScreen()),
                  ),
                  GoRoute(
                    path: 'retention',
                    parentNavigatorKey: rootKey,
                    builder: (c, s) => const ResponsiveFrame(child: RetentionScreen()),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/payday',
        parentNavigatorKey: rootKey,
        builder: (c, s) => const ResponsiveFrame(child: PaydayScreen()),
      ),
      GoRoute(
        path: '/envelope/:id',
        parentNavigatorKey: rootKey,
        builder: (c, s) => ResponsiveFrame(child: EnvelopeDetailScreen(envelopeId: int.parse(s.pathParameters['id']!))),
      ),
    ],
  );
}

class _TabShell extends ConsumerWidget {
  const _TabShell({required this.shell});
  final StatefulNavigationShell shell;

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final home = await ref.read(homeDataProvider.future);
    if (!context.mounted) return;
    if (home.summary == null) {
      await startPayday(context);
    } else {
      await openExpenseForm(context, ref);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void select(int i) => shell.goBranch(i, initialLocation: i == shell.currentIndex);
    void record() => _record(context, ref);

    // Tablets, foldables and landscape phones: side rail instead of the bottom bar,
    // which frees vertical space and keeps navigation within thumb reach.
    if (isWideLayout(context)) {
      return Scaffold(
        body: Row(
          children: [
            AppNavigationRail(currentIndex: shell.currentIndex, onSelect: select, onRecord: record),
            Expanded(child: shell),
          ],
        ),
      );
    }

    return Scaffold(
      body: shell,
      floatingActionButton: RecordButton(onTap: record),
      floatingActionButtonLocation: const RecordButtonLocation(),
      bottomNavigationBar: AppBottomBar(currentIndex: shell.currentIndex, onSelect: select),
    );
  }
}
