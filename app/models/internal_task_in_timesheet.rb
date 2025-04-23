# == Schema Information
#
# Table name: internal_task_in_timesheets
#
#  id               :bigint           not null, primary key
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  internal_task_id :integer
#  timesheet_id     :integer
#
class InternalTaskInTimesheet < ApplicationRecord
  belongs_to :internal_task
  belongs_to :timesheet
end
