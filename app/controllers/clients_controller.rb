class ClientsController < ApplicationController
  before_action :set_client, only: %i[ show edit update destroy ]
  before_action :authorize_manager!, only: %i[new create edit update destroy]

  authorize_resource

  # GET /clients
  def index
    @show = params[:show]

    # Filters view by all clients or clients that a user is currently assigned to
    if @show == "All"
      @clients = Client.all
    elsif @show == "MyCurrent"
      if current_user.access == "manager"
        # If the user is a manager, finds their current projects and creates an array of their projects
        @my_projects = ZiiplineProject.where(manager_id: current_user.id)
        # Filters out old, completed projects
        @my_projects = @my_projects.where.not(project_status: "complete")
      else
        # If the user is a normal employee, checks their current project assignments and creates an array of all their projects
        @my_assignments = EmployeeInProject.where(user_id: current_user.id)
        @my_projects = []
        @my_assignments.each do |assignment|
          # Filters out old, completed projects
          if assignment.ziipline_project.project_status != "complete"
            @my_projects.push(assignment.ziipline_project)
          end
        end
      end

      @clients = []
      @my_projects.each do |project|
        @clients.push(project.client)
      end
    else
      # Used a catch all for if the parameter is incorrect
      @clients = Client.all
    end
  end

  # GET /clients/1
  def show
    @projects = ZiiplineProject.where(client_id: params[:id])
  end

  # GET /clients/new
  def new
    @client = Client.new
  end

  # GET /clients/1/edit
  def edit
  end

  # POST /clients
  def create
    @client = Client.new(client_params)

    if @client.save
      redirect_to @client, notice: "Client was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /clients/1
  def update
    if @client.update(client_params)
      redirect_to @client, notice: "Client was successfully updated.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /clients/1
  def destroy
    @client.destroy
    redirect_to clients_url, notice: "Client was successfully destroyed.", status: :see_other
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_client
      @client = Client.find(params[:id])
      
    end

    # Only allow a list of trusted parameters through.
    def client_params
      params.require(:client).permit(:name, :description)
    end

    # Used to only allow managers to do management tasks
    def authorize_manager!
      unless current_user.access == "manager"
        redirect_to clients_path, alert: "You are not authorized to perform this action."
      end
    end    
end
