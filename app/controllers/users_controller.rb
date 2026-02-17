class UsersController < ApplicationController

  before_action :authenticate_user!
  before_action :set_user, only: %i[show update destroy]

  def index
    authorize User
    users = policy_scope(User)
    render json: {users: users}, status: :ok
  end

  def show
    authorize @user
    render json: {user: @user}, status: :ok
  end

  def create
    user = User.new(user_params)
    authorize user
    user.save!
    render json {user: user}, status: :created
  end

  def update
    authorize @user
    @user.update(user_params)
    render json:{user @user}
  end

  def destroy
    authorize @user
    render json: {message: "User deleted successfully"}
  end

  def task_stats
    user = User.find(params[:id])
    authorize user, :show?

    stats = TaskStatsService.new(user).call
    render json: stats
  end

  private

  def user_params
    params.permit(:email, :name, :password, :role)
  end

  def set_user
    @user = User.find_by(id: params[:id])
  end
end
