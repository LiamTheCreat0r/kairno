import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../theme.dart';
import '../ui/kairno_icon.dart';
import '../ui/stair_border.dart';
import 'altitude_text.dart';
import 'day_controller.dart';
import 'french.dart';
import 'rules.dart';

const _titleStyle = TextStyle(fontSize: 19, fontWeight: FontWeight.w600);
const _bodyStyle = TextStyle(
  fontSize: 16,
  height: 1.4,
  color: KairnoColors.soft,
);

/// Le panneau sous la montagne. Tous ses visages prennent la hauteur du plus
/// grand, pour que la scène ne soit jamais redimensionnée en pleine marche.
class DayPanel extends StatefulWidget {
  const DayPanel({super.key, required this.day});

  final DayController day;

  @override
  State<DayPanel> createState() => _DayPanelState();
}

class _DayPanelState extends State<DayPanel> {
  DayController get day => widget.day;

  late DayPhase _phase = day.phase;

  /// Faux tant que la journée était déjà remplie à l'ouverture de l'appli :
  /// on ne fête pas deux fois la même arrivée.
  late bool _walked = !day.state.isComplete;

  @override
  void initState() {
    super.initState();
    day.addListener(_feel);
  }

  @override
  void dispose() {
    day.removeListener(_feel);
    super.dispose();
  }

  /// Une vibration marquée à l'arrivée au bivouac.
  void _feel() {
    if (!day.state.isComplete) _walked = true;
    final arrived = day.phase == DayPhase.bivouac && _phase != DayPhase.bivouac;
    _phase = day.phase;
    if (!arrived || !_walked) return;
    _walked = false;
    HapticFeedback.heavyImpact();
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: day.phase.index,
      sizing: StackFit.passthrough,
      children: [
        for (final phase in DayPhase.values)
          switch (phase) {
            DayPhase.walking => _Walking(day: day),
            DayPhase.bivouac => _Bivouac(key: ValueKey(day.date), day: day),
            DayPhase.finished => _Finished(day: day),
            DayPhase.storm => _Storm(day: day),
          },
      ],
    );
  }
}

class _Walking extends StatelessWidget {
  const _Walking({required this.day});

  final DayController day;

  String get _title {
    final state = day.state;
    if (day.saveFailed) return 'Pas enregistré, réessaie';
    if (day.planned.isEmpty) return 'Rien de prévu aujourd’hui';
    if (state.isComplete) {
      return day.atCamp ? 'Tout est tenu' : 'Cap sur le bivouac';
    }
    return _remaining(state.remaining);
  }

  static String _remaining(int habits) =>
      'Encore ${habits * metersPerHabit} m avant la nuit';

  @override
  Widget build(BuildContext context) {
    final state = day.state;
    final planned = day.planned;
    final score = planned.isEmpty
        ? null
        : Text(
            '${state.doneCount}/${state.done.length}',
            semanticsLabel: '${state.doneCount} sur ${state.done.length}',
            style: const TextStyle(
              fontFamily: altitudeFont,
              fontSize: 20,
              color: KairnoColors.soft,
            ),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // Le plus long des titres réserve la hauteur.
              Visibility(
                visible: false,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: _TitleRow(
                  title: _remaining(planned.length),
                  trailing: score,
                ),
              ),
              _TitleRow(
                title: _title,
                trailing: day.atCamp
                    ? TextButton(
                        onPressed: day.backToCamp,
                        child: const Text('Revenir au feu'),
                      )
                    : score,
              ),
            ],
          ),
        ),
        if (planned.isEmpty)
          const Text(
            'Marche sans rien cocher. Ton altitude ne bouge pas.',
            style: _bodyStyle,
          ),
        for (final habit in planned) ...[
          const Divider(),
          _HabitRow(day: day, habit: habit),
        ],
      ],
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({required this.title, required this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          liveRegion: true,
          child: Text(title, style: _titleStyle),
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 12), trailing!],
    ],
  );
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({required this.day, required this.habit});

  final DayController day;
  final Habit habit;

  bool get _held => isHeld(habit, day.valueOf(habit));

  /// Toujours une deuxième ligne : la hauteur ne change pas en cochant.
  String get _detail {
    final at = day.completedAt(habit);
    if (_held) return at == null ? 'Fait' : 'Fait à ${formatTime(at)}';
    if (habit.type != HabitType.count) return 'À faire';
    final left = habit.target - day.valueOf(habit);
    final unit = habit.unit;
    return unit == null ? 'Encore $left' : 'Encore $left $unit';
  }

  void _do(VoidCallback gesture) {
    final before = _held;
    gesture();
    if (!before && _held) HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final held = _held;
    final value = day.valueOf(habit);
    return Row(
      children: [
        Expanded(
          child: MergeSemantics(
            child: Semantics(
              checked: held,
              child: InkWell(
                onTap: () => _do(() => day.toggle(habit)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      _CheckBox(held: held),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              habit.name,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.25,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              _detail,
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: KairnoColors.mid,
                              ),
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
        ),
        if (habit.type == HabitType.count) ...[
          const SizedBox(width: 8),
          Text(
            '$value/${habit.target}',
            semanticsLabel: '$value sur ${habit.target}',
            style: TextStyle(
              fontFamily: altitudeFont,
              fontSize: 20,
              color: held ? KairnoColors.soft : KairnoColors.snow,
            ),
          ),
          if (!held) ...[
            const SizedBox(width: 12),
            _PlusButton(
              label: 'Ajouter un à ${habit.name}',
              onTap: () => _do(() => day.count(habit)),
              onLongPress: value == 0 ? null : () => day.count(habit, -1),
            ),
          ],
        ],
      ],
    );
  }
}

class _CheckBox extends StatelessWidget {
  const _CheckBox({required this.held});

  final bool held;

  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    alignment: Alignment.center,
    decoration: ShapeDecoration(
      color: held ? KairnoColors.fire : KairnoColors.deep,
      shape: StairBorder.small(
        side: held
            ? BorderSide.none
            : const BorderSide(width: 3, color: KairnoColors.steel),
      ),
    ),
    child: held
        ? const KairnoIcon(KairnoIcons.check, color: KairnoColors.ink, size: 20)
        : null,
  );
}

/// Toucher ajoute un ; un appui long en retire un.
class _PlusButton extends StatelessWidget {
  const _PlusButton({
    required this.label,
    required this.onTap,
    required this.onLongPress,
  });

  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    onLongPressHint: 'retirer un',
    child: Material(
      color: KairnoColors.deep,
      shape: const StairBorder.small(),
      clipBehavior: Clip.hardEdge,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: const SizedBox.square(
          dimension: 44,
          child: Center(
            child: KairnoIcon(KairnoIcons.plus, color: KairnoColors.snow),
          ),
        ),
      ),
    ),
  );
}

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

  void _finish() {
    FocusScope.of(context).unfocus();
    widget.day.finish();
  }

  @override
  Widget build(BuildContext context) {
    final day = widget.day;
    final count = day.planned.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Text(
            '${capitalize(formatCount(count))} sur ${formatCount(count)}, '
            '${count * metersPerHabit} m de plus',
            style: _titleStyle,
          ),
        ),
        const SizedBox(height: 10),
        const ExcludeSemantics(
          child: Text('Un mot pour ton carnet, si tu veux', style: _bodyStyle),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: 'Un mot pour ton carnet, si tu veux',
          child: TextField(
            controller: _note,
            onChanged: day.write,
            minLines: 2,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 16, height: 1.4),
            decoration: const InputDecoration(
              filled: true,
              fillColor: KairnoColors.deep,
              contentPadding: EdgeInsets.fromLTRB(16, 12, 16, 12),
              border: _StairInputBorder(),
            ),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(onPressed: _finish, child: const Text('Finir la journée')),
        TextButton(
          onPressed: () {
            FocusScope.of(context).unfocus();
            day.correct();
          },
          child: const Text('Corriger une habitude'),
        ),
      ],
    );
  }
}

/// Un champ aux coins en escalier, souligné d'aucun trait.
class _StairInputBorder extends InputBorder {
  const _StairInputBorder({super.borderSide = BorderSide.none});

  static const _shape = StairBorder();

  @override
  bool get isOutline => true;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  _StairInputBorder copyWith({BorderSide? borderSide}) =>
      _StairInputBorder(borderSide: borderSide ?? this.borderSide);

  @override
  _StairInputBorder scale(double t) =>
      _StairInputBorder(borderSide: borderSide.scale(t));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _shape.getInnerPath(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _shape.getOuterPath(rect);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {}
}

class _Finished extends StatelessWidget {
  const _Finished({required this.day});

  final DayController day;

  @override
  Widget build(BuildContext context) {
    final note = day.note.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: const Text('La journée est posée', style: _titleStyle),
        ),
        const SizedBox(height: 10),
        const Text(
          'Repose-toi près du feu. Le sentier reprend demain matin.',
          style: _bodyStyle,
        ),
        if (note.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 14),
          Text(
            note,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
        ],
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: day.correct,
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            child: const Text('Corriger une habitude'),
          ),
        ),
      ],
    );
  }
}

/// L'annonce, en attendant l'écran complet de l'étape 5.
class _Storm extends StatelessWidget {
  const _Storm({required this.day});

  final DayController day;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 8),
      Semantics(
        liveRegion: true,
        child: const Text('La tempête est passée', style: _titleStyle),
      ),
      const SizedBox(height: 10),
      Text(
        'Tu repars de ton dernier bivouac, à '
        '${formatMeters(day.state.base)}\u00A0m. Rien de plus n’est perdu.',
        style: _bodyStyle,
      ),
      const SizedBox(height: 20),
      FilledButton(onPressed: day.setOut, child: const Text('Repartir')),
    ],
  );
}
