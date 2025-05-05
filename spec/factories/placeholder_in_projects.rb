# == Schema Information
#
# Table name: placeholder_in_projects
#
#  id                  :bigint           not null, primary key
#  assignment_hours    :integer
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  role_id             :bigint
#  ziipline_project_id :bigint
#
# Indexes
#
#  index_placeholder_in_projects_on_role_id              (role_id)
#  index_placeholder_in_projects_on_ziipline_project_id  (ziipline_project_id)
#
FactoryBot.define do
  factory :placeholder_in_project do
    association :ziipline_project
    association :role
    assignment_hours { 2 }
  end
end
