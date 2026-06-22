# Resynchronise les animés "en cours" avec AniList : met à jour la date du
# prochain épisode et crée une notification pour chaque utilisateur qui suit
# l'animé quand une info importante change (nouvel épisode, fin de diffusion).
class EpisodeSyncService
  def self.call
    new.call
  end

  def call
    animes_by_anilist_id = Anime.airing.where.not(anilist_id: nil).index_by(&:anilist_id)
    return if animes_by_anilist_id.empty?

    # Un seul appel GraphQL (par lot de 50) pour tous les animés en cours,
    # plutôt qu'un appel par animé : ça reste sous la limite AniList de 90
    # requêtes/minute même si le catalogue grossit, quel que soit le trafic
    # du site (cette sync ne dépend que de la taille du catalogue, jamais
    # du nombre de visiteurs).
    AnilistService.fetch_media_batch(animes_by_anilist_id.keys).each do |media|
      sync(animes_by_anilist_id[media["id"]], media)
    end
  end

  private

  def sync(anime, media)
    return unless anime

    fresh_attributes = AnilistService.attributes_from(media)
    previous_next_episode_at = anime.next_episode_at

    # On ne touche pas cover_url/studio/season_year : la requête groupée ne
    # les récupère pas (inutile, ils ne changent quasiment jamais), donc les
    # garder dans fresh_attributes les écraserait à null à chaque sync.
    anime.update!(fresh_attributes.except(:anilist_id, :synopsis, :cover_url, :studio, :season_year))

    notify_new_episode(anime) if anime.next_episode_at.present? && anime.next_episode_at != previous_next_episode_at
    notify_finished(anime) if anime.finished?
  end

  def notify_new_episode(anime)
    notify(anime, :new_episode, "Nouvel épisode de #{anime.title} bientôt disponible")
  end

  def notify_finished(anime)
    notify(anime, :anime_finished, "#{anime.title} est maintenant terminé")
  end

  def notify(anime, type, message)
    anime.watchlist_entries.find_each do |entry|
      anime.notifications.create!(user: entry.user, notification_type: type, message: message)
    end
  end
end
