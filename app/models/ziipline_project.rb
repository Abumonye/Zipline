# == Schema Information
#
# Table name: ziipline_projects
#
#  id               :bigint           not null, primary key
#  active           :boolean          default(TRUE)
#  budget_available :decimal(, )
#  budget_used      :decimal(, )
#  client_name      :string
#  description      :text
#  end_date         :date
#  manager_name     :string
#  project_name     :string
#  project_status   :string
#  start_date       :date
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  client_id        :integer
#  manager_id       :integer
#
class ZiiplineProject < ApplicationRecord
  belongs_to :client, optional: true

  # New association for assigned employees
  has_many :employee_in_projects, inverse_of: :ziipline_project, dependent: :destroy
  accepts_nested_attributes_for :employee_in_projects, allow_destroy: true


  belongs_to :manager, class_name: "User", foreign_key: "manager_id", optional: true

  #Validations
  validates :project_name , presence: true

  validates :budget_available, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :budget_used, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  validate :budget_used_cannot_exceed_available

  has_many :project_in_timesheets
  has_many :timesheets, through: :project_in_timesheets
  #Planned", "In Progress" and "Complete

  # Calculates the amount of billable hours this project has within a given timeframe
  def billable_hours(timeframe: 1.month.ago.midnight)
    timesheets
      .where('date >= ?', timeframe)
      .sum(:time_spent)
  end

  # Calculates the value of billable hours this project has within a given timeframe
  def billable_value(timeframe: 1.month.ago.midnight)
    timesheets
      .where('date >= ?', timeframe)
      .sum { |t| t.time_spent * t.user.hourly_rate }
  end

  # Calculates billable hours for a specific role on this project
  def billable_hours_by_role(role, timeframe: 1.month.ago.midnight)
    timesheets
      .joins(:user)
      .where(users: { role: role })
      .where('date >= ?', timeframe)
      .sum(:time_spent)
  end

  # Calculates billable hours for a specific role on this project
  def billable_value_by_role(role, timeframe: 1.month.ago.midnight)
    timesheets
      .joins(:user)
      .where(users: { role: role })
      .where('date >= ?', timeframe)
      .sum { |t| t.time_spent * t.user.hourly_rate }
  end

  private

  def budget_used_cannot_exceed_available
    if budget_available.present? && budget_used.present? && budget_used > budget_available
      errors.add(:budget_used, "cannot be greater than budget available")
    end
  end
end
