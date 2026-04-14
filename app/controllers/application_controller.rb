class ApplicationController < ActionController::API
  private

  # Authenticate via JWT bearer token.
  def authenticate_request
    token = extract_token
    return render_error('Unauthorized — missing token', :unauthorized) unless token

    begin
      decoded = JwtService.decode(token)
      @current_user = User.find_by(id: decoded['user_id'])
      return render_error('Unauthorized — user not found or inactive', :unauthorized) unless @current_user&.active?
    rescue JWT::ExpiredSignature
      render_error('Token has expired', :unauthorized)
    rescue JWT::DecodeError
      render_error('Invalid token', :unauthorized)
    end
  end

  def current_user
    @current_user
  end

  # Call inside any action to restrict access to specific roles.
  # Usage: require_role('admin')  or  require_role('admin', 'salon_owner')
  def require_role(*roles)
    return if roles.map(&:to_s).include?(@current_user&.role)

    render_error('Forbidden — insufficient permissions', :forbidden)
  end

  def render_success(data, status: :ok)
    render json: data, status: status
  end

  def render_error(message, status = :unprocessable_entity)
    render json: { error: message }, status: status
  end

  private

  def extract_token
    request.headers['Authorization']&.split(' ')&.last
  end
end
