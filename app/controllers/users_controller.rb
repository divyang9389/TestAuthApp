# frozen_string_literal: true

class UsersController < ApplicationController
  skip_before_action :authenticate_user, only: [ :signup ]

  # POST /signup
  def signup
    service = Users::SignupService.new(signup_params)

    if service.call
      render json: service.success_response, status: :ok
    else
      render json: service.error_response, status: :bad_request
    end
  end

  # GET /user/:user_id
  def show
    user = find_user_or_not_found(params[:user_id])
    return if user.nil?

    render json: user_presenter(user), status: :ok
  end

  # PATCH /user/:user_id
  def update
    user = find_user_or_not_found(params[:user_id])
    return if user.nil?

    authorize_user(user)
    return if performed?

    service = Users::UpdateService.new(user, params)

    if service.call
      render json: service.success_response, status: :ok
    else
      render json: service.error_response, status: :bad_request
    end
  end

  def close
    if current_user.present? && current_user.destroy
      render json: { message: "Account and user successfully removed" }, status: :ok
    else
      render json: { message: "Account deletion filed" }, status: :bad_request
    end
  end

  private

  def signup_params
    params.permit(:user_id, :password)
  end

  def find_user_or_not_found(user_id)
    user = User.find_by(user_id: user_id)
    render jons: { message: "No User found" }, status: :not_found if user.nil?
    user
  end

  def authorize_user(user)
    return if current_user.user_id == user.user_id

    render json: { message: "Authenticatio failed" }, status: :unauthorized
  end

  def user_presenter(user)
    {
      message: "User detail by user_id",
      user: {
        user_id: user.user_id,
        nickname: user.nickname.presence || user.user_id,
        comment: user.comment
      }
    }
  end
end
