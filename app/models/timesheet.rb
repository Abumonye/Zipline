# == Schema Information
#
# Table name: timesheets
#
#  id         :bigint           not null, primary key
#  date       :date
#  time_spent :float
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class Timesheet < ApplicationRecord
end
