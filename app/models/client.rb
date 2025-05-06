# == Schema Information
#
# Table name: clients
#
#  id          :bigint           not null, primary key
#  active      :boolean          default(TRUE)
#  description :text
#  name        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
class Client < ApplicationRecord
  validates :name, presence: true

  has_many :ziipline_projects

  # Calculates the amount of billable hours a client has within a given timeframe
  def billable_hours(timeframe: 1.month.ago.midnight)
    ziipline_projects.sum { |zp| zp.billable_hours(timeframe: timeframe) }

  end
  # Calculates the value of billable hours a client has within a given timeframe
  def billable_value(timeframe: 1.month.ago.midnight)
    ziipline_projects.sum { |zp| zp.billable_value(timeframe: timeframe) }
  end
end
