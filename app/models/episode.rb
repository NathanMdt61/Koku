class Episode < ApplicationRecord
  belongs_to :anime

  validates :number, presence: true
end
