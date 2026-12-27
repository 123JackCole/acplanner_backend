class Api::V1::CollectablesController < ApplicationController
  def index
    render json: Collectable.all
  end

  def show
    render json: Collectable.find_by(name: params[:id])
  end
end
