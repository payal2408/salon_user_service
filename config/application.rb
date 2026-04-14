require_relative 'boot'

require 'rails/all'

Bundler.require(*Rails.groups)

module UserService
  class Application < Rails::Application
    config.load_defaults 7.1

    # API-only mode — no views, cookies, or session middleware
    config.api_only = true

    config.time_zone = 'UTC'
    config.active_record.default_timezone = :utc

    # Eager load paths
    config.eager_load_paths << Rails.root.join('app/services')

    # Log format
    config.log_formatter = ::Logger::Formatter.new
    if ENV['RAILS_LOG_TO_STDOUT'].present?
      logger = ActiveSupport::Logger.new($stdout)
      logger.formatter = config.log_formatter
      config.logger = ActiveSupport::TaggedLogging.new(logger)
    end
  end
end
