# JWT configuration — the actual encode/decode logic lives in app/services/jwt_service.rb.
# Ensure JWT_SECRET is set in your environment; never use the fallback in production.
raise 'JWT_SECRET environment variable must be set!' if Rails.env.production? && ENV['JWT_SECRET'].blank?
