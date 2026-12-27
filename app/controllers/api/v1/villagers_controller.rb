class Api::V1::VillagersController < ApplicationController
  skip_before_action :authorized

  def index
    render json: Villager.all
  end
end
