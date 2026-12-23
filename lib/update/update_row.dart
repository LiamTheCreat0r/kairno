import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../ui/kairno_icon.dart';
import 'updater.dart';

/// Une ligne discrète de l'accueil. Rien du tout quand l'appli est à jour.
class UpdateRow extends StatelessWidget {
  const UpdateRow({super.key, required this.updater});

  final Updater updater;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: updater,
    builder: (context, _) {
      final (text, action) = switch (updater.step) {
        UpdateStep.none => (null, null),
        UpdateStep.ready => ('Une nouvelle version est prête', 'Mettre à jour'),
        UpdateStep.needsPermission => (
          'Android demande ton accord pour que Kairno installe ses mises à '
              'jour.',
          'Ouvrir le réglage',
        ),
        UpdateStep.downloading => ('Nouvelle version en chemin', null),
        UpdateStep.confirming => (
          'Confirme, et Kairno se ferme le temps de s’installer. Tu peux le '
              'rouvrir juste après.',
          'Redemander',
        ),
        UpdateStep.downloadFailed => (
          'La nouvelle version n’est pas arrivée jusqu’ici.',
          'Réessayer',
        ),
        UpdateStep.installFailed => (
          'La nouvelle version n’a pas pu s’installer.',
          'Réessayer',
        ),
      };
      if (text == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: updater.step == UpdateStep.downloading
            ? _Download(text: text, progress: updater.progress)
            : _Offer(
                text: text,
                action: action!,
                onTap: updater.step == UpdateStep.needsPermission
                    ? updater.openSettings
                    : updater.start,
              ),
      );
    },
  );
}

const _style = TextStyle(fontSize: 16, height: 1.4);

class _Offer extends StatelessWidget {
  const _Offer({required this.text, required this.action, required this.onTap});

  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          // L'action passe dessous quand la phrase est longue ou agrandie.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 6,
            children: [
              Text(text, style: _style),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      action,
                      style: _style.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const KairnoIcon(
                    KairnoIcons.next,
                    color: KairnoColors.ink,
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Download extends StatelessWidget {
  const _Download({required this.text, required this.progress});

  final String text;
  final double progress;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(text, style: _style)),
              const SizedBox(width: 12),
              Text(
                '${(progress * 100).floor()}\u00A0%',
                style: _style.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Bleu : l'orange est pour les habitudes tenues.
          ColoredBox(
            color: Theme.of(context).colorScheme.outlineVariant,
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress.clamp(0, 1),
              child: const SizedBox(
                height: 4,
                child: ColoredBox(color: KairnoColors.steel),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
