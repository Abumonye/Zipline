class EmployeeInProjectsController < ApplicationController
  before_action :set_employee_in_project, only: %i[ show edit update destroy ]
  before_action :authorize_manager!, only: %i[new create edit update destroy]

  authorize_resource

  def index
    @project_id = params[:project_id]
    @project = ZiiplineProject.find(@project_id)
    @project_name = @project.project_name
    @assigned_employees = EmployeeInProject.where(ziipline_project_id: @project_id) if @project_id.present?
  end

  # Lists all employee assigned to project
  def show
  end

  # Assigns new employee/placeholder to given project
  def new
    @assignment = EmployeeInProject.new
    @project_id = params[:project_id]

    @available_employees = User.all

    @used_employees = EmployeeInProject.where(ziipline_project_id: @project_id)
    @used_employees.each do |employee|
      @used_id = employee.user_id
      @available_employees = @available_employees.where.not(id: @used_id)
    end

    @hours = []

    @available_employees.each do |employee|
      used_hours = EmployeeInProject.where(user_id: employee.id)
      total_used = 0
      used_hours.each do |used|
        total_used += used.assignment_hours
      end
      available_hours = employee.available_hours - total_used
      if available_hours <= 0
        @available_employees = @available_employees.where.not(id: employee.id)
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

    used_hours = EmployeeInProject.where(user_id: @assignment.user_id)
    total_used = 0
    used_hours.each do |used|
      total_used += used.assignment_hours
    end
    available_hours = User.find(@assignment.user_id).available_hours - total_used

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

    def authorize_manager!
      unless current_user.access == "manager"
        redirect_to employee_in_projects_path(project_id: params[:project_id]), alert: "You are not authorized to perform this action."
      end
    end   
end
