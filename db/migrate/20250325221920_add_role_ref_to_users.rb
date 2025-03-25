class AddRoleRefToUsers < ActiveRecord::Migration[7.0]
  def change
    add_reference :users, :roles, foreign_key: true
  end
end
