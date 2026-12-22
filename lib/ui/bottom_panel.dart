import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'stair_border.dart';

enum _Slot { background, panel }

/// Un panneau posé sur la montagne. La montagne passe derrière ses coins.
///
/// Quand le clavier s'ouvre, le panneau monte par-dessus la montagne, qui garde
/// sa taille : le `Scaffold` autour ne doit pas se redimensionner.
class BottomPanel extends StatelessWidget {
  const BottomPanel({super.key, required this.background, required this.child});

  final Widget background;
  final Widget child;

  static const _shape = StairBorder.panel();

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context).height;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) => ClipRect(
        child: CustomMultiChildLayout(
          delegate: _PanelLayout(
            // La barre d'onglets, sous le panneau, est déjà couverte.
            covered: math.max(0, keyboard - (screen - constraints.maxHeight)),
          ),
          children: [
            LayoutId(id: _Slot.background, child: background),
            LayoutId(
              id: _Slot.panel,
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                shape: _shape,
                clipBehavior: Clip.hardEdge,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelLayout extends MultiChildLayoutDelegate {
  _PanelLayout({required this.covered});

  /// Hauteur cachée par le clavier.
  final double covered;

  /// Part de la hauteur gardée par la montagne, même en très gros texte :
  /// au-delà, le panneau défile.
  static const _keptByBackground = .3;

  @override
  void performLayout(Size size) {
    final panel = layoutChild(
      _Slot.panel,
      BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
        maxHeight: size.height * (1 - _keptByBackground),
      ),
    );
    final top = size.height - panel.height;
    layoutChild(
      _Slot.background,
      BoxConstraints.tight(Size(size.width, top + BottomPanel._shape.corner)),
    );
    positionChild(_Slot.background, Offset.zero);
    positionChild(_Slot.panel, Offset(0, math.max(0, top - covered)));
  }

  @override
  bool shouldRelayout(_PanelLayout old) => old.covered != covered;
}
