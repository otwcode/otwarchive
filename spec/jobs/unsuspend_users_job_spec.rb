# frozen_string_literal: true

require "spec_helper"

describe UnsuspendUsersJob do
  context "when a user's suspension has not yet ended" do
    let!(:user) { create(:user, suspended: true, suspended_until: 1.week.from_now) }

    it "maintains the suspension" do
      UnsuspendUsersJob.perform_now
      user.reload

      expect(user.suspended).to be_truthy
      expect(user.suspended_until).not_to be_nil
    end
  end

  context "when a user's suspension has ended" do
    let!(:user) { create(:user, suspended: true, suspended_until: Time.current) }

    it "unsuspends the user" do
      UnsuspendUsersJob.perform_now
      user.reload

      expect(user.suspended).to be_falsey
      expect(user.suspended_until).to be_nil
    end
  end
end
