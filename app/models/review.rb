class Review < ApplicationRecord
  belongs_to :user
  belongs_to :anime

  validates :score, presence: true, inclusion: { in: 1..10 }
  validates :anime_id, uniqueness: { scope: :user_id }
end
