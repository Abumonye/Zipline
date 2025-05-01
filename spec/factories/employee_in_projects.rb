# == Schema Information
#
# Table name: employee_in_projects
#
#  id                  :bigint           not null, primary key
#  assignment_hours    :integer
#  assignment_level    :string
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  user_id             :bigint
#  ziipline_project_id :bigint
#
# Indexes
#
#  index_employee_in_projects_on_user_id              (user_id)
#  index_employee_in_projects_on_ziipline_project_id  (ziipline_project_id)
#
# Foreign Keys
#
#  fk_rails_...  (ziipline_project_id => ziipline_projects.id)
#
FactoryBot.define do
  factory :employee_in_project do
    association :ziipline_project
    association :user
  end
end
