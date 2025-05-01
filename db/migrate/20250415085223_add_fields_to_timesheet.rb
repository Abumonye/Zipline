class AddFieldsToTimesheet < ActiveRecord::Migration[7.0]
  def change
    add_column :timesheets, :day , :date
    add_column :timesheets, :time_spent , :float
    add_column :timesheets, :user_id , :integer
  end
end
