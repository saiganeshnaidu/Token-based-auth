class ApplicationController < ActionController::API
  before_action :authenticate_user

  private

  def authenticate_user
    # I should expect the token from request header for every subsequent API requests
    # Should check the token

    header = request.headers["Authorization"]
    token = header.split(" ").last if header
    decoded = JWT.decode(token, "ss", true, algorithm: "HS256")
    decoded = HashWithIndifferentAccess.new(decoded[0])

    if decoded
      @current_user = User.find_by(id: decoded[:user_id])
    else
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end
end
