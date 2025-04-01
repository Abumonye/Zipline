# == Schema Information
#
# Table name: roles
#
#  id          :bigint           not null, primary key
#  hourly_rate :decimal(5, 2)
#  name        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
require 'rails_helper'

RSpec.describe Role, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
