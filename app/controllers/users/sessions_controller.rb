class Users::SessionsController < Devise::SessionsController

  layout "session"
  before_action :admin_logout_required

  # POST /users/login
  def create
    super do |resource|
      unless resource.remember_me
        message = helpers.tag.strong(t("users.sessions.no_remember_me_warning",
                                       count: ArchiveConfig.DEFAULT_SESSION_LENGTH_IN_WEEKS))
      end
      flash[:notice] += message unless message.nil?
      flash[:notice] = helpers.tag.p(flash[:notice].html_safe) unless flash[:notice].empty?

      if resource.suspended?
        flash[:notice] += helpers.tag.p(suspension_notice(resource))
      elsif resource.banned?
        flash[:notice] += helpers.tag.p(ban_notice)
      end
    end
  end

  # GET /users/logout
  def confirm_logout
    # If the user is already logged out, we just redirect to the front page.
    redirect_to root_path unless user_signed_in?
  end

  include PathCleaner
  # DELETE /users/logout
  def destroy
    signed_out = (Devise.sign_out_all_scopes ? sign_out : sign_out(resource_name))
    set_flash_message! :notice, :signed_out if signed_out

    redirect_to relative_path(params[:return_to]) || root_path
  end
end
