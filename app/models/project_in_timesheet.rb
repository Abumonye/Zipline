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
class ProjectInTimesheet < ApplicationRecord
  belongs_to :timesheet, optional: true
  belongs_to :ziipline_project, optional: true
end
