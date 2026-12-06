# frozen_string_literal: true

# OmniAuth callback, failure and logout endpoints for the Auth0 login.
class Auth0Controller < ApplicationController
  def callback
    # OmniAuth puts the Auth0 response in request.env['omniauth.auth'];
    # keep the raw id_token claims as the logged-in user.
    auth_info = request.env['omniauth.auth']
    session[:userinfo] = auth_info['extra']['raw_info']

    redirect_to '/dashboard'
  end

  def failure
    @error_msg = request.params['message']
  end

  def logout
    reset_session
    redirect_to logout_url, allow_other_host: true
  end

  private

  def logout_url
    request_params = {
      returnTo: root_url,
      client_id: AUTH0_CONFIG['auth0_client_id']
    }

    URI::HTTPS.build(host: AUTH0_CONFIG['auth0_domain'], path: '/v2/logout', query: request_params.to_query).to_s
  end
end
