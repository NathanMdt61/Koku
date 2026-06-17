# Koku 🎌

> Ta watch list animé tout-en-un — suis tes animés, reçois les alertes de sortie, note et donne ton avis, sur toutes les plateformes.

---

## 👤 À propos du développeur

**Nathan** — étudiant en reconversion, ayant suivi le bootcamp **Le Wagon Bordeaux** (Ruby on Rails, JavaScript, HTML/CSS, bases de données, APIs). Niveau débutant-intermédiaire, à l'aise avec Rails et la logique MVC. Ce projet est construit en solo dans un objectif d'apprentissage et de portfolio freelance.

Stack apprise au Wagon : Ruby · Rails · PostgreSQL · JavaScript · Stimulus · Tailwind · Git/GitHub · Heroku/Render

---

## 🎯 But du projet

Koku résout un problème simple : en tant que fan d'animés qui regarde sur **Crunchyroll, ADN, Netflix** et d'autres plateformes, il n'existe pas d'endroit centralisé pour :

- Savoir **où j'en suis** dans chaque animé
- Savoir **quand sort le prochain épisode**
- Savoir si **une nouvelle saison est annoncée**
- **Noter et donner son avis** sur les animés regardés
- Avoir une **vue agenda** des sorties de la semaine

L'inspiration visuelle vient de **Crunchyroll**, **MyAnimeList** et **AniList** — une interface propre, fluide, avec un catalogue le plus complet possible.

---

## ✨ Fonctionnalités (Phase 1 — Solo)

### Catalogue
- Parcourir +10 000 animés (via API AniList)
- Filtres : genre, studio, année, statut de diffusion
- Recherche par titre
- Fiche animé complète : synopsis, cover, genres, studio, note moyenne, statut

### Suivi personnel
- Ajouter un animé à sa liste avec un statut :
  - `watching` (en cours)
  - `completed` (fini)
  - `on_hold` (en pause)
  - `dropped` (abandonné)
  - `plan_to_watch` (à voir)
- Suivre sa progression : saison + épisode actuel
- Barre de progression visuelle
- Marquer comme favori

### Sorties & notifications
- Prochain épisode avec date de diffusion
- Alerte "nouvelle saison annoncée"
- Alerte "animé terminé"
- Vue **"Cette semaine"** sur la home : tous les épisodes à venir des animés suivis

### Notes & avis
- Note sur 10 (étoiles)
- Avis texte libre
- Tags : `banger`, `culte`, `déçu`, `chef-d'œuvre`...

### Profil
- Stats : nombre d'animés, épisodes vus, note moyenne donnée
- Genres favoris (auto-calculés)
- Activité récente

### Phase 2 — Social (plus tard)
- Ajouter des amis, voir leurs listes
- Watch list partagée à plusieurs
- Commentaires et discussions
- Classements communautaires

---

## 🗄️ Schéma de base de données

### Vue d'ensemble des relations

```
users
  └── has_many watchlist_entries
  └── has_many reviews
  └── has_many notifications

animes
  └── has_many watchlist_entries
  └── has_many reviews
  └── has_many episodes
  └── has_many notifications
  └── has_and_belongs_to_many genres (via anime_genres)

genres
  └── has_and_belongs_to_many animes (via anime_genres)
```

---

### Table : `users`

| Colonne | Type | Description |
|---|---|---|
| `id` | uuid PK | Identifiant unique |
| `username` | string | Pseudo affiché |
| `email` | string | Email (unique) |
| `password_digest` | string | Hash bcrypt |
| `avatar_url` | string | URL photo de profil |
| `created_at` | datetime | Date d'inscription |

---

### Table : `animes`

| Colonne | Type | Description |
|---|---|---|
| `id` | uuid PK | Identifiant interne |
| `anilist_id` | integer | ID sur l'API AniList (pour sync) |
| `title` | string | Titre principal |
| `title_japanese` | string | Titre japonais |
| `synopsis` | text | Description |
| `cover_url` | string | URL de l'affiche |
| `status` | enum | `airing` / `finished` / `not_yet_aired` / `cancelled` |
| `total_episodes` | integer | Nombre total d'épisodes (null si en cours) |
| `next_episode_at` | datetime | Date du prochain épisode |
| `studio` | string | Studio de production |
| `season_year` | integer | Année de diffusion |
| `avg_score` | decimal | Note moyenne calculée |
| `updated_at` | datetime | Dernière sync API |

---

### Table : `genres`

| Colonne | Type | Description |
|---|---|---|
| `id` | uuid PK | Identifiant |
| `name` | string | Nom (ex: "Shonen") |
| `slug` | string | Slug URL (ex: "shonen") |

---

### Table : `anime_genres` (jointure many-to-many)

| Colonne | Type | Description |
|---|---|---|
| `anime_id` | uuid FK | Référence → animes |
| `genre_id` | uuid FK | Référence → genres |

---

### Table : `watchlist_entries`

C'est la **table centrale** de l'app. Elle relie un utilisateur à un animé et stocke toute sa progression.

| Colonne | Type | Description |
|---|---|---|
| `id` | uuid PK | Identifiant |
| `user_id` | uuid FK | Référence → users |
| `anime_id` | uuid FK | Référence → animes |
| `status` | enum | `watching` / `completed` / `on_hold` / `dropped` / `plan_to_watch` |
| `current_episode` | integer | Épisode actuel |
| `current_season` | integer | Saison actuelle |
| `is_favorite` | boolean | Épinglé en favori |
| `updated_at` | datetime | Dernière mise à jour |

> Contrainte : unicité sur `(user_id, anime_id)` — un seul suivi par animé par utilisateur.

---

### Table : `reviews`

| Colonne | Type | Description |
|---|---|---|
| `id` | uuid PK | Identifiant |
| `user_id` | uuid FK | Référence → users |
| `anime_id` | uuid FK | Référence → animes |
| `score` | integer | Note de 1 à 10 |
| `body` | text | Avis texte libre |
| `tags` | string[] | Tags choisis |
| `created_at` | datetime | Date de l'avis |

> Contrainte : unicité sur `(user_id, anime_id)` — un seul avis par animé par utilisateur.

---

### Table : `episodes`

| Colonne | Type | Description |
|---|---|---|
| `id` | uuid PK | Identifiant |
| `anime_id` | uuid FK | Référence → animes |
| `number` | integer | Numéro d'épisode |
| `season` | integer | Numéro de saison |
| `title` | string | Titre de l'épisode |
| `aired_at` | datetime | Date de diffusion |

> Utilisé pour construire l'agenda "Cette semaine" et déclencher les notifications.

---

### Table : `notifications`

| Colonne | Type | Description |
|---|---|---|
| `id` | uuid PK | Identifiant |
| `user_id` | uuid FK | Référence → users |
| `anime_id` | uuid FK | Référence → animes |
| `type` | enum | `new_episode` / `new_season` / `anime_finished` / `review_reminder` |
| `message` | string | Texte de la notif |
| `read` | boolean | Lu ou non (default: false) |
| `created_at` | datetime | Date de création |

---

## 🖥️ Parcours utilisateur (wireframes)

Les écrans principaux du parcours solo :

```
/accueil         → Landing page + CTA inscription
/inscription     → Créer un compte (email/mdp)
/onboarding      → Choisir ses genres préférés
/home            → Dashboard : agenda semaine + tendances
/catalogue       → Tous les animés + filtres + recherche
/anime/:id       → Fiche animé + prochain épisode + ajouter à la liste
/ma-liste        → Mes animés (tabs : en cours / finis / à voir)
/notation        → Noter et rédiger un avis
/profil          → Stats perso + genres + animés favoris
/notifications   → Historique des alertes
```

Design inspiré de Crunchyroll et AniList : fond sombre, cards avec cover, badges de statut colorés, barre de progression sur chaque animé suivi.

---

## 🔌 APIs externes

### AniList API (GraphQL)
- URL : `https://graphql.anilist.co`
- Gratuite, sans clé API pour les requêtes publiques
- Fournit : catalogue complet, synopsis, covers, genres, studios, dates de diffusion, statut
- Utilisée pour : sync du catalogue, prochains épisodes, nouvelles saisons

**Exemple de requête GraphQL :**
```graphql
query {
  Media(id: 21, type: ANIME) {
    title { romaji french }
    status
    episodes
    nextAiringEpisode {
      airingAt
      episode
    }
    genres
    coverImage { large }
    averageScore
  }
}
```

### Jikan API (MyAnimeList wrapper)
- URL : `https://api.jikan.moe/v4`
- Gratuite, REST, pas de clé API
- Utilisée en complément pour : actus, rankings, données manquantes

---

## 🛠️ Stack technique

| Couche | Techno | Pourquoi |
|---|---|---|
| Backend | **Ruby on Rails 7** | Stack Le Wagon, MVC propre, rapide à scaffolder |
| Base de données | **PostgreSQL** | Arrays natifs (tags), robuste, bien supporté sur Render |
| Frontend | **Tailwind CSS** | Utility-first, parfait pour un design type Crunchyroll |
| JS | **Hotwire (Turbo + Stimulus)** | Pas de React, reste dans l'écosystème Rails |
| Auth | **Devise** | Gem standard Rails pour l'authentification |
| HTTP client | **Faraday** | Requêtes vers AniList et Jikan |
| Background jobs | **Sidekiq + Redis** | Sync périodique des épisodes et envoi des notifs |
| Deploy | **Render.com** | Gratuit pour commencer, simple à configurer |
| Storage | **Active Storage + Cloudinary** | Si stockage local des covers |

---

## 📁 Structure du projet (Rails)

```
koku/
├── app/
│   ├── controllers/
│   │   ├── animes_controller.rb
│   │   ├── watchlist_entries_controller.rb
│   │   ├── reviews_controller.rb
│   │   └── notifications_controller.rb
│   ├── models/
│   │   ├── user.rb
│   │   ├── anime.rb
│   │   ├── genre.rb
│   │   ├── watchlist_entry.rb
│   │   ├── review.rb
│   │   ├── episode.rb
│   │   └── notification.rb
│   ├── services/
│   │   ├── anilist_service.rb        # Requêtes GraphQL AniList
│   │   └── episode_sync_service.rb   # Sync périodique des épisodes
│   └── views/
│       ├── animes/
│       ├── watchlist_entries/
│       ├── reviews/
│       └── profiles/
├── config/
│   └── routes.rb
├── db/
│   ├── migrate/
│   └── schema.rb
└── README.md
```

---

## 🚀 Installation & lancement

```bash
# Cloner le repo
git clone https://github.com/ton-username/koku.git
cd koku

# Installer les dépendances
bundle install

# Créer et migrer la base de données
rails db:create
rails db:migrate

# (Optionnel) Seeder les genres depuis AniList
rails db:seed

# Lancer le serveur
rails server
```

> L'app sera accessible sur `http://localhost:3000`

---

## 🗺️ Roadmap

### v0.1 — MVP
- [ ] Auth (Devise)
- [ ] Catalogue animés (sync AniList)
- [ ] Fiche animé
- [ ] Ajouter à sa liste + statut
- [ ] Suivi épisode/saison

### v0.2 — Enrichissement
- [ ] Notifications (prochain épisode, nouvelle saison)
- [ ] Vue "Cette semaine"
- [ ] Système de notes et avis
- [ ] Page profil avec stats

### v0.3 — Social
- [ ] Système d'amis
- [ ] Watch list partagée
- [ ] Avis publics

---

## 📝 Notes pour Claude Code

Ce projet est développé avec **Claude Code** en assistant. Niveau débutant (Le Wagon), donc privilégier :
- Des explications sur les commandes Rails importantes
- Des migrations claires et commentées
- Du code Rails idiomatique (pas sur-ingénié)
- Tailwind pour tout le CSS — pas de CSS custom sauf si vraiment nécessaire
- Hotwire/Turbo pour le dynamisme — pas de React

L'objectif est un projet **portfolio freelance** propre, déployable sur Render, avec un code lisible et bien structuré.
