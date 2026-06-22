class Notification < ApplicationRecord
  enum :notification_type, { new_episode: 0, new_season: 1, anime_finished: 2, review_reminder: 3 }

  belongs_to :user
  belongs_to :anime

  scope :unread, -> { where(read: false) }
end
