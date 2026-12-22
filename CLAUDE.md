# Kairno

Appli mobile (Flutter) de suivi d'habitudes, ludique et contemplative. Un randonneur monte une montagne : tes objectifs du jour le font progresser. L'interface est en français, on se tutoie.

**`PLAN.md` fait foi** pour les règles, les données et les étapes ; les écrans visés sont dans `maquettes/`.

État : étapes 1 (socle) et 2 (une journée complète, sauvegardée) du plan faites. La scène 3D est native (`flutter_scene`). Le prototype web `kairno_3d.html` reste comme référence, ne pas le modifier. Le nom « Kairno » est provisoire (applis proches : Kairn, KAIRO, Kairo ; vérification INPI à faire).

## Règles du jeu

Voir `PLAN.md`. Côté scène :

- Le randonneur marche en permanence sur un terrain infini. Seul le bivouac l'arrête.
- Chaque habitude tenue : un cairn apparaît au bord du sentier, et il monte à l'écran, du bas à gauche vers le haut à droite. Décocher annule.
- Tout est tenu : il rejoint le bivouac, la nuit tombe, il s'assoit près du feu. Le jour suivant s'enchaîne sans coupure.
- Tempête : il redescend au dernier bivouac.
- Ton : jamais culpabilisant.

## Direction visuelle validée

- 3D low poly avec tramage (dithering Bayer 8×8), grain fin par défaut.
- Bleus froids partout ; l'orange est réservé à ce qui vit (randonneur, feu, tente, pierre du sommet, action principale).
- Rampe froide : `#0d1620 #22384a #4c6c80 #8fabb8 #c9d8dc #f1f3ee`
- Rampe chaude : `#1d1016 #5e2418 #b8421a #ff7a35 #ffb870 #fff0cf`
- Polices : DotGothic16 (altitude), IBM Plex Sans (le reste).
- Marche lourde et dramatique : corps penché, avance par à-coups, écharpe au vent, traces de pas, soleil bas énorme.
- Format téléphone, portrait.

Pistes rejetées, ne pas y revenir : claymorphism, escalade de paroi, vue très large ou très proche.

## La scène : `lib/scene/` et `assets/scene/`

Rendue par `flutter_scene` (Flutter GPU). Portage en Dart du prototype Three.js : tout est généré en code, aucun modèle 3D, aucun texte.

- `mountain.dart` : `Mountain`, la scène entière. `show(DayState)` compare à l'ancien état pour animer (le premier s'affiche tel quel), `update(dt)` avance, `onArrived` annonce le bivouac
- `terrain.dart` : sol infini par tronçons de 6 m, sentier, bivouacs ; Dart pur, testé
- `hiker.dart` : pas plantés, cinématique inverse des membres, écharpe, traces
- `shapes.dart`, `math.dart` : formes à facettes, bruit reproductible, rotations ; Dart pur, testé
- `mountain_view.dart` : widget, boucle à 30 images/s, rotation au doigt, mesures
- `assets/scene/*.fmat` : matières (`mountain`, `sky`, `snow`) ; `dither.frag` : tramage. Compilés par `hook/build.dart`

À savoir :
- Les matières calculent des couleurs « brutes », comme le prototype ; seul `dither.frag` choisit les couleurs affichées.
- Alpha d'un sommet : 1 = éclairé, 0 = brille de lui-même (flammes, écharpe).
- `flutter_scene` est en 0.x : lire son CHANGELOG avant toute mise à jour.
- `dither.frag` doit rester compilé en GLSL ES 3.00, sinon écran noir en OpenGL ES.

## Architecture

- `lib/router.dart`, `lib/shell.dart` : trois onglets (go_router), tous gardés en vie. La scène n'existe qu'une fois ; `TickerMode` la met en pause quand un autre onglet la cache
- `lib/theme.dart` : `mountainTheme` (sombre) et `paperTheme` (clair). `FilledButton` = action principale, `FilledButton.tonal` = secondaire
- `lib/ui/` : composants communs. `StairBorder` (coins en escalier) s'emploie partout où Flutter attend une forme, d'où un `ShapeBorder` plutôt que le `CustomClipper` du plan
- `lib/data/` : base Drift. Après un changement dans `tables.dart` : `dart run build_runner build`
- `lib/day/` : la journée
  - `rules.dart` : règles du plan, fonctions pures. Une journée est une date UTC sans heure (`logicalDate`, coupure à 4 h)
  - `day_controller.dart` : source de vérité. Chaque geste est affiché puis enregistré ; à l'ouverture, tout se déduit de la base. Une tempête n'est écrite dans l'historique qu'une fois annoncée (`setOut`)
  - `day_repository.dart` : lectures et écritures. `addFirstHabits` remplit le sac, provisoire jusqu'aux étapes 3 et 7
  - `day_panel.dart` : un visage par `DayPhase`, tous à la même hauteur
  - `DayState` : ce que la scène reçoit
- `lib/carnet/`, `lib/sac/` : écrans provisoires (étapes 6 et 3)
- `lib/scene/` : montre l'état, ne décide jamais des règles. Si elle ne charge pas, `DayController.sceneLost` laisse la journée se terminer sans elle
- Le panneau garde une hauteur constante, pour ne pas redimensionner la scène en pleine marche.

Tester sur un téléphone : `flutter run --profile`. « Test : jour suivant » passe au lendemain sans attendre 4 h. Le coin de la scène affiche les images/s de l'appli (60 quand l'altitude défile), puis les temps de calcul et de dessin. Les deux sont absents en release.

## Contraintes

- Batterie : viser 30 images/s, mettre en pause en arrière-plan ou quand la scène est masquée.
- Doit marcher hors ligne : tout est dans l'appli.
- Respecter la réduction des animations (`Mountain.still`).
- Pixel 8a : 29 images/s au lancement (étape 1). La fluidité dans la durée et la chauffe restent à mesurer.
