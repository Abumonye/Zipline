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
class Role < ApplicationRecord
    has_many :users
    
    validates :name, presence: true
    validates :hourly_rate, presence: true
    validates :hourly_rate, numericality: { greater_than: 0 }
end
