class ItemsController < ApplicationController
  before_action :set_item, only: [:show, :edit, :update, :destroy, :archive, :unarchive]
  
  def index
    @items = current_user.household.items
    
    # Apply filters
    @items = @items.active unless params[:show_archived] == 'true'
    @items = @items.by_category(params[:category]) if params[:category].present?
    @items = @items.search(params[:query]) if params[:query].present?
    
    # Apply status filter
    case params[:status]
    when 'expiring_soon'
      @items = @items.expiring_soon(30)
    when 'expired'
      @items = @items.expired
    end
    
    @items = @items.order(warranty_expires_on: :asc)
    @expiring_soon = current_user.household.items.active.expiring_soon(30)
    
    respond_to do |format|
      format.html
      format.turbo_stream
    end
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

  def archive
    @item.update(is_archived: true)
    redirect_to @item, notice: "Item was archived."
  end

  def unarchive
    @item.update(is_archived: false)
    redirect_to @item, notice: "Item was unarchived."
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
