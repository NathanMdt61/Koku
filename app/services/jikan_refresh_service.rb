# Resynchronise quotidiennement les animés "en cours" mis en cache via Jikan :
# nombre d'épisodes diffusés et statut. Crée une notification pour chaque
# utilisateur qui suit l'animé quand un nouvel épisode sort ou que la
# diffusion se termine. Symétrique à EpisodeSyncService (qui fait la même
# chose pour les animés synchronisés via AniList).
class JikanRefreshService
  def self.call
    new.call
  end

  def call
    Anime.airing.where.not(mal_id: nil).find_each { |anime| refresh(anime) }
  end

  private

  def refresh(anime)
    data = JikanService.fetch(anime.mal_id)
    return unless data

    fresh_attributes = JikanService.attributes_from(data)
    previous_episodes = anime.total_episodes

    anime.update!(fresh_attributes.except(:mal_id, :synopsis, :title_synonyms))

    notify_new_episode(anime) if anime.total_episodes.present? && anime.total_episodes != previous_episodes
    notify_finished(anime) if anime.finished?
  end

  def notify_new_episode(anime)
    notify(anime, :new_episode, "Nouvel épisode de #{anime.title} disponible")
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
