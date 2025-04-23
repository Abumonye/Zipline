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
FactoryBot.define do
  factory :internal_task_in_timesheet do
    
  end
end
