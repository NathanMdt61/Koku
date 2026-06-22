class ReviewsController < ApplicationController
  before_action :authenticate_user!

  def create
    anime = Anime.find(review_params[:anime_id])
    @review = current_user.reviews.find_or_initialize_by(anime: anime)
    @review.assign_attributes(review_params.merge(tags: tags_from_params))
    @review.save
    redirect_to anime_path(anime), notice: "Avis enregistré."
  end

  def update
    @review = current_user.reviews.find(params[:id])
    @review.update(review_params.merge(tags: tags_from_params))
    redirect_to anime_path(@review.anime), notice: "Avis mis à jour."
  end

  private

  def review_params
    params.require(:review).permit(:anime_id, :score, :body)
  end

  # Les tags sont saisis sous forme de texte séparé par des virgules (ex: "banger, culte")
  def tags_from_params
    params.dig(:review, :tags_input).to_s.split(",").map(&:strip).reject(&:blank?)
  end
end
