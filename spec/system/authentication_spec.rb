require 'rails_helper'

RSpec.describe "Authentication", type: :system do
  before do
  end

  let(:household) { create(:household, name: "Smith Household") }
  let(:user) { create(:user, household: household, name: "John Smith", email_address: "john@example.com", password: "password123") }

  describe "Sign In" do
    it "allows a user to sign in with valid credentials" do
      user # Create the user

      visit new_session_path

      expect(page).to have_content("Sign In")

      fill_in "Email address", with: "john@example.com"
      fill_in "Password", with: "password123"

      click_button "Sign in"

      expect(page).to have_current_path(dashboard_path)
      expect(page).to have_content("My Warranties Dashboard")
      expect(page).to have_content("Welcome, John Smith!")
      expect(page).to have_content("Household: Smith Household")
    end

    it "shows error message for invalid credentials" do
      user # Create the user

      visit new_session_path

      fill_in "Email address", with: "john@example.com"
      fill_in "Password", with: "wrongpassword"

      click_button "Sign in"

      expect(page).to have_current_path(new_session_path)
      expect(page).to have_content("Try another email address or password")
    end

    it "shows error message for non-existent email" do
      visit new_session_path

      fill_in "Email address", with: "nonexistent@example.com"
      fill_in "Password", with: "password123"

      click_button "Sign in"

      expect(page).to have_current_path(new_session_path)
      expect(page).to have_content("Try another email address or password")
    end
  end

  describe "Sign Out" do
    it "allows a user to sign out" do
      user # Create the user

      visit new_session_path
      fill_in "Email address", with: "john@example.com"
      fill_in "Password", with: "password123"
      click_button "Sign in"

      expect(page).to have_content("Welcome, John Smith!")

      click_link "Sign out"

      expect(page).to have_current_path(new_session_path)
      expect(page).to have_content("Sign In")
    end
  end

  describe "Navigation Links" do
    it "provides link to sign up from sign in page" do
      visit new_session_path

      click_link "Don't have an account? Sign up"

      expect(page).to have_current_path(new_registration_path)
      expect(page).to have_content("Create Your Account")
    end

    it "provides link to sign in from sign up page" do
      visit new_registration_path

      click_link "Already have an account? Sign in"

      expect(page).to have_current_path(new_session_path)
      expect(page).to have_content("Sign In")
    end
  end
end
