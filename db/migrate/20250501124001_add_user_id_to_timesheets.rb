class AddUserIdToTimesheets < ActiveRecord::Migration[7.0]
  def change
    add_column :timesheets, :user_id , :bigint
  end
end
