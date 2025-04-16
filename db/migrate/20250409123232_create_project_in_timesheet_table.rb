class CreateProjectInTimesheetTable < ActiveRecord::Migration[7.0]
  def change
    create_table :project_in_timesheets do |t|
      t.belongs_to :timesheet
      t.belongs_to :ziipline_project
      t.timestamps
    end
  end
end
