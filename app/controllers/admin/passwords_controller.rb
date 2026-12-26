# frozen_string_literal: true

class Admin::PasswordsController < Devise::PasswordsController
  before_action :user_logout_required
  before_action :load_totp_admin, only: [:edit, :update]
  before_action :require_valid_totp_attempt, only: :update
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

  private

  # Find the admin the reset token belongs to, but only when they have
  # two-step verification enabled and the token can still be used.
  def load_totp_admin
    token = params[:reset_password_token] ||
            resource_params[:reset_password_token]
    return if token.blank?

    admin = Admin.with_reset_password_token(token)
    return unless admin&.reset_password_period_valid? && admin&.totp_enabled?

    @totp_admin = admin
  end

  def require_valid_totp_attempt
    return if @totp_admin.nil? ||
              @totp_admin.valid_totp_attempt?(params[:totp_attempt])

    self.resource = resource_class.new
    set_minimum_password_length
    resource.reset_password_token = resource_params[:reset_password_token]

    flash.now[:error] = t("admin.passwords.invalid_totp")
    render :edit
  end
end
