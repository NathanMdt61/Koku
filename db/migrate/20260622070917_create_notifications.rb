class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.references :anime, null: false, foreign_key: true, type: :uuid
      t.integer :notification_type, null: false
      t.string :message
      t.boolean :read, null: false, default: false

      t.timestamps
    end
  end
end
