# frozen_string_literal: true

module Users
  class SignupService
    VALID_USER_ID_FORMAT = /\A[a-zA-Z0-9]+\Z/.freeze
    VALID_PASSWORD_FORMAT = /\A[\x21-\x7E]+\Z/.freeze
    USER_ID_MIN_LENGTH = 6
    USER_ID_MAX_LENGTH = 20
    PASSWORD_MIN_LENGTH = 8
    PASSWORD_MAX_LENGTH =20

    def initialize(params)
      @user_id = params[:user_id]
      @password = params[:password]
      @errors = []
    end

    def call
      validate && create_user
    end

    def success_response
      {
        message: "Account successfully created",
        user: {
          user_id: @user.user_id,
          nickname: @user.nickname || @user.user_id
        }
      }
    end

    def error_response
      {
        message: "Account creation failed",
        cause: @errors.first
      }
    end

    private

    def validate
      validate_presence &&
        validate_user_id_format &&
        validate_password_format &&
        validate_uniqueness
    end

    def validate_presence
      if @user_id.blank? || @password.blank?
        @errors << "Required user_id and password"
        return false
      end
      true
    end

    def validate_user_id_format
      if !valid_length?(@user_id, USER_ID_MIN_LENGTH, USER_ID_MAX_LENGTH)
        @errors << "Input length is incorrect"
        return false
      end

      unless @user_id.match?(VALID_USER_ID_FORMAT)
        @errors << "Incorrect character pattern"
        return false
      end
      true
    end

    def validate_password_format
      if !valid_length?(@password, PASSWORD_MIN_LENGTH, PASSWORD_MAX_LENGTH)
        @errors << "Input length is incorrect"
        return false
      end

      unless @password.match?(VALID_PASSWORD_FORMAT)
        @errors << "Incorrect character pattern"
        return false
      end
      true
    end

    def validate_uniqueness
      if User.exists?(user_id: @user_id)
        @errors << "Already same user_id is used"
        return false
      end
      true
    end

    def create_user
      @user = User.new(
        user_id: @user_id,
        password: @password,
        nickname: @user_id,
        comment: ""
        )

      unless @user.save
        @errors << @user.errors.full_messages.join(", ")
        return false
      end
      true
    end

    def valid_length?(value, min, max)
      value.length >= min && value.length <= max
    end
  end
end