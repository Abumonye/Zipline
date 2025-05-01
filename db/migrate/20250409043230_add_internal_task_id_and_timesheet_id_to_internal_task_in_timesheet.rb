class AddInternalTaskIdAndTimesheetIdToInternalTaskInTimesheet < ActiveRecord::Migration[7.0]
  def change
    add_column :internal_task_in_timesheets, :internal_task_id, :integer
    add_column :internal_task_in_timesheets, :timesheet_id, :integer
  end
end
