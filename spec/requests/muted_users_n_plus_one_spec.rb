# frozen_string_literal: true

require "spec_helper"

describe "n+1 queries in the muted users controller" do
  include LoginMacros

  describe "#index", n_plus_one: true, work_search: true, bookmark_search: true, collection_search: true, pseud_search: true do
    context "with a logged in user who has muted someone" do
      let!(:muter) { create(:user) }

      populate do |n|
        muted_users = create_list(:user, n)
        muted_users.each do |muted|
          Mute.create(muter: muter, muted: muted)
        end
      end

      before do
        fake_login_known_user(muter)
      end

      subject do
        proc do
          get user_muted_users_path(user_id: muter)
        end
      end

      warmup { subject.call }

      it "produces a constant number of queries" do
        expect { subject.call }
          .to perform_constant_number_of_queries
      end
    end
  end
end
