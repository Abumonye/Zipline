class CreateRoles < ActiveRecord::Migration[7.0]
  def change
    create_table :roles do |t|
      t.string :role_name
      t.decimal :hourly_rate , precision: 10 , scale: 2

      t.timestamps
    end
  end
end
