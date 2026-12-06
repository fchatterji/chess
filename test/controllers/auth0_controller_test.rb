# frozen_string_literal: true

require 'test_helper'

class Auth0ControllerTest < ActionDispatch::IntegrationTest
  teardown { OmniAuth.config.mock_auth.delete(:auth0) }

  test 'login button posts to the Auth0 request phase' do
    post '/auth/auth0'

    assert_redirected_to '/auth/auth0/callback'
  end

  test 'callback stores the user and opens the dashboard' do
    log_in_as('sub' => 'auth0|123', 'name' => 'Test Player')

    assert_redirected_to '/dashboard'
    follow_redirect!

    assert_response :success
    assert_includes response.body, 'Test Player'
  end

  test 'failed login shows the error message' do
    OmniAuth.config.mock_auth[:auth0] = :invalid_credentials

    get '/auth/auth0/callback'
    follow_redirect!

    assert_response :success
    assert_select 'h1', 'Login failed'
    assert_includes response.body, 'invalid_credentials'
  end

  test 'logout clears the session and redirects to the Auth0 logout endpoint' do
    log_in_as('sub' => 'auth0|123', 'name' => 'Test Player')

    get '/auth/logout'

    location = URI.parse(response.location)
    assert_equal ['https', 'test-tenant.auth0.example', '/v2/logout'], [location.scheme, location.host, location.path]
    assert_equal({ 'client_id' => 'test-client-id', 'returnTo' => root_url }, Rack::Utils.parse_query(location.query))

    get '/dashboard'
    assert_redirected_to '/'
  end
end
