import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../day/altitude_text.dart';
import '../day/day_controller.dart';
import '../day/french.dart';
import '../day/rules.dart';
import '../theme.dart';
import '../ui/kairno_icon.dart';
import '../ui/stair_border.dart';

/// Le chemin parcouru. Le relief est encore une image : l'étape 6 le dessinera
/// à partir des vraies journées.
class CarnetScreen extends StatelessWidget {
  const CarnetScreen({super.key, required this.day});

  final DayController day;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: ListenableBuilder(
          listenable: day,
          builder: (context, _) {
            final history = day.history;
            return ListView.builder(
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top + 20,
                bottom: 24,
              ),
              itemCount: history.length + 1,
              itemBuilder: (context, i) => i == 0
                  ? _Summary(day: day, history: history)
                  : _DayRow(history[i - 1].day, history[i - 1].altitude),
            );
          },
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.day, required this.history});

  final DayController day;
  final List<({Day day, int altitude})> history;

  int _count(DayStatus status) =>
      history.where((h) => h.day.status == status).length;

  @override
  Widget build(BuildContext context) {
    const side = EdgeInsets.symmetric(horizontal: 20);
    final start = formatDate(day.startedOn, weekday: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: side,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                history.isEmpty ? 'Aujourd’hui' : 'Depuis le $start',
                style: const TextStyle(fontSize: 15, color: KairnoColors.deep),
              ),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  text: '+${formatMeters(day.climbed)}',
                  children: const [
                    TextSpan(text: ' m', style: TextStyle(fontSize: 22)),
                  ],
                ),
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.4),
                semanticsLabel: '${day.climbed} mètres de plus',
                style: const TextStyle(
                  fontFamily: altitudeFont,
                  fontSize: 44,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
        Image.asset(
          'assets/images/relief.png',
          height: 225,
          fit: BoxFit.cover,
          alignment: Alignment.bottomRight,
          filterQuality: FilterQuality.none,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: 20),
        Padding(
          padding: side,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Total(_count(DayStatus.bivouac), 'bivouac'),
              _Total(_count(DayStatus.refuge), 'refuge'),
              _Total(_count(DayStatus.halt), 'halte'),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Padding(
          padding: side,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: const Text(
                  'Derniers jours',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 10),
              const Divider(),
              if (history.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: Text(
                    'Ta première journée s’écrira ici demain matin.',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      color: KairnoColors.deep,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.count, this.name);

  final int count;
  final String name;

  @override
  Widget build(BuildContext context) => Expanded(
    child: MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: const TextStyle(
              fontFamily: altitudeFont,
              fontSize: 36,
              height: 1.1,
            ),
          ),
          Text(
            count > 1 ? '${name}s' : name,
            style: const TextStyle(fontSize: 15, color: KairnoColors.deep),
          ),
        ],
      ),
    ),
  );
}

class _DayRow extends StatelessWidget {
  const _DayRow(this.day, this.altitude);

  final Day day;
  final int altitude;

  String get _detail {
    final note = day.note?.trim() ?? '';
    if (note.isNotEmpty) return note;
    final held = day.meters ~/ metersPerHabit;
    final habits = held > 1 ? 'habitudes tenues' : 'habitude tenue';
    return switch (day.status) {
      DayStatus.bivouac => 'Tout est tenu.',
      DayStatus.refuge => 'Refuge, jour de repos.',
      DayStatus.neutral => 'Rien de prévu.',
      _ =>
        held == 0
            ? 'Halte, sans bouger.'
            : 'Halte, ${formatCount(held)} $habits.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final (icon, back, front) = switch (day.status) {
      DayStatus.bivouac => (
        KairnoIcons.check,
        KairnoColors.fire,
        KairnoColors.ink,
      ),
      DayStatus.refuge => (
        KairnoIcons.tent,
        KairnoColors.ink,
        KairnoColors.snow,
      ),
      _ => (KairnoIcons.cairn, KairnoColors.soft, KairnoColors.ink),
    };
    return MergeSemantics(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(width: 2, color: KairnoColors.soft),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: back,
                shape: const StairBorder.small(),
              ),
              child: KairnoIcon(icon, color: front, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatDate(day.date),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: KairnoColors.deep,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${formatMeters(altitude)} m',
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.4),
              style: const TextStyle(fontFamily: altitudeFont, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}
