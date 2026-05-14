require 'rails_helper'

RSpec.describe "Registrations", type: :request do
  describe "GET /registration/new" do
    it "displays the registration form" do
      get new_registration_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Create Your Account")
      expect(response.body).to include("Household Name")
    end
  end

  describe "POST /registration" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          household: {
            name: "Test Family",
            users_attributes: {
              "0" => {
                name: "John Doe",
                email_address: "john@example.com",
                password: "password123",
                password_confirmation: "password123"
              }
            }
          }
        }
      end

      it "creates a new household and user" do
        expect {
          post registration_path, params: valid_params
        }.to change(Household, :count).by(1)
         .and change(User, :count).by(1)
      end

      it "redirects to the dashboard" do
        post registration_path, params: valid_params
        expect(response).to redirect_to(dashboard_path)
      end

      it "displays a welcome message" do
        post registration_path, params: valid_params
        follow_redirect!
        expect(response.body).to include("Welcome! Your account has been created.")
      end

      it "signs the user in automatically" do
        post registration_path, params: valid_params
        expect(response.cookies["session_id"]).to be_present
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) do
        {
          household: {
            name: "",
            users_attributes: {
              "0" => {
                name: "",
                email_address: "invalid",
                password: "short",
                password_confirmation: "different"
              }
            }
          }
        }
      end

      it "does not create a household or user" do
        expect {
          post registration_path, params: invalid_params
        }.not_to change(Household, :count)
      end

      it "renders the new template with errors" do
        post registration_path, params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("Create Your Account")
      end
    end
  end
end
