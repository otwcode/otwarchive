class UnsuspendUsersJob < ApplicationJob
  queue_as :utilities

  def perform
    User.where(suspended_until: ...12.hours.from_now).update_all(suspended_until: nil, suspended: false)
  end
end
