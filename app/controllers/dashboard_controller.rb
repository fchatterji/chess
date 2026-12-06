# frozen_string_literal: true

# Shows the profile of the user logged in through Auth0.
class DashboardController < ApplicationController
  include Secured

  def show
    # session[:userinfo] is set by Auth0Controller#callback
    @user = session[:userinfo]
  end
end
