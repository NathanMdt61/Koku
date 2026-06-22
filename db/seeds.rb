# Seed idempotent : peut être relancé sans dupliquer les données.
# Crée les genres usuels puis synchronise un catalogue d'animés depuis AniList.

puts "Seeding des genres..."
Genre::TRANSLATIONS.each_value { |name| Genre.find_or_create_by!(name: name) }

puts "Synchronisation du catalogue AniList..."
(1..4).each do |page|
  medias = AnilistService.fetch_page(page: page, per_page: 25)

  medias.each do |media|
    next if media["title"].blank?

    attributes = AnilistService.attributes_from(media)
    anime = Anime.find_or_initialize_by(anilist_id: attributes[:anilist_id])
    anime.update!(attributes)

    (media["genres"] || []).each do |anilist_genre|
      genre = Genre.find_or_create_by!(name: Genre::TRANSLATIONS.fetch(anilist_genre, anilist_genre))
      anime.genres << genre unless anime.genres.include?(genre)
    end
  end

  print "."
end

puts "\nTerminé : #{Anime.count} animés, #{Genre.count} genres."
