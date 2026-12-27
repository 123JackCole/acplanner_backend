require "test_helper"

class SeedsTest < ActionDispatch::IntegrationTest
  LISTS = { "bugs" => 80, "fish" => 78, "fossils" => 35, "villagers" => 389 }.freeze

  def seed
    capture_io { Rails.application.load_seed }
  end

  def file(list)
    JSON.parse(Rails.root.join("db/game_data/#{list}.json").read)
  end

  def get_list(list)
    get "/api/v1/#{list}/"
    assert_response :success
    json
  end

  test "every entry in the files is served" do
    seed

    LISTS.each do |list, count|
      served = get_list(list).map { |entry| entry.except("id", "collectable_id") }

      assert_equal count, served.size, list
      assert_equal file(list).sort_by { |entry| entry["name"] }, served.sort_by { |entry| entry["name"] }
    end
  end

  test "no entry has an empty field or a name used twice" do
    LISTS.each_key do |list|
      entries = file(list)

      assert_empty entries.select { |entry| entry.values.any?(&:blank?) }, list
      assert_equal entries.size, entries.pluck("name").uniq.size, list
      assert entries.all? { |entry| entry["image"].start_with?("https://dodo.ac/np/images/") }, list
    end
  end

  test "seeding again changes nothing" do
    seed
    before = LISTS.keys.to_h { |list| [list, get_list(list)] }

    seed

    assert_equal before, LISTS.keys.to_h { |list| [list, get_list(list)] }
    assert_equal 1, Collectable.count
  end

  test "seeding corrects changed entries and removes ones that aren't in the files" do
    seed
    before = LISTS.keys.to_h { |list| [list, get_list(list)] }
    [Bug, Fish, Fossil, Villager].each { |model| model.order(:name).first.update!(image: "old.png") }
    [Bug, Fish, Fossil].each { |model| model.create!(name: "Not in the game", collectable: Collectable.first) }
    Villager.create!

    seed

    assert_equal before, LISTS.keys.to_h { |list| [list, get_list(list)] }
  end

  test "seeding keeps accounts, checklists and tasks" do
    user = sign_up("isabelle")
    get "/api/v1/dailychecklists/#{user[:id]}", headers: as(user)
    checklist = json
    tasks = Task.order(:id).map(&:attributes)

    seed

    get "/api/v1/dailychecklists/#{user[:id]}", headers: as(user)
    assert_equal checklist, json
    assert_equal tasks, Task.order(:id).map(&:attributes)
    assert_not_empty tasks
  end
end
