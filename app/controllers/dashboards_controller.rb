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
    elsif current_user.access == "manager"
      @in_progress_projects = current_user.list_projects(true).where(project_status: "in_progress").order(budget_available: :desc)
      @planned_projects = current_user.list_projects(true).where(project_status: "planned").order(budget_available: :desc)
      
      @clients = current_user.list_clients(true)

      @roles = Role.all
      available_hours_per_role = []
      placeholder_hours_per_role = []
      @roles.each do |role|
        placeholder_hours_per_role.push(role.placeholder_hours)
        available_hours_per_role.push(role.employee_metrics[2])
      end
      @roles = @roles.zip(available_hours_per_role, placeholder_hours_per_role)
    elsif current_user.access == "HR"
      @users = User.where(access: "employee").filter {|user| user.utilisation <= 50}

      @roles = Role.all
      employees_per_role = []
      available_hours_per_role = []
      placeholder_hours_per_role = []
      @roles.each do |role|
        placeholder_hours_per_role.push(role.placeholder_hours)
        employees_per_role.push(role.employee_metrics[0])
        available_hours_per_role.push(role.employee_metrics[2])
      end
      @roles = @roles.zip(available_hours_per_role, placeholder_hours_per_role, employees_per_role)

      @time_logs = Timesheet.where("time_spent > ?", 8).where("date > ?", (Date.today - 30))

      @day_logs = []
      User.all.each do |user|
        ((Date.today - 30)..(Date.today)).each do |date|
          if Timesheet.total_per_day(date, user) > 10
            @day_logs.push([user, date, Timesheet.total_per_day(date, user)])
          end
        end
      end
    elsif current_user.access == "finance"
      @roles = Role.all

      @in_progress_projects = ZiiplineProject.where(project_status: "in_progress").order(budget_available: :desc)
      @planned_projects = ZiiplineProject.where(project_status: "planned").order(budget_available: :desc).where("start_date < ?", (Date.today + 30))
      @completed_projects = ZiiplineProject.where(project_status: "complete").order(budget_available: :desc).where("end_date > ?", (Date.today - 30))
    elsif current_user.access == "executive"
      @roles = Role.all
      employees_per_role = []
      available_hours_per_role = []
      placeholder_hours_per_role = []
      @roles.each do |role|
        placeholder_hours_per_role.push(role.placeholder_hours)
        employees_per_role.push(role.employee_metrics[0])
        available_hours_per_role.push(role.employee_metrics[2])
      end
      @roles = @roles.zip(available_hours_per_role, placeholder_hours_per_role, employees_per_role)

      @access = []
      @access.push(["Normal Employee", User.where(access: "employee").count])
      @access.push(["Manager", User.where(access: "manager").count])
      @access.push(["HR", User.where(access: "HR").count])
      @access.push(["Finance", User.where(access: "finance").count])

      @projects = ZiiplineProject.where.not(project_status: "complete")

      @clients = []
      @projects.each do |project|
        # Adds client to list unless the project has no client, or the client is already included
        @clients.push(project.client) unless (@clients.include?(project.client)) || (project.client == nil)
      end
    elsif current_user.access == "admin"
      @users = User.where(active: true)

      @internal_tasks = InternalTask.all.filter {|task| InternalTaskInTimesheet.where(internal_task: task).count == 0}
    
      @roles = Role.all.filter {|role| (PlaceholderInProject.where(role: role).count == 0) && (User.where(role: role).count == 0)}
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