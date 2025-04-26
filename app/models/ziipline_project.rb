# == Schema Information
#
# Table name: ziipline_projects
#
#  id               :bigint           not null, primary key
#  budget_available :decimal(, )
#  budget_used      :decimal(, )
#  description      :text
#  end_date         :date
#  project_name     :string
#  project_status   :string
#  start_date       :date
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  client_id        :integer
#  manager_id       :integer
#
class ZiiplineProject < ApplicationRecord
  #TODO need to link user once that table exists
  belongs_to :client, optional: true
  belongs_to :manager, class_name: "User", foreign_key: "manager_id", optional: true
  validates :project_name , presence: true
  #Planned", "In Progress" and "Complete
end
