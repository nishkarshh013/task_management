class ApplicationController < ActionController::API
  include Pundit

  before_action :authenticate_user!

  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: "Record not found" }, status: :not_found
  end

  rescue_from Pundit::NotAuthorizedError do
    render json: { error: "Forbidden" }, status: :forbidden
  end

  rescue_from ActiveRecord::RecordInvalid do |e|
    render json: { error: e.record.errors.full_messages.join(", ") }, status: :unprocessable_entity
  end

  private

  def authenticate_user!
    header = request.headers["Authorization"]

    return render json: { error: "Unauthorized" }, status: :unauthorized unless header

    token = header.split(" ").last
    decoded = JsonWebToken.decode(token)

    return render json: { error: "Unauthorized" }, status: :unauthorized unless decoded

    @current_user = User.find_by(id: decoded[:user_id], auth_token: token)

    render json: { error: "Unauthorized" }, status: :unauthorized unless @current_user
  end

  def current_user
    @current_user
  end
end
