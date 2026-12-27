require "test_helper"

# Who may read and change what.
class AccessTest < ActionDispatch::IntegrationTest
  setup do
    @isabelle = sign_up("isabelle")
    @tom = sign_up("tom")
    @toms_checklist = Dailychecklist.find_by!(user_id: @tom[:id])
    @toms_task = Task.find_by!(dailychecklist_id: @toms_checklist.id)
  end

  test "nothing personal can be read or changed without logging in" do
    [
      [:get, "dailychecklists/#{@tom[:id]}"],
      [:put, "dailychecklists/#{@tom[:id]}", { dailychecklist: { checked_statuses: "[true]" } }],
      [:get, "tasks/#{@toms_checklist.id}"],
      [:post, "tasks", { task: { dailychecklist_id: @toms_checklist.id, name: "Extra", num_of_boxes: 1 } }],
      [:delete, "tasks/#{@toms_task.id}"],
      [:get, "collectables"],
      [:get, "collectables/seed_collection"]
    ].each { |request| assert_changes_nothing(:unauthorized, *request) }
  end

  test "another user's checklist and tasks can't be read or changed" do
    [
      [:get, "dailychecklists/#{@tom[:id]}"],
      [:put, "dailychecklists/#{@tom[:id]}", { dailychecklist: { checked_statuses: "[true]" } }],
      [:get, "tasks/#{@toms_checklist.id}"],
      [:delete, "tasks/#{@toms_task.id}"]
    ].each { |request| assert_changes_nothing(:not_found, *request, headers: as(@isabelle)) }
  end

  test "another user's ID gets the same answer as one that doesn't exist" do
    answers = [@tom[:id], 0].map do |id|
      get "/api/v1/dailychecklists/#{id}", headers: as(@isabelle)
      [response.status, response.body]
    end

    assert_equal answers.first, answers.last
  end

  test "a checklist can't be handed to another user" do
    put "/api/v1/dailychecklists/#{@isabelle[:id]}", headers: as(@isabelle), as: :json,
      params: { dailychecklist: { user_id: @tom[:id], checked_statuses: "[true]" } }

    assert_response :success
    assert_equal @isabelle[:id], json["dailychecklist"]["user_id"]
    assert_equal [@toms_checklist], Dailychecklist.where(user_id: @tom[:id]).to_a
  end

  test "tasks are added to and deleted from your own checklist only" do
    own_checklist = Dailychecklist.find_by!(user_id: @isabelle[:id])

    post "/api/v1/tasks", headers: as(@isabelle), as: :json,
      params: { task: { dailychecklist_id: @toms_checklist.id, name: "Extra", num_of_boxes: 1 } }
    assert_response :success
    assert_equal own_checklist.id, json["task"]["dailychecklist_id"]
    assert_equal 7, @toms_checklist.tasks.count

    delete "/api/v1/tasks/#{json["task"]["id"]}", headers: as(@isabelle)
    assert_response :success
    assert_equal 7, own_checklist.tasks.count
  end

  test "game data can't be written, and there are no lists of users or checklists" do
    game_data = %w[bugs fish fossils villagers collectables].map { |name| [:post, name, { name.singularize => { name: "x" } }] }
    lists = %w[users users/1 dailychecklists tasks settings settings/1].map { |path| [:get, path] }
    checklist = [:post, "dailychecklists", { dailychecklist: { user_id: @tom[:id], checked_statuses: "[true]" } }]

    [*game_data, *lists, checklist].each { |request| assert_changes_nothing(:not_found, *request, headers: as(@isabelle)) }
  end

  private

  def assert_changes_nothing(status, verb, path, params = nil, headers: {})
    before = everything
    send(verb, "/api/v1/#{path}", params: params, headers: headers, as: (:json if params))
    assert_response status, "#{verb.upcase} #{path}"
    assert_equal before, everything, "#{verb.upcase} #{path} changed something"
  end

  def everything
    [User, Dailychecklist, Task, Bug, Fish, Fossil, Villager, Collectable].map { |model| model.order(:id).map(&:attributes) }
  end
end
