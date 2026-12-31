# frozen_string_literal: true

class ApplicationController < ActionController::Base
  before_action :require_password_or_local_device

  private

  def require_password_or_local_device
    password = ENV.fetch("APP_PASSWORD", "")
    return require_password(password) if password.present?
    return if request.local?

    render(plain: t("access.local_only"), status: :forbidden)
  end

  def require_password(password)
    authenticate_or_request_with_http_basic("Gym Weight Tracker") do |_user, given|
      ActiveSupport::SecurityUtils.secure_compare(given, password)
    end
  end
end
