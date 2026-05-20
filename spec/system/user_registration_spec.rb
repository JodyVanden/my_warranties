require 'rails_helper'

RSpec.describe "User Registration", type: :system do
  before do
  end

  it "allows a user to create a new account" do
    visit new_registration_path

    expect(page).to have_content("Create Your Account")
    expect(page).to have_content("Household Information")
    expect(page).to have_content("Your Information")

    fill_in "Household Name", with: "Johnson Family"
    fill_in "Your Name", with: "Alice Johnson"
    fill_in "Email Address", with: "alice@example.com"
    fill_in "Password", with: "securepassword123"
    fill_in "Confirm Password", with: "securepassword123"

    click_button "Create Account"

    expect(page).to have_current_path(root_path)
    expect(page).to have_content("Welcome! Your account has been created.")
    expect(page).to have_content("My Warranties")
    expect(page).to have_content("Welcome, Alice Johnson")
    expect(page).to have_content("Johnson Family")
  end

  it "shows validation errors for invalid input" do
    visit new_registration_path

    fill_in "Household Name", with: ""
    fill_in "Your Name", with: ""
    fill_in "Email Address", with: "invalid-email"
    fill_in "Password", with: "short"
    fill_in "Confirm Password", with: "different"

    click_button "Create Account"

    expect(page).to have_content("Create Your Account")
    expect(page).to have_content("error")
  end

  it "prevents duplicate email addresses" do
    create(:user, email_address: "existing@example.com")

    visit new_registration_path

    fill_in "Household Name", with: "New Family"
    fill_in "Your Name", with: "Bob Smith"
    fill_in "Email Address", with: "existing@example.com"
    fill_in "Password", with: "password123"
    fill_in "Confirm Password", with: "password123"

    click_button "Create Account"

    expect(page).to have_content("Create Your Account")
    expect(page).to have_content(/email address has already been taken/i)
  end
end
