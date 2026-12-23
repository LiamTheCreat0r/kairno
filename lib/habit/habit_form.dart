import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../alerts/alerts.dart';
import '../data/database.dart';
import '../day/day_controller.dart';
import '../day/french.dart';
import '../day/rules.dart';
import '../theme.dart';
import '../ui/day_strip.dart';
import '../ui/kairno_icon.dart';
import '../ui/stair_border.dart';
import '../ui/stair_field.dart';
import '../ui/stair_switch.dart';

/// Créer ou modifier une habitude, ou une tâche à faire une seule fois. Un nom
/// suffit : le reste a déjà une réponse.
class HabitForm extends StatefulWidget {
  const HabitForm({
    super.key,
    required this.day,
    required this.alerts,
    this.habit,
    this.onDay,
  });

  final DayController day;
  final Alerts alerts;

  /// Null pour une nouvelle habitude.
  final Habit? habit;

  /// Jour proposé pour une nouvelle tâche. Aujourd'hui par défaut.
  final DateTime? onDay;

  @override
  State<HabitForm> createState() => _HabitFormState();
}

class _HabitFormState extends State<HabitForm> {
  late final _habit = widget.habit;
  late final _name = TextEditingController(text: _habit?.name);
  late final _target = TextEditingController(
    text: _type == HabitType.check ? '10' : '${_habit!.target}',
  );
  late final _unit = TextEditingController(text: _habit?.unit);
  late var _type = _habit?.type ?? HabitType.check;
  late final _weekdays = {...?_habit?.weekdays};

  late var _once = _habit == null || _habit.onDay != null;
  late var _onDay = _habit?.onDay ?? widget.onDay ?? widget.day.date;

  late var _reminds = _habit?.reminder != null;
  late var _reminder = _habit?.reminder ?? 9 * 60;

  @override
  void initState() {
    super.initState();
    if (_habit == null) _weekdays.addAll([1, 2, 3, 4, 5, 6, 7]);
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _unit.dispose();
    super.dispose();
  }

  /// Ce qui empêche d'ajouter, à dire en clair.
  String? get _limit {
    final day = widget.day;
    if (_once) {
      return _habit?.onDay != _onDay && day.tasksOn(_onDay) >= maxTasks
          ? 'Trois tâches en plus des habitudes, c’est le maximum. Choisis un '
                'autre jour.'
          : null;
    }
    return _habit == null && day.isFull
        ? 'Cinq habitudes, c’est le maximum. Retires-en une pour en ajouter '
              'une autre.'
        : null;
  }

  /// Null tant qu'il manque quelque chose.
  HabitDraft? get _draft {
    final name = _name.text.trim();
    final target = int.tryParse(_target.text.trim()) ?? 0;
    if (name.isEmpty || _limit != null) return null;
    if (_once) {
      return (
        name: name,
        type: HabitType.check,
        target: 1,
        unit: null,
        weekdays: {..._weekdays},
        onDay: _onDay,
        reminder: _reminds ? _reminder : null,
      );
    }
    final checked = _type == HabitType.check;
    if (_weekdays.isEmpty || (!checked && target < 1)) return null;
    final unit = _unit.text.trim();
    return (
      name: name,
      type: _type,
      target: checked ? 1 : target,
      unit: _type == HabitType.count && unit.isNotEmpty ? unit : null,
      weekdays: {..._weekdays},
      onDay: null,
      reminder: _reminds ? _reminder : null,
    );
  }

  /// L'autorisation se demande quand elle sert, pas au premier lancement.
  Future<void> _toggleReminder(bool on) async {
    setState(() => _reminds = on);
    if (on) await widget.alerts.ask();
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _reminder ~/ 60, minute: _reminder % 60),
      initialEntryMode: TimePickerEntryMode.dialOnly,
      helpText: 'Me le rappeler à',
      cancelText: 'Annuler',
      confirmText: 'Choisir',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: Theme(data: paperTheme, child: child!),
      ),
    );
    if (time == null || !mounted) return;
    setState(() => _reminder = time.hour * 60 + time.minute);
  }

  void _save(HabitDraft draft) {
    final habit = _habit;
    habit == null
        ? widget.day.addHabit(draft)
        : widget.day.editHabit(habit, draft);
    Navigator.of(context).pop(draft.onDay);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: paperTheme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                    children: [
                      _title(context),
                      const _Label('Que veux-tu faire ?'),
                      StairField(
                        label: 'Nom',
                        hint: _once
                            ? 'Prendre rendez-vous'
                            : 'Étirements du soir',
                        controller: _name,
                        onChanged: (_) => setState(() {}),
                        autofocus: _habit == null,
                        maxLength: 60,
                        action: TextInputAction.done,
                      ),
                      if (_habit == null) ...[
                        const _Label('Quand ?'),
                        Row(
                          spacing: 8,
                          children: [
                            Expanded(
                              child: _Choice(
                                title: 'Une fois',
                                detail: 'un jour précis',
                                selected: _once,
                                onTap: () => setState(() => _once = true),
                              ),
                            ),
                            Expanded(
                              child: _Choice(
                                title: 'Régulièrement',
                                detail: 'une habitude',
                                selected: !_once,
                                onTap: () => setState(() => _once = false),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (_once) ...[
                        const _Label('Quel jour ?'),
                        DayStrip(
                          first: widget.day.date,
                          selected: _onDay,
                          tasksOn: widget.day.tasksOn,
                          onSelect: (date) => setState(() => _onDay = date),
                        ),
                      ] else ...[
                        const _Label('Quels jours ?'),
                        _days(),
                        const _Label('Comment la valider ?'),
                        Row(
                          spacing: 8,
                          children: [
                            Expanded(
                              child: _Choice(
                                title: 'Cocher',
                                detail: 'fait ou pas',
                                selected: _type == HabitType.check,
                                onTap: () =>
                                    setState(() => _type = HabitType.check),
                              ),
                            ),
                            Expanded(
                              child: _Choice(
                                title: 'Minuter',
                                detail: 'marche, lecture',
                                selected: _type == HabitType.timer,
                                onTap: () =>
                                    setState(() => _type = HabitType.timer),
                              ),
                            ),
                            Expanded(
                              child: _Choice(
                                title: 'Compter',
                                detail: 'pages, verres',
                                selected: _type == HabitType.count,
                                onTap: () =>
                                    setState(() => _type = HabitType.count),
                              ),
                            ),
                          ],
                        ),
                        if (_type == HabitType.timer) ...[
                          const _Label('Combien de minutes ?'),
                          StairField(
                            label: 'Combien de minutes',
                            controller: _target,
                            onChanged: (_) => setState(() {}),
                            number: true,
                            maxLength: 3,
                          ),
                        ],
                        if (_type == HabitType.count) ...[
                          const _Label('Combien par jour ?'),
                          Row(
                            spacing: 8,
                            children: [
                              Expanded(
                                flex: 2,
                                child: StairField(
                                  label: 'Combien par jour',
                                  controller: _target,
                                  onChanged: (_) => setState(() {}),
                                  number: true,
                                  maxLength: 4,
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: StairField(
                                  label: 'Unité',
                                  hint: 'pages',
                                  controller: _unit,
                                  maxLength: 20,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                      const _Label('Un rappel ?'),
                      _reminderRow(),
                      if (_limit case final limit?)
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Text(
                            limit,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.4,
                              color: KairnoColors.deep,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: FilledButton(
                    onPressed: switch (_draft) {
                      null => null,
                      final draft => () => _save(draft),
                    },
                    child: Text(_habit == null ? 'Ajouter' : 'Enregistrer'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _title(BuildContext context) => Row(
    children: [
      IconButton(
        onPressed: () => Navigator.of(context).pop(),
        tooltip: 'Retour',
        padding: EdgeInsets.zero,
        alignment: Alignment.centerLeft,
        icon: const KairnoIcon(KairnoIcons.back, color: KairnoColors.ink),
      ),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            _habit != null
                ? 'Modifier'
                : _once
                ? 'Nouvelle tâche'
                : 'Nouvelle habitude',
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.4),
            style: const TextStyle(fontFamily: altitudeFont, fontSize: 28),
          ),
        ),
      ),
    ],
  );

  Widget _reminderRow() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: _reminds
                ? Semantics(
                    button: true,
                    label: 'Heure du rappel',
                    child: InkWell(
                      onTap: _pickTime,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          formatMinutes(_reminder),
                          style: const TextStyle(
                            fontFamily: altitudeFont,
                            fontSize: 30,
                          ),
                        ),
                      ),
                    ),
                  )
                : const Text('Pas de rappel', style: TextStyle(fontSize: 17)),
          ),
          StairSwitch(
            label: 'Rappel',
            value: _reminds,
            onChanged: _toggleReminder,
          ),
        ],
      ),
      if (_reminds)
        ValueListenableBuilder(
          valueListenable: widget.alerts.allowed,
          builder: (context, allowed, _) => allowed
              ? const SizedBox.shrink()
              : TextButton(
                  onPressed: widget.alerts.openSettings,
                  child: const Text(
                    'Les notifications de Kairno sont coupées. Touche ici pour '
                    'les autoriser.',
                  ),
                ),
        ),
    ],
  );

  Widget _days() => Row(
    spacing: 6,
    children: [
      for (final (i, (letter, name)) in const [
        ('L', 'Lundi'), ('M', 'Mardi'), ('M', 'Mercredi'), ('J', 'Jeudi'), //
        ('V', 'Vendredi'), ('S', 'Samedi'), ('D', 'Dimanche'),
      ].indexed)
        Expanded(
          child: _Choice(
            title: letter,
            label: name,
            selected: _weekdays.contains(i + 1),
            onTap: () => setState(() {
              if (!_weekdays.remove(i + 1)) _weekdays.add(i + 1);
            }),
          ),
        ),
    ],
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 10),
    child: Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.title,
    this.detail,
    this.label,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String? detail;

  /// Lu à la place du titre.
  final String? label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? KairnoColors.snow : KairnoColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: label != null,
      onTap: label == null ? null : onTap,
      child: Material(
        color: selected ? KairnoColors.ink : KairnoColors.soft,
        shape: const StairBorder.small(),
        clipBehavior: Clip.hardEdge,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 4),
            child: Column(
              children: [
                Text(
                  title,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                if (detail case final detail?)
                  Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, height: 1.5, color: color),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
