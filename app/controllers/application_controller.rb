class ApplicationController < ActionController::API
  TOKEN_LIFETIME = 30.days

  before_action :authorized

  private

  def encode_token(user)
    claims = { user_id: user.id, username: user.username, exp: TOKEN_LIFETIME.from_now.to_i }
    JWT.encode(claims, Rails.application.secret_key_base, "HS256")
  end

  def current_user
    @current_user ||= User.find_by(id: user_id_from_token)
  end

  # nil when the token is missing, made up, changed or expired.
  def user_id_from_token
    token = request.headers["Authorization"]
    options = { algorithm: "HS256", required_claims: ["exp"] }
    JWT.decode(token, Rails.application.secret_key_base, true, options).first["user_id"]
  rescue JWT::DecodeError
    nil
  end

  def authorized
    render json: { message: "You are not logged in." }, status: :unauthorized unless current_user
  end

  def too_many_attempts
    render json: { error: "Too many attempts. Please wait a few minutes and try again." }, status: :too_many_requests
  end
end
