class AdminController < ApplicationController
    before_action :set_user, only: %i[edit_user_role update_user_role]
    before_action :authorize_admin!
  
    def edit_user_role
      @roles = Role.all
    end
  
    def update_user_role
      if @user.update(roles_id: params[:user][:roles_id])
        redirect_to edit_user_role_path(@user), notice: "User role updated successfully."
      else
        @roles = Role.all
        flash.now[:alert] = "Failed to update user role."
        render :edit_user_role, status: :unprocessable_entity
      end
    end
  
    private
  
    def set_user
      @user = User.find(params[:id])
    end
  
    def authorize_admin!
      unless (current_user&.role&.name&.downcase == "admin") || (current_user.access == "admin")
        redirect_to root_path, alert: "You are not authorized to perform this action."
      end
    end
  end
  