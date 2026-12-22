import 'package:material_ui/material_ui.dart';

import 'stair_border.dart';

/// Un panneau posé sur la montagne. La montagne passe derrière ses coins.
class BottomPanel extends StatelessWidget {
  const BottomPanel({super.key, required this.background, required this.child});

  final Widget background;
  final Widget child;

  static const _shape = StairBorder.panel();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(bottom: -_shape.corner, child: background),
          ],
        ),
      ),
      Material(
        color: Theme.of(context).colorScheme.surface,
        shape: _shape,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: child,
        ),
      ),
    ],
  );
}
