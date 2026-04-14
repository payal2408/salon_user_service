class JwtService
  SECRET_KEY = ENV.fetch('JWT_SECRET') { raise 'JWT_SECRET not set' if Rails.env.production? || 'dev_fallback_secret_32chars_long!' }
  ALGORITHM  = 'HS256'
  TTL        = 24.hours

  # Encodes a payload into a JWT string.
  # @param payload [Hash] data to embed in the token
  # @param exp [Time] expiration time; defaults to 24 hours from now
  # @return [String] signed JWT
  def self.encode(payload, exp = TTL.from_now)
    payload = payload.dup
    payload[:exp] = exp.to_i
    payload[:iat] = Time.current.to_i
    JWT.encode(payload, SECRET_KEY, ALGORITHM)
  end

  # Decodes and verifies a JWT string.
  # @param token [String]
  # @return [HashWithIndifferentAccess] decoded payload
  # @raise [JWT::ExpiredSignature] if expired
  # @raise [JWT::DecodeError] if invalid
  def self.decode(token)
    decoded = JWT.decode(token, SECRET_KEY, true, { algorithm: ALGORITHM })
    HashWithIndifferentAccess.new(decoded[0])
  end
end
