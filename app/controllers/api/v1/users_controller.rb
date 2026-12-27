class Api::V1::UsersController < ApplicationController
  skip_before_action :authorized, only: :create
  rate_limit to: 10, within: 3.minutes, only: :create, with: :too_many_attempts

  def create
    user = User.new(user_params)
    if user.save
      Dailychecklist.create_for(user)
      render json: { user: UserSerializer.new(user), jwt: encode_token(user) }
    else
      render json: { error: user.errors.full_messages }
    end
  end

  private

  def user_params
    params.require(:user).permit(:username, :password)
  end
end
