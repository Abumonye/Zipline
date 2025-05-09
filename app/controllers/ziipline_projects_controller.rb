class ZiiplineProjectsController < ApplicationController
  before_action :set_ziipline_project, only: %i[ show edit update destroy toggle_status ]
  before_action :authorize_manager!, only: %i[new create edit update destroy]

  authorize_resource

  # GET /ziipline_projects
  def index
    @show = params[:show]

    # Filters view by all projects or projects that a user is currently assigned to
    if @show == "MyCurrent"
      @ziipline_projects = current_user.list_projects(true)
    else
      # Used to show all and also used a catch all for if the parameter is incorrect
      @ziipline_projects = ZiiplineProject.all
    end
  end
  

  # GET /ziipline_projects/1
  def show
  end

  # GET /ziipline_projects/new
  def new
    @ziipline_project = ZiiplineProject.new
    @ziipline_project.employee_in_projects.build 
  end

  # GET /ziipline_projects/1/edit
  def edit
  end

  # POST /ziipline_projects
  def create
    @ziipline_project = ZiiplineProject.new(ziipline_project_params)

    if @ziipline_project.save
      redirect_to @ziipline_project, notice: "Ziipline project was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /ziipline_projects/1
  def update
    if @ziipline_project.update(ziipline_project_params)
      redirect_to @ziipline_project, notice: "Ziipline project was successfully updated.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def toggle_status
    @ziipline_project.update(active: !@ziipline_project.active)
    status = @ziipline_project.active ? 'brought back' : 'hidden'
    redirect_to ziipline_projects_path, notice: "Project has been #{status}."
  end

  # DELETE /ziipline_projects/1
  def destroy
    # Deletes associated employee and placeholder assignments
    @assigned_employees = EmployeeInProject.where(ziipline_project_id: @ziipline_project)
    @assigned_employees.each do |employee|
      employee.destroy
    end
    @assigned_placeholders = PlaceholderInProject.where(ziipline_project_id: @ziipline_project)
    @assigned_placeholders.each do |placeholder|
      placeholder.destroy
    end
    @ziipline_project.destroy
    redirect_to ziipline_projects_url, notice: "Ziipline project was successfully destroyed.", status: :see_other
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_ziipline_project
      @ziipline_project = ZiiplineProject.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def ziipline_project_params
      params.require(:ziipline_project).permit(
        :project_name,
        :description,
        :start_date,
        :end_date,
        :project_status,
        :budget_available,
        :budget_used,
        :manager_id,
        :client_id,
        employee_in_projects_attributes: [:id, :user_id, :assignment_level, :assignment_hours, :_destroy]
      )
    end

    def authorize_manager!
      unless current_user.access == "manager"
        redirect_to ziipline_projects_path, alert: "You are not authorized to perform this action."
      end
    end    
end
