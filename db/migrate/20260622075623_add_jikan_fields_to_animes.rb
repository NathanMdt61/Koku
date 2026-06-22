class AddJikanFieldsToAnimes < ActiveRecord::Migration[8.1]
  def change
    add_column :animes, :mal_id, :integer
    add_column :animes, :title_english, :string
    add_column :animes, :title_synonyms, :string, array: true, default: [], null: false
    add_column :animes, :jikan_synced_at, :datetime

    add_index :animes, :mal_id, unique: true
    add_index :animes, :title_synonyms, using: :gin
  end
end
