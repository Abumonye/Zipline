class ChangeAssignmentLevelToBeIntInEmployeeInProjects < ActiveRecord::Migration[7.0]
  def change
    add_column :employee_in_projects, :assignment_hours, :integer
  end
end
