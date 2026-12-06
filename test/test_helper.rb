# frozen_string_literal: true

ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
require 'rails/test_help'

# Keep test keys apart from the development counter in the same Redis database.
Kredis.global_namespace = 'test'

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)
    parallelize_setup { |worker| Kredis.thread_namespace = "worker-#{worker}" }

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all
  end
end

module ActionDispatch
  class IntegrationTest
    # Logs in through the OmniAuth test-mode callback with the given Auth0 profile.
    def log_in_as(raw_info)
      OmniAuth.config.mock_auth[:auth0] = OmniAuth::AuthHash.new(
        provider: 'auth0', uid: raw_info['sub'], extra: { raw_info: raw_info }
      )
      get '/auth/auth0/callback'
    end
  end
end

OmniAuth.config.test_mode = true
