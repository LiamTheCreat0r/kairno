import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'ui/kairno_icon.dart';
import 'ui/kairno_tab_bar.dart';

/// Les trois onglets, tous gardés en vie : la montagne n'est jamais
/// rechargée, seulement mise en pause quand un autre onglet la cache.
class KairnoShell extends StatelessWidget {
  const KairnoShell({super.key, required this.tabs});

  final StatefulNavigationShell tabs;

  static const _tabs = <KairnoTab>[
    (label: 'Montagne', icon: KairnoIcons.mountain),
    (label: 'Carnet', icon: KairnoIcons.book),
    (label: 'Sac', icon: KairnoIcons.bag),
  ];

  @override
  Widget build(BuildContext context) {
    final onMountain = tabs.currentIndex == 0;
    // Sur Android, le bouton retour ramène à la montagne avant de quitter.
    return PopScope(
      canPop: onMountain,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) tabs.goBranch(0);
      },
      child: Theme(
        data: onMountain ? mountainTheme : paperTheme,
        child: Scaffold(
          // Chaque onglet s'arrange du clavier : la montagne garde sa taille.
          resizeToAvoidBottomInset: false,
          body: tabs,
          // Flutter lit ici le style des boutons système du bas, et en haut de
          // l'écran celui de la barre d'état.
          bottomNavigationBar: AnnotatedRegion<SystemUiOverlayStyle>(
            value: onMountain
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark,
            child: KairnoTabBar(
              tabs: _tabs,
              current: tabs.currentIndex,
              // Toucher l'onglet déjà ouvert revient à son premier écran.
              onSelect: (i) =>
                  tabs.goBranch(i, initialLocation: i == tabs.currentIndex),
            ),
          ),
        ),
      ),
    );
  }
}
