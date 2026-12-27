class Api::V1::DailychecklistsController < ApplicationController
  before_action :find_checklist

  def show
    render json: @dailychecklist
  end

  def update
    if @dailychecklist.update(dailychecklist_params)
      render json: { dailychecklist: DailychecklistSerializer.new(@dailychecklist) }
    else
      render json: { message: @dailychecklist.errors.full_messages }
    end
  end

  private

  # The ID in the address is the user's, not the checklist's. Another user's ID
  # gets the same answer as one that doesn't exist.
  def find_checklist
    @dailychecklist = current_user.dailychecklist if params[:id] == current_user.id.to_s
    render json: { error: "Checklist not found" }, status: :not_found unless @dailychecklist
  end

  def dailychecklist_params
    params.require(:dailychecklist).permit(:checked_statuses)
  end
end
