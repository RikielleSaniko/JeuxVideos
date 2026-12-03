# Insect Diner — guide complet

_Avec Ama, l'abeille serveuse_

![Game Play](./images/game_play.png)

---

## Sommaire

1. [Histoire](#histoire)
2. [Présentation du jeu](#présentation-du-jeu)
3. [Contrôles](#contrôles)
4. [Règles et objectif](#règles-et-objectif)
5. [Personnages](#personnages)
6. [Le menu](#le-menu)
7. [Les journées](#les-journées)
8. [Algorithme 1 : recherche de chemin A\*](#algorithme-1--recherche-de-chemin-a)
9. [Algorithme 2 : patron State](#algorithme-2--patron-state-machine-à-états-des-clients)
10. [Mécaniques de jeu](#mécaniques-de-jeu)
11. [Fonctionnalités du projet](#fonctionnalités-du-projet)
12. [Références](#références)

---

## Histoire

Au cœur d'un grand marché d'une ville d'Afrique centrale se trouve l'**Insect Diner**, un petit restaurant populaire où tous les insectes du quartier viennent manger : fourmis, coccinelles et papillons.

Le restaurant appartient à **Fatou**, une cuisinière connue pour ses beignets au miel et son nectar d'hibiscus. Mais depuis l'ouverture d'un grand fast-food de l'autre côté du marché, les clients se font rares et les dettes s'accumulent.

C'est à ce moment qu'arrive **Ama**, une jeune abeille rapide et débrouillarde, engagée comme serveuse. Sa mission : servir les clients plus vite que jamais, gagner leur confiance et rendre au restaurant sa réputation.

Ama réussira-t-elle à sauver le restaurant de Fatou ?

---

## Présentation du jeu

**INSECT DINER** est un jeu de gestion de restaurant en 2D, vu de haut, réalisé avec **Godot 4**. Le joueur incarne Ama, une abeille serveuse.

Les clients insectes entrent dans le restaurant et font la file à l'accueil. Le joueur doit les installer à une table libre, lire leur commande, récupérer le bon plat au comptoir et le leur servir avant qu'ils perdent patience.

Chaque journée de travail est plus intense que la précédente : plus de clients, des clients plus pressés et de nouveaux plats. La rapidité, l'organisation et le choix des priorités sont les atouts à avoir.

### Thématiques principales

- La débrouillardise.
- La gestion du temps et des priorités.

---

## Contrôles

Le jeu se joue entièrement **sans souris**, pour être compatible avec la borne arcade.

| Action | Clavier | Borne / manette |
|---|---|---|
| Déplacer Ama | Flèches ou W A S D | Joystick |
| Interagir (appeler un client, l'installer, prendre ou servir un plat) | Espace | Bouton A |
| Valider dans les menus | Entrée | Bouton A |
| Pause | P ou Échap | Bouton Y |
| Sourdine | M ou Ctrl + M | Bouton X |
| Aller directement à la scène de fin | F10 | Bouton R1 |
| Données de débogage | F12 | Bouton L1 |
| Quitter le jeu | — | Start + Select |

Il n'y a qu'**un seul bouton d'action** : Ama agit toujours sur l'objet le plus proche d'elle qui peut réagir.

---

## Règles et objectif

Chaque journée possède un **objectif d'argent** et une **durée**.

- **Victoire** : l'objectif d'argent est atteint avant la fin du chrono. La journée s'arrête aussitôt et le **temps réalisé** est enregistré dans le classement.
- **Défaite** : le chrono arrive à zéro avant l'objectif, ou **3 clients** sont partis fâchés.

Le déroulement d'un service :

1. Le client entre et attend à l'accueil.
2. Ama l'appelle : il la suit.
3. Ama s'approche d'une table libre : le client s'assoit et une bulle affiche sa commande.
4. Ama prend le bon plat au comptoir et le lui apporte.
5. Le client mange, paie, puis repart.

Pendant qu'il attend (dans la file ou à table), la **patience** du client diminue. À zéro, il se fâche et part sans payer.

---

## Personnages

**Ama**

- Statut : abeille
- Rôle : personnage principal, serveuse

### Les clients

Dans INSECT DINER, les clients remplacent les ennemis : ils peuvent faire perdre la partie s'ils sont mal servis. Tous les clients partagent les mêmes animations (marche dans 4 directions, attente, assis, repas, joie, colère) grâce à une planche de sprites commune.

| Client | Apparaît à partir de |
|---|---|
| Fourmi | Journée 1 |
| Coccinelle | Journée 2 |
| Papillon | Journée 3 |

---

## Le menu

| Plat | Description |
|---|---|
| Beignets au miel | Beignets dorés nappés de miel |
| Jus de mangue bien mûre | Jus de fruit très mûr, presque fermenté |
| Nectar d'hibiscus | Boisson sucrée à la fleur d'hibiscus |
| Bol de graines et pollen | Graines et pollen |

Les plats qui ne sont pas encore débloqués sont **grisés** sur le comptoir et ne peuvent pas être pris.

---

## Les journées

Le jeu est découpé en journées de travail, qui jouent le rôle de niveaux.

### Journée 1 — L'ouverture

- **Description** : premier jour d'Ama à l'Insect Diner.
- **Clients** : fourmis.
- **Menu disponible** : beignets au miel.
- **Objectif** : apprendre les bases du service et atteindre le premier objectif d'argent.

### Journée 2 — Le restaurant s'anime

- **Description** : le bouche-à-oreille fonctionne et le restaurant attire plus de monde.
- **Clients** : fourmis et coccinelles.
- **Menu disponible** : ajout du nectar d'hibiscus.
- **Objectif** : lire les commandes et gérer plus de tables en même temps sans perdre de clients.

### Journée 3 — La grande réussite

- **Description** : le restaurant devient le plus populaire du marché.
- **Clients** : fourmis, coccinelles et papillons.
- **Menu disponible** : ajout du jus de mangue bien mûre et du bol de graines et pollen (tout le menu). Le papillon commande l'un ou l'autre.
- **Objectif** : atteindre le dernier objectif d'argent.
- **Fin du jeu** : si l'objectif est atteint, l'Insect Diner devient le restaurant le plus populaire du marché. Sinon, il doit fermer ses portes.

À chaque journée, les clients arrivent **plus souvent** et sont **moins patients**. Le niveau de difficulté choisi dans la configuration (Facile, Normal, Difficile) modifie aussi ces deux valeurs.

---

## Algorithme 1 : recherche de chemin A\*

### Le problème

Les clients doivent se rendre de l'accueil à leur chaise, puis de leur chaise à la sortie. En ligne droite, ils traversaient les tables. Il fallait donc qu'ils trouvent un chemin **qui contourne les meubles**, et le plus court possible.

### Le principe

L'algorithme **A\***  trouve le plus court chemin entre deux cases d'une grille, en évitant les cases bloquées. Pour chaque case envisagée, il calcule :

| Valeur | Signification |
|---|---|
| **g** | le nombre de pas déjà faits depuis le départ |
| **h** | une estimation du nombre de pas restants jusqu'à l'arrivée (distance de Manhattan : `|Δx| + |Δy|`) |
| **f = g + h** | le coût total estimé d'un chemin qui passe par cette case |

À chaque tour, A\* explore la case à explorer qui a le **plus petit f**. Grâce à l'estimation h, il avance vers l'arrivée au lieu d'explorer toutes les directions : il trouve le même chemin qu'une recherche complète, en explorant beaucoup moins de cases.


### Étape 1 : la grille de navigation

Au démarrage de la salle, le plancher est découpé en une grille de cases de **32 × 32 pixels** (36 colonnes × 16 lignes). Pour chaque case, le jeu interroge le moteur physique au centre de la case : s'il y trouve une forme de collision (table, comptoir, mur), la case est **bloquée**, sinon elle est **libre**. Le résultat est rangé dans un tableau à deux dimensions `cells[ligne][colonne]`.

Des fonctions de conversion permettent de passer des **pixels** (la position d'un client) aux **cases** (ce que comprend A\*), et inversement.

![La grille et un chemin calculé dans le jeu](./images/Algorithm_A.png)

_Dans le jeu : les cases rouges sont bloquées par les tables, les points bleus montrent le chemin calculé pour un client._

---

## Algorithme 2 : patron State (machine à états des clients)

### Le problème

Un client a des comportements très différents selon le moment : il marche, attend, suit Ama, s'assoit, mange, se fâche… Tout gérer avec des `if` dans un seul script deviendrait vite illisible et fragile.

### Le principe

Avec le **patron de conception State**, chaque comportement est une **classe séparée** (un état). Le client n'est que dans un seul état à la fois, et c'est **l'état actif qui décide** quand passer au suivant.

- **`BaseState`** : la classe de base dont héritent tous les états. Elle définit `enter()`, `exit()`, `update(delta)`, `physics_update(delta)` et `handle_inputs(event)`, ainsi que le signal `Transitioned`.
- **`StateMachine`** : retrouve tous les états enfants, appelle `update` et `physics_update` sur l'état actif seulement, et change d'état quand un état émet `Transitioned`. Elle appelle `exit()` sur l'ancien état et `enter()` sur le nouveau.
- **Les états du client** : chacun ne contient que la logique qui le concerne.

![Machine à états des clients](./images/Algo_2.png)

### Les états

| État | Rôle | Transition |
|---|---|---|
| `CustomerArriving` | Marche de l'entrée jusqu'à sa place dans la file | arrivé → `CustomerWaiting` |
| `CustomerWaiting` | Attend à l'accueil, sa patience diminue | appelé par Ama → `CustomerFollowing` ; patience à 0 → `CustomerAngry` |
| `CustomerFollowing` | Suit Ama en gardant une distance | chaise attribuée → `CustomerGoingToTable` |
| `CustomerGoingToTable` | Marche jusqu'à sa chaise avec A\* | arrivé → `CustomerSeated` |
| `CustomerSeated` | S'assoit avec la pose de sa chaise, affiche sa commande, sa patience diminue | bon plat servi → `CustomerEating` ; patience à 0 → `CustomerAngry` |
| `CustomerEating` | Mange pendant quelques secondes, puis paie | repas fini → `CustomerLeaving` |
| `CustomerAngry` | Animation de colère, signale un client perdu | après 1,5 s → `CustomerLeaving` |
| `CustomerLeaving` | Libère sa chaise et repart par la porte avec A\* | arrivé → le client est supprimé |


### Efficacité et pertinence

- Seul l'**état actif** est exécuté à chaque image : un client qui mange ne vérifie pas s'il doit marcher.
- Ajouter un comportement revient à ajouter **un nouvel état**, sans modifier les autres. Les états `CustomerEating` et `CustomerAngry` ont été ajoutés de cette façon.
- La règle de paiement en découle naturellement : le paiement se fait à la fin de `CustomerEating`, donc un client fâché, qui passe directement à `CustomerLeaving`, ne paie jamais.
- Les compteurs de temps (repas, patience) utilisent `delta` dans `physics_update()` : ils s'arrêtent automatiquement quand le jeu est en pause.

---

## Mécaniques de jeu

En plus des deux algorithmes, le jeu repose sur plusieurs mécaniques programmées à partir de zéro.

### Interaction par proximité

Ama possède une zone circulaire (`Area2D`). Quand le joueur appuie sur le bouton d'action, Ama parcourt tous les objets dans cette zone, ignore ceux qui ne peuvent pas réagir maintenant (fonction `can_interact()`), et garde **le plus proche** (recherche du minimum). Elle appelle ensuite sa fonction `interact()`. Un seul bouton suffit donc pour toutes les actions, ce qui convient à la borne arcade.

### File d'attente des clients

Les clients se rangent côte à côte à l'accueil, avec un maximum de 4. Quand un client quitte la file (appelé par Ama ou parti fâché), il émet un **signal** ; la salle le retire de la file et fait avancer les clients suivants. C'est le **patron Observateur** : le client n'a pas besoin de connaître la salle.

### Patience des clients

Chaque client a une jauge de patience qui diminue pendant l'attente, affichée au-dessus de sa tête. À zéro, il passe dans l'état `CustomerAngry`.

### Génération des clients et des commandes

Les clients arrivent à intervalle régulier (selon le niveau et la difficulté). Leur espèce est choisie au hasard parmi les clients du niveau, et leur commande au hasard parmi les plats débloqués. Une seule scène de client sert pour toutes les espèces : seule la planche de sprites change.

### Progression par journées

Les réglages de chaque journée (durée, objectif, fréquence d'arrivée, patience, clients et plats débloqués) sont décrits dans des données (`GameState`), ce qui permet d'ajouter ou de modifier un niveau sans changer le code de la salle.

### Classement des meilleurs temps

Les **5 meilleurs temps de chaque journée** sont sauvegardés dans un fichier JSON (`user://leaderboard.json`) et affichés dans la scène de fin, par onglets, avec le nouveau record en doré.

---

## Fonctionnalités du projet

| Exigence | Dans INSECT DINER |
|---|---|
| Menu initial | Jouer, Configuration, Quitter |
| Instructions | Écran *Comment jouer*, accessible depuis la Configuration (au menu et pendant la pause), avec toutes les touches |
| Configuration | Volume de la musique et des effets sonores (séparés), sourdine, difficulté ; aussi accessible depuis la pause |
| Interaction | Clavier et manette / borne, sans souris |
| Graphisme et animation | Animations des personnages, « +10 $ » qui s'envole, réactions de joie et de colère |
| Overlay (HUD) | Argent / objectif, temps restant, clients perdus, numéro de niveau |
| Son | Musique de fond et effets sonores sur deux bus audio (`Music`, `SFX`) ; sourdine avec M ou Ctrl + M |
| Changement de scène | Menu → salle → scène de fin |
| Données pour les geeks (F12) | FPS, mémoire actuelle / minimale / maximale, boîtes de collision, grille et chemins A\*, vecteurs de déplacement |
| Scène de fin | Fin gagnante et fin perdante ; Quitter, Menu, Redémarrer, Journée suivante |
| Touche spéciale vers la fin | F10 |
| Leaderboard | 5 meilleurs temps par journée, sauvegardés en JSON, affichés par onglets |
| Pause | P ou Échap |


---





## Références

### Algorithmes

- Patel, A. _Introduction to the A\* Algorithm_. Red Blob Games. https://www.redblobgames.com/pathfinding/a-star/introduction.html
- Nystrom, R. (2014). « State ». _Game Programming Patterns_. https://gameprogrammingpatterns.com/state.html
- Notes de cours https://www.nicolasbourre.com/0sw_notes_cours/

### Godot

- Documentation officielle de Godot 4 : https://docs.godotengine.org/fr/stable/
  - _Singletons (Autoload)_
  - _Sauvegarder des parties_ (FileAccess, JSON)
  - Classes `Area2D`, `PhysicsDirectSpaceState2D`, `AnimatedSprite2D`, `Tween`, `AudioServer`
- Notes de cours : machine à états du joueur (`BaseState`, `StateMachine`) et chapitre _Jouer des sons et de la musique dans Godot_ (projet `c09_audio`).

### Images

- Personnages, décors, meubles, plats et boutons : générés avec **Chatgpt**.


### Sons et musique

- Effets sonores : packs _Interface Sounds_, _RPG Audio_ et _Music Jingles_ de **Kenney** (licence CC0). https://kenney.nl/assets
- Musique de Menu Principal : _African cafe (Mysterious African Musique)_ sur **pixabay**. https://pixabay.com/music/search/african%20cafe%20/.
- Musique de jeu : _African cafe slow (Addis jazz)_ sur **pixabay**. https://pixabay.com/music/search/african%20cafe%20slow/.
