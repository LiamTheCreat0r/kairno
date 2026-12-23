import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../day/day_controller.dart';
import '../day/french.dart';
import '../day/rules.dart';
import '../theme.dart';
import '../ui/kairno_icon.dart';
import '../ui/stair_border.dart';

/// Tout ce qu'on peut faire d'une habitude.
Future<void> showHabitSheet(
  BuildContext context,
  DayController day,
  Habit habit,
) => showModalBottomSheet(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  backgroundColor: KairnoColors.snow,
  shape: const StairBorder.panel(),
  clipBehavior: Clip.hardEdge,
  builder: (_) => Theme(
    data: paperTheme,
    child: ListenableBuilder(
      listenable: day,
      builder: (context, _) => _HabitSheet(
        day: day,
        // Retirée pendant que la feuille se ferme : on garde la dernière.
        habit: day.habit(habit.id) ?? habit,
        messenger: ScaffoldMessenger.of(context),
      ),
    ),
  ),
);

class _HabitSheet extends StatelessWidget {
  const _HabitSheet({
    required this.day,
    required this.habit,
    required this.messenger,
  });

  final DayController day;
  final Habit habit;
  final ScaffoldMessengerState messenger;

  void _archive(BuildContext context) {
    Navigator.of(context).pop();
    day.archive(habit);
    _announce('« ${habit.name} » est retirée.', () => day.restore(habit.id));
  }

  void _postpone(BuildContext context, DateTime from) {
    final to = from.add(const Duration(days: 1));
    Navigator.of(context).pop();
    day.moveTask(habit.id, to);
    _announce(
      '« ${habit.name} » passe au ${formatDate(to).toLowerCase()}.',
      () => day.moveTask(habit.id, from),
    );
  }

  void _announce(String text, VoidCallback undo) => messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        persist: false,
        action: SnackBarAction(label: 'Annuler', onPressed: undo),
      ),
    );

  @override
  Widget build(BuildContext context) {
    final onDay = habit.onDay;
    final when = onDay == null
        ? formatWeekdays(habit.weekdays)
        : formatDate(onDay);
    final reminder = habit.reminder;
    final walks =
        habit.type == HabitType.timer &&
        isPlanned(habit, day.date) &&
        !day.isResting &&
        !day.isDone(habit);
    final counts =
        habit.type == HabitType.count &&
        isPlanned(habit, day.date) &&
        !day.isResting;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              habit.name,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              reminder == null
                  ? when
                  : '$when, rappel à ${formatMinutes(reminder)}',
              style: const TextStyle(fontSize: 15, color: KairnoColors.deep),
            ),
            if (counts) ...[
              const SizedBox(height: 20),
              _Counter(day: day, habit: habit),
            ],
            const SizedBox(height: 24),
            FilledButton.tonal(
              onPressed: () {
                Navigator.of(context).pop();
                context.push('/habitude/${habit.id}');
              },
              child: const Text('Modifier'),
            ),
            const SizedBox(height: 4),
            if (walks)
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  day.toggle(habit);
                },
                child: const Text('C’est déjà fait'),
              ),
            if (day.hasTimer(habit))
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  day.stopTimer(habit);
                },
                child: const Text('Arrêter le minuteur'),
              ),
            if (onDay != null && !(onDay == day.date && day.isDone(habit)))
              TextButton(
                onPressed: () => _postpone(context, onDay),
                child: Text(
                  onDay == day.date
                      ? 'Reporter à demain'
                      : 'Reporter d’un jour',
                ),
              ),
            TextButton(
              onPressed: () => _archive(context),
              child: const Text('Retirer de ma liste'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.day, required this.habit});

  final DayController day;
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final value = day.valueOf(habit);
    final unit = habit.unit;
    return Row(
      children: [
        _Step(
          icon: KairnoIcons.minus,
          label: 'Retirer un',
          onTap: value == 0 ? null : () => day.count(habit, -1),
        ),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              '$value sur ${habit.target}${unit == null ? '' : ' $unit'}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        _Step(
          icon: KairnoIcons.plus,
          label: 'Ajouter un',
          onTap: day.isDone(habit) ? null : () => day.count(habit),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.label, required this.onTap});

  final KairnoIcons icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: onTap != null,
    label: label,
    child: Material(
      color: KairnoColors.soft,
      shape: const StairBorder(),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 52,
          child: Center(
            child: KairnoIcon(
              icon,
              color: onTap == null ? KairnoColors.mid : KairnoColors.ink,
            ),
          ),
        ),
      ),
    ),
  );
}
