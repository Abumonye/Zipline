# == Schema Information
#
# Table name: timesheets
#
#  id         :bigint           not null, primary key
#  date       :date
#  time_spent :float
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint
#
# Indexes
#
#  index_timesheets_on_user_id  (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (user_id => users.id)
#
class Timesheet < ApplicationRecord
    belongs_to :user
end
