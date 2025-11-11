module Users
  class UpdateService
    NICKNAME_MAX_LENGTH = 30
    COMMENT_MAX_LENGTH = 100

    def initialize(user, params)
      @user = user
      @params = params
      @errors = []
    end

    def call
      validate && update_user
    end

    def success_response
      {
        message: "User successfully updated",
        user: {
          user_id: @user.user_id,
          nickname: @user.nickname || @user.user_id,
          comment: @user.comment
        }
      }
    end

    def error_response
      {
        message: "User updation failed",
        cause: @errors.first
      }
    end

    private

    def validate
      validate_non_updatable_fields &&
        validate_required_fields &&
        validate_nickname &&
        validate_comment
    end

    def validate_non_updatable_fields
      if @params.key?(:user_id) && @params[:user_id] != @user.user_id
        @errors << "Not updatable user_id and password"
        return false
      end

      if @params.key?(:password)
        @errors << "Not updatable user_id and password"
        return false
      end
      true
    end

    def validate_required_fields
      unless @params.key?(:nickname) || @params.key?(:comment)
        @errors << "Required nickname or comment"
        return false
      end
      true
    end

    def validate_nickname
      return true unless @params.key?(:nickname)

      nickname = @params[:nickname]
      if nickname.present? && nickname.length > NICKNAME_MAX_LENGTH
        @errors << "String length limit exceeded or containing invalid characters"
        return false
      end
      true
    end

    def validate_comment
      return true unless @params.key?(:comment)

      comment = @params[:comment]

      if comment.present?
        if comment.length > COMMENT_MAX_LENGTH
          @errors << "String length limit exceeded or containing invalid characters"
          return false
        end

        if comment.match?(/[\x00-\x1F\x7F]/)
          @errors << "String length limit exceeded or containing invalid characters"
          return false
        end
      end
      true
    end

    def update_user
      update_params = build_update_params
      unless @user.update(update_params)
        @errors << @user.errors.full_messages.join(", ")
        return false
      end
      true
    end

    def build_update_params
      {}.tap do |params|
        if @params.key?(:nickname)
          params[:nickname] = @params[:nickname].presence || @user.user_id
        end

        if @params.key?(:comment)
          params[:comment] = @params[:comment] || ""
        end
      end
    end
  end
end
