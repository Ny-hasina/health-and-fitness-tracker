# FitLife — Application de Fitness & Santé

<p align="center">
  <img src="screenshots/home.png" width="200"/>
  <img src="screenshots/workout.png" width="200"/>
  <img src="screenshots/exercises.png" width="200"/>
  <img src="screenshots/progress.png" width="200"/>
</p>

## Description

FitLife est une application mobile de fitness et santé développée avec Flutter.
Elle permet de suivre ses séances sportives, consulter une bibliothèque d'exercices,
visualiser sa progression et gérer son profil utilisateur.

---

## Fonctionnalités

- **Authentification** — Inscription, connexion, déconnexion avec persistance de session
- **Dashboard** — Statistiques du mois (séances, calories, minutes)
- **Séances (CRUD)** — Créer, lire, modifier et supprimer des séances sportives
- **Exercices** — Bibliothèque d'exercices depuis une API REST avec recherche et filtres
- **Progrès** — Graphiques d'évolution (séances par semaine, courbe de poids)
- **Profil** — Gestion des informations personnelles et objectifs fitness
- **Stockage local** — Toutes les données utilisateur persistées en SQLite
- **Design** — Interface moderne noir et blanc, responsive

---

## Architecture MVC

Le projet suit strictement l'architecture **MVC (Model — View — Controller)** :
lib/
├── models/                  # M — Modèles de données
│   ├── user_model.dart
│   ├── exercise_model.dart
│   ├── workout_model.dart
│   └── weight_entry_model.dart
│
├── views/                   # V — Interfaces graphiques
│   ├── auth/
│   │   ├── login_view.dart
│   │   └── register_view.dart
│   ├── home/
│   │   └── home_view.dart
│   ├── workout/
│   │   ├── workout_list_view.dart
│   │   └── add_workout_view.dart
│   ├── exercises/
│   │   └── exercise_list_view.dart
│   ├── progress/
│   │   └── progress_view.dart
│   └── profile/
│       └── profile_view.dart
│
├── controllers/             # C — Logique métier
│   ├── auth_controller.dart
│   ├── workout_controller.dart
│   └── exercise_controller.dart
│
├── services/                # Accès aux données
│   ├── database_service.dart   # SQLite
│   └── api_service.dart        # API REST
│
├── widgets/                 # Composants réutilisables
│   ├── custom_button.dart
│   └── custom_text_field.dart
│
├── utils/                   # Constantes et utilitaires
│   ├── constants.dart
│   └── validators.dart
│
└── routes/
└── app_routes.dart
### Rôle de chaque couche

| Couche | Rôle | Exemple |
|--------|------|---------|
| **Model** | Définit la structure des données et la sérialisation JSON/SQLite | `WorkoutModel.fromJson()` |
| **View** | Affiche l'interface, gère les interactions utilisateur | `WorkoutListView` |
| **Controller** | Traite la logique métier, fait le pont View ↔ Service | `WorkoutController.addWorkout()` |
| **Service** | Accès direct aux données (SQLite, API REST) | `DatabaseService.createWorkout()` |

---

## Technologies utilisées

| Technologie | Usage |
|-------------|-------|
| Flutter / Dart | Framework mobile |
| SQLite (sqflite) | Stockage local |
| SharedPreferences | Session utilisateur |
| HTTP | Consommation API REST |
| ExerciseDB API | Bibliothèque d'exercices |
| fl_chart | Graphiques de progression |
| google_fonts | Typographie (Inter) |
| go_router | Navigation entre écrans |

---

## Prérequis

- Flutter SDK **3.x+**
- Dart SDK **3.x+**
- Android Studio ou VS Code
- Un émulateur Android/iOS ou un appareil physique
- Une clé API **ExerciseDB** (RapidAPI) — gratuite

---

## Installation

**1. Cloner le dépôt**
```bash
git clone https://github.com/Ny-hasina/health-and-fitness-tracker
cd health-and-fitness-tracker
```

**2. Installer les dépendances**
```bash
flutter pub get
```
**3. Configurer la clé API**

Copier le fichier exemple et y ajouter la clé :
```bash
cp lib/config/api_config.example.dart lib/config/api_config.dart
```
Puis ouvrir `lib/config/api_config.dart` et remplacer `VOTRE_CLE_ICI`
par la clé obtenue gratuitement sur
[rapidapi.com/justin-WFnsXH_t6/api/exercisedb](https://rapidapi.com/justin-WFnsXH_t6/api/exercisedb)

**4. Lancer l'application**
```bash
flutter run
```

---

## Captures d'écran

| Login | Register | Home |
|-------|----------|------|
| ![Login](screenshots/login.png) | ![Register](screenshots/register.png) | ![Home](screenshots/home.png) |

| Séances | Exercices | Progrès | Profil |
|---------|-----------|---------|--------|
| ![Workouts](screenshots/workout.png) | ![Exercises](screenshots/exercises.png) | ![Progress](screenshots/progress.png) | ![Profile](screenshots/profile.png) |

---

## Structure de la base de données

```sql
-- Utilisateurs
CREATE TABLE users (
  id       INTEGER PRIMARY KEY AUTOINCREMENT,
  name     TEXT    NOT NULL,
  email    TEXT    NOT NULL UNIQUE,
  password TEXT    NOT NULL,
  age      INTEGER,
  weight   REAL,
  height   REAL,
  goal     TEXT
);

-- Séances sportives
CREATE TABLE workouts (
  id               INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id          INTEGER NOT NULL,
  title            TEXT    NOT NULL,
  type             TEXT    NOT NULL,
  duration_minutes INTEGER NOT NULL,
  calories_burned  INTEGER,
  date             TEXT    NOT NULL,
  notes            TEXT,
  FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Suivi du poids
CREATE TABLE weight_entries (
  id      INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INTEGER NOT NULL,
  weight  REAL    NOT NULL,
  date    TEXT    NOT NULL,
  FOREIGN KEY (user_id) REFERENCES users(id)
);
```

---

## Auteure

| Nom | GitHub |
|-----|--------|
| ANDRIANJAKA Ambinintsoa Ny Hasina | [@Ny-hasina](https://github.com/Ny-hasina) |


---
