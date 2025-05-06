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
class PlaceholderInProject < ApplicationRecord
  belongs_to :ziipline_project
  belongs_to :role

  validates :role_id, :assignment_hours, :ziipline_project_id, presence: true

end
