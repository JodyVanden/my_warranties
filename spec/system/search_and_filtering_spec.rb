require 'rails_helper'

RSpec.describe "Search and Filtering", type: :system do
  before do
  end

  let(:household) { create(:household) }
  let(:user) { create(:user, household: household, password: "password123") }

  before do
    # Create test items with unique prefixed names to avoid UI label collisions
    # Use :active trait to ensure these items have valid warranties and won't appear in expired filter
    create(:item, :active, household: household, name: "Test Dell Laptop", category: "Electronics", manufacturer: "Dell", store: "Best Buy")
    create(:item, :active, household: household, name: "Test Samsung TV", category: "Electronics", manufacturer: "Samsung", store: "Amazon")
    create(:item, :active, household: household, name: "Test DeWalt Drill", category: "Tools", manufacturer: "DeWalt", store: "Home Depot")
    create(:item, :expiring_soon, household: household, name: "Test Expiring Item", category: "Appliances")
    create(:item, :expired, household: household, name: "Test Expired Item", category: "Furniture")
    create(:item, :archived, household: household, name: "Test Archived Item", category: "Electronics")

    visit new_session_path
    fill_in "Email Address", with: user.email_address
    fill_in "Password", with: "password123"
    click_button "Sign In"
  end

  describe "Text Search" do
    it "searches by item name" do
      visit root_path

      fill_in "Search", with: "Laptop"
      click_button "Search", match: :first

      expect(page).to have_content("Test Dell Laptop")
      expect(page).not_to have_content("Test Samsung TV")
      expect(page).not_to have_content("Test DeWalt Drill")
    end

    it "searches by manufacturer" do
      visit root_path

      fill_in "Search", with: "Samsung"
      click_button "Search", match: :first

      expect(page).to have_content("Test Samsung TV")
      expect(page).not_to have_content("Test Dell Laptop")
    end

    it "searches by store" do
      visit root_path

      fill_in "Search", with: "Home Depot"
      click_button "Search", match: :first

      expect(page).to have_content("Test DeWalt Drill")
      expect(page).not_to have_content("Test Dell Laptop")
      expect(page).not_to have_content("Test Samsung TV")
    end

    it "shows all items when search is cleared" do
      visit root_path

      fill_in "Search", with: "Laptop"
      click_button "Search", match: :first
      expect(page).to have_content("Test Dell Laptop")
      expect(page).not_to have_content("Test Samsung TV")

      click_link "Clear Filters"

      expect(page).to have_content("Test Dell Laptop")
      expect(page).to have_content("Test Samsung TV")
      expect(page).to have_content("Test DeWalt Drill")
    end
  end

  describe "Category Filter" do
    it "filters by Electronics category" do
      visit root_path

      select "Electronics", from: "Category"
      click_button "Search", match: :first

      expect(page).to have_content("Test Dell Laptop")
      expect(page).to have_content("Test Samsung TV")
      expect(page).not_to have_content("Test DeWalt Drill")
    end

    it "filters by Tools category" do
      visit root_path

      select "Tools", from: "Category"
      click_button "Search", match: :first

      expect(page).to have_content("Test DeWalt Drill")
      expect(page).not_to have_content("Test Dell Laptop")
      expect(page).not_to have_content("Test Samsung TV")
    end

    it "shows all categories when 'All Categories' is selected" do
      visit root_path

      select "Electronics", from: "Category"
      click_button "Search", match: :first
      expect(page).to have_content("Test Dell Laptop")
      expect(page).not_to have_content("Test DeWalt Drill")

      select "All Categories", from: "Category"
      click_button "Search", match: :first

      expect(page).to have_content("Test Dell Laptop")
      expect(page).to have_content("Test DeWalt Drill")
    end
  end

  describe "Status Filter" do
    it "filters by expiring soon status" do
      visit root_path

      select "Expiring Soon", from: "Status"
      click_button "Search", match: :first

      expect(page).to have_content("Test Expiring Item")
      expect(page).not_to have_content("Test Dell Laptop")
      expect(page).not_to have_content("Test Expired Item")
    end

    it "filters by expired status" do
      visit root_path

      select "Expired", from: "Status"
      click_button "Search", match: :first

      # Should show the expired item
      expect(page).to have_content("Test Expired Item")
      
      # Should not show active items in the filtered results table
      # Note: "Test Expiring Item" may still appear in the alert section at the top,
      # but shouldn't be in the items table when filtering by expired
      within "turbo-frame#items_list" do
        expect(page).to have_content("Test Expired Item")
        expect(page).not_to have_content("Test Dell Laptop")
      end
    end
  end

  describe "Archive Filter" do
    it "does not show archived items by default" do
      visit root_path

      expect(page).to have_content("Test Dell Laptop")
      expect(page).not_to have_content("Test Archived Item")
    end

    it "shows archived items when checkbox is checked" do
      visit root_path

      check "Show Archived"
      click_button "Search", match: :first

      expect(page).to have_content("Test Dell Laptop")
      expect(page).to have_content("Test Archived Item")
    end
  end

  describe "Combined Filters" do
    it "applies multiple filters simultaneously" do
      visit root_path

      fill_in "Search", with: "Dell"
      select "Electronics", from: "Category"
      click_button "Search", match: :first

      expect(page).to have_content("Test Dell Laptop")
      expect(page).not_to have_content("Test Samsung TV")
      expect(page).not_to have_content("Test DeWalt Drill")
    end
  end
end
