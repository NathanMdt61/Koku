class HomeController < ApplicationController
  # Page d'accueil : dashboard personnalisé si connecté, landing page sinon.
  def index
    @trending_animes = Anime.order(avg_score: :desc).limit(6)
    @new_animes = Anime.order(season_year: :desc, created_at: :desc).limit(6)

    if user_signed_in?
      @this_week = current_user.animes
                                .where(next_episode_at: Time.current..1.week.from_now)
                                .order(:next_episode_at)
    end
  end
end
