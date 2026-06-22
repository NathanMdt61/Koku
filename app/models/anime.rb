class Anime < ApplicationRecord
  enum :status, { airing: 0, finished: 1, not_yet_aired: 2, cancelled: 3 }

  has_many :watchlist_entries, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :episodes, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_many :anime_genres, dependent: :destroy
  has_many :genres, through: :anime_genres

  validates :title, presence: true
  validates :anilist_id, uniqueness: true, allow_nil: true
  validates :mal_id, uniqueness: true, allow_nil: true

  # Recherche floue locale : titre, titre anglais, ou un des synonymes/alias
  # mis en cache (ex. "snk" une fois qu'un utilisateur a déjà cherché ce terme).
  def self.search_by_title(query)
    return all if query.blank?

    term = "%#{sanitize_sql_like(query.strip)}%"
    where(
      "title ILIKE :term OR title_english ILIKE :term OR EXISTS " \
      "(SELECT 1 FROM unnest(title_synonyms) AS synonym WHERE synonym ILIKE :term)",
      term: term
    )
  end
end
