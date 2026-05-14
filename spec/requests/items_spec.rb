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
  end

  describe "GET /dashboard" do
    it "returns http success" do
      get dashboard_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /items/:id" do
    it "displays the item details" do
      get item_path(item)
      expect(response).to have_http_status(:success)
      expect(response.body).to include(item.name)
      expect(response.body).to include(item.category)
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
        expect(response).to have_http_status(:unprocessable_entity)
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
        expect(response).to have_http_status(:unprocessable_entity)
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
end
