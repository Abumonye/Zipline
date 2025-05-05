class RolesController < ApplicationController
  before_action :set_role, only: %i[ show edit update destroy ]
  before_action :authorize_manager!, only: %i[show new create edit update destroy]

  authorize_resource

  # GET /roles
  def index
    @roles = Role.all

    employees_per_role = []
    total_hours_per_role = []
    available_hours_per_role = []

    # For each role
    @roles.each do |role|
      employee_numbers = 0
      total_hours = 0
      available_hours = 0
      # Finds all employees with that role (filtering out the placeholder)
      employees = User.where(roles_id: role.id)
      employees = employees.where.not(last_name: "PLACEHOLDER")
      # For each of theses employees, adds up their total hours and available hours
      employees.each do |employee|
        employee_numbers += 1
        total_hours += employee.available_hours

        # Finds how many hours an employee is assigned for then subtracts from total available for the employee to find their current available hours
        current_assignments = EmployeeInProject.where(user_id: employee.id)
        total_assigned = 0
        current_assignments.each do |assignment|
          total_assigned += assignment.assignment_hours
        end
        available_hours += employee.available_hours - total_assigned
      end
      # Adds a roles employee metrics to the relevant array
      employees_per_role.push(employee_numbers)
      total_hours_per_role.push(total_hours)
      available_hours_per_role.push(available_hours)
    end

    # Zips the different metrics together with their specific role so they can be displayed in order on the index page
    @roles = @roles.zip(employees_per_role, total_hours_per_role, available_hours_per_role)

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
      # Creates a placeholder user, so that when assigning employees a placeholder can be used if a final employee isn't decided yet
      @role_name = @role.name
      @role_email = @role_name + "@placeholder.com"
      @role_id = @role.id
      @role_user = User.new(
        email: @role_email,
        password: "Role_User", 
        password_confirmation: "Role_User",
        roles_id: @role_id,
        first_name: @role_name,
        last_name: 'PLACEHOLDER',
        available_hours: 100000
      )
      if @role_user.save
        redirect_to @role, notice: "Role was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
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

    # Used to only allow managers to do management tasks
    def authorize_manager!
      unless current_user.access == "manager"
        redirect_to roles_path, alert: "You are not authorized to perform this action."
      end
    end    
end
