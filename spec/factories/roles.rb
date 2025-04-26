# == Schema Information
#
# Table name: roles
#
#  id          :bigint           not null, primary key
#  hourly_rate :decimal(5, 2)
#  name        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
FactoryBot.define do
  factory :role do
    # Random role, name will just be `Role n`
    sequence(:name) { |n| "Role #{n}" }
    hourly_rate { rand(10.0..50.0).round(2) }

    # Specific roles
    trait :admin do
      name { 'Admin' }
      hourly_rate { 50.00 }
    end

    trait :manager do
      name { 'Manager' }
      hourly_rate { 35.50 }
    end

    trait :architect do
      name { 'Architect' }
      hourly_rate { 25.00 }
    end

    trait :intern do
      name { 'Intern' }
      hourly_rate { 15.75 }
    end
  end
end
