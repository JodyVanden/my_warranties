class ItemsController < ApplicationController
  def index
    @items = current_user.household.items.active.order(warranty_expires_on: :asc)
    @expiring_soon = @items.expiring_soon(30)
  end
end
