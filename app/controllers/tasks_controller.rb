class TasksController < ApplicationController
  after_action :clear_cache, only: [:create, :update, :destroy]

  def index
    page     = params[:page] || 1
    per_page = params[:per_page] || 10

    cache_key = "tasks/#{current_user.id}/#{page}/#{per_page}"

    tasks_json = Rails.cache.fetch(cache_key) do
      tasks = policy_scope(Task)
                .includes(:user)
                .select(:id, :title, :status, :due_date, :user_id)
                .order(created_at: :desc)
                .page(page)
                .per(per_page)

      tasks.as_json
    end

    render json: tasks_json
  end


  def show
    task = Task.find(params[:id])
    authorize task
    render json: task
  end

  def create
    task = current_user.admin? ? Task.new(task_params) : current_user.tasks.new(task_params)
    authorize task

    task.save!
    render json: task, status: :created
  end

  def update
    task = Task.find(params[:id])
    authorize task
    task.update!(task_params)
    render json: task
  end

  def destroy
    task = Task.find(params[:id])
    authorize task
    task.destroy!
    render json: { message: "Deleted successfully" }
  end

  private

  def task_params
    params.permit(:title, :description, :status, :due_date, :user_id)
  end

  def clear_cache
    Rails.cache.delete_matched("tasks/*")
  end
end
