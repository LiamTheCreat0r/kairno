import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../day/countdown.dart';
import '../day/day_controller.dart';
import '../day/french.dart';
import '../theme.dart';
import '../ui/kairno_icon.dart';
import '../ui/stair_border.dart';
import 'habit_sheet.dart';

/// Une habitude dans la liste. La case la tient, compte un de plus ou lance le
/// minuteur ; le reste de la ligne ouvre sa
/// feuille (compter, modifier, retirer).
class HabitRow extends StatelessWidget {
  const HabitRow({
    super.key,
    required this.day,
    required this.habit,
    required this.planned,
    required this.onWalk,
  });

  final DayController day;
  final Habit habit;

  /// Prévue aujourd'hui : elle a une case. Sinon, elle est seulement montrée.
  final bool planned;

  /// Ouvre le minuteur.
  final VoidCallback onWalk;

  /// Null pour une tâche des jours à venir : la section dit déjà tout.
  String? get _detail {
    final reminder = habit.reminder == null
        ? null
        : 'Rappel à ${formatMinutes(habit.reminder!)}';
    if (!planned) {
      return habit.onDay == null ? formatWeekdays(habit.weekdays) : reminder;
    }
    if (day.isDone(habit)) {
      final at = day.completedAt(habit);
      return at == null ? 'Fait' : 'Fait à ${formatTime(at)}';
    }
    if (day.isResting) return 'Au repos';
    if (habit.type != HabitType.count) return reminder ?? 'À faire';
    return '${day.valueOf(habit)} sur ${habit.target}';
  }

  void _tap() {
    if (habit.type == HabitType.timer && !day.isDone(habit)) return onWalk();
    final counts = habit.type == HabitType.count && !day.isDone(habit);
    counts ? day.count(habit) : day.toggle(habit);
    if (!day.isDone(habit)) return;
    // Plus marquée quand toute la journée est tenue.
    day.state.isComplete
        ? HapticFeedback.heavyImpact()
        : HapticFeedback.lightImpact();
  }

  static const _small = TextStyle(
    fontSize: 14,
    height: 1.3,
    color: KairnoColors.deep,
  );

  @override
  Widget build(BuildContext context) {
    // En très gros texte, le nom passe avant l'historique.
    final showsHistory = MediaQuery.textScalerOf(context).scale(10) <= 15;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(width: 2, color: KairnoColors.soft)),
      ),
      child: Row(
        children: [
          if (planned)
            _Box(day: day, habit: habit, onTap: day.isResting ? null : _tap),
          Expanded(
            child: Semantics(
              container: true,
              button: true,
              onTapHint: 'modifier',
              child: InkWell(
                onTap: () => showHabitSheet(context, day, habit),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              habit.name,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.25,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (planned && day.hasTimer(habit)) ...[
                              const SizedBox(height: 2),
                              Countdown(
                                day: day,
                                habit: habit,
                                builder: (_, left) => Text(
                                  '${day.isRunning(habit) ? 'En marche' : 'En pause'}'
                                  ', encore ${formatCountdown(left)}',
                                  style: _small,
                                ),
                              ),
                            ] else if (_detail case final detail?) ...[
                              const SizedBox(height: 2),
                              Text(detail, style: _small),
                            ],
                          ],
                        ),
                      ),
                      if (planned && habit.onDay == null && showsHistory) ...[
                        const SizedBox(width: 12),
                        _LastDays(day.lastDays(habit)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cochée d'un geste. Une habitude qui se compte y ajoute un à chaque appui.
class _Box extends StatelessWidget {
  const _Box({required this.day, required this.habit, required this.onTap});

  final DayController day;
  final Habit habit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final held = day.isDone(habit);
    final counts = habit.type == HabitType.count && !held;
    final walks = habit.type == HabitType.timer && !held;
    final going = walks && day.hasTimer(habit);
    return Semantics(
      container: true,
      checked: counts || walks ? null : held,
      button: counts || walks,
      enabled: onTap != null,
      label: counts
          ? 'Ajouter un : ${habit.name}'
          : going
          ? 'Voir le minuteur : ${habit.name}'
          : walks
          ? 'Lancer : ${habit.name}'
          : habit.name,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          // 32 px de case, 56 px pour le doigt.
          padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: held
                  ? KairnoColors.fire
                  : going
                  ? KairnoColors.ink
                  : KairnoColors.snow,
              shape: StairBorder.small(
                side: held || going
                    ? BorderSide.none
                    : BorderSide(
                        width: 2,
                        color: onTap == null
                            ? KairnoColors.soft
                            : KairnoColors.steel,
                      ),
              ),
            ),
            child: held
                ? const KairnoIcon(
                    KairnoIcons.check,
                    color: KairnoColors.ink,
                    size: 20,
                  )
                : counts || walks
                ? KairnoIcon(
                    counts ? KairnoIcons.plus : KairnoIcons.play,
                    color: going
                        ? KairnoColors.snow
                        : onTap == null
                        ? KairnoColors.soft
                        : KairnoColors.steel,
                    size: 16,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

/// Un carré par jour : orange tenu, clair manqué, foncé repos, vide pour
/// aujourd'hui, un point quand rien n'était prévu.
class _LastDays extends StatelessWidget {
  const _LastDays(this.marks);

  final List<DayMark> marks;

  @override
  Widget build(BuildContext context) {
    final held = marks.where((m) => m == DayMark.held).length;
    return Semantics(
      label: 'tenue $held fois en 7 jours',
      child: Row(
        spacing: 3,
        children: [
          for (final mark in marks)
            SizedBox.square(
              dimension: 11,
              child: switch (mark) {
                DayMark.held => const ColoredBox(color: KairnoColors.fire),
                DayMark.missed => const ColoredBox(color: KairnoColors.soft),
                DayMark.rest => const ColoredBox(color: KairnoColors.ink),
                DayMark.pending => DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(width: 2, color: KairnoColors.ink),
                  ),
                ),
                DayMark.unplanned => const Center(
                  child: SizedBox.square(
                    dimension: 3,
                    child: ColoredBox(color: KairnoColors.mid),
                  ),
                ),
              },
            ),
        ],
      ),
    );
  }
}
