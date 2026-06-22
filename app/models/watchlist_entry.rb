class WatchlistEntry < ApplicationRecord
  enum :status, { watching: 0, completed: 1, on_hold: 2, dropped: 3, plan_to_watch: 4 }

  belongs_to :user
  belongs_to :anime

  validates :anime_id, uniqueness: { scope: :user_id }
end
