class RenameTablesToPlural < ActiveRecord::Migration[7.0]
  def change
    drop_table :timesheets
    drop_table :employee_in_projects
    drop_table :internal_task_in_timesheets

    rename_table :timesheet, :timesheets 
    rename_table :employee_in_project, :employee_in_projects
    rename_table :internal_task_in_timesheet, :internal_task_in_timesheets
  end
end
