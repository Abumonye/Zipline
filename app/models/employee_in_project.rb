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
    available_employees = User.where.not(access: "manager")
    available_employees = available_employees.where.not(access: "admin")

    # Filters out employees already used in project being assigned to
    used_employees = EmployeeInProject.where(ziipline_project_id: project_id)
    used_employees.each do |employee|
      available_employees = available_employees.where.not(id: employee.user_id)
    end

    hours = []

    # Filters out employees with no time availability or no role
    # And stores their available hours for displaying on screen
    available_employees.each do |employee|
      available_hours = employee.availability
      if (available_hours <= 0) || (employee.roles_id == nil)
        available_employees = available_employees.where.not(id: employee.id)
      elsif available_hours > 0
        hours.push(available_hours.to_s)
      end
    end

    return available_employees.zip(hours)
  end

  def update_placeholder(change)
    role_id = user.roles_id
    placeholder = PlaceholderInProject.find_by(role_id: role_id, ziipline_project_id: ziipline_project_id)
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
