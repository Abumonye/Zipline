class AddDetailsToEmployeeInProjects < ActiveRecord::Migration[7.0]
  def change
    add_column :employee_in_projects, :employee_name, :string
    add_column :employee_in_projects, :assignment_level, :string
    add_column :employee_in_projects, :role_on_project, :string
    add_reference :employee_in_projects, :ziipline_project, null: false, foreign_key: true
  end
end
