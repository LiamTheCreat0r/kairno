import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// La journée en un coup d'œil : un segment par habitude prévue.
class DaySegments extends StatelessWidget {
  const DaySegments({super.key, required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final empty = Theme.of(context).colorScheme.outlineVariant;
    return ExcludeSemantics(
      child: Row(
        spacing: 4,
        children: [
          for (var i = 0; i < total; i++)
            Expanded(
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
                height: 8,
                color: i < done ? KairnoColors.fire : empty,
              ),
            ),
        ],
      ),
    );
  }
}
