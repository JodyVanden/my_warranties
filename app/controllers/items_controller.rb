class ItemsController < ApplicationController
  before_action :set_item, only: [:show, :edit, :update, :destroy]
  
  def index
    @items = current_user.household.items.active.order(warranty_expires_on: :asc)
    @expiring_soon = @items.expiring_soon(30)
  end

  def show
  end

  def new
    @item = current_user.household.items.build
  end

  def create
    @item = current_user.household.items.build(item_params)
    
    if @item.save
      redirect_to @item, notice: "Item was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @item.update(item_params)
      redirect_to @item, notice: "Item was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @item.destroy
    redirect_to items_path, notice: "Item was successfully deleted."
  end

  private

  def set_item
    @item = current_user.household.items.find(params[:id])
  end

  def item_params
    params.require(:item).permit(
      :name,
      :category,
      :manufacturer,
      :serial_number,
      :purchase_date,
      :price,
      :store,
      :warranty_duration_months,
      :notes,
      :receipt
    )
  end
end
