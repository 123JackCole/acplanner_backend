# Loads the game lists from db/game_data. It updates them in place, so it can be
# run again at any time, and it leaves accounts and checklists alone.
collection = Collectable.find_or_create_by!(name: "seed_collection")

{ "bugs" => Bug, "fish" => Fish, "fossils" => Fossil, "villagers" => Villager }.each do |file, model|
  entries = JSON.parse(Rails.root.join("db/game_data/#{file}.json").read)

  model.transaction do
    ids = entries.map do |entry|
      record = model.find_or_initialize_by(name: entry["name"])
      record.collectable = collection unless model == Villager
      record.update!(entry)
      record.id
    end
    model.where.not(id: ids).delete_all
  end

  puts "#{file}: #{model.count}"
end
