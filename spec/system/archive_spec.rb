require 'rails_helper'

RSpec.describe "Archive and Unarchive", type: :system do
  before do
  end

  let(:household) { create(:household) }
  let(:user) { create(:user, household: household, password: "password123") }
  let!(:active_item) { create(:item, household: household, name: "Warranty Test Active Item", is_archived: false) }
  let!(:archived_item) { create(:item, household: household, name: "Warranty Test Archived Item", is_archived: true) }

  before do
    visit new_session_path
    fill_in "Email address", with: user.email_address
    fill_in "Password", with: "password123"
    click_button "Sign in"
  end

  describe "Archiving Items" do
    it "allows user to archive an active item" do
      visit item_path(active_item)

      expect(page).to have_content("Warranty Test Active Item")
      expect(page).to have_link("📦 Archive Item")

      click_link "📦 Archive Item"

      expect(page).to have_content("Item was archived")
      expect(page).to have_link("🔄 Unarchive Item")
      expect(page).not_to have_link("📦 Archive Item")
    end

    it "removes archived items from default dashboard view" do
      visit dashboard_path

      expect(page).to have_content("Warranty Test Active Item")
      expect(page).not_to have_content("Warranty Test Archived Item")
    end

    it "excludes archived items from active count" do
      visit dashboard_path

      # Should only count the one active item
      expect(page).to have_content("Total Active Items: 1")
    end
  end

  describe "Unarchiving Items" do
    it "allows user to unarchive an archived item" do
      visit item_path(archived_item)

      expect(page).to have_content("Warranty Test Archived Item")
      expect(page).to have_link("🔄 Unarchive Item")

      click_link "🔄 Unarchive Item"

      expect(page).to have_content("Item was unarchived")
      expect(page).to have_link("📦 Archive Item")
      expect(page).not_to have_link("🔄 Unarchive Item")
    end

    it "shows unarchived items in default dashboard view" do
      # Unarchive the item
      visit item_path(archived_item)
      click_link "🔄 Unarchive Item"

      visit dashboard_path

      expect(page).to have_content("Warranty Test Active Item")
      expect(page).to have_content("Warranty Test Archived Item")
    end
  end

  describe "Viewing Archived Items" do
    it "shows archived items when 'Show Archived Items' is checked" do
      visit dashboard_path

      expect(page).to have_content("Warranty Test Active Item")
      expect(page).not_to have_content("Warranty Test Archived Item")

      check "Show Archived Items"
      click_button "Search"

      expect(page).to have_content("Warranty Test Active Item")
      expect(page).to have_content("Warranty Test Archived Item")
    end

    it "allows viewing individual archived items directly via URL" do
      visit item_path(archived_item)

      expect(page).to have_content("Warranty Test Archived Item")
      expect(page).to have_content("ARCHIVED")
    end
  end

  describe "Archive Workflow" do
    it "completes full archive/unarchive cycle" do
      # Start with active item
      visit dashboard_path
      expect(page).to have_content("Warranty Test Active Item")

      # Archive it
      visit item_path(active_item)
      click_link "📦 Archive Item"
      expect(page).to have_content("Item was archived")

      # Verify it's hidden from dashboard
      visit dashboard_path
      expect(page).not_to have_content("Warranty Test Active Item")

      # View archived items
      check "Show Archived Items"
      click_button "Search"
      expect(page).to have_content("Warranty Test Active Item")

      # Unarchive it
      click_link "Warranty Test Active Item"
      click_link "🔄 Unarchive Item"
      expect(page).to have_content("Item was unarchived")

      # Verify it's visible in dashboard again
      visit dashboard_path
      expect(page).to have_content("Warranty Test Active Item")
    end
  end
end
