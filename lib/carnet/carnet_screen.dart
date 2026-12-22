import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Le chemin parcouru. Vide jusqu'à l'étape 6, qui le dessinera à partir des
/// vraies journées.
class CarnetScreen extends StatelessWidget {
  const CarnetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + 16,
            bottom: 24,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Semantics(
                header: true,
                child: const Text(
                  'Carnet',
                  style: TextStyle(
                    fontFamily: altitudeFont,
                    fontSize: 44,
                    height: 1.1,
                  ),
                ),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ton chemin se dessinera ici',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Chaque journée y laissera sa trace : bivouacs, refuges '
                    'et tempêtes.',
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
