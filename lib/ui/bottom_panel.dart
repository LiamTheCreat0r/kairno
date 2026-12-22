import 'package:material_ui/material_ui.dart';

import 'stair_border.dart';

/// Un panneau posé sur la montagne. La montagne passe derrière ses coins.
class BottomPanel extends StatelessWidget {
  const BottomPanel({super.key, required this.background, required this.child});

  final Widget background;
  final Widget child;

  static const _shape = StairBorder.panel();

  /// Part de la hauteur gardée par la montagne, même en très gros texte :
  /// au-delà, le panneau défile.
  static const _keptByBackground = .3;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Column(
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
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: constraints.maxHeight * (1 - _keptByBackground),
            ),
            child: Material(
              color: Theme.of(context).colorScheme.surface,
              shape: _shape,
              clipBehavior: Clip.hardEdge,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
