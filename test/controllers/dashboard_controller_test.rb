# frozen_string_literal: true

require 'test_helper'

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test 'redirects to the home page when not logged in' do
    get '/dashboard'

    assert_redirected_to '/'
  end
end
