# == Schema Information
#
# Table name: roles
#
#  id          :bigint           not null, primary key
#  hourly_rate :decimal(10, 2)
#  role_name   :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
class Role < ApplicationRecord
  validates :hourly_rate, numericality: { greater_than: 0 }
  validates :role_name, presence: true
end
