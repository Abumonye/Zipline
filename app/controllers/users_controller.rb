class UsersController < ApplicationController
    before_action :authorize_admin!
    before_action :set_user, only: %i[toggle_status edit update]
  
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
    
    def authorize_admin!
      unless current_user&.role&.name&.downcase == "admin"
        redirect_to root_path, alert: "You are not authorized to perform this action."
      end
    end
    
    def user_params
      permitted = [:first_name, :last_name, :email, :roles_id]
      if params[:user][:password].present?
        permitted += [:password, :password_confirmation]
      end
      params.require(:user).permit(permitted)
    end
  end
  
  