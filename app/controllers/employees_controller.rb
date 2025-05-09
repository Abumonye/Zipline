class EmployeesController < ApplicationController
  before_action :set_user, only: %i[ show edit update destroy update_password ]



  # GET /users
  def index
    @users = User.all
  end

  # GET /utilisation/1
  def utilisation
    timesheet = Timesheet.where(user_id: params[:id])
    @period = params[:period] || "day"
    _range  = params[:range] || 1.month.ago.midnight

    # For titles
    case @period
      when "day"
        @title = "Month"
      when "week"
        @title = "6 Months"
      when "month"
        @title = "Year"
    end

    working_hours = {
      "day" => 8,
      "week" => 5 * 8,
      "month" => 20 * 8
    }

    # Group and sum time_spent
    raw_data = timesheet.group_by_period(
      @period,
      :date,
      permit: ["day", "week", "month"],
      range: _range.to_date..Time.now
    ).sum(:time_spent)

    # Convert to utilisation percentage
    @utilisation = raw_data.map do |period, hours_spent|
      [period, (hours_spent / working_hours[@period] * 100).round(1).clamp(0, 100)]
    end.to_h
  end


  # GET /users/1
  def show
  end

  # GET /users/new
  def new
    @user = User.new
  end

  # GET /users/1/edit
  def edit
  end

  # GET /users/1/update_password
  def update_password
  end

  # POST /users
  def create
    @user = User.new(user_params)

    if @user.save
      redirect_to @user, notice: "User was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /users/1
  def update
    if @user.update(user_params)
      redirect_to employee_path(@user), notice: "User was successfully updated.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /users/1
  def destroy
    @user.destroy
    redirect_to users_url, notice: "User was successfully destroyed.", status: :see_other
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_user
      @user = User.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def user_params
      params.require(:user).permit(:first_name, :last_name, :email, :roles_id, :access, :password, :password_confirmation)
    end
end
