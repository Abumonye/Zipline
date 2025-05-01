# == Schema Information
#
# Table name: ziipline_projects
#
#  id               :bigint           not null, primary key
#  budget_available :decimal(, )
#  budget_used      :decimal(, )
#  client_name      :string
#  description      :text
#  end_date         :date
#  manager_name     :string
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

  # New association for assigned employees
  has_many :employee_in_projects, inverse_of: :ziipline_project, dependent: :destroy
  accepts_nested_attributes_for :employee_in_projects, allow_destroy: true

  #Validations
  validates :project_name , presence: true
  #Planned", "In Progress" and "Complete
end
