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
#  project_status   :integer
#  start_date       :date
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  client_id        :integer
#  manager_id       :integer
#
class ZiiplineProject < ApplicationRecord
  #TODO need to link user once that table exists
  belongs_to :client
end
