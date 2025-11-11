class ApplicationController < ActionController::API
  include ActionController::HttpAuthentication::Basic::ControllerMethods

  before_action :authenticate_user, except: [ :signup ]

  private

  def authenticate_user
    authenticate_with_http_basic do |user_id, password|
      @current_user = User.find_by(user_id: user_id)
      if @current_user && @current_user.password == password
        return true  # Authentication successful
      end
    end

    # If we reach here, authentication failed
    render json: { message: "Authentication failed" }, status: :unauthorized
    false
  end

  def current_user
    @current_user
  end
end
