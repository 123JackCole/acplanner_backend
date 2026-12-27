class Api::V1::BugsController < ApplicationController
  skip_before_action :authorized

  def index
    render json: Bug.all
  end
end
