class AnimesController < ApplicationController
  PER_PAGE = 24

  # Catalogue : recherche par titre + filtres genre/année/statut
  def index
    animes = Anime.includes(:genres).order(avg_score: :desc)
    animes = animes.search_by_title(params[:query]) if params[:query].present?
    animes = animes.joins(:genres).where(genres: { slug: params[:genre] }) if params[:genre].present?
    animes = animes.where(season_year: params[:year]) if params[:year].present?
    animes = animes.where(status: params[:status]) if params[:status].present?
    animes = animes.distinct

    @genres = Genre.order(:name)
    @years = Anime.distinct.order(season_year: :desc).pluck(:season_year).compact

    @page = (params[:page] || 1).to_i
    @total_pages = (animes.count / PER_PAGE.to_f).ceil
    @animes = animes.offset((@page - 1) * PER_PAGE).limit(PER_PAGE)

    no_other_filters = params[:genre].blank? && params[:year].blank? && params[:status].blank?
    search_jikan_in_background(params[:query]) if params[:query].present? && animes.none? && no_other_filters
  end

  # Fiche animé : détail + statut dans la liste de l'utilisateur connecté + avis
  def show
    @anime = Anime.includes(:genres).find(params[:id])
    @watchlist_entry = current_user&.watchlist_entries&.find_by(anime: @anime)
    @reviews = @anime.reviews.includes(:user).order(created_at: :desc)
    @ranking = @anime.avg_score.present? ? Anime.where("avg_score > ?", @anime.avg_score).count + 1 : nil
  end

  private

  # Aucun résultat local : on délègue la recherche à Jikan en tâche de fond
  # (jamais pendant le cycle de requête) puis on affiche un état d'attente.
  # Un verrou court évite de ré-enqueuer le même job à chaque frappe/F5.
  def search_jikan_in_background(query)
    @jikan_stream_key = JikanSearchJob.stream_key(query)
    @jikan_search_pending = true

    lock_key = "jikan_search_pending:#{@jikan_stream_key}"
    return unless Rails.cache.write(lock_key, true, expires_in: 30.seconds, unless_exist: true)

    JikanSearchJob.perform_later(query)
  end
end
