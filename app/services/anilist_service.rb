# Client GraphQL pour l'API publique AniList (https://graphql.anilist.co).
# Aucune clé API n'est nécessaire pour les requêtes en lecture.
class AnilistService
  ENDPOINT = "https://graphql.anilist.co"

  # Récupère une page du catalogue, triée par popularité.
  # Retourne un tableau de hashes "media" bruts (format AniList).
  def self.fetch_page(page: 1, per_page: 20)
    query = <<~GRAPHQL
      query ($page: Int, $perPage: Int) {
        Page(page: $page, perPage: $perPage) {
          media(type: ANIME, sort: POPULARITY_DESC) {
            id
            title { romaji }
            description(asHtml: false)
            status
            episodes
            studios(isMain: true) { nodes { name } }
            seasonYear
            averageScore
            genres
            coverImage { large }
            nextAiringEpisode { airingAt episode }
          }
        }
      }
    GRAPHQL

    response = post(query, { page: page, perPage: per_page })
    response.dig("data", "Page", "media") || []
  end

  # Récupère plusieurs animés en un seul appel GraphQL via leurs ids AniList
  # (utilisé pour la sync périodique). AniList limite à 50 résultats par page :
  # on découpe nous-mêmes en lots de 50 si la liste est plus longue.
  # Renvoie un tableau de hashes "media" (vide en cas d'échec réseau).
  def self.fetch_media_batch(anilist_ids)
    slices = anilist_ids.each_slice(50).to_a

    slices.flat_map.with_index do |batch, index|
      sleep(0.7) if index.positive? # marge de sécurité, même pour de très gros catalogues

      query = <<~GRAPHQL
        query ($ids: [Int]) {
          Page(perPage: 50) {
            media(id_in: $ids, type: ANIME) {
              id
              title { romaji }
              status
              episodes
              averageScore
              nextAiringEpisode { airingAt episode }
            }
          }
        }
      GRAPHQL

      response = post(query, { ids: batch })
      response.dig("data", "Page", "media") || []
    end
  end

  # Convertit un hash "media" AniList en attributs prêts à être assignés
  # à un Anime (utilisé par le seed et par EpisodeSyncService).
  def self.attributes_from(media)
    next_airing = media["nextAiringEpisode"]

    {
      anilist_id: media["id"],
      title: media.dig("title", "romaji"),
      synopsis: ActionView::Base.full_sanitizer.sanitize(media["description"].to_s),
      cover_url: media.dig("coverImage", "large"),
      status: STATUS_MAPPING.fetch(media["status"], "airing"),
      total_episodes: media["episodes"],
      next_episode_at: next_airing && Time.zone.at(next_airing["airingAt"]),
      studio: media.dig("studios", "nodes", 0, "name"),
      season_year: media["seasonYear"],
      avg_score: media["averageScore"] && (media["averageScore"] / 10.0)
    }
  end

  STATUS_MAPPING = {
    "RELEASING" => "airing",
    "FINISHED" => "finished",
    "NOT_YET_RELEASED" => "not_yet_aired",
    "CANCELLED" => "cancelled",
    "HIATUS" => "airing"
  }.freeze

  def self.post(query, variables)
    connection = Faraday.new(url: ENDPOINT) do |f|
      f.request :json
      f.response :json
      f.adapter Faraday.default_adapter
      f.options.timeout = 10
    end

    response = connection.post("", { query: query, variables: variables })

    if response.status == 200
      response.body
    else
      Rails.logger.warn("[AnilistService] réponse #{response.status}")
      {}
    end
  rescue Faraday::Error => e
    Rails.logger.warn("[AnilistService] erreur réseau : #{e.message}")
    {}
  end
  private_class_method :post
end
