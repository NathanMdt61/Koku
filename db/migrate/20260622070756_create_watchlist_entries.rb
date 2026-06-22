class CreateWatchlistEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :watchlist_entries, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :anime, null: false, foreign_key: true, type: :uuid
      t.integer :status, null: false, default: 4 # 4 = plan_to_watch (cf. enum sur le modèle WatchlistEntry)
      t.integer :current_episode, default: 0
      t.integer :current_season, default: 1
      t.boolean :is_favorite, null: false, default: false

      t.timestamps
    end

    # Un seul suivi par animé et par utilisateur (cf. README)
    add_index :watchlist_entries, [:user_id, :anime_id], unique: true
  end
end
