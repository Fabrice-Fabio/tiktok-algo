# TikTok Algorithm — Mini Flutter App
## Spec technique complète · Dev Branch EP01

---

## Table des matières

1. [Contexte et objectif](#1-contexte-et-objectif)
2. [Ce qu'on simule vs ce qu'on ne simule pas](#2-ce-quon-simule-vs-ce-quon-ne-simule-pas)
3. [Les concepts mathématiques utilisés](#3-les-concepts-mathématiques-utilisés)
4. [Architecture de l'app](#4-architecture-de-lapp)
5. [Le modèle de données](#5-le-modèle-de-données)
6. [Le moteur de recommandation](#6-le-moteur-de-recommandation)
7. [Screen 1 — Video Feed](#7-screen-1--video-feed)
8. [Screen 2 — Algorithm Inspector](#8-screen-2--algorithm-inspector)
9. [Screen 3 — Tiered Testing](#9-screen-3--tiered-testing)
10. [State management — Provider](#10-state-management--provider)
11. [Structure des fichiers](#11-structure-des-fichiers)
12. [Ce qu'on explique en vidéo avec ce code](#12-ce-quon-explique-en-vidéo-avec-ce-code)

---

## 1. Contexte et objectif

Cette app Flutter est construite pour l'épisode 1 de **Dev Branch** — une chaîne YouTube qui décortique les apps et outils tech sous l'angle engineering.

L'objectif n'est pas de reproduire TikTok. C'est de **rendre visible et interactif** le fonctionnement de son algorithme de recommandation, pour qu'on puisse l'expliquer en vidéo en le montrant tourner en direct.

L'app simule les 3 mécaniques fondamentales de l'algo TikTok :
- La construction et mise à jour du vecteur utilisateur
- Le calcul de similarité entre user et vidéos (nearest neighbor)
- La propagation d'une vidéo à travers les pools de distribution

---

## 2. Ce qu'on simule vs ce qu'on ne simule pas

### Ce qu'on simule ✅

| Mécanique | Comment on la simule |
|-----------|----------------------|
| Vecteurs utilisateur et vidéo | Listes de 5 `double` représentant des dimensions de goût |
| Mise à jour du vecteur user | Formule mathématique appliquée à chaque interaction |
| Calcul de similarité | Cosine similarity codée à la main en Dart |
| Ranking des vidéos | Tri par score décroissant après chaque interaction |
| Cold start | User démarre avec un vecteur neutre `[0.5, 0.5, 0.5, 0.5, 0.5]` |
| Tiered testing | Simulation stochastique des 4 pools avec seuil configurable |

### Ce qu'on ne simule pas ❌

| Ce que fait le vrai TikTok | Pourquoi on ne le fait pas |
|---------------------------|---------------------------|
| Training ML (apprentissage des vecteurs) | Nécessite des milliards de données et des GPUs |
| Vecteurs à 256+ dimensions | 5 dimensions suffisent pour illustrer la mécanique |
| Cuckoo hashing / collisionless embedding | Optimisation système, pas pertinent pour l'explication |
| Traitement vidéo réel (transcoding, CDN) | Hors scope — on parle de l'algo, pas de l'infra |
| Données réelles d'utilisateurs | On simule des vidéos et des interactions à la main |

### La nuance importante à comprendre

Le vrai ML de TikTok **apprend les vecteurs automatiquement** à partir de milliards d'interactions. Un réseau de neurones ajuste les poids tout seul pour maximiser l'engagement.

Nous on **part avec les vecteurs déjà construits** (on les écrit à la main) et on applique la même logique d'inférence — cosine similarity, update, ranking. 

> C'est comme la différence entre fabriquer les ingrédients (ML training) et cuisiner la recette (inférence). On fait la cuisine. La math est identique.

---

## 3. Les concepts mathématiques utilisés

### 3.1 Le vecteur

Un vecteur est une **liste ordonnée de nombres**. Chaque nombre représente une dimension.

```
video_dance   = [0.9, 0.1, 0.8, 0.2, 0.5]
video_cooking = [0.1, 0.8, 0.2, 0.9, 0.3]
user_A        = [0.7, 0.2, 0.6, 0.3, 0.4]
```

Dans notre app, on utilise **5 dimensions** qui représentent des catégories de contenu :

| Index | Dimension | Description |
|-------|-----------|-------------|
| 0 | Entertainment | Contenu fun, danse, humour |
| 1 | Education | Tutoriels, explications |
| 2 | Lifestyle | Fitness, food, travel |
| 3 | Tech | Tech, code, gadgets |
| 4 | Music | Musique, covers, beats |

> Note : dans le vrai TikTok, ces dimensions ne sont pas labellisées. Le modèle les invente. On les labellise ici uniquement pour rendre la chose pédagogique.

### 3.2 La cosine similarity

C'est la formule qu'on utilise pour mesurer à quel point deux vecteurs sont proches — donc à quel point une vidéo correspond à un utilisateur.

**Formule :**

```
cosine_similarity(A, B) = (A · B) / (||A|| × ||B||)
```

- `A · B` = produit scalaire = somme de (A[i] × B[i]) pour chaque dimension
- `||A||` = magnitude de A = racine carrée de la somme des carrés
- Résultat entre **-1 et 1** (dans notre cas entre **0 et 1** car nos valeurs sont positives)

**En Dart :**

```dart
double cosineSimilarity(List<double> a, List<double> b) {
  double dotProduct = 0;
  double magnitudeA = 0;
  double magnitudeB = 0;

  for (int i = 0; i < a.length; i++) {
    dotProduct += a[i] * b[i];
    magnitudeA += a[i] * a[i];
    magnitudeB += b[i] * b[i];
  }

  if (magnitudeA == 0 || magnitudeB == 0) return 0;
  return dotProduct / (sqrt(magnitudeA) * sqrt(magnitudeB));
}
```

**Pourquoi cosine similarity et pas distance euclidienne ?**

La distance euclidienne mesure l'écart absolu entre deux points.
La cosine similarity mesure l'**angle** entre deux vecteurs — elle ignore la magnitude et se concentre sur la direction. C'est plus pertinent pour comparer des goûts : un user qui aime "beaucoup" la tech et un qui aime "un peu" la tech vont dans la même direction, même si leurs magnitudes diffèrent.

### 3.3 La mise à jour du vecteur utilisateur

Quand un user interagit avec une vidéo, son vecteur se **déplace** vers (ou loin de) le vecteur de cette vidéo.

**Formule :**

```
new_user_vector[i] = user_vector[i] + (learning_rate × signal × (video_vector[i] - user_vector[i]))
```

- `learning_rate` = vitesse d'apprentissage (on utilise 0.1)
- `signal` = poids de l'action

**Poids des actions :**

| Action | Signal | Explication |
|--------|--------|-------------|
| Watch (jusqu'au bout) | +0.8 | Signal fort — l'attention ne ment pas |
| Replay | +1.0 | Signal maximum — intentionnel |
| Like | +0.4 | Signal modéré — facile à faker |
| Skip | -0.3 | Signal négatif — éloigne le vecteur |

**Exemple concret :**

```
user_vector   = [0.5, 0.5, 0.5, 0.5, 0.5]  ← vecteur neutre au départ
video_vector  = [0.9, 0.1, 0.8, 0.2, 0.3]  ← vidéo de danse
action        = Watch → signal = 0.8
learning_rate = 0.1

nouvelle dimension 0 :
0.5 + (0.1 × 0.8 × (0.9 - 0.5)) = 0.5 + 0.032 = 0.532

→ le user s'est légèrement rapproché de la dimension "entertainment"
```

Après plusieurs interactions, le vecteur user converge vers ses vrais goûts.

---

## 4. Architecture de l'app

```
┌─────────────────────────────────────────────────────┐
│                     Flutter App                      │
│                                                      │
│  ┌──────────────────────────────────────────────┐   │
│  │              AppState (Provider)              │   │
│  │                                              │   │
│  │   User user          ← vecteur qui évolue   │   │
│  │   List<Video> videos ← vidéos avec vecteurs │   │
│  │   List<Video> ranked ← triées par score     │   │
│  │   RecommendationEngine engine               │   │
│  └──────────────────────────────────────────────┘   │
│            ↑              ↑              ↑           │
│     ┌──────┴───┐   ┌──────┴───┐   ┌─────┴────┐      │
│     │ Screen 1 │   │ Screen 2 │   │ Screen 3 │      │
│     │  Feed    │   │Inspector │   │  Tiered  │      │
│     └──────────┘   └──────────┘   └──────────┘      │
│                                                      │
│  ┌──────────────────────────────────────────────┐   │
│  │         RecommendationEngine (pure Dart)     │   │
│  │                                              │   │
│  │   cosineSimilarity(a, b) → double           │   │
│  │   updateUserVector(user, video, action)     │   │
│  │   rankVideos(user, videos) → List<Video>    │   │
│  │   simulatePool(video, threshold) → bool     │   │
│  └──────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────┘
```

**Principe clé :** Les 3 écrans partagent le même `AppState`. Toute interaction sur le Screen 1 se répercute automatiquement sur le Screen 2. L'engine est une classe pure sans Flutter — testable indépendamment.

---

## 5. Le modèle de données

### Video

```dart
class Video {
  final String id;
  final String title;
  final String category;
  final String emoji;        // pour l'affichage visuel
  final int durationSeconds;
  final List<double> vector; // 5 dimensions

  Video({
    required this.id,
    required this.title,
    required this.category,
    required this.emoji,
    required this.durationSeconds,
    required this.vector,
  });
}
```

### User

```dart
class User {
  List<double> vector;        // 5 dimensions, évolue avec les interactions
  List<Interaction> history;  // historique des actions

  User({
    List<double>? vector,
  }) : vector = vector ?? [0.5, 0.5, 0.5, 0.5, 0.5]; // cold start neutre
}
```

### Interaction

```dart
enum UserAction { watch, replay, like, skip }

class Interaction {
  final String videoId;
  final UserAction action;
  final DateTime timestamp;
}
```

### Les vidéos simulées (données hardcodées)

```dart
final List<Video> seedVideos = [
  Video(id: '1', title: 'Insane dance challenge 🕺', category: 'Entertainment',
        emoji: '🕺', durationSeconds: 30,
        vector: [0.9, 0.0, 0.3, 0.1, 0.7]),

  Video(id: '2', title: 'How to build a REST API', category: 'Tech',
        emoji: '💻', durationSeconds: 120,
        vector: [0.1, 0.8, 0.2, 0.9, 0.0]),

  Video(id: '3', title: 'Easy pasta recipe', category: 'Lifestyle',
        emoji: '🍝', durationSeconds: 60,
        vector: [0.2, 0.5, 0.9, 0.1, 0.1]),

  Video(id: '4', title: 'Flutter tutorial for beginners', category: 'Tech',
        emoji: '📱', durationSeconds: 180,
        vector: [0.1, 0.9, 0.1, 0.95, 0.0]),

  Video(id: '5', title: 'Lo-fi beats to code to', category: 'Music',
        emoji: '🎵', durationSeconds: 45,
        vector: [0.4, 0.2, 0.3, 0.5, 0.9]),

  Video(id: '6', title: 'Morning workout routine', category: 'Lifestyle',
        emoji: '💪', durationSeconds: 90,
        vector: [0.3, 0.4, 0.95, 0.1, 0.2]),

  Video(id: '7', title: 'Comedian does impressions', category: 'Entertainment',
        emoji: '😂', durationSeconds: 25,
        vector: [0.95, 0.0, 0.1, 0.0, 0.3]),

  Video(id: '8', title: 'Explain neural networks simply', category: 'Education',
        emoji: '🧠', durationSeconds: 150,
        vector: [0.1, 0.95, 0.0, 0.8, 0.1]),
];
```

---

## 6. Le moteur de recommandation

C'est la classe centrale. Elle ne contient aucun widget Flutter — que de la logique pure en Dart.

```dart
class RecommendationEngine {

  // Cosine similarity entre deux vecteurs
  double cosineSimilarity(List<double> a, List<double> b) { ... }

  // Met à jour le vecteur user selon l'action effectuée
  void updateUserVector(User user, Video video, UserAction action) { ... }

  // Retourne les vidéos triées par score pour ce user
  List<RankedVideo> rankVideos(User user, List<Video> videos) { ... }

  // Simule un pool du tiered testing
  // Retourne true si le seuil est dépassé (vidéo avance)
  PoolResult simulatePool(Video video, int poolSize, double threshold) { ... }
}
```

### RankedVideo — objet retourné par rankVideos

```dart
class RankedVideo {
  final Video video;
  final double score; // cosine similarity avec le user actuel, entre 0 et 1
}
```

### PoolResult — objet retourné par simulatePool

```dart
class PoolResult {
  final int poolSize;                // nombre de personnes dans ce pool
  final double watchTimeRate;        // taux de watch time généré
  final double completionRate;       // taux de complétion généré
  final double threshold;            // seuil requis pour avancer
  final bool passed;                 // a-t-on dépassé le seuil ?
  final bool boostedByInteraction;   // a-t-on bénéficié du boost Screen 1 ?
}
```

---

## 7. Screen 1 — Video Feed

### Ce qu'on voit

- Liste scrollable de cards vidéo
- Chaque card affiche : emoji, titre, catégorie, durée, score de match en %
- 4 boutons d'action sur chaque card : Watch / Replay / Like / Skip
- En bas de l'écran : le vecteur user affiché sous forme de 5 mini-barres colorées
- Un compteur d'interactions effectuées

### Ce qui se passe quand on appuie sur un bouton

```
1. AppState.interact(video, action) est appelé
2. engine.updateUserVector(user, video, action) met à jour user.vector
3. engine.rankVideos(user, videos) recalcule les scores
4. AppState notifie les listeners → UI se rebuilde
5. La liste se re-trie visuellement (avec animation)
6. Le vecteur user en bas de l'écran se met à jour
```

### Ce qu'on gère

- `ChangeNotifier` sur `AppState` pour le rebuild automatique
- Animation de re-tri de la liste (`AnimatedList` ou simple `setState`)
- Affichage du vecteur user en 5 barres de progression horizontales
- Calcul et affichage du score de match en % sur chaque card

---

## 8. Screen 2 — Algorithm Inspector

### Ce qu'on voit

- En haut : le vecteur utilisateur en 5 barres labellisées (Entertainment, Education, etc.)
- En dessous : la liste de toutes les vidéos avec pour chacune :
  - Son vecteur en 5 mini-barres
  - Son score de cosine similarity avec le user affiché en %
  - Une barre de progression représentant ce score
- La vidéo avec le score le plus élevé est surlignée en vert → c'est la prochaine recommandation

### Ce qui se passe en temps réel

Quand le user interagit sur le Screen 1, le Screen 2 se met à jour automatiquement car les deux écrans lisent le même `AppState`. Les scores changent, l'ordre change, la vidéo surlignée peut changer.

### Ce qu'on gère

- Lecture du `AppState` via `Provider.of<AppState>`
- Calcul et tri des scores à l'affichage
- Mise en évidence visuelle du meilleur match
- Labels des 5 dimensions pour rendre les barres lisibles

---

## 9. Screen 3 — Tiered Testing

### Rôle de cet écran

Cet écran simule comment une vidéo se propage à travers les pools de distribution de TikTok. Il répond à la question : *"Pourquoi une vidéo peut-elle devenir virale des semaines après avoir été postée ?"*

**Important — ce que le vecteur d'une vidéo représente ici :**
Le vecteur d'une vidéo est fixe — il est calculé une fois à l'upload et ne change jamais. Ce qui évolue dans le tiered testing c'est uniquement l'audience exposée et les métriques d'engagement mesurées à chaque pool.

### Lien avec le Screen 1

C'est ici que les deux écrans se connectent. Quand le user interagit avec une vidéo sur le Screen 1 (Watch, Replay, Like), l'`AppState` enregistre ces interactions dans l'historique de la vidéo. Sur le Screen 3, cet historique influence le score d'engagement de base de la vidéo dans la simulation.

```
Screen 1 — user regarde "Dance challenge" jusqu'au bout (Watch)
     ↓
AppState enregistre : video_1.interactionScore += 0.8
     ↓
Screen 3 — "Dance challenge" sélectionnée pour le tiered testing
     ↓
simulatePool utilise interactionScore comme boost sur baseEngagement
     ↓
La vidéo a statistiquement plus de chances de passer les pools
```

**Ce que ça montre en vidéo :**
> *"Les vidéos que les vrais utilisateurs regardent vraiment jusqu'au bout ont un meilleur signal d'engagement — et donc plus de chances d'avancer dans les pools. Ce n'est pas aléatoire."*

### Le modèle de données — ajout sur Video

On ajoute un champ `interactionScore` à la classe `Video` dans l'`AppState`. Ce score est initialisé à `0.0` et s'incrémente à chaque interaction du user sur le Screen 1 :

```dart
// Dans AppState — map qui stocke le score d'interaction par vidéo
final Map<String, double> _videoInteractionScores = {};

// Mis à jour dans interact()
void interact(Video video, UserAction action) {
  double signal = _signalForAction(action); // Watch=0.8, Replay=1.0, Like=0.4, Skip=-0.3
  _videoInteractionScores[video.id] = 
      (_videoInteractionScores[video.id] ?? 0.0) + signal;
  
  _engine.updateUserVector(_user, video, action);
  _ranked = _engine.rankVideos(_user, _videos);
  notifyListeners();
}

// Getter utilisé par le Screen 3
double interactionScoreFor(String videoId) {
  return (_videoInteractionScores[videoId] ?? 0.0).clamp(0.0, 2.0);
}
```

### Ce qu'on voit

- Un sélecteur pour choisir quelle vidéo tester
- Un badge sur chaque vidéo dans le sélecteur indiquant si elle a été interagie sur le Screen 1 (🔥 si score > 0)
- Un slider pour ajuster le seuil d'engagement (0.1 → 0.9)
- Un bouton "Launch simulation"
- 4 cards de pools qui s'animent séquentiellement :

```
Pool 1 : 200 personnes    → métriques générées → passed / stopped
Pool 2 : 2 000 personnes  → métriques générées → passed / stopped
Pool 3 : 20 000 personnes → métriques générées → passed / stopped
Pool 4 : 🚀 VIRAL
```

- Pour chaque pool : watch time rate, completion rate, résultat (✅ ou ❌)
- Message final : "Video went viral 🚀" ou "Distribution stopped at pool X"
- Une note indiquant si le score d'interaction du Screen 1 a boosté la simulation

### La logique de simulation — avec boost Screen 1

```dart
PoolResult simulatePool(
  Video video, 
  int poolSize, 
  double threshold,
  double interactionBoost, // ← vient du Screen 1 via AppState
) {
  // Base engagement = moyenne du vecteur de la vidéo (ses caractéristiques intrinsèques)
  double baseEngagement = video.vector.reduce((a, b) => a + b) / video.vector.length;
  
  // Boost = interactions réelles du user sur le Screen 1 (normalisé entre 0 et 0.2)
  double normalizedBoost = (interactionBoost / 2.0) * 0.2;
  
  // Watch time = base + boost + bruit aléatoire
  double watchTimeRate = baseEngagement + normalizedBoost + (Random().nextDouble() * 0.3 - 0.15);
  double completionRate = watchTimeRate * (0.7 + Random().nextDouble() * 0.3);

  watchTimeRate = watchTimeRate.clamp(0.0, 1.0);
  completionRate = completionRate.clamp(0.0, 1.0);

  bool passed = watchTimeRate >= threshold;

  return PoolResult(
    poolSize: poolSize,
    watchTimeRate: watchTimeRate,
    completionRate: completionRate,
    threshold: threshold,
    passed: passed,
    boostedByInteraction: normalizedBoost > 0, // ← flag visuel dans l'UI
  );
}
```

### L'animation step-by-step

```
1. User appuie sur "Launch"
2. Pool 1 apparaît → métriques s'affichent progressivement
3. Après 1.5s → résultat passed/stopped apparaît
4. Si passed → Pool 2 s'anime
5. Si stopped → animation "stopped" + message d'explication
6. Et ainsi de suite jusqu'au Pool 4 (viral)
```

### Ce qu'on gère

- `Future.delayed` pour les animations séquentielles
- `setState` local pour l'avancement de la simulation
- Slider avec valeur entre 0.1 et 0.9 (step 0.05)
- Dropdown pour choisir la vidéo à tester
- Lecture de `appState.interactionScoreFor(video.id)` pour le boost
- Indicateur visuel 🔥 si la vidéo a été boostée par les interactions du Screen 1

---

## 10. State management — Provider

On utilise **Provider** — la solution officielle Flutter pour le state management simple.

### Pourquoi Provider et pas Riverpod ou Bloc ?

Pour ce projet : Provider est suffisant, bien connu, et facile à expliquer en vidéo. Pas besoin de la complexité de Riverpod ou Bloc pour gérer un état aussi simple.

### AppState

```dart
class AppState extends ChangeNotifier {
  final RecommendationEngine _engine = RecommendationEngine();
  
  User _user = User();
  final List<Video> _videos = List.from(seedVideos);
  List<RankedVideo> _ranked = [];

  // Getters
  User get user => _user;
  List<RankedVideo> get ranked => _ranked;
  List<Video> get videos => _videos;

  AppState() {
    _ranked = _engine.rankVideos(_user, _videos);
  }

  // Appelé depuis les 3 screens
  void interact(Video video, UserAction action) {
    _engine.updateUserVector(_user, video, action);
    _ranked = _engine.rankVideos(_user, _videos);
    notifyListeners(); // ← déclenche le rebuild sur tous les screens
  }

  void resetUser() {
    _user = User();
    _ranked = _engine.rankVideos(_user, _videos);
    notifyListeners();
  }
}
```

### Comment les screens s'abonnent

```dart
// Dans n'importe quel widget des 3 screens :
final appState = Provider.of<AppState>(context);

// Lecture du vecteur user
appState.user.vector

// Lecture de la liste rankée
appState.ranked

// Déclencher une interaction
appState.interact(video, UserAction.watch);
```

---

## 11. Structure des fichiers

```
lib/
├── main.dart                    ← entry point, Provider setup, BottomNav
│
├── models/
│   ├── video.dart               ← classe Video + seedVideos
│   ├── user.dart                ← classe User + Interaction
│   └── pool_result.dart         ← classe PoolResult + RankedVideo
│
├── engine/
│   └── recommendation_engine.dart ← toute la logique math pure
│
├── state/
│   └── app_state.dart           ← AppState ChangeNotifier
│
└── screens/
    ├── feed_screen.dart         ← Screen 1
    ├── inspector_screen.dart    ← Screen 2
    └── tiered_screen.dart       ← Screen 3
```

---

## 12. Ce qu'on explique en vidéo avec ce code

Ce tableau résume quoi montrer à l'écran pour chaque concept expliqué.

| Concept expliqué | Ce qu'on montre dans l'app |
|-----------------|---------------------------|
| "TikTok transforme tout en vecteurs" | Screen 2 → les barres colorées de chaque vidéo |
| "Le cold start — vecteur neutre au départ" | Screen 1 → vecteur user à `[0.5, 0.5, 0.5, 0.5, 0.5]` au lancement |
| "Watch time est le signal le plus fort" | Screen 1 → appuyer Watch vs Like → voir le vecteur changer plus ou moins |
| "L'algo calcule la proximité entre user et vidéo" | Screen 2 → les scores de cosine similarity en % |
| "La prochaine recommandation c'est le nearest neighbor" | Screen 2 → la vidéo surlignée en vert |
| "Les vidéos passent par des pools successifs" | Screen 3 → l'animation des 4 pools |
| "Le seuil détermine si une vidéo avance" | Screen 3 → slider threshold → voir l'impact |
| "Une vidéo peut devenir virale des semaines après" | Screen 3 → baisser le threshold → plus de pools dépassés |
| "Les vraies interactions boostent la propagation" | Screen 1 → Watch une vidéo → Screen 3 → même vidéo → 🔥 boost visible |

---

## Sources

| Source | Type | Lien |
|--------|------|------|
| TikTok Newsroom — How TikTok recommends videos | Officiel TikTok | newsroom.tiktok.com/en-us/how-tiktok-recommends-videos-for-you |
| Monolith: Real Time Recommendation System With Collisionless Embedding Table | ByteDance · RecSys 2022 | arxiv.org/abs/2209.07663 |
| ByteDance/monolith | GitHub officiel | github.com/bytedance/monolith |

---

*Dev Branch · EP01 · Under The Hood — TikTok*
