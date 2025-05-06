# == Schema Information
#
# Table name: roles
#
#  id          :bigint           not null, primary key
#  hourly_rate :decimal(5, 2)
#  name        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
class Role < ApplicationRecord
  has_many :users
      
  validates :name, presence: true
  validates :hourly_rate, presence: true
  validates :hourly_rate, numericality: { greater_than: 0 }

  def employee_metrics
    employee_numbers = 0
    total_hours = 0
    available_hours = 0

    employees = User.where(roles_id: id)
    employees = employees.where.not(access: "manager")
    employees = employees.where.not(access: "admin")

    employees.each do |employee|
      employee_numbers += 1

      if employee.available_hours != nil
        total_hours += employee.available_hours

        # Calculates how much an employee is currently assigned
        # Then subtracts that from their total available hours to find their current availability
        current_assignments = EmployeeInProject.where(user_id: employee.id)
        total_assigned = current_assignments.sum {|assignment| assignment.assignment_hours}

        available_hours += employee.available_hours - total_assigned
      end
    end
    return employee_numbers, total_hours, available_hours
  end

  def placeholder_hours
    placeholders = PlaceholderInProject.where(role_id: id)
    sum_hours = placeholders.sum {|placeholder| placeholder.assignment_hours}
    return sum_hours
  end

end
