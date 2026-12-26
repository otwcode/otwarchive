require "spec_helper"

describe ChallengeSignupsController do
  include LoginMacros
  include RedirectExpectationHelper
  let(:user) { create(:user) }

  let(:closed_challenge) { create(:gift_exchange, :closed) }
  let(:closed_collection) { create(:collection, challenge: closed_challenge) }
  let(:closed_signup) { create(:gift_exchange_signup, collection_id: closed_collection.id) }
  let(:closed_collection_owner) { User.find(closed_collection.all_owners.first.user_id) }
  let(:closed_signup_owner) { Pseud.find(closed_signup.pseud_id).user }

  let(:open_challenge) { create(:gift_exchange, :open) }
  let(:open_collection) { create(:collection, challenge: open_challenge) }
  let(:open_signup) { create(:gift_exchange_signup, collection_id: open_collection.id) }
  let(:open_collection_owner) { User.find(open_collection.all_owners.first.user_id) }
  let(:open_signup_owner) { Pseud.find(open_signup.pseud_id).user }

  let(:open_challenge2) { create(:prompt_meme) }
  let(:open_collection2) { create(:collection, challenge: open_challenge2) }
  let(:open_collection_owner2) { User.find(open_collection2.all_owners.first.user_id) }

  describe "new" do
    context "when sign-ups are closed" do
      it "redirects and errors" do
        fake_login
        get :new, params: { collection_id: closed_collection.name }
        it_redirects_to_with_error(collection_path(closed_collection),
                                   "Sign-up is currently closed: please contact a moderator for help.")
      end
    end

    context "when sign-ups are open" do
      it "redirects to edit page with notice if user is already signed up" do
        fake_login_known_user(open_signup_owner)
        get :new, params: { collection_id: open_collection.name, pseud: user.pseuds.first }
        it_redirects_to_with_notice(edit_collection_signup_path(open_collection, open_signup),
                                    "You are already signed up for this challenge. You can edit your sign-up below.")
      end

      it "allows sign up when only title field is filled out" do
        fake_login_known_user(user)
        open_challenge2.request_restriction.update!(title_allowed: true, title_required: true, description_allowed: false, 
                                                    fandom_num_allowed: 0, character_num_allowed: 0, freeform_num_allowed: 0, category_num_allowed: 0, 
                                                    rating_num_allowed: 0, relationship_num_allowed: 0, archive_warning_num_allowed: 0)
        open_challenge2.update!(signup_open: true)
        post :create, params: { collection_id: open_collection2.name, pseud: user.pseuds.first, challenge_signup: {
          pseud_id: user.pseuds.first.id,
          requests_attributes: {
            "0" => {
              title: "Tester title"
            }
          }
        } }
        signup = ChallengeSignup.last
        it_redirects_to_with_notice(collection_signup_path(open_collection2, signup), "Sign-up was successfully created.")
      end
    end

    context "when collection has no challenge" do
      let(:plain_collection) { create(:collection) }

      it "redirects and errors" do
        fake_login
        get :new, params: { collection_id: plain_collection }
        it_redirects_to_with_error(collection_path(plain_collection),
                                   "What challenge did you want to sign up for?")
      end
    end

    context "when collection does not exist" do
      it "raises a RecordNotFound error" do
        fake_login
        expect do
          get :new, params: { collection_id: "nonexistent_collection" }
        end.to raise_error ActiveRecord::RecordNotFound
      end
    end
  end

  describe "summary" do
    context "when collection does not exist" do
      it "raises a RecordNotFound error" do
        expect do
          get :summary, params: { collection_id: "nonexistent_collection" }
        end.to raise_error ActiveRecord::RecordNotFound
      end
    end
  end

  describe "show" do
    it "redirects and errors if the user does not own the sign-up or the collection" do
      fake_login
      get :show, params: { id: closed_signup, collection_id: closed_collection.name }
      it_redirects_to_with_error(collection_path(closed_collection),
                                 "Sorry, you're not allowed to do that.")
    end

    context "when the sign-up is from another collection" do
      it "redirects and errors" do
        fake_login_known_user(closed_collection_owner)
        get :show, params: { collection_id: closed_collection.name,
                             id: open_signup.id }
        it_redirects_to_with_error(closed_collection,
                                   "Sorry, that sign-up isn't associated with that collection.")
      end
    end
  end

  describe "index" do
    it "redirects and errors if the current user is not allowed to see the specified user's sign-ups" do
      fake_login
      get :index, params: { user_id: closed_signup_owner }
      it_redirects_to_with_error(root_path,
                                 "You aren't allowed to see that user's sign-ups.")
    end

    it "redirects and errors if the current user is not allowed to see the CSV" do
      fake_login
      get :index, params: { collection_id: closed_collection.name, format: :csv }
      it_redirects_to_with_error(closed_collection,
                                 "You aren't allowed to see the CSV summary.")
    end

    context "when user visits their own sign-ups" do
      it "sets the page subtitle correctly" do
        fake_login_known_user(user)
        get :index, params: { user_id: user.login }
        expect(assigns(:page_subtitle)).to eq("#{user.login} - Challenge Sign-ups")
      end
    end
  end

  describe "destroy" do
    context "when sign-ups are open" do
      it "deletes the sign-up and redirects with notice" do
        fake_login_known_user(open_signup_owner)
        delete :destroy, params: { id: open_signup, collection_id: open_collection.name }
        it_redirects_to_with_notice(collection_path(open_collection),
                                    "Challenge sign-up was deleted.")
      end
    end
    context "when sign-ups are closed" do
      it "redirects and errors" do
        fake_login_known_user(closed_signup_owner)
        delete :destroy, params: { id: closed_signup, collection_id: closed_collection.name }
        it_redirects_to_with_error(collection_path(closed_collection),
                                   "You cannot delete your sign-up after sign-ups are closed. Please contact a moderator for help.")
      end
    end
  end

  describe "update" do
    context "when sign-ups are open" do
      let(:params) do
        {
          challenge_signup: { pseud_id: open_signup_owner.pseuds.first.id },
          id: open_signup,
          collection_id: open_collection.name
        }
      end

      it "renders edit if update fails" do
        fake_login_known_user(open_signup_owner)
        allow_any_instance_of(ChallengeSignup).to receive(:update).and_return(false)
        put :update, params: params
        allow_any_instance_of(ChallengeSignup).to receive(:update).and_call_original
        expect(response).to render_template :edit
      end

      it "redirects and errors if the current user can't edit the sign-up" do
        fake_login_known_user(user)
        put :update, params: params
        it_redirects_to_with_error(open_collection,
                                   "You can't edit someone else's sign-up!")
      end
    end

    context "when sign-ups are closed" do
      let(:params) do
        {
          challenge_signup: { pseud_id: closed_signup_owner.pseuds.first.id },
          id: closed_signup,
          collection_id: closed_collection.name
        }
      end

      it "redirects and errors without updating the sign-up" do
        fake_login_known_user(closed_signup_owner)
        put :update, params: params
        it_redirects_to_with_error(closed_collection,
                                   "Sign-up is currently closed: please contact a moderator for help.")
      end

      it "redirects and errors if the current user can't edit the sign-up" do
        fake_login_known_user(user)
        put :update, params: params
        it_redirects_to_with_error(closed_collection,
                                   "You can't edit someone else's sign-up!")
      end
    end

    context "when the sign-up is from another collection" do
      let(:params) do
        {
          challenge_signup: { pseud_id: open_signup.pseud_id },
          id: open_signup,
          collection_id: closed_collection.name
        }
      end

      it "redirects and errors" do
        fake_login_known_user(closed_collection_owner)
        put :update, params: params
        it_redirects_to_with_error(closed_collection,
                                   "Sorry, that sign-up isn't associated with that collection.")
      end
    end
  end

  describe "edit" do
    context "when the sign-up is from another collection" do
      it "redirects and errors" do
        fake_login_known_user(closed_collection_owner)
        get :edit, params: { collection_id: closed_collection.name,
                             id: open_signup.id }
        it_redirects_to_with_error(closed_collection,
                                   "Sorry, that sign-up isn't associated with that collection.")
      end
    end
  end

  describe "gift_exchange_to_csv" do
    let(:collection) { create(:collection, challenge: create(:gift_exchange)) }
    let(:signup) { create(:gift_exchange_signup, collection_id: collection.id) }

    before do
      challenge = collection.challenge
      challenge.offer_restriction.update!(title_allowed: true)
      challenge.request_restriction.update!(title_allowed: true)

      signup_offer = signup.offers.first
      signup_offer.description = ""
      signup_offer.tag_set = create(:tag_set)
      signup_offer.save

      signup_request = signup.requests.first
      signup_request.description = ""
      signup_request.tag_set = create(:tag_set)
      signup_request.save
    end

    it "generates a CSV with all the challenge information" do
      controller.instance_variable_set(:@challenge, collection.challenge)
      controller.instance_variable_set(:@collection, collection)
      expect(controller.send(:gift_exchange_to_csv))
        .to eq([["Pseud", "Email", "Sign-up URL", "Request 1 Tags", "Request 1 Title", "Request 1 Description", "Offer 1 Tags", "Offer 1 Title", "Offer 1 Description"],
                [signup.pseud.name, signup.pseud.user.email, collection_signup_url(collection, signup),
                 signup.requests.first.tag_set.tags.first.name, "", "", signup.offers.first.tag_set.tags.first.name, "", ""]])
    end
  end

  describe "prompt_meme_to_csv" do
    let(:collection) { create(:collection, challenge: create(:prompt_meme)) }
    let(:signup) { create(:prompt_meme_signup, collection_id: collection.id) }
    let(:challenge) { collection.challenge }
    let(:prompt) { signup.prompts.first }

    before do
      prompt.description = ""
      prompt.tag_set = create(:tag_set)
      prompt.save

      controller.instance_variable_set(:@challenge, collection.challenge)
      controller.instance_variable_set(:@collection, collection)
    end

    it "generates a CSV with all the challenge information" do
      expect(controller.send(:prompt_meme_to_csv))
        .to eq([["Pseud", "Sign-up URL", "Tags", "Description"],
                [signup.pseud.name, collection_signup_url(collection, signup),
                 signup.requests.first.tag_set.tags.first.name, ""]])
    end

    context "when title is allowed" do
      before do
        challenge.request_restriction.update!(title_allowed: true)
      end

      it "includes title in CSV" do
        expect(controller.send(:prompt_meme_to_csv))
          .to eq([["Pseud", "Sign-up URL", "Tags", "Title", "Description"],
                  [signup.pseud.name, collection_signup_url(collection, signup),
                   signup.requests.first.tag_set.tags.first.name, "", ""]])
      end
    end

    context "when description is not allowed" do
      before do
        challenge.request_restriction.update!(description_allowed: false)
      end

      it "omits description from CSV" do
        expect(controller.send(:prompt_meme_to_csv))
          .to eq([["Pseud", "Sign-up URL", "Tags"],
                  [signup.pseud.name, collection_signup_url(collection, signup),
                   signup.requests.first.tag_set.tags.first.name]])
      end
    end

    context "when prompt is anonymous" do
      before do
        prompt.update!(anonymous: true)
      end

      it "omits the anonymous prompt's pseud and sign-up URL from CSV" do
        expect(controller.send(:prompt_meme_to_csv))
          .to eq([["Pseud", "Sign-up URL", "Tags", "Description"],
                  ["(Anonymous)", "", signup.requests.first.tag_set.tags.first.name, ""]])
      end
    end
  end

  describe "admin access to signups pages" do
    authorized_roles = %w[support policy_and_abuse superadmin].freeze

    describe "GET #index" do
      subject { get :index, params: { collection_id: closed_collection.name } }

      let(:success) do
        expect(response).to have_http_status(:success)
        expect(response).to render_template(:index)
      end

      it_behaves_like "an action only authorized admins can access", authorized_roles: authorized_roles
    end

    describe "GET #show" do
      subject { get :show, params: { id: closed_signup.id, collection_id: closed_collection.name } }

      let(:success) do
        expect(response).to have_http_status(:success)
        expect(response).to render_template(:show)
      end

      it_behaves_like "an action only authorized admins can access", authorized_roles: authorized_roles
    end

    it "allows support admins to download CSV" do
      fake_login_admin(create(:support_admin))

      get :index, params: { collection_id: closed_collection.name, format: :csv }

      expect(response).to have_http_status(:success)
      expect(response.content_type).to include("text/csv")
    end
  end
end
