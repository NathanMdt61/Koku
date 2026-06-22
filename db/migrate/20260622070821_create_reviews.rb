class CreateReviews < ActiveRecord::Migration[8.1]
  def change
    create_table :reviews, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :anime, null: false, foreign_key: true, type: :uuid
      t.integer :score
      t.text :body
      # Array Postgres natif (ex: ["banger", "chef-d'œuvre"]) — cf. stack technique du README
      t.string :tags, array: true, default: []

      t.timestamps
    end

    add_index :reviews, [:user_id, :anime_id], unique: true
  end
end
