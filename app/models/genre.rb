class Genre < ApplicationRecord
  # Traduction des noms de genres tels que renvoyés par AniList/Jikan (anglais)
  # vers leur libellé français affiché dans l'app.
  TRANSLATIONS = {
    "Action" => "Action",
    "Adventure" => "Aventure",
    "Comedy" => "Comédie",
    "Drama" => "Drame",
    "Ecchi" => "Ecchi",
    "Fantasy" => "Fantasy",
    "Horror" => "Horreur",
    "Mahou Shoujo" => "Mahô Shôjo",
    "Mecha" => "Mecha",
    "Music" => "Musique",
    "Mystery" => "Mystère",
    "Psychological" => "Psychologique",
    "Romance" => "Romance",
    "Sci-Fi" => "Science-Fiction",
    "Slice of Life" => "Tranche de vie",
    "Sports" => "Sport",
    "Supernatural" => "Surnaturel",
    "Thriller" => "Thriller",
    "Suspense" => "Thriller",
    "Award Winning" => "Primé",
    "Gourmet" => "Gastronomie",
    "Boys Love" => "Boys Love",
    "Girls Love" => "Girls Love",
    "Avant Garde" => "Avant-Garde"
  }.freeze

  has_many :anime_genres, dependent: :destroy
  has_many :animes, through: :anime_genres

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true

  before_validation { self.slug = name.parameterize if slug.blank? && name.present? }
end
