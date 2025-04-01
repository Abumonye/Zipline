class AlterUsersColumn < ActiveRecord::Migration[7.0]
  def change
    change_column_default :users, :manager, from: false, to: "user"
    rename_column :users, :manager, :access 
  end
end
