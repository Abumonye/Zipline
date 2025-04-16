# == Schema Information
#
# Table name: internal_task_in_timesheets
#
#  id               :bigint           not null, primary key
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  internal_task_id :bigint
#  timesheet_id     :bigint
#
# Indexes
#
#  index_internal_task_in_timesheets_on_internal_task_id  (internal_task_id)
#  index_internal_task_in_timesheets_on_timesheet_id      (timesheet_id)
#
require 'rails_helper'

RSpec.describe InternalTaskInTimesheet, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
