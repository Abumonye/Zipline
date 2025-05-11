class TimesheetsController < ApplicationController
  before_action :set_timesheet, only: %i[ show edit update destroy ]
  
  authorize_resource

  def new
    @timesheet = Timesheet.new
    @timesheet.build_internal_task_in_timesheet
    @timesheet.build_project_in_timesheet

    if params[:date].present?
      @timesheet.date = Date.parse(params[:date])
    end

  end

  def index
    unless params[:date].present?
      redirect_to timesheets_path(date: get_monday(Date.today), user: params[:user])
    end

    if params[:date].present?
      monday = get_monday(Date.parse(params[:date]))

      usertimesheets = Timesheet.where(user: current_user)
      @user = current_user
      @fullname = "#{current_user.first_name} #{current_user.last_name}"
      @email = current_user.email

      if params[:user].present?
        #TODO account for errors
        #TODO only managers and hr should be able to view other peoples' timesheets
        other_user = User.find_by(id: params[:user])
        usertimesheets = Timesheet.where(user: other_user)
        @fullname = "#{other_user.first_name} #{other_user.last_name}"
        @email = other_user.email
        @user = other_user
      end

      d1timesheets = usertimesheets.where(date: monday)
      d2timesheets = usertimesheets.where(date: monday + 1)
      d3timesheets = usertimesheets.where(date: monday + 2)
      d4timesheets = usertimesheets.where(date: monday + 3)
      d5timesheets = usertimesheets.where(date: monday + 4)

      @start_date = monday
      @timesheets = [d1timesheets, d2timesheets, d3timesheets,d4timesheets,d5timesheets]
      @weekly_total = Timesheet.total_per_week(monday, @user)
      @per_project = Timesheet.total_per_project_per_week(monday, @user)
    end
  end

  def create
    
    @timesheet = Timesheet.new(timesheet_params)
    #TODO only managers should be able to create timesheets for others
    #TODO make sure to handle case where user isnt found
    if params[:user].present?
      @timesheet.user = User.find_by(id: params[:user])
    else
      @timesheet.user = current_user
    end

    if params[:log_type] == "task"
      @timesheet.project_in_timesheet = nil
    elsif params[:log_type] == "project"
      @timesheet.internal_task_in_timesheet = nil
    end

    if @timesheet.save
      if params[:user].present?
        redirect_to timesheets_path(user: params[:user]), notice: "Timesheet was successfully created."

      else
        redirect_to timesheets_path, notice: "Timesheet was successfully created."
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    user = @timesheet.user.id
    @timesheet.destroy
    redirect_to timesheets_path(user: user), notice: "Timesheet was successfully destroyed.", status: :see_other
  end

  def show
  end

  def edit
    if @timesheet.internal_task_in_timesheet.nil?
      @timesheet.build_internal_task_in_timesheet
    end
    if @timesheet.project_in_timesheet.nil?
      @timesheet.build_project_in_timesheet
    end
  end

  def update

    if @timesheet.update(timesheet_params)

      if params[:log_type] == "task"
        @timesheet.project_in_timesheet.ziipline_project = nil
        @timesheet.project_in_timesheet = nil
      elsif params[:log_type] == "project"
        @timesheet.internal_task_in_timesheet.internal_task = nil
        @timesheet.internal_task_in_timesheet = nil
      end

      if params[:user].present?
        redirect_to timesheets_path(user: params[:user]), notice: "Internal task was successfully created."

      else
        redirect_to timesheets_path(user: @timesheet.user.id), notice: "Internal task was successfully created."
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private
  # Use callbacks to share common setup or constraints between actions.
    def set_timesheet
      @timesheet = Timesheet.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    # TODO: date and user should not be able to be set here
    def timesheet_params
      params.require(:timesheet).permit(:date,:time_spent,:employee, internal_task_in_timesheet_attributes: [:id, :internal_task_id],project_in_timesheet_attributes: [:id, :ziipline_project_id])
    end

    #given a date, find the monday of that week
    def get_monday(date)

      day_of_week = date.wday
      go_back_to_monday = day_of_week - 1

      #account for sunday
      if day_of_week == 0
        go_back_to_monday = 6
      end

      date - go_back_to_monday
    end
end