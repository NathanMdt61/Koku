# Déclenché quand une recherche utilisateur ne trouve rien en base locale.
# Interroge Jikan UNE seule fois (un seul appel /anime?q= renvoie déjà tous
# les champs utiles pour plusieurs animés), met en cache ce qui n'existe pas
# encore, puis demande aux pages qui affichent cette recherche de se
# rafraîchir (Turbo Stream) pour relire le résultat depuis la base.
class JikanSearchJob < ApplicationJob
  queue_as :default

  def self.stream_key(query)
    "jikan_search_#{Digest::MD5.hexdigest(query.to_s.strip.downcase)}"
  end

  def perform(query)
    resolved_query = JikanService.resolve_query(query)
    results = JikanService.search(resolved_query)

    results.first(6).each { |data| cache_anime(data, query, resolved_query) }
  rescue StandardError => e
    Rails.logger.error("[JikanSearchJob] échec pour \"#{query}\" : #{e.message}")
  ensure
    Turbo::StreamsChannel.broadcast_refresh_to(self.class.stream_key(query))
  end

  private

  def cache_anime(data, query, resolved_query)
    return if data["mal_id"].blank?

    anime = Anime.find_or_initialize_by(mal_id: data["mal_id"])
    return if anime.persisted? && anime.jikan_synced_at.present?

    attributes = JikanService.attributes_from(data)
    attributes[:title_synonyms] = (attributes[:title_synonyms] + [ query, resolved_query ])
      .map { |t| t.to_s.strip }.reject(&:blank?).uniq

    anime.assign_attributes(attributes)
    anime.save!

    sync_genres(anime, data)
  end

  def sync_genres(anime, data)
    JikanService.genre_names_from(data).each do |name|
      genre = Genre.find_or_create_by!(name: Genre::TRANSLATIONS.fetch(name, name))
      anime.genres << genre unless anime.genres.include?(genre)
    end
  end
end
