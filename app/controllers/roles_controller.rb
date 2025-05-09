class RolesController < ApplicationController
  before_action :set_role, only: %i[ show edit update destroy ]
  before_action :authorize_manager_admin!, only: %i[show new create edit update destroy]

  authorize_resource

  # GET /roles
  def index
    @roles = Role.all

    employees_per_role = []
    total_hours_per_role = []
    available_hours_per_role = []
    placeholder_hours_per_role = []

    @roles.each do |role|

      placeholder_hours_per_role.push(role.placeholder_hours)

      employee_numbers, total_hours, available_hours = role.employee_metrics

      employees_per_role.push(employee_numbers)
      total_hours_per_role.push(total_hours)
      available_hours_per_role.push(available_hours)
    end

    # Zips the different metrics together with their specific role so they can be displayed in the correct order on the index page
    @roles = @roles.zip(employees_per_role, total_hours_per_role, available_hours_per_role, placeholder_hours_per_role)

  end

  # GET /roles/1
  def show
  end

  # GET /roles/new
  def new
    @role = Role.new
  end

  # GET /roles/1/edit
  def edit
  end

  # POST /roles
  def create
    @role = Role.new(role_params)
    
    if @role.save
      redirect_to @role, notice: "Role was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /roles/1
  def update
    if @role.update(role_params)
      redirect_to @role, notice: "Role was successfully updated.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /roles/1
  def destroy
    @role.destroy
    redirect_to roles_url, notice: "Role was successfully destroyed.", status: :see_other
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_role
      @role = Role.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def role_params
      params.require(:role).permit(:name, :hourly_rate, :id)
    end

    # Used to only allow managers and admins to do management tasks
    def authorize_manager_admin!
      unless (current_user.access == "manager") || (current_user.access == "admin")
        redirect_to roles_path, alert: "You are not authorized to perform this action."
      end
    end    
end
