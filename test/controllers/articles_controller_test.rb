# frozen_string_literal: true

require 'test_helper'

class ArticlesControllerTest < ActionDispatch::IntegrationTest
  test 'home page shows the login and logout buttons' do
    get root_url

    assert_response :success
    assert_select 'form[action=?][method=post] button', '/auth/auth0', text: 'Login'
    assert_select 'form[action=?][method=get] button', '/auth/logout', text: 'Logout'
  end

  test '/articles renders the same page' do
    get '/articles'

    assert_response :success
    assert_select 'h1', 'Articles#index'
  end
end
