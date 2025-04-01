class CreateInternalTaskInTimesheets < ActiveRecord::Migration[7.0]
  def change
    create_table :internal_task_in_timesheets do |t|

      t.timestamps
    end
  end
end
