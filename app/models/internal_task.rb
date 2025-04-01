# == Schema Information
#
# Table name: internal_tasks
#
#  id         :bigint           not null, primary key
#  task_name  :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class InternalTask < ApplicationRecord
  validates :task_name, presence: true
end
