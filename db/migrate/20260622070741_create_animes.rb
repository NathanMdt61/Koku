class CreateAnimes < ActiveRecord::Migration[8.1]
  def change
    create_table :animes, id: :uuid do |t|
      t.integer :anilist_id
      t.string :title, null: false
      t.string :title_japanese
      t.text :synopsis
      t.string :cover_url
      t.integer :status, null: false, default: 0
      t.integer :total_episodes
      t.datetime :next_episode_at
      t.string :studio
      t.integer :season_year
      t.decimal :avg_score, precision: 3, scale: 1

      t.timestamps
    end

    add_index :animes, :anilist_id, unique: true
  end
end
