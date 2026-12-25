import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'alerts/alerts.dart';
import 'carnet/carnet_screen.dart';
import 'day/day_controller.dart';
import 'day/mountain_screen.dart';
import 'habit/habit_form.dart';
import 'profile/profile_screen.dart';
import 'scene/mountain_view.dart';
import 'shell.dart';
import 'today/today_screen.dart';
import 'update/updater.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final alerts = ref.watch(alertsProvider);
  final updater = ref.watch(updaterProvider);

  /// Un écran relié à la journée en cours.
  GoRoute screen(
    String path,
    Widget Function(DayController day, GoRouterState state) build,
  ) => GoRoute(
    path: path,
    builder: (_, state) => Consumer(
      builder: (_, ref, _) => build(ref.watch(dayControllerProvider), state),
    ),
  );

  StatefulShellBranch tab(
    String path,
    Widget Function(DayController day) build,
  ) => StatefulShellBranch(routes: [screen(path, (day, _) => build(day))]);

  final router = GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, tabs) => KairnoShell(tabs: tabs),
        branches: [
          tab(
            '/',
            (day) => TodayScreen(day: day, alerts: alerts, updater: updater),
          ),
          tab(
            '/montagne',
            (day) => MountainScreen(
              day: day,
              scene: MountainView(day: day),
              alerts: alerts,
            ),
          ),
          tab('/carnet', (day) => CarnetScreen(day: day)),
          tab('/profil', (day) => ProfileScreen(day: day, alerts: alerts)),
        ],
      ),
      // Par-dessus les onglets.
      screen(
        '/habitude',
        (day, state) => HabitForm(
          day: day,
          alerts: alerts,
          onDay: state.extra as DateTime?,
        ),
      ),
      screen(
        '/habitude/:id',
        (day, state) => HabitForm(
          day: day,
          alerts: alerts,
          habit: day.habit(int.parse(state.pathParameters['id']!)),
        ),
      ),
    ],
  );
  alerts.onOpen(
    (kind) => router.go(switch (kind) {
      AlertKind.reminder => '/',
      AlertKind.timer => '/montagne',
    }),
  );
  ref.onDispose(router.dispose);
  return router;
});
