require 'rails_helper'

RSpec.describe "Stat Cards Filtering", type: :system do
  let(:household) { create(:household) }
  let(:user) { create(:user, household: household, name: "Test User", password: "password123") }
  
  before do
    visit new_session_path
    fill_in "Email Address", with: user.email_address
    fill_in "Password", with: "password123"
    click_button "Sign In"
  end

  describe "Clickable Stat Cards" do
    let!(:active_item) { create(:item, household: household, name: "Active Laptop", warranty_expires_on: 90.days.from_now) }
    let!(:expiring_item) { create(:item, household: household, name: "Expiring Phone", warranty_expires_on: 15.days.from_now) }

    it "Household card clears all filters" do
      visit root_path(status: 'expiring_soon')
      
      # Verify we're on expiring soon filter
      expect(current_url).to include('status=expiring_soon')
      
      # Click Household card to clear all filters
      click_link household.name
      
      # Should navigate to items_path with no filters
      expect(current_url).not_to include('status=')
    end

    it "Active Items card clears status filter" do
      visit root_path(status: 'expiring_soon')
      
      # Click Active Items card
      click_link "Active Items"
      
      # Should have status= empty (cleared)
      expect(current_url).to include('status=')
      expect(current_url).not_to include('status=expiring_soon')
    end

    it "Expiring Soon card applies expiring filter" do
      visit root_path
      
      # Click Expiring Soon card
      click_link "Expiring Soon"
      
      # Should have status=expiring_soon
      expect(current_url).to include('status=expiring_soon')
    end
  end

  describe "Stat Card Counts" do
    let!(:item1) { create(:item, household: household, warranty_expires_on: 90.days.from_now) }
    let!(:item2) { create(:item, household: household, warranty_expires_on: 60.days.from_now) }
    let!(:expiring_item) { create(:item, household: household, warranty_expires_on: 10.days.from_now) }

    it "displays correct counts on stat cards" do
      visit root_path
      
      expect(page).to have_content(household.name)
      expect(page).to have_content("Active Items")
      expect(page).to have_content("3") # Total active items
      expect(page).to have_content("Expiring Soon")
      expect(page).to have_content("1") # Items expiring soon
    end
  end
end
