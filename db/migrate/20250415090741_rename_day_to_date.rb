class RenameDayToDate < ActiveRecord::Migration[7.0]
  def change
    rename_column :timesheets, :day , :date
  end
end
