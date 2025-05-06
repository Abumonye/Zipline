class AddEndDateToEmployeeInProject < ActiveRecord::Migration[7.0]
  def change
    add_column :employee_in_projects, :end_date, :date
  end
end
