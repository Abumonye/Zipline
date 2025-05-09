# == Schema Information
#
# Table name: ziipline_projects
#
#  id               :bigint           not null, primary key
#  active           :boolean          default(TRUE)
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
FactoryBot.define do
  factory :ziipline_project do
    sequence(:project_name) { |n| "#{Faker::Company.industry} Project #{n}" }
    description { Faker::Lorem.paragraph }
    start_date { Faker::Date.between(from: 1.year.ago, to: Date.today) }
    end_date { Faker::Date.between(from: start_date, to: 1.year.from_now) }
    project_status { ["Planned", "In Progress", "Complete"].sample }
    budget_available { rand(10000..100000) }
    budget_used { rand(0..budget_available) }

    # Creates a new manager and client by default
    association :manager, factory: [:user, :manager]
    association :client

    # Optionally use existing manager and client
    trait :with_existing do
      manager { User.where(access: 'manager').sample || create(:user, :manager) }
      client { Client.all.sample || create(:client) }
    end
  end
end
