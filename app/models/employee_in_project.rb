# == Schema Information
#
# Table name: employee_in_projects
#
#  id                  :bigint           not null, primary key
#  assignment_hours    :integer
#  assignment_level    :string
#  end_date            :date
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  user_id             :bigint
#  ziipline_project_id :bigint
#
# Indexes
#
#  index_employee_in_projects_on_user_id              (user_id)
#  index_employee_in_projects_on_ziipline_project_id  (ziipline_project_id)
#
class EmployeeInProject < ApplicationRecord
  belongs_to :ziipline_project
  belongs_to :user

  validates :user_id, :assignment_level, :assignment_hours, :ziipline_project_id, presence: true

  def list_of_available_employees_and_hours(project_id)
    
    # Filters out employees already in the project and non-employees
    available_employees = User.all.filter { |user| ((EmployeeInProject.find_by(ziipline_project_id: project_id, user: user)) == nil) && (user.access == "employee")}

    # Filters out employees with no time availability or no role
    available_employees = available_employees.filter { |user| ((user.availability <= 0) || (user.roles_id == nil)) == false}
    
    # Stores their available hours in order for displaying on screen
    hours = []
    available_employees.each do |employee|
        hours.push(employee.availability.to_s)
    end

    return available_employees.zip(hours)
  end

  def update_placeholder(change)
    # Returns true if a placeholder is changed/destroyed
    # Returns false if no placeholder is changed
    placeholder = PlaceholderInProject.find_by(role_id: user.roles_id, ziipline_project_id: ziipline_project_id)
    if (placeholder != nil) && (change != 0)
      if placeholder.assignment_hours <= change
        placeholder.destroy
      else
        new_hours = placeholder.assignment_hours - change
        placeholder.update(assignment_hours: new_hours)
      end
      return true
    end
    return false
  end

end
