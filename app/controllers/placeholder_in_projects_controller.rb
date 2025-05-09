class PlaceholderInProjectsController < ApplicationController
  before_action :set_placeholder_in_project, only: %i[ show edit update destroy ]
  before_action :authorize_manager_admin!, only: %i[new create edit update destroy]

  authorize_resource

  # GET /placeholder_in_projects
  def index
  end

  # GET /placeholder_in_projects/1
  def show
  end

  # GET /placeholder_in_projects/new
  def new
    @placeholder = PlaceholderInProject.new
    @project_id = params[:project_id]

    # Creates list of all roles
    @available_placeholders = Role.all

    # Filters out roles that are already assigned as placeholders to the current project
    @used_roles = PlaceholderInProject.where(ziipline_project_id: @project_id)
    @used_roles.each do |placeholder|
      @used_id = placeholder.role_id
      @available_placeholders = @available_placeholders.where.not(id: @used_id)
    end

  end

  # GET /placeholder_in_projects/1/edit
  def edit
    @placeholder = PlaceholderInProject.find(params[:id])
    @project_id = @placeholder.ziipline_project_id
  end

  # POST /placeholder_in_projects
  def create
    @placeholder_in_project = PlaceholderInProject.new(placeholder_in_project_params)

    if @placeholder_in_project.assignment_hours == nil ||@placeholder_in_project.assignment_hours <= 0
      redirect_to employee_in_projects_path(project_id: @placeholder_in_project.ziipline_project_id), alert: "Failure - Invalid hours assigned."
    elsif @placeholder_in_project.save
      redirect_to employee_in_projects_path(project_id: @placeholder_in_project.ziipline_project_id), notice: "Placeholder was successfully assigned."
    else
      redirect_to employee_in_projects_path(project_id: @placeholder_in_project.ziipline_project_id), alert: "Failure - Incomplete Data Entered."
    end
  end

  # PATCH/PUT /placeholder_in_projects/1
  def update
    @placeholder = PlaceholderInProject.find(params[:id])
    old_hours = @placeholder.assignment_hours
    if @placeholder.update(placeholder_in_project_params)
      if @placeholder.assignment_hours <= 0
        @placeholder.update(assignment_hours: old_hours)
        redirect_to employee_in_projects_path(project_id: @placeholder.ziipline_project_id), alert: "Failure - Invalid hours assigned."
      else
        redirect_to employee_in_projects_path(project_id: @placeholder.ziipline_project_id), notice: "Placeholder was successfully edited."
      end
      else
      redirect_to employee_in_projects_path(project_id: @placeholder.ziipline_project_id), alert: "Failure - Invalid Edit."
    end
  end

  # DELETE /placeholder_in_projects/1
  def destroy
    @ziipline_project = @placeholder_in_project.ziipline_project_id
    @placeholder_in_project.destroy
    # Uses @ziipline_project to redirect back to the correct project
    redirect_to employee_in_projects_path(project_id: @ziipline_project), notice: "Placeholder unassigned from project.", status: :see_other
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_placeholder_in_project
      @placeholder_in_project = PlaceholderInProject.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def placeholder_in_project_params
      params.require(:placeholder_in_project).permit(:role_id, :ziipline_project_id, :assignment_hours)
    end
    
    # Used to only allow managers to do management tasks
    def authorize_manager_admin!
      unless (current_user.access == "manager") || (current_user.access == "admin")
        redirect_to employee_in_projects_path(project_id: params[:project_id]), alert: "Failure - You are not authorized to perform this action."
      end
    end   
end
