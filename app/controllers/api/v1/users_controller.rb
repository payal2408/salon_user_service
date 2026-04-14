module Api
  module V1
    class UsersController < ApplicationController
      before_action :authenticate_request, except: [:validate_token]
      before_action :set_user, only: [:show, :update, :deactivate]

      # GET /api/v1/users  (admin only)
      def index
        require_role('admin')
        return if performed?

        users = User.order(created_at: :desc)
        users = users.by_role(params[:role]) if params[:role].present?
        users = users.where(active: ActiveModel::Type::Boolean.new.cast(params[:active])) if params[:active].present?

        render json: {
          users: users.map { |u| serialize_user(u) },
          total: users.count
        }
      end

      # GET /api/v1/users/:id
      def show
        unless current_user.role == 'admin' || current_user.id == @user.id
          return render_error('Forbidden', :forbidden)
        end

        render json: { user: serialize_user(@user) }
      end

      # PUT /api/v1/users/:id
      def update
        unless current_user.role == 'admin' || current_user.id == @user.id
          return render_error('Forbidden', :forbidden)
        end

        if @user.update(update_params)
          render json: { message: 'User updated successfully', user: serialize_user(@user) }
        else
          render_error(@user.errors.full_messages, :unprocessable_entity)
        end
      end

      # PATCH /api/v1/users/:id/deactivate  (admin only)
      def deactivate
        require_role('admin')
        return if performed?

        @user.update!(active: false)
        render json: { message: "User #{@user.email} has been deactivated" }
      end

      # GET /api/v1/users/validate_token
      # Used internally by other microservices to verify a JWT token.
      def validate_token
        token = request.headers['Authorization']&.split(' ')&.last
        return render json: { valid: false, error: 'Missing token' }, status: :unauthorized unless token

        begin
          decoded = JwtService.decode(token)
          user = User.find_by(id: decoded['user_id'])

          if user&.active?
            render json: {
              valid: true,
              user_id: user.id,
              role: user.role,
              email: user.email,
              full_name: user.full_name
            }
          else
            render json: { valid: false, error: 'User not found or inactive' }, status: :unauthorized
          end
        rescue JWT::ExpiredSignature
          render json: { valid: false, error: 'Token expired' }, status: :unauthorized
        rescue JWT::DecodeError
          render json: { valid: false, error: 'Invalid token' }, status: :unauthorized
        end
      end

      private

      def set_user
        @user = User.find_by(id: params[:id])
        render_error('User not found', :not_found) unless @user
      end

      def update_params
        # Users can only update profile fields; role and active status are admin-only
        if current_user.role == 'admin'
          params.permit(:first_name, :last_name, :phone, :role, :active)
        else
          params.permit(:first_name, :last_name, :phone)
        end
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
          created_at: user.created_at,
          updated_at: user.updated_at
        }
      end
    end
  end
end
