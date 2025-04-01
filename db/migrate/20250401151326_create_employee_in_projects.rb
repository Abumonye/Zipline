class CreateEmployeeInProjects < ActiveRecord::Migration[7.0]
  def change
    create_table :employee_in_projects do |t|

      t.timestamps
    end
  end
end
