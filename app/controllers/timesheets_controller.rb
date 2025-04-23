class TimesheetsController < ApplicationController
  before_action :set_timesheet, only: %i[ show edit update destroy ]
  
  def new
    @timesheet = Timesheet.new
    @timesheet.build_internal_task_in_timesheet
  end

  def index

    unless params[:date].present?
      redirect_to timesheets_path(date: get_monday(Date.today))
    end

    if params[:date].present?
      monday = get_monday(Date.parse(params[:date]))

      usertimesheets = Timesheet.where(user: current_user)

      d1timesheets = usertimesheets.where(date: monday)
      d2timesheets = usertimesheets.where(date: monday + 1)
      d3timesheets = usertimesheets.where(date: monday + 2)
      d4timesheets = usertimesheets.where(date: monday + 3)
      d5timesheets = usertimesheets.where(date: monday + 4)

      @start_date = monday
      @timesheets = [d1timesheets, d2timesheets, d3timesheets,d4timesheets,d5timesheets]
    end
  end

  def create
    @timesheet = Timesheet.new(timesheet_params)
    @timesheet.user = current_user

    if @timesheet.save
      redirect_to @timesheet, notice: "Internal task was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @timesheet.destroy
    redirect_to timesheets_path, notice: "Timesheet was successfully destroyed.", status: :see_other
  end

  def show
  end

  def edit
  end

  def update
    if @timesheet.update(timesheet_params)
      redirect_to @timesheet, notice: "Timesheet was successfully updated.", status: :see_other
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
      params.require(:timesheet).permit(:date,:time_spent,:user_id, internal_task_in_timesheet_attributes: [:id, :internal_task_id])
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