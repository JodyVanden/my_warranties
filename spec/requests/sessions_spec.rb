require 'rails_helper'

RSpec.describe "Sessions", type: :request do
  let(:household) { create(:household) }
  let(:user) { create(:user, household: household, password: "password123") }

  describe "GET /session/new" do
    it "displays the sign in form" do
      get new_session_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Sign In")
    end
  end

  describe "POST /session" do
    context "with valid credentials" do
      it "signs the user in" do
        post session_path, params: { email_address: user.email_address, password: "password123" }
        expect(response).to redirect_to(dashboard_path)
        expect(response.cookies["session_id"]).to be_present
      end

      it "creates a new session record" do
        expect {
          post session_path, params: { email_address: user.email_address, password: "password123" }
        }.to change(Session, :count).by(1)
      end
    end

    context "with invalid credentials" do
      it "does not sign the user in" do
        post session_path, params: { email_address: user.email_address, password: "wrongpassword" }
        expect(response).to redirect_to(new_session_path)
        expect(response.cookies["session_id"]).to be_nil
      end

      it "displays an error message" do
        post session_path, params: { email_address: user.email_address, password: "wrongpassword" }
        follow_redirect!
        expect(response.body).to include("Try another email address or password")
      end
    end
  end

  describe "DELETE /session" do
    before do
      post session_path, params: { email_address: user.email_address, password: "password123" }
    end

    it "signs the user out" do
      delete session_path
      expect(response).to redirect_to(new_session_path)
    end

    it "destroys the session record" do
      expect {
        delete session_path
      }.to change(Session, :count).by(-1)
    end
  end
end
