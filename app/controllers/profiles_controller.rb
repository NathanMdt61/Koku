class ProfilesController < ApplicationController
  before_action :authenticate_user!

  AVERAGE_EPISODE_MINUTES = 24

  def show
    @user = current_user
    episodes_count = @user.watchlist_entries.sum(:current_episode)

    @stats = {
      animes_count: @user.watchlist_entries.count,
      episodes_count: episodes_count,
      avg_score: @user.reviews.average(:score)&.round(1),
      # Estimation : nombre moyen de minutes par épisode, faute de durée réelle en base
      watch_days: ((episodes_count * AVERAGE_EPISODE_MINUTES) / 1440.0).round
    }
    @favorite_genres = favorite_genres
    @top_rated = @user.reviews.includes(:anime).order(score: :desc).limit(6)
  end

  private

  def favorite_genres
    genre_counts = Hash.new(0)
    @user.animes.includes(:genres).each do |anime|
      anime.genres.each { |genre| genre_counts[genre.name] += 1 }
    end

    total = genre_counts.values.sum
    return [] if total.zero?

    genre_counts.sort_by { |_name, count| -count }
                .first(5)
                .map { |name, count| [name, (count * 100.0 / total).round] }
  end
end
