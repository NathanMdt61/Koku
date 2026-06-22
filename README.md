# Koku 🎌

> Ta watch list animé tout-en-un — suis tes animés, reçois les alertes de sortie, note et donne ton avis, sur toutes les plateformes.

---

## 👤 À propos du développeur

**Nathan** — étudiant en reconversion, ayant suivi le bootcamp **Le Wagon Bordeaux** (Ruby on Rails, JavaScript, HTML/CSS, bases de données, APIs). Niveau débutant-intermédiaire, à l'aise avec Rails et la logique MVC. Ce projet est construit en solo dans un objectif d'apprentissage et de portfolio freelance.

---

## 🎯 But du projet

Koku résout un problème simple : en tant que fan d'animés qui regarde sur **Crunchyroll, ADN, Netflix** et d'autres plateformes, il n'existe pas d'endroit centralisé pour :

- Savoir **où j'en suis** dans chaque animé
- Savoir **quand sort le prochain épisode**
- Savoir si **une nouvelle saison est annoncée**
- **Noter et donner son avis** sur les animés regardés
- Avoir une **vue agenda** des sorties de la semaine

L'ambiance visuelle s'inspire de **Crunchyroll**, **MyAnimeList** et **AniList** : thème sombre, élégant, accents violets, typographie nette (Sora pour les titres, Manrope pour le reste).

---

## 🛠️ Stack technique

| Couche | Techno | Pourquoi |
|---|---|---|
| Backend | **Ruby on Rails 8.1** | Stack Le Wagon, MVC propre. Version 8 car c'est celle installée en local (compatible avec ce qui a été appris en formation). |
| Base de données | **PostgreSQL** | Arrays natifs (tags des avis), UUID en clé primaire, robuste. |
| Frontend | **Tailwind CSS v4** | Utility-first, thème sombre custom défini en variables CSS (`app/assets/tailwind/application.css`). |
| JS | **Hotwire (Turbo + Stimulus)** | Pas de React/Vue — reste dans l'écosystème Rails. Un seul contrôleur Stimulus pour l'instant (menu mobile). |
| Auth | **Devise** | Inscription/connexion par email + mot de passe, avec un champ `username` ajouté en plus du standard Devise. |
| HTTP client | **Faraday** | `AnilistService` interroge l'API GraphQL publique d'AniList pour peupler le catalogue. |
| Background jobs | **Solid Queue** (au lieu de Sidekiq + Redis) | Rails 8 embarque Solid Queue par défaut (jobs stockés en base, pas de Redis à installer/lancer). Même rôle que prévu initialement, une dépendance système en moins. |
| Déploiement | À définir | Render/Heroku envisageables (cf. pistes d'évolution). |

> **Note** : une première version de ce README proposait React + Vite pour une maquette front-end sans backend. Après discussion, le projet a été construit en **Rails complet avec vraie base de données et vraie authentification**, conformément à la stack apprise au Wagon.

---

## 📁 Structure du projet

```
app/
├── controllers/
│   ├── home_controller.rb               # Landing page (déconnecté) / dashboard (connecté)
│   ├── animes_controller.rb             # Catalogue (filtres/recherche) + fiche animé
│   ├── watchlist_entries_controller.rb  # Ma liste : ajout, statut, "+ Ép. suivant"
│   ├── reviews_controller.rb            # Notes & avis
│   ├── notifications_controller.rb      # Historique des alertes
│   └── profiles_controller.rb           # Stats perso + genres favoris
├── models/
│   ├── user.rb, anime.rb, genre.rb, anime_genre.rb
│   └── watchlist_entry.rb, review.rb, episode.rb, notification.rb
├── services/
│   ├── anilist_service.rb        # Requêtes GraphQL vers AniList + mapping vers Anime
│   └── episode_sync_service.rb   # Resync les animés en cours, crée des notifications
├── jobs/
│   └── episode_sync_job.rb       # Déclenché toutes les heures via Solid Queue (config/recurring.yml)
├── helpers/
│   └── application_helper.rb     # Badges de statut, libellés FR, format de score (8,7)
└── views/
    ├── home/, animes/, watchlist_entries/, profiles/, notifications/
    ├── devise/                   # Vues d'auth personnalisées (thème sombre)
    └── shared/                   # _navbar, _footer, _status_badge
db/
├── migrate/                      # 8 migrations, clés primaires UUID partout
└── seeds.rb                      # Crée les genres + synchronise ~100 animés depuis AniList
```

---

## 🗄️ Schéma de base de données

```
users
  └── has_many watchlist_entries, reviews, notifications

animes
  └── has_many watchlist_entries, reviews, episodes, notifications
  └── has_many genres (via anime_genres)

genres
  └── has_many animes (via anime_genres)
```

Toutes les tables utilisent un `id` de type **UUID**. Contraintes d'unicité : un seul `watchlist_entry` et un seul `review` par couple `(user, anime)`.

| Table | Rôle |
|---|---|
| `users` | Compte (email, mot de passe via Devise, `username`, `avatar_url`) |
| `animes` | Catalogue synchronisé depuis AniList (`anilist_id`, titre, synopsis, cover, statut, studio, score…) |
| `genres` / `anime_genres` | Taxonomie many-to-many, genres traduits en français |
| `watchlist_entries` | Table centrale : statut (`watching`/`completed`/`on_hold`/`dropped`/`plan_to_watch`), épisode/saison en cours, favori |
| `reviews` | Note sur 10, avis texte libre, tags (array Postgres) |
| `episodes` | Prévu pour la vue agenda détaillée (non peuplé pour l'instant, voir pistes d'évolution) |
| `notifications` | Générées par `EpisodeSyncService` (nouvel épisode, fin de diffusion) |

---

## 🖥️ Pages

| Route | Description |
|---|---|
| `/` | Landing page (hero + tendances + nouveautés + CTA) si déconnecté ; dashboard "Cette semaine" si connecté |
| `/animes` | Catalogue : recherche par titre, filtres genre/année/statut, pagination |
| `/animes/:id` | Fiche animé : synopsis, stats (score, classement, studio, saison), prochain épisode, avis |
| `/watchlist_entries` | **Ma liste** : onglets En cours / Finis / À voir, barre de progression, bouton "+ Ép. suivant" |
| `/profile` | Stats perso (animés vus, épisodes regardés, note moyenne, jours de visionnage estimés), genres favoris, mieux notés |
| `/notifications` | Historique des alertes (nouvel épisode, fin de diffusion) |
| `/users/sign_up`, `/users/sign_in` | Authentification Devise (thème sombre personnalisé) |

---

## 🔌 API externe

**AniList** (`https://graphql.anilist.co`, GraphQL, sans clé) est utilisée par `AnilistService` pour :
- peupler le catalogue (`rails db:seed`, ~100 animés sur 4 pages)
- resynchroniser les animés en cours toutes les heures (`EpisodeSyncJob` via Solid Queue) : prochain épisode, fin de diffusion → génère des `Notification` pour chaque utilisateur qui suit l'animé concerné

L'intégration Jikan (MyAnimeList) prévue dans le brief initial n'a pas été implémentée — AniList suffit largement pour peupler le catalogue.

---

## 🎨 Choix de design

- **Couleurs** : fond `#0c0c0e`, surfaces `#141417/#161619/#18181c`, accent violet `#534AB7` (→ `#7c72ec` clair), score doré `#FFD25A`. Statuts : violet = en cours, vert `#36C28B` = terminé, orange `#F0883E` = à venir.
- **Typographie** : Sora 700/800 pour les titres, Manrope 400→800 pour le reste — chargées via Google Fonts dans `app/assets/tailwind/application.css`.
- **Tailwind v4** : thème défini en CSS pur (`@theme`), pas de `tailwind.config.js`.
- **Format français** : virgule décimale pour les scores (`8,7`), dates et mois en français (`config/locales/fr.yml`).
- Cards animé avec hover `translateY(-7px)` + glow violet, grilles responsive 6 → 2 colonnes, menu mobile en burger (Stimulus).

---

## 🚀 Installation & lancement

```bash
# Installer les dépendances Ruby
bundle install

# Créer et migrer la base de données
rails db:create
rails db:migrate

# Peupler les genres + ~100 animés depuis AniList (nécessite une connexion internet)
rails db:seed

# Lancer le serveur (+ le watcher Tailwind en parallèle)
bin/dev
```

L'app est accessible sur `http://localhost:3000`.

---

## 🗺️ Pistes d'évolution

- **Onboarding** (`/onboarding`, choix des genres préférés) : prévu dans les wireframes, pas encore implémenté.
- **Table `episodes`** : créée mais non peuplée — permettrait une vraie vue "Cette semaine" épisode par épisode plutôt que basée uniquement sur `anime.next_episode_at`.
- **Pagination** : maison (offset/limit), une gem comme Pagy serait plus robuste à grande échelle.
- **Tests** : structure Minitest générée par défaut, à compléter (modèles, services, contrôleurs).
- **Déploiement** : Kamal est déjà configuré par défaut (Rails 8), Render reste une alternative simple.
- **Phase 2 (social)** : amis, watch list partagée, commentaires — cf. roadmap initiale, non démarré.
