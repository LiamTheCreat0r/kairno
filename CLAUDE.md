# Kairno

Appli mobile (Flutter) de suivi d'habitudes, ludique et contemplative. Un randonneur monte une montagne : tes objectifs du jour le font progresser. L'interface est en français, on se tutoie.

État : prototype web terminé (`kairno_3d.html`), projet Flutter à créer. Le nom « Kairno » est provisoire (applis proches : Kairn, KAIRO, Kairo ; vérification INPI à faire).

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

## La scène : `kairno_3d.html`

Page autonome, Three.js r128 (chargé depuis cdnjs) et deux polices Google. Tout est généré en code, aucun modèle 3D.

Repères dans le script :
- `HABITS` : liste des objectifs, en dur pour l'instant ; `GRADE`, `METERS`, `SPAN` : pente, mètres par objectif, amplitude à l'écran
- `S` : état `{done, day, base, seed, mode}`, `mode` vaut `walk` ou `storm`
- `chunk()`, `stream()` : terrain créé devant, effacé derrière
- `pitchCamp()`, `addCairn()` : bivouac et cairns
- `step()`, `solve()` : pas et cinématique inverse des membres
- `post` : shader de tramage ; `frame()` : boucle d'animation ; `ui()` : interface HTML
- `window.claude?.hot` : propre à l'hébergement du prototype, à retirer
- `window.__f`, `window.__x` : compteurs de test, à retirer

## Architecture prévue

WebView d'abord, pour valider l'idée vite. Migration vers `flutter_scene` à étudier plus tard.

- **Flutter** : objectifs, boutons, altitude, textes, rappels, sauvegarde. Source de vérité de l'état.
- **WebView** : seulement la montagne. Retirer `#hud`, `#panel` et le cadre de téléphone.
- Pont à créer (n'existe pas encore) :
  - Flutter vers scène : `setState({done, day, base, seed, mode})`, `pause()`, `resume()`
  - scène vers Flutter : `ready`, `arrivedAtCamp`

## Contraintes

- Batterie : viser 30 images/s, mettre en pause en arrière-plan ou quand la scène est masquée.
- Embarquer Three.js et les polices dans les assets, pour marcher hors ligne.
- Respecter la réduction des animations (déjà gérée par `prefers-reduced-motion`).
- Jamais testé sur un vrai téléphone : mesurer fluidité et chauffe dès la première version.

## Étapes

1. Créer le projet Flutter et ranger la scène dans `assets/scene/`.
2. Isoler la scène, écrire le pont, l'afficher en WebView et tester sur un vrai téléphone.
3. Écran du jour en widgets Flutter, avec sauvegarde locale.
4. Création et modification des objectifs, jours de repos, passage automatique au jour suivant.
5. Rappels.

## À décider

Android, iPhone ou les deux ; nombre maximum d'objectifs ; règle exacte des jours de repos ; heure de fin de journée.
