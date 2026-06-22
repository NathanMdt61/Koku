# Client pour l'API publique Jikan v4 (https://api.jikan.moe/v4), un wrapper
# REST autour de MyAnimeList. Gratuit, sans clé, mais limité à ~1 requête
# toutes les 4 secondes : on impose ce délai nous-mêmes (cf. #throttle) et on
# ne l'appelle JAMAIS pendant le cycle de requête web — uniquement depuis des
# jobs en arrière-plan (JikanSearchJob, JikanRefreshJob).
#
# Toute la base catalogue reste alimentée "au fil de l'eau" : on ne récupère
# que les animés réellement recherchés par un utilisateur, jamais le
# catalogue entier (interdit par les CGU de MyAnimeList).
class JikanService
  # Le slash final est important : Faraday résout les chemins relatifs (sans
  # slash initial) par rapport à cette base. Un chemin commençant par "/"
  # serait résolu depuis la racine du host et perdrait le "/v4".
  ENDPOINT = "https://api.jikan.moe/v4/"
  MIN_DELAY = 4.seconds
  THROTTLE_LOCK_KEY = 0x4a696b616e # arbitraire, doit juste être stable

  STATUS_MAPPING = {
    "Currently Airing" => "airing",
    "Finished Airing" => "finished",
    "Not yet aired" => "not_yet_aired"
  }.freeze

  # Recherche large par titre (utilisée pour le cache "à la demande").
  # Renvoie un tableau de hashes Jikan bruts, ou [] en cas d'échec/429/503.
  def self.search(query, limit: 6)
    return [] if query.blank?

    response = get("anime", q: query, limit: limit, sfw: true)
    response&.dig("data") || []
  end

  # Récupère un animé précis par son mal_id (utilisé pour le rafraîchissement
  # périodique des animés "en cours" déjà en cache).
  def self.fetch(mal_id)
    response = get("anime/#{mal_id}")
    response&.dig("data")
  end

  # Convertit un hash "data" Jikan en attributs prêts à être assignés à un Anime.
  def self.attributes_from(data)
    {
      mal_id: data["mal_id"],
      title: data["title"].presence || data["title_english"],
      title_english: data["title_english"],
      synopsis: data["synopsis"],
      cover_url: data.dig("images", "jpg", "large_image_url") || data.dig("images", "webp", "large_image_url"),
      status: STATUS_MAPPING.fetch(data["status"], "airing"),
      total_episodes: data["episodes"],
      studio: Array(data["studios"]).first&.dig("name"),
      season_year: data["year"] || data.dig("aired", "prop", "from", "year"),
      avg_score: data["score"],
      title_synonyms: synonyms_from(data),
      jikan_synced_at: Time.current
    }.compact
  end

  # Liste des libellés de genres Jikan (à faire passer par Genre::TRANSLATIONS).
  def self.genre_names_from(data)
    Array(data["genres"]).map { |g| g["name"] }.compact
  end

  # Variantes de titre (anglais, japonais, synonymes officiels) utiles pour
  # qu'une future recherche locale ("snk", titre japonais...) retombe en cache.
  def self.synonyms_from(data)
    titles = Array(data["titles"]).map { |t| t["title"] }
    (titles + [ data["title_english"] ]).compact.map(&:strip).reject(&:blank?).uniq
  end

  # Traduit un alias/abréviation utilisateur ("snk", "aot"...) vers le titre
  # à envoyer à Jikan, via config/anime_aliases.yml. Renvoie la requête telle
  # quelle si aucun alias ne correspond.
  def self.resolve_query(query)
    aliases.fetch(query.to_s.strip.downcase, query)
  end

  def self.aliases
    @aliases ||= YAML.load_file(Rails.root.join("config/anime_aliases.yml"))
  end

  # Impose un délai minimum de 4s entre deux appels Jikan, à l'échelle du
  # process ET entre plusieurs processus/threads (verrou Postgres + horodatage
  # partagé en cache), pour ne jamais déclencher de 429 même avec plusieurs
  # jobs en arrière-plan qui tournent en parallèle.
  def self.throttle
    connection = ApplicationRecord.connection
    connection.execute("SELECT pg_advisory_lock(#{THROTTLE_LOCK_KEY})")

    last_call_at = Rails.cache.read(:jikan_last_call_at)
    if last_call_at
      elapsed = Time.current - last_call_at
      sleep(MIN_DELAY - elapsed) if elapsed < MIN_DELAY
    end

    yield
  ensure
    Rails.cache.write(:jikan_last_call_at, Time.current)
    connection.execute("SELECT pg_advisory_unlock(#{THROTTLE_LOCK_KEY})")
  end
  private_class_method :throttle

  def self.get(path, params = {})
    throttle do
      connection = Faraday.new(url: ENDPOINT) do |f|
        f.request :json
        f.response :json
        f.adapter Faraday.default_adapter
        f.options.timeout = 10
      end

      response = connection.get(path, params)

      case response.status
      when 200
        response.body
      when 429
        Rails.logger.warn("[JikanService] 429 rate limited sur #{path}")
        nil
      when 503
        Rails.logger.warn("[JikanService] 503 MyAnimeList indisponible sur #{path}")
        nil
      else
        Rails.logger.warn("[JikanService] réponse #{response.status} sur #{path}")
        nil
      end
    end
  rescue Faraday::Error => e
    Rails.logger.warn("[JikanService] erreur réseau sur #{path} : #{e.message}")
    nil
  end
  private_class_method :get
end
