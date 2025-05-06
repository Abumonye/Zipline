class ClientsController < ApplicationController
  before_action :set_client, only: %i[ show edit update destroy toggle_status ]
  before_action :authorize_manager_admin!, only: %i[new create edit update destroy]

  authorize_resource

  # GET /clients
  def index
    @show = params[:show]

    # Filters view by all clients or clients that a user is currently assigned to
    if @show == "MyCurrent"
      @clients = current_user.list_clients(true)
    else
      # Also used a catch all for if the parameter is incorrect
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

  def toggle_status
    @client.update(active: !@client.active)
    status = @client.active ? 'brought back' : 'hidden'
    redirect_to clients_path, notice: "Client has been #{status}."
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

    # Used to only allow managers/admins to do management jobs
    def authorize_manager_admin!
      unless (current_user.access == "manager") || (current_user.access == "admin")
        redirect_to clients_path, alert: "You are not authorized to perform this action."
      end
    end    
end
