# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_06_22_075623) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "anime_genres", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "anime_id", null: false
    t.datetime "created_at", null: false
    t.uuid "genre_id", null: false
    t.datetime "updated_at", null: false
    t.index ["anime_id", "genre_id"], name: "index_anime_genres_on_anime_id_and_genre_id", unique: true
    t.index ["anime_id"], name: "index_anime_genres_on_anime_id"
    t.index ["genre_id"], name: "index_anime_genres_on_genre_id"
  end

  create_table "animes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.integer "anilist_id"
    t.decimal "avg_score", precision: 3, scale: 1
    t.string "cover_url"
    t.datetime "created_at", null: false
    t.datetime "jikan_synced_at"
    t.integer "mal_id"
    t.datetime "next_episode_at"
    t.integer "season_year"
    t.integer "status", default: 0, null: false
    t.string "studio"
    t.text "synopsis"
    t.string "title", null: false
    t.string "title_english"
    t.string "title_japanese"
    t.string "title_synonyms", default: [], null: false, array: true
    t.integer "total_episodes"
    t.datetime "updated_at", null: false
    t.index ["anilist_id"], name: "index_animes_on_anilist_id", unique: true
    t.index ["mal_id"], name: "index_animes_on_mal_id", unique: true
    t.index ["title_synonyms"], name: "index_animes_on_title_synonyms", using: :gin
  end

  create_table "episodes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "aired_at"
    t.uuid "anime_id", null: false
    t.datetime "created_at", null: false
    t.integer "number"
    t.integer "season"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["anime_id"], name: "index_episodes_on_anime_id"
  end

  create_table "genres", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_genres_on_slug", unique: true
  end

  create_table "notifications", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "anime_id", null: false
    t.datetime "created_at", null: false
    t.string "message"
    t.integer "notification_type", null: false
    t.boolean "read", default: false, null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["anime_id"], name: "index_notifications_on_anime_id"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "reviews", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "anime_id", null: false
    t.text "body"
    t.datetime "created_at", null: false
    t.integer "score"
    t.string "tags", default: [], array: true
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["anime_id"], name: "index_reviews_on_anime_id"
    t.index ["user_id", "anime_id"], name: "index_reviews_on_user_id_and_anime_id", unique: true
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "users", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.string "avatar_url"
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.string "username", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  create_table "watchlist_entries", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "anime_id", null: false
    t.datetime "created_at", null: false
    t.integer "current_episode", default: 0
    t.integer "current_season", default: 1
    t.boolean "is_favorite", default: false, null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.uuid "user_id", null: false
    t.index ["anime_id"], name: "index_watchlist_entries_on_anime_id"
    t.index ["user_id", "anime_id"], name: "index_watchlist_entries_on_user_id_and_anime_id", unique: true
    t.index ["user_id"], name: "index_watchlist_entries_on_user_id"
  end

  add_foreign_key "anime_genres", "animes"
  add_foreign_key "anime_genres", "genres"
  add_foreign_key "episodes", "animes"
  add_foreign_key "notifications", "animes"
  add_foreign_key "notifications", "users"
  add_foreign_key "reviews", "animes"
  add_foreign_key "reviews", "users"
  add_foreign_key "watchlist_entries", "animes"
  add_foreign_key "watchlist_entries", "users"
end
