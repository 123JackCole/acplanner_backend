require "test_helper"

class AccountsTest < ActionDispatch::IntegrationTest
  test "signing up returns the user and a token that works" do
    post "/api/v1/signup", params: { user: { username: "isabelle", password: "test-pass" } }, as: :json

    assert_response :success
    assert_equal %w[jwt user], json.keys.sort
    assert_equal({ "id" => User.last.id, "username" => "isabelle" }, json["user"])

    get "/api/v1/current_user", headers: { "Authorization" => json["jwt"] }
    assert_response :success
    assert_equal({ "id" => User.last.id, "username" => "isabelle" }, json)
  end

  test "signing up creates the seven daily tasks and an empty checklist" do
    user = sign_up("isabelle")

    get "/api/v1/dailychecklists/#{user[:id]}", headers: as(user)
    checklist = json
    assert_equal %w[checked_statuses id user_id], checklist.keys.sort
    assert_equal user[:id], checklist["user_id"]
    assert_not_includes checklist["checked_statuses"], "true"

    get "/api/v1/tasks/#{checklist["id"]}", headers: as(user)
    assert_equal [
      ["Hit Rocks", 6], ["Excavate Fossils", 4], ["Plant/Harvest Money Tree", 2], ["Find Recipe Bottle on Beach", 1],
      ["Furniture From Trees", 2], ["Wasps From Trees", 5], ["Coins From Trees", 10]
    ], json.map { |task| task.values_at("name", "num_of_boxes") }
    assert_equal %w[dailychecklist_id id name num_of_boxes], json.first.keys.sort

    boxes = checklist["checked_statuses"].split("][").map { |group| group.split(",").size }
    assert_equal json.map { |task| task["num_of_boxes"] }, boxes
  end

  test "a username can only be taken once, whatever its case" do
    sign_up("isabelle")

    post "/api/v1/signup", params: { user: { username: "Isabelle", password: "other-pass" } }, as: :json

    assert_response :success
    assert_equal({ "error" => ["Username has already been taken"] }, json)
    assert_equal 1, User.count
  end

  test "signing up needs a password" do
    post "/api/v1/signup", params: { user: { username: "isabelle", password: "" } }, as: :json

    assert_equal ["Password can't be blank"], json["error"]
    assert_equal 0, User.count
  end

  # The frontend sends the login fields at the top level, not inside "auth".
  test "logging in returns the user and a token that works" do
    user = sign_up("isabelle")

    post "/api/v1/login", params: { username: "isabelle", password: "test-pass" }, as: :json

    assert_response :success
    assert_equal({ "id" => user[:id], "username" => "isabelle" }, json["user"])

    get "/api/v1/current_user", headers: { "Authorization" => json["jwt"] }
    assert_response :success
  end

  test "a wrong password and an unknown username get the same answer" do
    sign_up("isabelle")

    [["isabelle", "wrong"], ["nobody", "test-pass"]].each do |username, password|
      post "/api/v1/login", params: { username: username, password: password }, as: :json
      assert_response :unauthorized
      assert_equal({ "error" => "User could not be found" }, json)
    end
  end

  test "requests without a valid token are refused" do
    [{}, { "Authorization" => "null" }, { "Authorization" => "made-up" }].each do |headers|
      get "/api/v1/current_user", headers: headers
      assert_response :unauthorized
      assert_equal({ "message" => "You are not logged in." }, json)
    end
  end

  test "responses never include the password hash" do
    sign_up("isabelle")
    assert_no_match(/digest|\$2a\$/, response.body)

    post "/api/v1/login", params: { username: "isabelle", password: "test-pass" }, as: :json
    assert_no_match(/digest|\$2a\$/, response.body)
  end
end
