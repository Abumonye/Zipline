# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  access                 :string           default("employee")
#  active                 :boolean          default(TRUE)
#  available_hours        :integer
#  current_sign_in_at     :datetime
#  current_sign_in_ip     :string
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  first_name             :string
#  last_name              :string
#  last_sign_in_at        :datetime
#  last_sign_in_ip        :string
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  sign_in_count          :integer          default(0), not null
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  roles_id               :bigint
#
# Indexes
#
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#  index_users_on_roles_id              (roles_id)
#
# Foreign Keys
#
#  fk_rails_...  (roles_id => roles.id)
#
FactoryBot.define do
#   factory :user do
#     sequence(:email) { |n| "user#{n}@example.com" }
#     password { 'Password1234' }
#     password_confirmation { password }
#     first_name { "first" }
#     last_name { "last" }
#     available_hours { 20 }

#     trait :manager do
#       access { 'manager' }
#     end

#     trait :admin do
#       access { 'admin' }
#     end

#   end

  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    password { 'Password1234' }
    password_confirmation { password }
    first_name { Faker::Name.first_name }
    last_name { Faker::Name.last_name }
    available_hours { 20 }
    access { 'user' }
    association :role, factory: :role, strategy: :build

    # Add transient attribute to control project assignment
    # The idea is that the other roles don't get assigned to projects
    # (And manager is assigned a bit differently through project.manager)
    transient do
      skip_default_projects { false }
    end

    # after(:create) do |user, evaluator|
    #   unless evaluator.skip_default_projects
    #     user.ziipline_projects << (ZiiplineProject.all.sample || create(:ziipline_project))
    #   end
    # end

    trait :manager do
      access { 'manager' }
      skip_default_projects { true }
      association :role, factory: [:role, :manager], strategy: :build
      available_hours { rand(30..50) }
    end

    trait :finance do
      access { 'finance' }
      skip_default_projects { true }
      association :role, factory: [:role, :finance], strategy: :build
      available_hours { rand(30..50) }
    end

    trait :admin do
      access { 'admin' }
      skip_default_projects { true }
      association :role, factory: [:role, :admin], strategy: :build
      available_hours { 10..30 }
    end
  end
end
