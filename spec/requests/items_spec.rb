require 'rails_helper'

RSpec.describe "Items", type: :request do
  let(:household) { create(:household) }
  let(:user) { create(:user, household: household, password: "password123") }

  before do
    # Sign in the user
    post session_path, params: { email_address: user.email_address, password: "password123" }
  end

  describe "GET /items" do
    it "returns http success" do
      get items_path
      expect(response).to have_http_status(:success)
    end

    it "displays the dashboard" do
      get items_path
      expect(response.body).to include("My Warranties Dashboard")
      expect(response.body).to include(household.name)
    end
  end

  describe "GET /dashboard" do
    it "returns http success" do
      get dashboard_path
      expect(response).to have_http_status(:success)
    end
  end
end
