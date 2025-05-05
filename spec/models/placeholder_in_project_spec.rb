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
require 'rails_helper'

RSpec.describe PlaceholderInProject, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
