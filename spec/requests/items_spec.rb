require 'rails_helper'

RSpec.describe "Items", type: :request do
  let(:household) { create(:household) }
  let(:user) { create(:user, household: household, password: "password123") }
  let(:item) { create(:item, household: household) }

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

    context "with search query" do
      let!(:laptop) { create(:item, household: household, name: "MacBook Pro", manufacturer: "Apple") }
      let!(:phone) { create(:item, household: household, name: "iPhone", manufacturer: "Apple") }
      let!(:tv) { create(:item, household: household, name: "Samsung TV", manufacturer: "Samsung") }

      it "searches by name" do
        get items_path, params: { query: "MacBook" }
        expect(response.body).to include("MacBook Pro")
        expect(response.body).not_to include("iPhone")
        expect(response.body).not_to include("Samsung TV")
      end

      it "searches by manufacturer" do
        get items_path, params: { query: "Apple" }
        expect(response.body).to include("MacBook Pro")
        expect(response.body).to include("iPhone")
        expect(response.body).not_to include("Samsung TV")
      end
    end

    context "with category filter" do
      let!(:electronics) { create(:item, household: household, category: "Electronics", name: "Electronics Item") }
      let!(:appliance) { create(:item, household: household, category: "Appliances", name: "Appliance Item") }

      it "filters by category" do
        get items_path, params: { category: "Electronics" }
        expect(response.body).to include(electronics.name)
        expect(response.body).not_to include(appliance.name)
      end
    end

    context "with status filter" do
      let!(:expiring) { create(:item, :expiring_soon, household: household, name: "Warranty Expiring Item") }
      let!(:expired) { create(:item, :expired, household: household, name: "Warranty Expired Item") }
      let!(:active) { create(:item, :active, household: household, name: "Warranty Active Item") }

      it "filters expiring soon items" do
        get items_path, params: { status: "expiring_soon" }
        expect(response.body).to include(expiring.name)
        expect(response.body).not_to include(active.name)
      end

      it "filters expired items" do
        get items_path, params: { status: "expired" }
        expect(response.body).to include(expired.name)
        expect(response.body).not_to include(active.name)
      end
    end

    context "with archived items" do
      let!(:active_item) { create(:item, household: household, is_archived: false) }
      let!(:archived_item) { create(:item, household: household, is_archived: true) }

      it "hides archived items by default" do
        get items_path
        expect(response.body).to include(active_item.name)
        expect(response.body).not_to include(archived_item.name)
      end

      it "shows archived items when requested" do
        get items_path, params: { show_archived: 'true' }
        expect(response.body).to include(active_item.name)
        expect(response.body).to include(archived_item.name)
      end
    end
  end

  describe "GET /dashboard" do
    it "returns http success" do
      get dashboard_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /items/:id" do
    let!(:item) { create(:item, household: household, category: "Electronics") }
    
    it "displays the item details" do
      get item_path(item)
      expect(response).to have_http_status(:success)
      expect(response.body).to include(item.name)
      expect(response.body).to include("Electronics")
    end
  end

  describe "GET /items/new" do
    it "displays the new item form" do
      get new_item_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Add New Item")
    end
  end

  describe "POST /items" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          item: {
            name: "Test Item",
            category: "Electronics",
            manufacturer: "Test Manufacturer",
            purchase_date: Date.today,
            warranty_duration_months: 12
          }
        }
      end

      it "creates a new item" do
        expect {
          post items_path, params: valid_params
        }.to change(Item, :count).by(1)
      end

      it "redirects to the item show page" do
        post items_path, params: valid_params
        expect(response).to redirect_to(item_path(Item.last))
      end

      it "displays a success message" do
        post items_path, params: valid_params
        follow_redirect!
        expect(response.body).to include("Item was successfully created")
      end

      it "associates the item with the user's household" do
        post items_path, params: valid_params
        expect(Item.last.household).to eq(household)
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) do
        {
          item: {
            name: "",
            category: "",
            purchase_date: nil,
            warranty_duration_months: nil
          }
        }
      end

      it "does not create a new item" do
        expect {
          post items_path, params: invalid_params
        }.not_to change(Item, :count)
      end

      it "renders the new template with errors" do
        post items_path, params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("Add New Item")
      end
    end
  end

  describe "GET /items/:id/edit" do
    it "displays the edit item form" do
      get edit_item_path(item)
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Edit Item")
      expect(response.body).to include(item.name)
    end
  end

  describe "PATCH /items/:id" do
    context "with valid parameters" do
      let(:new_name) { "Updated Item Name" }
      let(:valid_params) do
        {
          item: {
            name: new_name
          }
        }
      end

      it "updates the item" do
        patch item_path(item), params: valid_params
        item.reload
        expect(item.name).to eq(new_name)
      end

      it "redirects to the item show page" do
        patch item_path(item), params: valid_params
        expect(response).to redirect_to(item_path(item))
      end

      it "displays a success message" do
        patch item_path(item), params: valid_params
        follow_redirect!
        expect(response.body).to include("Item was successfully updated")
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) do
        {
          item: {
            name: "",
            category: ""
          }
        }
      end

      it "does not update the item" do
        original_name = item.name
        patch item_path(item), params: invalid_params
        item.reload
        expect(item.name).to eq(original_name)
      end

      it "renders the edit template with errors" do
        patch item_path(item), params: invalid_params
        expect(response).to have_http_status(:unprocessable_content)
        expect(response.body).to include("Edit Item")
      end
    end
  end

  describe "DELETE /items/:id" do
    it "destroys the item" do
      item # Create the item
      expect {
        delete item_path(item)
      }.to change(Item, :count).by(-1)
    end

    it "redirects to the items index" do
      delete item_path(item)
      expect(response).to redirect_to(items_path)
    end

    it "displays a success message" do
      delete item_path(item)
      follow_redirect!
      expect(response.body).to include("Item was successfully deleted")
    end
  end

  describe "PATCH /items/:id/archive" do
    it "archives the item" do
      patch archive_item_path(item)
      item.reload
      expect(item.is_archived).to be true
    end

    it "redirects to the item show page" do
      patch archive_item_path(item)
      expect(response).to redirect_to(item_path(item))
    end

    it "displays a success message" do
      patch archive_item_path(item)
      follow_redirect!
      expect(response.body).to include("Item was archived")
    end
  end

  describe "PATCH /items/:id/unarchive" do
    let(:archived_item) { create(:item, household: household, is_archived: true) }

    it "unarchives the item" do
      patch unarchive_item_path(archived_item)
      archived_item.reload
      expect(archived_item.is_archived).to be false
    end

    it "redirects to the item show page" do
      patch unarchive_item_path(archived_item)
      expect(response).to redirect_to(item_path(archived_item))
    end

    it "displays a success message" do
      patch unarchive_item_path(archived_item)
      follow_redirect!
      expect(response.body).to include("Item was unarchived")
    end
  end
end
