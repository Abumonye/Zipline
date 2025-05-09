class EmployeeInProjectsController < ApplicationController
  before_action :set_employee_in_project, only: %i[ show edit update destroy ]
  before_action :authorize_manager_admin!, only: %i[new create edit update destroy]

  authorize_resource

  def index
    # Finds all the employee assignments for the requested project
    @project_id = params[:project_id]
    @project = ZiiplineProject.find(@project_id)
    @project_name = @project.project_name

    @assigned_employees = EmployeeInProject.where(ziipline_project_id: @project_id) if @project_id.present?
    # Checks if an assignment end date has passed, and removes those which have
    @assigned_employees.each do |assignment|
      if (assignment.end_date != nil) && (assignment.end_date < Date.today)
        @assigned_employees = @assigned_employees.where.not(user_id: assignment.user_id)
        flash.notice = "Removed " + assignment.user.first_name + " " + assignment.user.last_name + " because their end date has passed"
        assignment.destroy
      end
    end

    @assigned_placeholders = PlaceholderInProject.where(ziipline_project_id: @project_id) if @project_id.present?
  end

  # Lists all employee assigned to project
  def show
  end

  # Assigns new employee/placeholder to given project
  def new
    @assignment = EmployeeInProject.new
    @project_id = params[:project_id]

    @available_employees = @assignment.list_of_available_employees_and_hours(@project_id)
  end

  def create
    @assignment = EmployeeInProject.new(employee_in_project_params)
    
    if params[:log_type] == "no_end"
      @assignment.end_date = nil
    end

    if (@assignment.assignment_hours == nil) || (@assignment.assignment_level == "")
      redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), alert: "Failure - Form incomplete."
    elsif (@assignment.end_date != nil) && (@assignment.end_date < Date.today)
      redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), alert: "Failure - Selected end date has already passed."
    elsif @assignment.assignment_hours <= 0
      redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), alert: "Failure - Zero or Negative hours assigned."
    elsif @assignment.assignment_hours > @assignment.user.availability
      redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), alert: "Failure - More hours than available were assigned."
    elsif @assignment.save
      placeholder_change = @assignment.update_placeholder(@assignment.assignment_hours)
      if placeholder_change
        redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), notice: "Employee was successfully assigned and placeholder reduced accordingly."
      else
        redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), notice: "Employee was successfully assigned."
      end
    else
      redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), notice: "Error"
    end
  end

  # Edit an employees assignment hours and level to given project
  def edit
    @assignment = EmployeeInProject.find(params[:id])
    @project_id = @assignment.ziipline_project_id
    @max_hours = (@assignment.user.availability + @assignment.assignment_hours).to_s
  end

  def update
    @assignment = EmployeeInProject.find(params[:id])

    # Stores old values so they can be returned if new ones are invalid
    old_end_date = @assignment.end_date
    old_hours = @assignment.assignment_hours

    employee_availability = @assignment.user.availability
    if @assignment.update(employee_in_project_params)
      if params[:log_type] == "no_end"
        @assignment.update(end_date: nil)
      end
      if (@assignment.end_date != nil) && (@assignment.end_date < Date.today)
        @assignment.update(end_date: old_end_date)
        redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), alert: "Failure - Selected End Date Has Already Passed."
      elsif @assignment.assignment_hours <= 0
        @assignment.update(assignment_hours: old_hours)
        redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), alert: "Failure - Zero or Negative hours assigned."
      elsif (@assignment.assignment_hours - old_hours) > employee_availability
        @assignment.update(assignment_hours: old_hours)
        redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), alert: "Failure - More hours assigned than available."
      else
        placeholder_change = @assignment.update_placeholder(@assignment.assignment_hours - old_hours)
        if placeholder_change
          redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), notice: "Employee was successfully edited and placeholder changed accordingly."
        else
          redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), notice: "Employee was successfully edited."
        end
      end
    else
      redirect_to employee_in_projects_path(project_id: @assignment.ziipline_project_id), alert: "Failure - Invalid Edit."
    end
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
      params.require(:employee_in_project).permit(:assignment_hours, :assignment_level, :user_id, :ziipline_project_id, :end_date)
    end

    # Used to only allow managers to do management tasks
    def authorize_manager_admin!
      unless (current_user.access == "manager") || (current_user.access == "admin")
        redirect_to employee_in_projects_path(project_id: params[:project_id]), alert: "Failure - You are not authorized to perform this action."
      end
    end   
end
