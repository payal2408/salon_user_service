module Api
  module V1
    class AuthController < ApplicationController
      before_action :authenticate_request, only: [:me, :logout]

      # POST /api/v1/auth/register
      def register
        user = User.new(register_params)
        if user.save
          token = JwtService.encode(user_payload(user))
          render json: {
            message: 'Registration successful',
            token: token,
            user: serialize_user(user)
          }, status: :created
        else
          render_error(user.errors.full_messages, :unprocessable_entity)
        end
      end

      # POST /api/v1/auth/login
      def login
        user = User.find_by(email: params[:email]&.downcase)

        unless user&.authenticate(params[:password])
          return render_error('Invalid email or password', :unauthorized)
        end

        unless user.active?
          return render_error('Account is deactivated. Please contact support.', :forbidden)
        end

        token = JwtService.encode(user_payload(user))
        render json: {
          message: 'Login successful',
          token: token,
          user: serialize_user(user)
        }
      end

      # GET /api/v1/auth/me
      def me
        render json: { user: serialize_user(current_user) }
      end

      # DELETE /api/v1/auth/logout
      def logout
        # JWT is stateless; logout is handled client-side by discarding the token.
        # For blacklisting, store the jti in Redis with a TTL matching token expiry.
        render json: { message: 'Logged out successfully' }
      end

      private

      def register_params
        params.permit(:email, :password, :password_confirmation,
                      :first_name, :last_name, :phone, :role)
      end

      def user_payload(user)
        { user_id: user.id, role: user.role, email: user.email }
      end

      def serialize_user(user)
        {
          id: user.id,
          email: user.email,
          first_name: user.first_name,
          last_name: user.last_name,
          full_name: user.full_name,
          phone: user.phone,
          role: user.role,
          active: user.active,
          created_at: user.created_at
        }
      end
    end
  end
end
