require "spec_helper"

describe Admin::PasswordsController do
  include RedirectExpectationHelper

  before do
    @request.env["devise.mapping"] = Devise.mappings[:admin]
  end

  describe "create" do
    let!(:admin) { create(:admin) }

    context "when resetting password with a correct email address" do
      it "sends reset instructions and shows a success message" do
        expect do
          post :create, params: { admin: { email: admin.email } }
        end.to send_email(
                 to: admin.email,
                 subject: "[#{ArchiveConfig.APP_SHORT_NAME}] Reset your admin password"
               )

        it_redirects_to_with_notice(new_admin_session_path, "If the email address you entered is currently associated with an admin account, you should receive an email with instructions to reset your password.")
      end
    end

    context "when resetting password with a correct username" do
      it "does not send reset instructions and shows an error" do
        expect do
          post :create, params: { admin: { login: admin.login } }
        end.to_not send_email

        it_redirects_to_with_error(new_admin_password_path, "You must enter your email address.")
      end
    end

    context "when resetting password with an incorrect email address" do
      it "does not send reset instructions and shows a fake success message" do
        expect do
          post :create, params: { admin: { email: "incorrect-email@example.com" } }
        end.to_not send_email

        it_redirects_to_with_notice(new_admin_session_path, "If the email address you entered is currently associated with an admin account, you should receive an email with instructions to reset your password.")
      end
    end
  end
end
