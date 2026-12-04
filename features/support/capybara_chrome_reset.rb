require "capybara/selenium/driver"

# Backport of https://github.com/teamcapybara/capybara/pull/2868 for Chrome 158.
# Remove once we use a Capybara release that includes it.
module ChromeResetStorageFix
  def reset!
    @origin_before_reset = current_origin if @browser
    super
  end

  def execute_cdp(cmd, params = {})
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    raise unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    # Clear all cookies and the storage of the page being reset instead.
    super("Network.clearBrowserCookies")
    return unless @origin_before_reset && clear_all_storage?

    super("Storage.clearDataForOrigin",
          origin: @origin_before_reset, storageTypes: "local_storage")
  end

  private

  def current_origin
    origin = Addressable::URI.parse(current_url)&.origin
    origin if origin&.start_with?("http")
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeResetStorageFix)
