import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../day/altitude_text.dart';
import '../day/day_controller.dart';
import '../day/french.dart';
import '../day/rules.dart';
import '../theme.dart';
import '../ui/day_segments.dart';
import '../ui/kairno_icon.dart';
import '../ui/stair_border.dart';
import '../ui/stair_field.dart';
import 'habit_row.dart';

/// L'accueil : la liste du jour. La montagne n'y est qu'un rappel.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key, required this.day});

  final DayController day;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: ListenableBuilder(
          listenable: day,
          builder: (context, _) {
            final planned = day.planned;
            final others = [
              for (final habit in day.habits)
                if (!planned.contains(habit)) habit,
            ];
            return ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 20,
                20,
                24,
              ),
              children: [
                _Header(day: day),
                const SizedBox(height: 28),
                if (planned.isNotEmpty) ...[
                  const _SectionTitle(
                    'Tes habitudes',
                    side: '7 derniers jours',
                  ),
                  for (final habit in planned)
                    HabitRow(
                      key: ValueKey(habit.id),
                      day: day,
                      habit: habit,
                      planned: true,
                    ),
                ] else
                  _NothingPlanned(empty: day.habits.isEmpty),
                if (day.state.isComplete)
                  _Bivouac(key: ValueKey(day.date), day: day),
                if (others.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  const _SectionTitle('Pas prévues aujourd’hui'),
                  for (final habit in others)
                    HabitRow(
                      key: ValueKey(habit.id),
                      day: day,
                      habit: habit,
                      planned: false,
                    ),
                ],
                const SizedBox(height: 20),
                _AddHabit(day: day),
                const SizedBox(height: 8),
                _Rest(day: day),
                if (!kReleaseMode)
                  // Pour essayer l'appli sans attendre 4 h.
                  TextButton(
                    onPressed: day.skipToTomorrow,
                    child: const Text('Test : jour suivant'),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.day});

  final DayController day;

  String get _title {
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
                    formatDate(day.date),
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
        const SizedBox(height: 14),
        DaySegments(done: state.doneCount, total: state.done.length),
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

class _AddHabit extends StatelessWidget {
  const _AddHabit({required this.day});

  final DayController day;

  @override
  Widget build(BuildContext context) => day.isFull
      ? const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text(
            'Cinq habitudes, c’est le maximum. Retires-en une pour en ajouter '
            'une autre.',
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
              color: KairnoColors.deep,
            ),
          ),
        )
      : FilledButton.tonal(
          onPressed: () => context.push('/habitude'),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              KairnoIcon(KairnoIcons.plus, color: KairnoColors.snow, size: 18),
              SizedBox(width: 12),
              Flexible(child: Text('Ajouter une habitude')),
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
