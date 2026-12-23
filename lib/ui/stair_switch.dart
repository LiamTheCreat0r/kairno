import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'stair_border.dart';

/// Un interrupteur aux coins en escalier.
class StairSwitch extends StatelessWidget {
  const StairSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: label,
    toggled: value,
    onTap: () => onChanged(!value),
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Padding(
        // 34 px de haut, 50 px pour le doigt.
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 150),
          width: 60,
          height: 34,
          padding: const EdgeInsets.all(4),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          decoration: ShapeDecoration(
            color: value ? KairnoColors.fire : KairnoColors.soft,
            shape: const StairBorder.small(),
          ),
          child: Container(
            width: 26,
            height: 26,
            decoration: ShapeDecoration(
              color: value ? KairnoColors.ink : KairnoColors.steel,
              shape: const StairBorder.small(),
            ),
          ),
        ),
      ),
    ),
  );
}
