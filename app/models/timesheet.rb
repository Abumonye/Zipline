# == Schema Information
#
# Table name: timesheets
#
#  id         :bigint           not null, primary key
#  date       :date
#  day        :date
#  time_spent :float
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer
#
class Timesheet < ApplicationRecord
  belongs_to :user
  has_one :internal_task_in_timesheet, dependent: :destroy
  has_one :internal_task, through: :internal_task_in_timesheet
  has_one :project_in_timesheet, dependent: :destroy
  has_one :ziipline_project, through: :project_in_timesheet
  accepts_nested_attributes_for :internal_task_in_timesheet, :allow_destroy => true
  accepts_nested_attributes_for :project_in_timesheet, :allow_destroy => true
end
