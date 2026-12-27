class Api::V1::FossilsController < ApplicationController
  skip_before_action :authorized

  def index
    render json: Fossil.order(:name)
  end
end
