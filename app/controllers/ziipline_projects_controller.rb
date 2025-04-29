class ZiiplineProjectsController < ApplicationController
  before_action :set_ziipline_project, only: %i[ show edit update destroy ]

  # GET /ziipline_projects
  def index
    @ziipline_projects = ZiiplineProject.all
  end

  # GET /ziipline_projects/1
  def show
  end

  # GET /ziipline_projects/new
  def new
    @ziipline_project = ZiiplineProject.new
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

  # DELETE /ziipline_projects/1
  def destroy
    @assigned_employees = EmployeeInProject.where(ziipline_project_id: @ziipline_project)
    @assigned_employees.each do |employee|
      employee.destroy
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
      params.require(:ziipline_project).permit(:id, :project_name, :description, :start_date, :end_date, :project_status, :budget_available, :budget_used, :manager_id, :client_id)
    end
end
