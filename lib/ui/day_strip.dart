import 'package:material_ui/material_ui.dart';

import '../day/french.dart';
import '../theme.dart';
import 'stair_border.dart';

/// Une rangée de jours à faire défiler, de [first] à deux semaines plus tard.
/// Un petit carré par tâche prévue.
class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.first,
    required this.selected,
    required this.tasksOn,
    required this.onSelect,
  });

  static const length = 14;

  final DateTime first;
  final DateTime selected;
  final int Function(DateTime date) tasksOn;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: 6,
      children: [
        for (var i = 0; i < length; i++)
          if (first.add(Duration(days: i)) case final date)
            _Day(
              date: date,
              tasks: tasksOn(date),
              selected: date == selected,
              onTap: () => onSelect(date),
            ),
      ],
    ),
  );
}

class _Day extends StatelessWidget {
  const _Day({
    required this.date,
    required this.tasks,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final int tasks;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? KairnoColors.snow : KairnoColors.ink;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: switch (tasks) {
        0 => formatDate(date),
        1 => '${formatDate(date)}, une tâche',
        _ => '${formatDate(date)}, ${formatCount(tasks)} tâches',
      },
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? KairnoColors.ink : KairnoColors.soft,
        shape: const StairBorder.small(),
        clipBehavior: Clip.hardEdge,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 6, 7),
              child: Column(
                children: [
                  Text(
                    formatShortWeekday(date),
                    style: TextStyle(fontSize: 13, height: 1.2, color: color),
                  ),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      fontFamily: altitudeFont,
                      fontSize: 21,
                      height: 1.25,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 5,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 3,
                      children: [
                        // Au-delà, les carrés ne tiendraient plus.
                        for (var i = 0; i < tasks && i < 4; i++)
                          SizedBox.square(
                            dimension: 5,
                            child: ColoredBox(color: color),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
