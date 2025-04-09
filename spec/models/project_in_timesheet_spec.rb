# == Schema Information
#
# Table name: project_in_timesheets
#
#  id                  :bigint           not null, primary key
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  timesheet_id        :bigint
#  ziipline_project_id :bigint
#
# Indexes
#
#  index_project_in_timesheets_on_timesheet_id         (timesheet_id)
#  index_project_in_timesheets_on_ziipline_project_id  (ziipline_project_id)
#
require 'rails_helper'

RSpec.describe ProjectInTimesheet, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
