# Kairno : de la scène 3D à une vraie appli

À lire avec `CLAUDE.md`. Ce plan remplace ses sections « Étapes » et « À décider ». Les maquettes sont dans `maquettes/`, en 390 × 844 (images en 2x). La scène 3D existante reste la même : on construit autour.

## L'idée

> Changé le 22 décembre, après l'essai de l'étape 2 : l'appli ressemblait trop à un jeu. La liste passe devant, la montagne au second plan, et on ne redescend plus. `AccueilListe` remplace les autres maquettes là où elles se contredisent.

> Ajouté le même jour, après le premier essai de la liste : prévoir des tâches pour les jours à venir (règle 9), et la lumière de la montagne suit l'heure du téléphone (règle 12).

> Ajouté le 24 décembre : un quatrième onglet, Profil, tout à droite. Toujours sans compte ni serveur : le prénom reste sur le téléphone.

Quatre onglets, et rien de plus. L'appli s'ouvre sur le premier :

| Onglet | Rôle | Maquettes |
|---|---|---|
| **Aujourd'hui** | Faire sa journée, préparer les suivantes, gérer ses habitudes, sans 3D | `AccueilListe`, `AppHabitude` |
| **Montagne** | Voir sa progression | `AccueilListe`, `AppEnMarche`, `AppRefuge` |
| **Carnet** | Voir le chemin parcouru | `AccueilListe`, `AppCarnet` |
| **Profil** | Son prénom, ses totaux, l'autorisation des rappels | |

Hors onglets : `AppBienvenue`, `AppPremierSac` (premier lancement), `AppWidgets` (rappel et widgets).

## Règles

1. Une habitude tenue = +30 m. Tout tenu = bivouac, l'altitude du jour est acquise.
2. Journée incomplète = halte : on garde les mètres gagnés et on s'arrête là. Rien de tenu : on reste où on est. On ne redescend jamais.
3. Un jour de repos (refuge) par semaine, posable le jour même, remis à zéro le lundi. L'altitude ne bouge pas.
4. Cinq habitudes au maximum ; trois la première semaine.
5. Une habitude non prévue ce jour-là ne compte pas. Un jour sans aucune habitude prévue est neutre.
6. La journée se termine à 4 h du matin, pas à minuit.
7. Trois façons de valider : cocher, minuter, compter. Une erreur se corrige jusqu'à la fin de la journée.
8. Départ à 180 m, au village.
9. En plus des habitudes, jusqu'à trois tâches par jour, à faire une seule fois, prévues jusqu'à deux semaines à l'avance. Elles comptent comme une habitude (+30 m). Pas faite, une tâche passe toute seule au jour suivant.
10. Un seul minuteur marche à la fois. Il compte pour la journée où il sonne. En pause, il ne passe pas la nuit. « Terminer » valide avant la fin : on se fait confiance.
11. Pas de rappel pour ce qui est déjà fait, ni un jour de repos. Après deux semaines sans ouvrir l'appli, les rappels se taisent.
12. Le jour et la nuit suivent l'heure du téléphone et la saison, pas l'avancée de la journée. Tout tenu en plein jour : il s'assoit au bivouac au soleil. Encore en route le soir : il marche de nuit, avec une lampe.

L'historique garde le résultat de chaque jour. L'altitude se recalcule à partir de lui, elle n'est jamais une valeur isolée qu'on modifie.

## Données

```
Habit      id, nom, type (check | timer | count), cible, unité, jours[1..7],
           jour? (tâche d'un seul jour), rappel?, ordre, crééLe, archivéLe?
HabitLog   habitId, date, valeur, terminéÀ?
Day        date, statut (enCours | bivouac | halte | refuge | neutre),
           metres, mot?, raison?, seed
TimerRun   habitId, débutÀ, pauseCumulée, pausedAt?
Settings   premierLancement, rappelsActifs, grain, son, prénom?
```

- `date` est la journée logique (coupure à 4 h), en heure locale.
- Le minuteur se calcule avec `débutÀ`, jamais avec un compteur en mémoire : il doit survivre à la fermeture de l'appli.
- Archiver une habitude au lieu de la supprimer, pour garder le carnet juste.

## Technique proposée

À confirmer selon ce qui est déjà dans le projet, sans tout réécrire :

- État : Riverpod. Navigation : go_router avec trois branches.
- Stockage local : Drift (SQLite). Pas de compte ni de serveur en V1.
- Mises à jour : depuis les releases GitHub en attendant une publication, au plus une question toutes les 6 h. Aucun autre accès au réseau. Jamais dans une version Google Play, qui l'interdit.
- Rappels : flutter_local_notifications. Widgets : home_widget, avec une partie native.
- Une seule instance de la scène, gardée en vie entre les onglets et mise en pause quand elle est cachée.
- Commandes à la scène : `setState`, `pause`, `resume`, plus `setFraming(jour | marche | bivouac | tempete | refuge)` à ajouter. Le minuteur et le refuge ont un cadrage différent de l'accueil.

## Style des composants

- Écrans de montagne sur fond `#0d1620`, écrans de gestion (Carnet, Sac) sur fond `#f1f3ee`.
- Coins en escalier (pas de 3 px, 4 px pour les panneaux) au lieu d'arrondis : un `CustomClipper` partagé. C'est la signature visuelle, elle rappelle le tramage.
- Orange `#ff7a35` : action principale et habitudes tenues seulement. Texte toujours foncé dessus.
- DotGothic16 pour altitudes, minuteur et titres d'onglets. IBM Plex Sans pour le reste, 13 px minimum.
- Zones tactiles de 44 px minimum. Zones sûres haut et bas respectées.
- Images : `FilterQuality.none` pour garder les pixels nets.

## Ce qui fait « vraie appli »

- Vibration légère quand on tient une habitude, plus marquée au bivouac.
- Panneau d'accueil qui se tire vers le bas pour ne voir que la montagne.
- Appui long sur une habitude : modifier, annuler, reporter.
- Transitions de feuille natives, retour par balayage sur iPhone, bouton retour sur Android.
- États vides, erreurs, textes agrandis et lecteur d'écran prévus dès le départ.

## Étapes

Chaque étape doit être jouable sur téléphone avant de passer à la suivante.

**1. Socle.** Composants communs (coins en escalier, boutons, panneau, onglets), thème, navigation, base locale.
Fini quand : on passe d'un onglet à l'autre sans que la scène redémarre.

**2. Une journée complète.** Accueil relié aux données, cocher et compter, altitude, bivouac avec mot du jour, passage au lendemain à 4 h.
Fini quand : on peut fermer et rouvrir l'appli à tout moment sans rien perdre. Les règles 1, 2, 5 et 6 ont des tests unitaires.

**3. Le sac.** Liste, création, modification, archivage, jours, limite de cinq.
Fini quand : plus aucune habitude n'est en dur dans le code ni dans la scène (`HABITS`).

**4. Minuteur et rappels.** Écran de marche, pause, fin en arrière-plan, rappel par habitude.
Fini quand : un minuteur de 20 minutes sonne à l'heure, écran éteint.

> L'écran de marche est l'onglet Montagne, avec le panneau du minuteur : une seule scène, comme prévu. Avant de publier : `USE_EXACT_ALARM` (sonner à l'heure exacte) est à justifier auprès du Play Store.

**5. Tempête et refuge.** Lendemain raté, raison, proposition d'alléger le sac, jour de repos.
Fini quand : une semaine simulée avec bivouacs, tempête et refuge donne la bonne altitude.

**6. Carnet.** Relief du parcours dessiné à partir des vraies journées, compteurs, liste, détail d'un jour.

**7. Premier lancement.** Bienvenue, premier sac, demande d'autorisation des rappels au moment où elle sert.

**8. Widgets et finitions.** Widgets, icône, écran de démarrage, batterie, accessibilité.

Version testable par des amis : fin de l'étape 5. Version à publier : fin de l'étape 8.

## Plus tard

Sommets à atteindre avec une carte à partager, cordée entre amis, saisons et massifs, équipement à débloquer, sauvegarde en ligne, Apple Santé et Santé Connect.

## Reste à décider

- Android, iPhone ou les deux en premier.
- Nom définitif, après vérification.
