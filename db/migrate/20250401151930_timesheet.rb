class Timesheet < ActiveRecord::Migration[7.0]
  def change
    create_table :timesheet do |t|
      t.date :date
      t.float :time_spent
    end

    create_table :internal_task_in_timesheet do |t|
      t.belongs_to :timesheet
      t.belongs_to :internal_task
    end
  end
end
