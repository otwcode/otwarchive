# frozen_string_literal: true

class Admin::PasswordsController < Devise::PasswordsController
  before_action :user_logout_required
  layout "session"

  def create
    admin = Admin.find_or_initialize_with_errors([:email], resource_params, :not_found)

    unless params[:admin][:email].to_s.match?(EmailFormatValidator.email_regex)
      flash[:error] = t(".invalid_email")
      redirect_to new_admin_password_path and return
    end

    if admin.nil? || admin.new_record?
      # Fake success message
      flash[:notice] = t("devise.passwords.admin.send_instructions")
      redirect_to new_admin_session_path and return
    end

    super
  end
end
