require "spec_helper"

describe DownloadsController do
  include RedirectExpectationHelper

  describe "GET #show" do
    let(:work) { create(:work) }

    context "if epub downloads are disabled" do
      before do
        allow(ArchiveConfig).to receive(:DOWNLOAD_FORMATS).and_return(%w[azw3 mobi pdf html])
      end

      it "returns an HTML 404 page for .epub" do
        get :show, params: { id: work.id, download_title: work.title, format: :epub }
        it_redirects_to_simple("/404")
      end

      it "returns an HTML 200 for .html" do
        get :show, params: { id: work.id, download_title: work.title, format: :html }
        expect(response.status).to eq(200)
      end
    end
  end
end
