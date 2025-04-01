class ChangeManagerToStringInUsers < ActiveRecord::Migration[7.0]
  def change
    change_table :users do |t|
      t.change :manager, :string
    end
  end
end
