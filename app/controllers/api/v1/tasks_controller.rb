class Api::V1::TasksController < ApplicationController
  # The ID in the address is the checklist's.
  def show
    if params[:id] == current_user.dailychecklist&.id.to_s
      # The ticks are saved by position, so the order must never change.
      render json: current_user.tasks.order(:id)
    else
      render json: { error: "Checklist not found" }, status: :not_found
    end
  end

  def create
    task = Task.new(task_params.merge(dailychecklist: current_user.dailychecklist))
    if task.save
      render json: { task: TaskSerializer.new(task) }
    else
      render json: { message: task.errors.full_messages }
    end
  end

  def destroy
    task = current_user.tasks.find_by(id: params[:id])
    if task
      task.destroy
      render json: { message: "Task successfully deleted" }
    else
      render json: { error: "Task not found" }, status: :not_found
    end
  end

  private

  def task_params
    params.require(:task).permit(:name, :num_of_boxes)
  end
end
