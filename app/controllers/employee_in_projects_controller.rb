class EmployeeInProjectsController < ApplicationController
  before_action :set_employee_in_project, only: %i[ show edit update destroy ]
  before_action :authorize_manager!, only: %i[new create edit update destroy]

  authorize_resource

  def index
    # Finds all the employee assignments for the requested project
    @project_id = params[:project_id]
    @project = ZiiplineProject.find(@project_id)
    @project_name = @project.project_name
    @assigned_employees = EmployeeInProject.where(ziipline_project_id: @project_id) if @project_id.present?
    @assigned_placeholders = PlaceholderInProject.where(ziipline_project_id: @project_id) if @project_id.present?
  end

  # Lists all employee assigned to project
  def show
  end

  # Assigns new employee/placeholder to given project
  def new
    @assignment = EmployeeInProject.new
    @project_id = params[:project_id]

    # Creates list of all employees
    @available_employees = User.all

    # Filters out employees that are already assigned to the current project
    @used_employees = EmployeeInProject.where(ziipline_project_id: @project_id)
    @used_employees.each do |employee|
      @used_id = employee.user_id
      @available_employees = @available_employees.where.not(id: @used_id)
    end

    @hours = []

    # Finds the number of available hours for each employee
    @available_employees.each do |employee|
      assignments = EmployeeInProject.where(user_id: employee.id)
      total_assigned = 0
      assignments.each do |assignment|
        total_assigned += assignment.assignment_hours
      end
      available_hours = employee.available_hours - total_assigned

      # Filter out employees with no availability
      if available_hours <= 0
        @available_employees = @available_employees.where.not(id: employee.id)
      # Used to display the placeholders differently
      elsif available_hours >= 1000
        @hours.push("")
      elsif available_hours > 0
        @hours.push("Available Hours: " + available_hours.to_s)
      end
    end
    
    @available_employees = @available_employees.zip(@hours)

  end

  def create
    @assignment = EmployeeInProject.new(employee_in_project_params)

    # Finds total available hours for employee
    assignments = EmployeeInProject.where(user_id: @assignment.user_id)
    total_assigned = 0
    assignments.each do |assignment|
      total_assigned += assignment.assignment_hours
    end
    available_hours = @assignment.user.available_hours - total_assigned

    # If employee is being assigned more than possible, cancels and gives a warning
    if @assignment.assignment_hours > available_hours
      redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), alert: "Invalid assignment hours inputted."
    elsif @assignment.save
      redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), notice: "Employee was successfully assigned."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # Edit an employees assignment hours and level to given project
  def edit
  end

  def update
  end

  # Unassign employee from project
  def destroy
    @ziipline_project = @employee_in_project.ziipline_project_id
    @employee_in_project.destroy
    # Uses @ziipline_project to redirect back to the correct project
    redirect_to employee_in_projects_path(project_id: @ziipline_project), notice: "Employee unassigned from project.", status: :see_other
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_employee_in_project
      @employee_in_project = EmployeeInProject.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def employee_in_project_params
      params.require(:employee_in_project).permit(:assignment_hours, :assignment_level, :user_id, :ziipline_project_id)
    end

    # Used to only allow managers to do management tasks
    def authorize_manager!
      unless current_user.access == "manager"
        redirect_to employee_in_projects_path(project_id: params[:project_id]), alert: "You are not authorized to perform this action."
      end
    end   
end
