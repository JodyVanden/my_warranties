require 'rails_helper'

RSpec.describe "Item Management", type: :system do
  before do
  end

  let(:household) { create(:household) }
  let(:user) { create(:user, household: household, name: "Test User", password: "password123") }

  before do
    visit new_session_path
    fill_in "Email address", with: user.email_address
    fill_in "Password", with: "password123"
    click_button "Sign in"
  end

  describe "Creating Items" do
    it "allows user to create a new item without a receipt" do
      visit dashboard_path

      click_link "Add New Item"

      expect(page).to have_content("New Item")

      fill_in "Name", with: "Laptop"
      select "Electronics", from: "Category"
      fill_in "Manufacturer", with: "Dell"
      fill_in "Serial number", with: "SN123456"
      fill_in "Purchase date", with: "2024-01-15"
      fill_in "Price", with: "1200.00"
      fill_in "Store", with: "Best Buy"
      fill_in "Warranty Duration (months)", with: "24"
      fill_in "Notes", with: "Work laptop with extended warranty"

      click_button "Create Item"

      expect(page).to have_content("Item was successfully created")
      expect(page).to have_content("Laptop")
      expect(page).to have_content("Dell")
      expect(page).to have_content("Electronics")
      expect(page).to have_content("SN123456")
      expect(page).to have_content("Best Buy")
    end

    it "shows validation errors for invalid input" do
      visit new_item_path

      click_button "Create Item"

      expect(page).to have_content("New Item")
      # Form should be re-rendered with errors
    end
  end

  describe "Viewing Items" do
    let!(:item) { create(:item, household: household, name: "Test Item", manufacturer: "Test Brand") }

    it "displays item details" do
      visit item_path(item)

      expect(page).to have_content("Test Item")
      expect(page).to have_content("Test Brand")
      expect(page).to have_content(item.category)
    end

    it "navigates to item details from dashboard by clicking item name" do
      visit dashboard_path

      click_link "Test Item"

      # Should navigate to full item page (not inside turbo frame)
      expect(page).to have_current_path(item_path(item))
      expect(page).to have_content("Test Item")
      expect(page).to have_content("Test Brand")
      expect(page).to have_content("Item Details")
      expect(page).to have_content("Purchase Information")
      expect(page).to have_content("Warranty Information")
      expect(page).to have_link("Edit")
      expect(page).to have_link("← Back to Dashboard")
    end

    it "navigates to item details from dashboard by clicking View button" do
      visit dashboard_path

      # Find the View link in the actions column
      within("tr", text: "Test Item") do
        click_link "View"
      end

      # Should navigate to full item page
      expect(page).to have_current_path(item_path(item))
      expect(page).to have_content("Test Item")
      expect(page).to have_content("Item Details")
    end

    it "shows warranty status" do
      active_item = create(:item, :active, household: household, name: "Active Warranty Item")
      expired_item = create(:item, :expired, household: household, name: "Expired Warranty Item")

      visit item_path(active_item)
      expect(page).to have_content("Active")

      visit item_path(expired_item)
      expect(page).to have_content("Expired")
    end
  end

  describe "Editing Items" do
    let!(:item) { create(:item, household: household, name: "Original Name") }

    it "allows user to edit an existing item" do
      visit item_path(item)

      click_link "Edit"

      expect(page).to have_content("Edit Item")

      fill_in "Name", with: "Updated Name"
      fill_in "Manufacturer", with: "Updated Brand"

      click_button "Update Item"

      expect(page).to have_content("Item was successfully updated")
      expect(page).to have_content("Updated Name")
      expect(page).to have_content("Updated Brand")
    end
  end

  describe "Deleting Items" do
    let!(:item) { create(:item, household: household, name: "Item to Delete") }

    it "allows user to delete an item" do
      visit item_path(item)

      click_link "🗑️ Delete Item"

      expect(page).to have_current_path(items_path)
      expect(page).to have_content("Item was successfully deleted")
      expect(page).not_to have_content("Item to Delete")
    end
  end

  describe "Dashboard" do
    it "displays total active items count" do
      create(:item, :active, household: household, name: "Item 1")
      create(:item, :active, household: household, name: "Item 2")
      create(:item, :archived, household: household, name: "Archived Item")

      visit dashboard_path

      expect(page).to have_content("Total Active Items: 2")
    end

    it "shows expiring soon alert" do
      create(:item, :expiring_soon, household: household, name: "Expiring Soon Item")

      visit dashboard_path

      expect(page).to have_content("Items Expiring Soon")
      expect(page).to have_content("Expiring Soon Item")
    end

    it "does not show expiring soon alert when no items are expiring" do
      create(:item, :active, household: household, name: "Safe Item")

      visit dashboard_path

      expect(page).not_to have_content("Items Expiring Soon")
    end
  end

  describe "Household Isolation" do
    let(:other_household) { create(:household) }
    let!(:other_item) { create(:item, household: other_household, name: "Other Household Item") }

    it "does not show items from other households" do
      visit dashboard_path

      expect(page).not_to have_content("Other Household Item")
    end

    it "prevents accessing items from other households directly" do
      # This should be caught by policy_scope and result in RecordNotFound error page
      visit item_path(other_item)
      
      # In development/test, Rails shows an error page
      # In production, this would be a 404 page
      expect(page).to have_content("ActiveRecord::RecordNotFound").or have_content("The page you were looking for doesn't exist")
    end
  end
end
