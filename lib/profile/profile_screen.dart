import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../alerts/alerts.dart';
import '../day/altitude_text.dart';
import '../day/day_controller.dart';
import '../day/french.dart';
import '../theme.dart';
import '../ui/kairno_icon.dart';
import '../ui/stair_border.dart';
import '../ui/stair_field.dart';

/// Qui marche, et depuis quand. Pas de compte : tout reste sur le téléphone.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.day, required this.alerts});

  final DayController day;
  final Alerts alerts;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final _name = TextEditingController(text: widget.day.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Le téléphone ne pose la question qu'une fois : ensuite, seuls ses réglages
  /// peuvent changer la réponse.
  Future<void> _changeAlerts() async {
    final alerts = widget.alerts;
    if (alerts.allowed.value || !await alerts.ask()) {
      await alerts.openSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final day = widget.day;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: ListenableBuilder(
          listenable: day,
          builder: (context, _) => ListView(
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.paddingOf(context).top + 20,
              20,
              24,
            ),
            children: [
              _Header(day: day),
              const SizedBox(height: 28),
              const ExcludeSemantics(
                child: Text(
                  'Ton prénom',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 10),
              StairField(
                label: 'Ton prénom',
                hint: 'Comme tu veux',
                controller: _name,
                onChanged: day.rename,
                maxLength: 30,
                action: TextInputAction.done,
              ),
              if (day.saveFailed) ...[
                const SizedBox(height: 10),
                const Text(
                  'Ton dernier geste n’a pas été enregistré. Réessaie.',
                  style: TextStyle(fontSize: 15, color: KairnoColors.ember),
                ),
              ],
              const SizedBox(height: 28),
              const _SectionTitle('Depuis le départ'),
              _Total('Altitude', '${formatMeters(day.state.altitude)} m'),
              _Total('Jours en chemin', formatMeters(day.dayCount)),
              _Total('Tâches faites', formatMeters(day.heldCount)),
              const SizedBox(height: 28),
              const _SectionTitle('Réglages'),
              ValueListenableBuilder(
                valueListenable: widget.alerts.allowed,
                builder: (context, allowed, _) =>
                    _AlertsRow(allowed: allowed, onTap: _changeAlerts),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.day});

  final DayController day;

  @override
  Widget build(BuildContext context) {
    final name = day.name;
    return Row(
      children: [
        Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          decoration: const ShapeDecoration(
            color: KairnoColors.ink,
            shape: StairBorder(),
          ),
          child: name.isEmpty
              ? const KairnoIcon(
                  KairnoIcons.person,
                  color: KairnoColors.fire,
                  size: 34,
                )
              : ExcludeSemantics(
                  child: Text(
                    name.characters.first.toUpperCase(),
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(
                      fontFamily: altitudeFont,
                      fontSize: 38,
                      height: 1.1,
                      color: KairnoColors.fire,
                    ),
                  ),
                ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  name.isEmpty ? 'Profil' : name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.4),
                  style: const TextStyle(
                    fontFamily: altitudeFont,
                    fontSize: 32,
                    height: 1.1,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'En chemin depuis le '
                '${formatDate(day.startedOn, weekday: false)}',
                style: const TextStyle(fontSize: 15, color: KairnoColors.deep),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(
          text,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
        ),
      ),
      const SizedBox(height: 10),
      const Divider(),
    ],
  );
}

const _style = TextStyle(fontSize: 16, height: 1.4);

class _Total extends StatelessWidget {
  const _Total(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(width: 2, color: KairnoColors.soft)),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: _style)),
          const SizedBox(width: 12),
          Text(
            value,
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.4),
            style: const TextStyle(fontFamily: altitudeFont, fontSize: 22),
          ),
        ],
      ),
    ),
  );
}

class _AlertsRow extends StatelessWidget {
  const _AlertsRow({required this.allowed, required this.onTap});

  final bool allowed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              const Expanded(child: Text('Notifications', style: _style)),
              const SizedBox(width: 8),
              Text(
                allowed ? 'autorisées' : 'coupées',
                style: _style.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              const KairnoIcon(
                KairnoIcons.next,
                color: KairnoColors.ink,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
