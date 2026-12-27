require "test_helper"

class GameListsTest < ActionDispatch::IntegrationTest
  CRITTER = {
    "name" => "Common Butterfly", "image" => "b.png", "scientific_name" => "Pieris rapae", "family" => "Pieridae",
    "time_year" => "Sep-Jun", "time_day" => "4 AM - 7 PM", "location" => "Flying", "size" => "N/A", "rarity" => "Common", "price" => "160"
  }.freeze

  VILLAGER = %w[
    name image quote gender personality species birthday sign phrase clothes picture siblings goal fear favclothing
    leastfavclothing favcolor
  ].to_h { |field| [field, "Some #{field}"] }.freeze

  setup { @collection = Collectable.create!(name: "seed_collection") }

  test "bugs, fish and fossils can be read without logging in" do
    fossil = CRITTER.slice("name", "image", "scientific_name", "price").merge("sections" => "1", "period" => "Devonian", "length" => "60 cm")

    { "bugs" => [Bug, CRITTER], "fish" => [Fish, CRITTER.merge("shadow" => "Tiny")], "fossils" => [Fossil, fossil] }.each do |path, (model, fields)|
      record = model.create!(fields.merge("collectable_id" => @collection.id))

      get "/api/v1/#{path}/"

      assert_response :success
      assert_equal [fields.merge("id" => record.id, "collectable_id" => @collection.id)], json
    end
  end

  test "villagers can be read without logging in" do
    villager = Villager.create!(VILLAGER)

    get "/api/v1/villagers/"

    assert_response :success
    assert_equal [VILLAGER.merge("id" => villager.id)], json
  end
end
