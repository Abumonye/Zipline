class DashboardsController < ApplicationController
  

  def home
    if current_user.access == "employee"
      # Top 2 Assignments
      @assignments = EmployeeInProject.where(user: current_user).order(assignment_hours: :desc).limit(2)

      # Utilisation
      timesheet = Timesheet.where(user_id: current_user.id)
      raw_data = timesheet.group_by_period(
        "day",
        :date,
        range: 1.month.ago.midnight.to_date..Time.now
      ).sum(:time_spent)
      @utilisation = raw_data.map do |period, hours_spent|
        [period, (hours_spent / 8 * 100).round(1).clamp(0, 100)]
      end.to_h

      # Timesheets Stats
      @weekly_total = Timesheet.total_per_week(get_monday(Date.today), current_user)
      @per_project = Timesheet.total_per_project_per_week(get_monday(Date.today), current_user)
    end
  end

  private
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