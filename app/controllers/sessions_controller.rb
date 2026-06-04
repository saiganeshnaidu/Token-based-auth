class SessionsController < ApplicationController
  # require "jwt"

  skip_before_action :authenticate_user, only: [ :create ]

  def create
    # Once the user provided password is valid then we can send back the token in response
    # Frontend will store the token and sends back for every API request header as bearer authorization token

    user = User.find_by(email: params[:email])
    # This authenticate method is provided by bycrypt to cross check the user entered password with password_digest
    if user&.authenticate(params[:password])
      # JWT encode can have payload, secret_key, algorith, other fields like exp
      # It's mandate to provide the secret key, and algorithm otherwise token doesn't contain the signed signature
      # token = JWT.encode({ user_id: user.id }, nil, "none")

      # Above encode will give the token with only 2 parts as we didn't provided the secret and algorithm
      # So we should provide a secret key(Encoding salt) and algorithm to make it secured

      # Time bounded token(Token with expiry, once the expiry time is completed then token will be unavailable)
      # 24.hours.from_now
      binding.pry
      token = JWT.encode({ user_id: user.id, exp: 1.seconds.from_now.to_i }, "ss", "HS256")


      # To verify the token upon every request we need it in before_action
      # Just fetch the token from request header ehich was attached by react/other applications
      # And decode to get user_id(We can store whatever payload we need) only when token expired then we can redirect to login
      # Check application controller for decoding
      render json: { token: token }, status: :ok
    else
      render json: { error: "Invalid credentials" }, status: :unauthorized
    end
  end
end

# So in the process of token based authentication JWT is one format of the token which contains header, payload, and signed key
# If any application to use another application resources(Hitting one application API from another application) or a user to be logged into the application
# We request a unexpired token however if this token hijacked then it's a big threat to application
# Other hand if we make the session with minimal time window then everytime the other app have to authenticate, and user have to login which is not the best user experience

# To overcome the above 2 problems we use OAuth2 concept called Access and Refresh Token!!!