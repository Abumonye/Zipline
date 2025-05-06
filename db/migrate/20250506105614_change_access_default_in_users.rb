class ChangeAccessDefaultInUsers < ActiveRecord::Migration[7.0]
  def change
    change_column_default :users, :access, from: "user", to: "employee"
  end
end
