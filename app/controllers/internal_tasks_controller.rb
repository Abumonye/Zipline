class InternalTasksController < ApplicationController
  before_action :set_internal_task, only: %i[ show edit update destroy ]

  authorize_resource

  # GET /internal_tasks
  def index
    @internal_tasks = InternalTask.all
  end

  # GET /internal_tasks/1
  def show
  end

  # GET /internal_tasks/new
  def new
    @internal_task = InternalTask.new
  end

  # GET /internal_tasks/1/edit
  def edit
  end

  # POST /internal_tasks
  def create
    @internal_task = InternalTask.new(internal_task_params)

    if @internal_task.save
      redirect_to @internal_task, notice: "Internal task was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /internal_tasks/1
  def update
    if @internal_task.update(internal_task_params)
      redirect_to @internal_task, notice: "Internal task was successfully updated.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /internal_tasks/1
  def destroy
    @internal_task.destroy
    redirect_to internal_tasks_url, notice: "Internal task was successfully destroyed.", status: :see_other
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_internal_task
      @internal_task = InternalTask.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def internal_task_params
      params.require(:internal_task).permit(:task_name)
    end
end
