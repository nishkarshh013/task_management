class AuthController < ApplicationController
  skip_before_action :authenticate_user!, only: [:signup, :login]

  def signup
    user = User.create!(user_params)
    token = JsonWebToken.encode(user_id: user.id)
    user.update!(auth_token: token)
    render json: {token: token}, status: :created
  end

  def login
    user = User.find_by(email: user_params[:email])
    if user && user.authenticate(params[:password])
      token = JsonWebToken.encode(user_id: user.id)
      user.update!(auth_token: token)
      render json: {token: token}
    else
      render json: {error: "Invalid credentials"}, status: :unauthorized
    end
  end

  private

  def user_params
    params.permit(:email, :password, :role)
  end
end
