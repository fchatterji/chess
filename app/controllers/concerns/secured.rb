# frozen_string_literal: true

# Redirects to the home page unless a user is logged in through Auth0.
module Secured
  extend ActiveSupport::Concern

  included do
    before_action :require_login
  end

  def require_login
    redirect_to '/' if session[:userinfo].blank?
  end
end
