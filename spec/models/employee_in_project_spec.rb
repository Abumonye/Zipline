# == Schema Information
#
# Table name: employee_in_projects
#
#  id                  :bigint           not null, primary key
#  assignment_level    :string
#  employee_name       :string
#  role_on_project     :string
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  ziipline_project_id :bigint           not null
#
# Indexes
#
#  index_employee_in_projects_on_ziipline_project_id  (ziipline_project_id)
#
# Foreign Keys
#
#  fk_rails_...  (ziipline_project_id => ziipline_projects.id)
#
require 'rails_helper'

RSpec.describe EmployeeInProject, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
