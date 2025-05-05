class RolesController < ApplicationController
  before_action :set_role, only: %i[ show edit update destroy ]
  before_action :authorize_manager!, only: %i[show new create edit update destroy]

  authorize_resource

  # GET /roles
  def index
    @roles = Role.all

    employee_amounts = []
    role_total_hours = []
    role_available_hours = []

    @roles.each do |role|
      employee_numbers = 0
      total_hours = 0
      available_hours = 0
      employees = User.where(roles_id: role.id)
      employees = employees.where.not(last_name: "PLACEHOLDER")
      employees.each do |employee|
        employee_numbers += 1
        total_hours += employee.available_hours

        used_hours = EmployeeInProject.where(user_id: employee.id)
        total_used = 0
        used_hours.each do |used|
          total_used += used.assignment_hours
        end
        available_hours += employee.available_hours - total_used
      end
      employee_amounts.push(employee_numbers)
      role_total_hours.push(total_hours)
      role_available_hours.push(available_hours)
    end

    @roles = @roles.zip(employee_amounts, role_total_hours, role_available_hours)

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
    @role_name = @role.name
    @role_id = @role.id
    @role_email = @role_name + "@placeholder.com"
    
    if @role.save
      @role_user = User.new(
        email: @role_email,
        password: @role_name, 
        password_confirmation: @role_name,
        roles_id: @role_id,
        first_name: @role_name,
        last_name: 'PLACEHOLDER',
        available_hours: 100000
      )
      @role_user.save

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

    def authorize_manager!
      unless current_user.access == "manager"
        redirect_to roles_path, alert: "You are not authorized to perform this action."
      end
    end    
end
