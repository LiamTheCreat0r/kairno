import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'carnet/carnet_screen.dart';
import 'day/day_controller.dart';
import 'day/day_screen.dart';
import 'sac/sac_screen.dart';
import 'scene/mountain_view.dart';
import 'shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/montagne',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, tabs) => KairnoShell(tabs: tabs),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/montagne',
                builder: (_, _) => Consumer(
                  builder: (_, ref, _) {
                    final day = ref.watch(dayControllerProvider);
                    return DayScreen(
                      day: day,
                      scene: MountainView(day: day),
                    );
                  },
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/carnet', builder: (_, _) => const CarnetScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/sac', builder: (_, _) => const SacScreen()),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
