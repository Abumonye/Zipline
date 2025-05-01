# == Schema Information
#
# Table name: timesheets
#
#  id         :bigint           not null, primary key
#  date       :date
#  time_spent :float
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer
#
class Timesheet < ApplicationRecord
  belongs_to :user
  has_one :internal_task_in_timesheet, dependent: :destroy
  has_one :project_in_timesheet, dependent: :destroy
  accepts_nested_attributes_for :internal_task_in_timesheet, :allow_destroy => true
  accepts_nested_attributes_for :project_in_timesheet, :allow_destroy => true
end
