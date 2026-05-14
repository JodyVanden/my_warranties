class RegistrationsController < ApplicationController
  allow_unauthenticated_access
  
  def new
    @household = Household.new
    @household.users.build
  end

  def create
    @household = Household.new(household_params)
    
    if @household.save
      @user = @household.users.first
      start_new_session_for @user
      redirect_to dashboard_path, notice: "Welcome! Your account has been created.", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  private
  
  def household_params
    params.require(:household).permit(
      :name, 
      users_attributes: [:name, :email_address, :password, :password_confirmation]
    )
  end
end
