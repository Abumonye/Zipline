# == Schema Information
#
# Table name: internal_tasks
#
#  id         :bigint           not null, primary key
#  task_name  :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
require 'rails_helper'

RSpec.describe InternalTask, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
