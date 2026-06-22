module ApplicationHelper
  ANIME_STATUS_BADGES = {
    "airing" => { label: "En cours", color: "var(--color-status-watching)" },
    "finished" => { label: "Terminé", color: "var(--color-status-finished)" },
    "not_yet_aired" => { label: "À venir", color: "var(--color-status-upcoming)" },
    "cancelled" => { label: "Annulé", color: "var(--color-text-faint)" }
  }.freeze

  WATCHLIST_STATUS_LABELS = {
    "watching" => "En cours",
    "completed" => "Terminé",
    "on_hold" => "En pause",
    "dropped" => "Abandonné",
    "plan_to_watch" => "À voir"
  }.freeze

  def anime_status_badge(anime)
    ANIME_STATUS_BADGES.fetch(anime.status)
  end

  def watchlist_status_label(status)
    WATCHLIST_STATUS_LABELS.fetch(status, status)
  end

  # Affiche une note avec la virgule décimale française, ex: 8,7
  def score_fr(score)
    return nil if score.blank?

    number_with_precision(score, precision: 1, separator: ",")
  end
end
