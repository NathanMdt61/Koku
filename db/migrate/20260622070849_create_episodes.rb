class CreateEpisodes < ActiveRecord::Migration[8.1]
  def change
    create_table :episodes, id: :uuid do |t|
      t.references :anime, null: false, foreign_key: true, type: :uuid
      t.integer :number
      t.integer :season
      t.string :title
      t.datetime :aired_at

      t.timestamps
    end
  end
end
