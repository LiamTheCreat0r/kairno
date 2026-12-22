import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../day/day_controller.dart';
import '../day/french.dart';
import '../theme.dart';

/// Les habitudes. En lecture seule jusqu'à l'étape 3 (créer, modifier,
/// archiver).
class SacScreen extends ConsumerWidget {
  const SacScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(dayControllerProvider).habits;
    final colors = Theme.of(context).colorScheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + 16,
            bottom: 24,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Semantics(
                header: true,
                child: const Text(
                  'Sac',
                  style: TextStyle(
                    fontFamily: altitudeFont,
                    fontSize: 44,
                    height: 1.1,
                  ),
                ),
              ),
            ),
            Image.asset(
              'assets/images/sac.png',
              scale: 2,
              filterQuality: FilterQuality.none,
              excludeFromSemantics: true,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: const Text(
                      'Tes habitudes',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  for (final habit in habits) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            formatWeekdays(habit.weekdays),
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
