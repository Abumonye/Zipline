class UsersController < ApplicationController
    before_action :authorize_admin_manager_HR!
    before_action :set_user, only: %i[toggle_status edit update]
  
    authorize_resource

    # GET /users
    def index
      @users = User.includes(:role).all
    end
    
    # GET /users/new
    def new
      @user = User.new
    end

    # POST /users
    def create
      @user = User.new(user_params)
      if @user.available_hours == nil
        @user.available_hours = 0
      end
      if @user.save
        redirect_to users_path, notice: "User was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @user = User.find(params[:id])
    end
    
    def update
      @user = User.find(params[:id])
      if @user.update(user_params)
        if @user.available_hours == nil
          @user.update(available_hours: 0)
        end
        redirect_to users_path, notice: "User details were successfully updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    
    # PATCH /users/:id/toggle_status
    def toggle_status
      @user.update(active: !@user.active)
      status = @user.active ? 'activated' : 'deactivated'
      redirect_to users_path, notice: "User account has been #{status}."
    end
  
    private

    def set_user
      @user = User.find(params[:id])
    end
    
    def authorize_admin_manager_HR!
      unless (current_user.access == "HR") || (current_user.access == "admin") || (current_user.access == "manager")
        redirect_to root_path, alert: "You are not authorized to perform this action."
      end
    end
    
    def user_params
      params.require(:user).permit(:first_name, :last_name, :email, :password, :password_confirmation, :roles_id, :access, :available_hours)
    end
  end
  
  