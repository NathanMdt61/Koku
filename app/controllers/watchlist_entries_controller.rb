class WatchlistEntriesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_watchlist_entry, only: [:update, :destroy, :advance_episode]

  TABS = %w[watching completed plan_to_watch].freeze

  # "Ma liste" : les animés suivis, regroupés par statut (onglets)
  def index
    entries = current_user.watchlist_entries.includes(anime: :genres)
    @counts = TABS.index_with { |status| entries.count { |e| e.status == status } }
    @tab = TABS.include?(params[:tab]) ? params[:tab] : "watching"
    @entries = entries.select { |e| e.status == @tab }
  end

  # Ajoute un animé à la liste (statut par défaut : à voir)
  def create
    anime = Anime.find(params[:anime_id])
    @entry = current_user.watchlist_entries.find_or_initialize_by(anime: anime)
    @entry.status = params[:status].presence || "plan_to_watch" if @entry.new_record?
    @entry.save
    redirect_back fallback_location: anime_path(anime), notice: "Ajouté à ta liste."
  end

  def update
    @entry.update(watchlist_entry_params)
    redirect_back fallback_location: anime_path(@entry.anime), notice: "Mis à jour."
  end

  # Bouton "+ Ép. suivant" sur la page Ma liste
  def advance_episode
    @entry.increment!(:current_episode)
    redirect_back fallback_location: watchlist_entries_path
  end

  def destroy
    anime = @entry.anime
    @entry.destroy
    redirect_back fallback_location: anime_path(anime), notice: "Retiré de ta liste."
  end

  private

  def set_watchlist_entry
    @entry = current_user.watchlist_entries.find(params[:id])
  end

  def watchlist_entry_params
    params.require(:watchlist_entry).permit(:status, :current_episode, :current_season, :is_favorite)
  end
end
