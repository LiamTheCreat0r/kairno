# Kairno

Appli mobile (Flutter) de suivi d'habitudes, ludique et contemplative. Un randonneur monte une montagne : tes objectifs du jour le font progresser. L'interface est en français, on se tutoie.

État : la scène tourne dans l'appli Flutter (WebView), pilotée par un écran provisoire, sans sauvegarde. Le prototype web `kairno_3d.html` reste comme référence, ne pas le modifier. Le nom « Kairno » est provisoire (applis proches : Kairn, KAIRO, Kairo ; vérification INPI à faire).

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

## La scène : `assets/scene/`

`index.html`, `scene.js` et Three.js r128 embarqué. Tout est généré en code, aucun modèle 3D, aucun texte.

Repères dans `scene.js` :
- `S` : dernier état reçu de Flutter ; `GRADE`, `SPAN` : pente, amplitude à l'écran
- `chunk()`, `stream()` : terrain créé devant, effacé derrière
- `pitchCamp()`, `addCairn()`, `dropCairn()` : bivouac et cairns
- `step()`, `solve()` : pas et cinématique inverse des membres
- `post` : shader de tramage ; `update()`, `draw()`, `tick()` : animation, rendu, boucle à 30 images/s
- `setState()` : compare à l'ancien état pour animer ; le tout premier état s'affiche sans animation

## Architecture

WebView d'abord, pour valider l'idée vite. Migration vers `flutter_scene` à étudier plus tard.

- **Flutter** : objectifs, boutons, altitude, textes, rappels, sauvegarde. Source de vérité de l'état.
- **WebView** : seulement la montagne.
- `lib/day/` : `DayState`, `DayController` (règles du jeu), écran provisoire
- `lib/scene/` : `SceneBridge` (pont, testable sans WebView), `SceneView`
- Le pont :
  - Flutter vers scène : `kairno.setState({done, day, base, seed, mode})`, `pause()`, `resume()`, `stats(actif)`
  - scène vers Flutter, en JSON sur le canal `KairnoBridge` : `ready`, `arrivedAtCamp` (aussi après une tempête), `stats`, `error`
- Le panneau garde une hauteur constante, pour ne pas redimensionner la scène en pleine marche.

Tester sur un téléphone : `flutter run --profile` (affiche images/s et temps de calcul par image ; absent en release).

## Contraintes

- Batterie : viser 30 images/s, mettre en pause en arrière-plan ou quand la scène est masquée.
- Doit marcher hors ligne : Three.js et les polices sont dans les assets.
- Respecter la réduction des animations (déjà gérée par `prefers-reduced-motion`).
- Testé sur émulateur Android seulement : fluidité et chauffe restent à mesurer sur un vrai téléphone.

## Étapes

1. (fait) Créer le projet Flutter et ranger la scène dans `assets/scene/`.
2. (fait, sauf l'essai sur un vrai téléphone) Isoler la scène, écrire le pont, l'afficher en WebView.
3. Écran du jour en widgets Flutter, avec sauvegarde locale.
4. Création et modification des objectifs, jours de repos, passage automatique au jour suivant.
5. Rappels.

## À décider

Android d'abord, iPhone ensuite ou non ; nombre maximum d'objectifs ; règle exacte des jours de repos ; heure de fin de journée.
