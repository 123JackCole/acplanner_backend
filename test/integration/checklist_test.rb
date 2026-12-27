require "test_helper"

class ChecklistTest < ActionDispatch::IntegrationTest
  # Copied from what the frontend sends when a box is ticked.
  test "saving ticks and reading them back" do
    user = sign_up("isabelle")
    get "/api/v1/dailychecklists/#{user[:id]}", headers: as(user)
    checklist = json
    statuses = "[true,false,false,false,false,false][false,false,false,true][false,false][false][false,false][false,false,false,false,false][false,false,false,false,false,false,false,false,false,true]"

    put "/api/v1/dailychecklists/#{user[:id]}", headers: as(user), as: :json,
      params: { dailychecklist: { id: checklist["id"], user_id: user[:id], checked_statuses: statuses } }
    assert_response :success
    assert_equal({ "dailychecklist" => checklist.merge("checked_statuses" => statuses) }, json)

    get "/api/v1/dailychecklists/#{user[:id]}", headers: as(user)
    assert_equal checklist.merge("checked_statuses" => statuses), json
  end
end
