require "test_helper"

class TokensAndLimitsTest < ActionDispatch::IntegrationTest
  test "a token stops working after 30 days" do
    user = sign_up("isabelle")

    travel 29.days
    assert_equal 200, status_with(user[:token])
    travel 2.days
    assert_equal 401, status_with(user[:token])
  end

  test "tokens the app didn't make are refused" do
    user = sign_up("isabelle")
    claims = { user_id: user[:id], username: "isabelle" }
    expiry = { exp: 1.day.from_now.to_i }
    secret = Rails.application.secret_key_base

    assert_equal 200, status_with(JWT.encode(claims.merge(expiry), secret, "HS256"))
    assert_equal 401, status_with(JWT.encode(claims.merge(expiry), "x" * 64, "HS256")), "signed with another secret"
    assert_equal 401, status_with(JWT.encode(claims.merge(expiry), nil, "none")), "not signed"
    assert_equal 401, status_with(JWT.encode(claims, secret, "HS256")), "never expires"
  end

  test "a deleted user's token stops working" do
    user = sign_up("isabelle")
    Task.delete_all
    Dailychecklist.delete_all
    User.delete_all

    assert_equal 401, status_with(user[:token])
  end

  test "ten wrong passwords in three minutes block further tries for a while" do
    sign_up("isabelle")

    10.times { assert_equal 401, log_in("wrong") }
    assert_equal 429, log_in("test-pass")
    assert_match(/Too many attempts/, json["error"])

    travel 4.minutes
    assert_equal 200, log_in("test-pass")
  end

  test "ten sign-ups in three minutes block further ones for a while" do
    10.times { |number| sign_up("user#{number}") }

    post "/api/v1/signup", params: { user: { username: "one-more", password: "test-pass" } }, as: :json

    assert_response :too_many_requests
    assert_equal 10, User.count
  end

  test "browsers may only call the API from the frontend's address" do
    { "https://123jackcole.github.io" => "https://123jackcole.github.io", "https://example.com" => nil }.each do |origin, allowed|
      get "/api/v1/bugs", headers: { "Origin" => origin }
      assert_equal [allowed], [response.headers["Access-Control-Allow-Origin"]]

      # What a browser asks before it saves the checklist.
      options "/api/v1/dailychecklists/1", headers: {
        "Origin" => origin, "Access-Control-Request-Method" => "PUT", "Access-Control-Request-Headers" => "authorization,content-type"
      }
      assert_equal [allowed], [response.headers["Access-Control-Allow-Origin"]]
    end
  end

  test "the health check answers" do
    get "/up"
    assert_response :success
  end

  private

  def status_with(token)
    get "/api/v1/current_user", headers: { "Authorization" => token }
  end

  def log_in(password)
    post "/api/v1/login", params: { username: "isabelle", password: password }, as: :json
  end
end
