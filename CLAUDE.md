# Kairno

Appli mobile (Flutter) de suivi d'habitudes, ludique et contemplative. Un randonneur monte une montagne : tes objectifs du jour le font progresser. L'interface est en français, on se tutoie.

État : la scène 3D est native (`flutter_scene`), pilotée par un écran provisoire, sans sauvegarde. Le prototype web `kairno_3d.html` reste comme référence, ne pas le modifier. Le nom « Kairno » est provisoire (applis proches : Kairn, KAIRO, Kairo ; vérification INPI à faire).

## Règles du jeu

- L'utilisateur a quelques objectifs par jour (4 dans le prototype, 5 maximum proposé, non validé).
- Le randonneur marche en permanence sur un terrain infini. Seul le bivouac l'arrête.
- Chaque objectif coché : +30 m, un cairn apparaît au bord du sentier, et il monte à l'écran, du bas à gauche vers le haut à droite. Décocher annule.
- Tout est coché : il rejoint le bivouac, la nuit tombe, il s'assoit près du feu. Le jour suivant s'enchaîne sans coupure.
- Jour raté : tempête, il redescend au dernier bivouac. On perd les mètres du jour, jamais plus.
- Jours de repos (à concevoir) : bivouac ou chalet, sans rien perdre, à la manière des jours protégés de Duolingo.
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

- `lib/day/` : `DayState`, `DayController` (règles du jeu, source de vérité), écran provisoire
- `lib/scene/` : montre l'état, ne décide jamais des règles
- Le panneau garde une hauteur constante, pour ne pas redimensionner la scène en pleine marche.

Tester sur un téléphone : `flutter run --profile`. Le coin de la scène affiche les images/s de l'appli (60 quand l'altitude défile), puis les temps de calcul et de dessin ; absent en release.

## Contraintes

- Batterie : viser 30 images/s, mettre en pause en arrière-plan ou quand la scène est masquée.
- Doit marcher hors ligne : tout est dans l'appli.
- Respecter la réduction des animations (`Mountain.still`).
- Testé sur émulateur Android seulement : fluidité et chauffe restent à mesurer sur un vrai téléphone.

## Étapes

1. (fait) Créer le projet Flutter et ranger la scène dans `assets/scene/`.
2. (fait, sauf l'essai sur un vrai téléphone) Afficher la scène dans l'appli, pilotée par Flutter. D'abord en WebView, remplacée par `flutter_scene`.
3. Écran du jour en widgets Flutter, avec sauvegarde locale.
4. Création et modification des objectifs, jours de repos, passage automatique au jour suivant.
5. Rappels.

## À décider

Android d'abord, iPhone ensuite ou non ; nombre maximum d'objectifs ; règle exacte des jours de repos ; heure de fin de journée.
