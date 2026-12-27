class Api::V1::FishController < ApplicationController
  skip_before_action :authorized

  def index
    render json: Fish.order(:name)
  end
end
