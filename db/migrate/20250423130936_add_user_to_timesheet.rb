class AddUserToTimesheet < ActiveRecord::Migration[7.0]
  def change
    add_reference :timesheets, :user, foreign_key: true
  end
end
