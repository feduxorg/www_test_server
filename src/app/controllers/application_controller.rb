require "resolv"

class ApplicationController < ActionController::Base
  include Pundit::Authorization
  include TestServer::WebHelper

  layout "application"

  # Every response gets explicit caching headers (see WebHelper#configure_caching):
  # `no-cache` by default, `max-age=N, public, must-revalidate` with ?expires=N.
  before_action :configure_caching

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  helper_method :parameter_sanitizer, :login_via_ssl?

  private

  def login_via_ssl?
    %w[true 1].include?(ENV["LOGIN_VIA_SSL"])
  end

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."

    if request.referrer.blank? || request.referrer == request.url
      redirect_to root_path, status: :see_other
    else
      redirect_to request.referrer, status: :see_other
    end
  end

  def parameter_sanitizer
    TestServer::PermittedParams::ParameterSanitizer.new
  end

  def dns_resolver
    name_servers = Rails.configuration.x.name_servers
    name_servers.blank? ? Resolv : Resolv::DNS.new(nameserver: name_servers)
  end
end
