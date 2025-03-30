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
FactoryBot.define do
  factory :ziipline_project do
    project_name { "MyString" }
    description { "MyText" }
    start_date { "2025-03-30" }
    end_date { "2025-03-30" }
    project_status { 1 }
    budget_available { "9.99" }
    budget_used { "9.99" }
    manager_id { 1 }
    client_id { 1 }
  end
end
