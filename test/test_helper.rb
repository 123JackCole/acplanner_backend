ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

class ActionDispatch::IntegrationTest
  # Forgets the login and sign-up attempts made by the test before.
  setup { Rails.cache.clear }

  # Creates an account the way the frontend does and returns what it needs to
  # make requests as that user.
  def sign_up(username, password: "test-pass")
    post "/api/v1/signup", params: { user: { username: username, password: password } }, as: :json
    assert_response :success
    { id: json["user"]["id"], token: json["jwt"] }
  end

  def as(user)
    { "Authorization" => user[:token] }
  end

  def json
    JSON.parse(response.body)
  end
end
