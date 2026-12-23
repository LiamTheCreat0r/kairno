import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../alerts/alerts.dart';
import '../data/database.dart';
import '../day/altitude_text.dart';
import '../day/day_controller.dart';
import '../day/french.dart';
import '../day/rules.dart';
import '../theme.dart';
import '../ui/day_segments.dart';
import '../ui/day_strip.dart';
import '../ui/kairno_icon.dart';
import '../ui/stair_border.dart';
import '../ui/stair_field.dart';
import '../update/update_row.dart';
import '../update/updater.dart';
import 'habit_row.dart';

/// L'accueil : la liste du jour, et celle des jours à venir. La montagne n'y est
/// qu'un rappel.
class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.day,
    required this.alerts,
    this.updater,
  });

  final DayController day;
  final Alerts alerts;

  /// Null quand l'appli ne se met pas à jour seule.
  final Updater? updater;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  /// Le jour montré. Null pour aujourd'hui.
  DateTime? _selected;

  void _select(DateTime date) =>
      setState(() => _selected = date == widget.day.date ? null : date);

  Future<void> _add(DateTime date) async {
    final added = await context.push<DateTime>('/habitude', extra: date);
    if (added != null && mounted) _select(added);
  }

  /// Lance le minuteur, ou le retrouve, et passe à la montagne.
  void _walk(Habit habit) {
    if (!widget.day.hasTimer(habit)) {
      widget.day.startTimer(habit);
      HapticFeedback.lightImpact();
      // Sans attendre la réponse : la marche est déjà partie.
      widget.alerts.ask();
    }
    context.go('/montagne');
  }

  @override
  Widget build(BuildContext context) {
    final day = widget.day;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: ListenableBuilder(
          listenable: day,
          builder: (context, _) {
            // Le jour choisi a pu arriver, ou passer, entre-temps.
            final selected = _selected;
            final later = selected != null && selected.isAfter(day.date);
            final date = later ? selected : day.date;
            return ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 20,
                20,
                24,
              ),
              children: [
                _Header(day: day, date: date),
                const SizedBox(height: 20),
                DayStrip(
                  first: day.date,
                  selected: date,
                  tasksOn: day.tasksOn,
                  onSelect: _select,
                ),
                if (widget.updater case final updater? when !later)
                  UpdateRow(updater: updater),
                const SizedBox(height: 28),
                ...later ? _later(date) : _today(),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _today() {
    final day = widget.day;
    final planned = day.planned;
    final habits = planned.where((h) => h.onDay == null);
    final tasks = planned.where((h) => h.onDay != null);
    final others = day.habits.where((h) => !planned.contains(h));
    return [
      if (planned.isEmpty) _NothingPlanned(empty: day.habits.isEmpty),
      if (habits.isNotEmpty) ...[
        const _SectionTitle('Tes habitudes', side: '7 derniers jours'),
        ..._rows(habits, planned: true),
      ],
      if (tasks.isNotEmpty) ...[
        if (habits.isNotEmpty) const SizedBox(height: 28),
        const _SectionTitle('Juste aujourd’hui'),
        ..._rows(tasks, planned: true),
      ],
      if (day.state.isComplete) _Bivouac(key: ValueKey(day.date), day: day),
      const SizedBox(height: 20),
      _Add(onTap: () => _add(day.date)),
      const SizedBox(height: 8),
      _Rest(day: day),
      if (others.isNotEmpty) ...[
        const SizedBox(height: 20),
        const _SectionTitle('Pas prévues aujourd’hui'),
        ..._rows(others, planned: false),
      ],
      if (!kReleaseMode)
        // Pour essayer l'appli sans attendre 4 h.
        TextButton(
          onPressed: day.skipToTomorrow,
          child: const Text('Test : jour suivant'),
        ),
    ];
  }

  /// Un jour à venir : on prévoit, on ne coche pas encore.
  List<Widget> _later(DateTime date) {
    final planned = widget.day.plannedOn(date);
    final habits = planned.where((h) => h.onDay == null);
    final tasks = planned.where((h) => h.onDay != null);
    return [
      const _SectionTitle('Juste ce jour-là'),
      if (tasks.isEmpty)
        const Padding(
          padding: EdgeInsets.only(top: 14),
          child: Text(
            'Un rendez-vous, une course, un appel ? Tu le retrouveras ici '
            'le jour venu.',
            style: TextStyle(
              fontSize: 16,
              height: 1.4,
              color: KairnoColors.deep,
            ),
          ),
        )
      else
        ..._rows(tasks, planned: false),
      const SizedBox(height: 20),
      _Add(onTap: () => _add(date)),
      if (habits.isNotEmpty) ...[
        const SizedBox(height: 28),
        const _SectionTitle('Tes habitudes'),
        ..._rows(habits, planned: false),
      ],
    ];
  }

  Iterable<Widget> _rows(Iterable<Habit> habits, {required bool planned}) =>
      habits.map(
        (habit) => HabitRow(
          key: ValueKey(habit.id),
          day: widget.day,
          habit: habit,
          planned: planned,
          onWalk: () => _walk(habit),
        ),
      );
}

class _Header extends StatelessWidget {
  const _Header({required this.day, required this.date});

  final DayController day;

  /// Aujourd'hui, ou un jour à venir.
  final DateTime date;

  bool get _later => date != day.date;

  String get _date {
    return date.difference(day.date).inDays == 1
        ? 'Demain, ${formatDate(date, weekday: false)}'
        : formatDate(date);
  }

  String get _title {
    if (_later) {
      return switch (day.plannedOn(date).length) {
        0 => 'Libre',
        1 => '1 prévue',
        final count => '$count prévues',
      };
    }
    final state = day.state;
    if (state.isResting) return 'Repos';
    if (state.done.isEmpty) return 'Libre';
    return '${state.doneCount} sur ${state.done.length}';
  }

  @override
  Widget build(BuildContext context) {
    final state = day.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _date,
                    style: const TextStyle(
                      fontSize: 15,
                      color: KairnoColors.deep,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _title,
                      style: const TextStyle(
                        fontFamily: altitudeFont,
                        fontSize: 40,
                        height: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _Altitude(meters: state.altitude),
          ],
        ),
        if (!_later) ...[
          const SizedBox(height: 14),
          DaySegments(done: state.doneCount, total: state.done.length),
        ],
        if (day.saveFailed) ...[
          const SizedBox(height: 14),
          const Text(
            'Ton dernier geste n’a pas été enregistré. Réessaie.',
            style: TextStyle(fontSize: 15, color: KairnoColors.ember),
          ),
        ],
      ],
    );
  }
}

/// Le rappel de la montagne : l'altitude, et le chemin pour y aller.
class _Altitude extends StatelessWidget {
  const _Altitude({required this.meters});

  final int meters;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: 'Voir la montagne, $meters mètres',
    excludeSemantics: true,
    child: Material(
      color: KairnoColors.ink,
      shape: const StairBorder(),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: () => context.go('/montagne'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const KairnoIcon(
                KairnoIcons.mountain,
                color: KairnoColors.fire,
                size: 22,
              ),
              const SizedBox(width: 8),
              Text(
                '${formatMeters(meters)} m',
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.4),
                style: const TextStyle(
                  fontFamily: altitudeFont,
                  fontSize: 19,
                  color: KairnoColors.snow,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.side});

  final String text;
  final String? side;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          Semantics(
            header: true,
            child: Text(
              text,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
          ),
          if (side case final side?)
            ExcludeSemantics(
              child: Text(
                side,
                style: const TextStyle(fontSize: 14, color: KairnoColors.deep),
              ),
            ),
          // Étire la ligne sur toute la largeur.
          const SizedBox(width: double.infinity),
        ],
      ),
      const SizedBox(height: 10),
      const Divider(),
    ],
  );
}

class _NothingPlanned extends StatelessWidget {
  const _NothingPlanned({required this.empty});

  /// Aucune habitude du tout.
  final bool empty;

  @override
  Widget build(BuildContext context) => Text(
    empty
        ? 'Ajoute une première habitude, même toute petite.'
        : 'Rien de prévu aujourd’hui. Profites-en.',
    style: const TextStyle(fontSize: 16, height: 1.4, color: KairnoColors.deep),
  );
}

/// Tout est tenu : un mot pour le carnet, si on veut.
class _Bivouac extends StatefulWidget {
  const _Bivouac({super.key, required this.day});

  final DayController day;

  @override
  State<_Bivouac> createState() => _BivouacState();
}

class _BivouacState extends State<_Bivouac> {
  late final _note = TextEditingController(text: widget.day.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.day.planned.length;
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              'Bivouac atteint, ${count * metersPerHabit} m de plus',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 10),
          StairField(
            label: 'Un mot pour ton carnet',
            hint: 'Un mot pour ton carnet, si tu veux',
            controller: _note,
            onChanged: widget.day.write,
            lines: 2,
          ),
        ],
      ),
    );
  }
}

class _Add extends StatelessWidget {
  const _Add({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.tonal(
    onPressed: onTap,
    child: const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        KairnoIcon(KairnoIcons.plus, color: KairnoColors.snow, size: 18),
        SizedBox(width: 12),
        Flexible(child: Text('Ajouter une tâche')),
      ],
    ),
  );
}

/// Le jour de repos de la semaine.
class _Rest extends StatelessWidget {
  const _Rest({required this.day});

  final DayController day;

  static const _style = TextStyle(fontSize: 16, height: 1.4);

  @override
  Widget build(BuildContext context) {
    if (day.isResting) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          const Text(
            'Jour de repos. Rien à cocher, tu gardes ton altitude et tu '
            'repars demain.',
            style: _style,
          ),
          const SizedBox(height: 12),
          FilledButton.tonal(
            onPressed: day.walkAnyway,
            child: const Text('Marcher quand même'),
          ),
        ],
      );
    }
    // Rien à reposer quand tout est fait ou que rien n'est prévu.
    if (day.state.isComplete || day.planned.isEmpty) {
      return const SizedBox.shrink();
    }
    final available = day.hasRest;
    return MergeSemantics(
      child: Semantics(
        button: available,
        child: InkWell(
          onTap: available ? day.rest : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                const KairnoIcon(KairnoIcons.tent, color: KairnoColors.ink),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Jour de repos cette semaine', style: _style),
                ),
                const SizedBox(width: 8),
                Text(
                  available ? '1 dispo' : 'déjà pris',
                  style: _style.copyWith(
                    fontWeight: available ? FontWeight.w600 : null,
                  ),
                ),
                if (available) ...[
                  const SizedBox(width: 8),
                  const KairnoIcon(
                    KairnoIcons.next,
                    color: KairnoColors.ink,
                    size: 20,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
