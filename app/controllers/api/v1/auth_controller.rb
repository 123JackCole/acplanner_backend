class Api::V1::AuthController < ApplicationController
  skip_before_action :authorized, only: :create
  rate_limit to: 10, within: 3.minutes, only: :create, with: :too_many_attempts

  def create
    user = User.find_by(username: auth_params[:username])
    if user&.authenticate(auth_params[:password])
      render json: { user: UserSerializer.new(user), jwt: encode_token(user) }
    else
      render json: { error: "User could not be found" }, status: :unauthorized
    end
  end

  def show
    render json: { id: current_user.id, username: current_user.username }
  end

  private

  def auth_params
    params.require(:auth).permit(:username, :password)
  end
end
