import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'kairno_icon.dart';

typedef KairnoTab = ({String label, KairnoIcons icon});

/// La barre d'onglets. Suit le thème de l'onglet affiché, clair ou sombre.
class KairnoTabBar extends StatelessWidget {
  const KairnoTabBar({
    super.key,
    required this.tabs,
    required this.current,
    required this.onSelect,
  });

  final List<KairnoTab> tabs;
  final int current;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(),
            Row(
              children: [
                for (final (i, tab) in tabs.indexed)
                  Expanded(
                    child: _Tab(
                      tab: tab,
                      selected: i == current,
                      onTap: () => onSelect(i),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.tab, required this.selected, required this.onTap});

  final KairnoTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final idle = dark ? KairnoColors.mid : KairnoColors.steel;
    final active = dark ? KairnoColors.fire : KairnoColors.ember;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                KairnoIcon(tab.icon, color: selected ? active : idle),
                const SizedBox(height: 2),
                // Quatre onglets côte à côte : sur un petit écran, le plus long
                // rétrécit au lieu de déborder.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tab.label,
                    maxLines: 1,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.3),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? colors.onSurface : idle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
