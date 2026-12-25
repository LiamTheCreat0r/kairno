# Kairno

Appli mobile (Flutter) de suivi d'habitudes, ludique et contemplative. Un randonneur monte une montagne : tes objectifs du jour le font progresser. L'interface est en français, on se tutoie.

**`PLAN.md` fait foi** pour les règles, les données et les étapes ; les écrans visés sont dans `maquettes/`.

État : étapes 1 à 3 du plan faites, réorganisées autour d'un accueil en liste (`maquettes/AccueilListe.png`), avec le jour de repos et un premier carnet. Le minuteur et les rappels sont là (4). Pas encore : relief dessiné à partir des vraies journées (6), premier lancement (7). La scène 3D est native (`flutter_scene`). Le prototype web `kairno_3d.html` reste comme référence, ne pas le modifier. Le nom « Kairno » est provisoire (applis proches : Kairn, KAIRO, Kairo ; vérification INPI à faire).

## Règles du jeu

Voir `PLAN.md`. Côté scène :

- Le randonneur marche en permanence sur un terrain infini. Seul le bivouac l'arrête.
- Chaque habitude tenue : un cairn apparaît au bord du sentier, et il monte à l'écran, du bas à gauche vers le haut à droite. Décocher annule.
- Tout est tenu : il rejoint le bivouac et s'assoit près du feu. Le jour suivant s'enchaîne sans coupure.
- Jour de repos : assis devant la tente.
- Le jour et la nuit suivent l'heure du téléphone (`nightAt`), jamais les habitudes. La nuit, il marche avec une lampe.
- La scène sait aussi montrer une tempête (`DayMode.storm`), mais les règles ne s'en servent plus : on ne redescend jamais.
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
- `daylight.dart` : lever et coucher selon la saison, à la latitude de la France ; Dart pur, testé
- `mountain_view.dart` : widget, boucle à 30 images/s, rotation au doigt, mesures
- `assets/scene/*.fmat` : matières (`mountain`, `sky`, `snow`) ; `dither.frag` : tramage. Compilés par `hook/build.dart`

À savoir :
- Les matières calculent des couleurs « brutes », comme le prototype ; seul `dither.frag` choisit les couleurs affichées.
- Alpha d'un sommet : 1 = éclairé, 0 = brille de lui-même (flammes, écharpe).
- `flutter_scene` est en 0.x : lire son CHANGELOG avant toute mise à jour.
- `dither.frag` doit rester compilé en GLSL ES 3.00, sinon écran noir en OpenGL ES.

## Architecture

- La liste passe avant la montagne : Liam trouvait l'appli trop « jeu vidéo ». Ne pas remettre de 3D dans l'accueil
- `lib/router.dart`, `lib/shell.dart` : quatre onglets (go_router), gardés en vie. La scène ne se charge qu'à la première visite de Montagne ; `TickerMode` la met en pause quand un autre onglet la cache
- `lib/today/` : l'accueil, avec les 14 prochains jours (`DayStrip`). La case tient l'habitude (ou compte un de plus, ou lance le minuteur), le reste de la ligne ouvre sa feuille
- `lib/habit/` : créer et modifier une habitude ou une tâche
- Une tâche d'un seul jour est une `Habit` avec `onDay` : `habits` ne la contient pas, `planned` oui. Pas faite, `_carryOver` la passe à aujourd'hui
- `lib/theme.dart` : `mountainTheme` (sombre) et `paperTheme` (clair). `FilledButton` = action principale, `FilledButton.tonal` = secondaire
- `lib/ui/` : composants communs. `StairBorder` (coins en escalier) s'emploie partout où Flutter attend une forme, d'où un `ShapeBorder` plutôt que le `CustomClipper` du plan
- `lib/data/` : base Drift. Après un changement dans `tables.dart` : `dart run build_runner build`
- `lib/day/` : la journée
  - `rules.dart` : règles du plan, fonctions pures. Une journée est une date UTC sans heure (`logicalDate`, coupure à 4 h)
  - `day_controller.dart` : source de vérité. Chaque geste est affiché puis enregistré ; à l'ouverture, tout se déduit de la base
  - `day_repository.dart` : lectures et écritures. `addFirstHabits` remplit la liste, provisoire jusqu'à l'étape 7
  - `mountain_screen.dart` : l'onglet Montagne ; `DayState` : ce que la scène reçoit
  - `walk_panel.dart` : le minuteur, sous la montagne à la place de la progression. `Countdown` se redessine chaque seconde ; le temps se calcule toujours avec l'heure de départ (`rules.dart`)
- `lib/alerts/` : les notifications. `plannedAlerts` dit tout ce qui doit sonner d'après la journée, `AlertSync` met le téléphone d'accord à chaque changement, `PhoneAlerts` est seul à connaître `flutter_local_notifications`. Rien à programmer à la main ailleurs. Tests : `FakeAlerts`
- `lib/update/` : les mises à jour depuis GitHub. `Updater` cherche une version plus récente (à l'ouverture, au plus toutes les 6 h) et mène l'installation, `Updates` est tout ce qui touche au réseau et au téléphone (`AndroidUpdates`, `UpdateChannel.kt` ; tests : `FakeUpdates`). Actif seulement en profile avec `KAIRNO_BUILD`, donné par l'action : un APK compilé sur le Mac ne propose rien
- `lib/carnet/` : le relief est encore une image
- `lib/profile/` : le prénom, les totaux depuis le départ, l'autorisation des rappels
- `lib/scene/` : montre l'état, ne décide jamais des règles. Si elle ne charge pas, `DayController.sceneLost` laisse la journée se terminer sans elle
- Le panneau de Montagne ne change de hauteur que quand un minuteur commence ou finit, pour ne pas redimensionner la scène en pleine marche.

Tester sur un téléphone : `flutter run --profile`. « Test : jour suivant » passe au lendemain sans attendre 4 h. Le coin de la scène affiche les images/s de l'appli (60 quand l'altitude défile), puis les temps de calcul et de dessin. Les deux sont absents en release.

Icône de l'appli : `dart run tool/icon.dart` redessine le cairn de la scène et réécrit toutes les tailles Android et iPhone. Ne pas retoucher les images à la main.

## Contraintes

- Batterie : viser 30 images/s, mettre en pause en arrière-plan ou quand la scène est masquée.
- Doit marcher hors ligne : tout est dans l'appli.
- Respecter la réduction des animations (`Mountain.still`).
- Pixel 8a : 29 images/s au lancement (étape 1). La fluidité dans la durée et la chauffe restent à mesurer.

## GitHub

- `main` est protégée : tout passe par une pull request, et le contrôle « Tests » (`flutter analyze` puis `flutter test`, `.github/workflows/tests.yml`) doit réussir avant la fusion. Ne pas renommer ce contrôle.
- Chaque push sur `main` publie une release `build-<numéro>` avec un APK par architecture (`.github/workflows/apk.yml`). L'appli installée s'en sert : ne pas changer le tag, les noms des fichiers ni la clé de signature (secret `ANDROID_DEBUG_KEYSTORE`). Le `versionCode` reste 1 pour tous, sinon Android refuserait ensuite un APK compilé sur le Mac.
- Google Play interdit à une appli qu'il distribue de se mettre à jour sans lui. `REQUEST_INSTALL_PACKAGES` reste donc dans le manifeste `profile`, jamais dans `main` : une version release, future version Play, ne se met pas à jour seule.
- Ne jamais créditer Claude : ni auteur, ni `Co-Authored-By`, ni lien de session dans les commits, ni mention « Generated with » dans les pull requests. L'auteur des commits est Liam.
- `README.md` est une vitrine en anglais, avec les captures de `captures/`. Pas d'instructions de lancement.
