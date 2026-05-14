class ItemsController < ApplicationController
  before_action :set_item, only: [:show, :edit, :update, :destroy, :archive, :unarchive]
  after_action :verify_authorized, except: :index
  after_action :verify_policy_scoped, only: :index
  
  def index
    @items = policy_scope(Item)
    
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
    authorize @item
  end

  def new
    @item = current_user.household.items.build
    authorize @item
  end

  def create
    @item = current_user.household.items.build(item_params)
    authorize @item
    
    if @item.save
      redirect_to @item, notice: "Item was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @item
  end

  def update
    authorize @item
    if @item.update(item_params)
      redirect_to @item, notice: "Item was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @item
    @item.destroy
    redirect_to items_path, notice: "Item was successfully deleted."
  end

  def archive
    authorize @item
    @item.update(is_archived: true)
    redirect_to @item, notice: "Item was archived."
  end

  def unarchive
    authorize @item
    @item.update(is_archived: false)
    redirect_to @item, notice: "Item was unarchived."
  end

  private

  def set_item
    @item = policy_scope(Item).find(params[:id])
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
