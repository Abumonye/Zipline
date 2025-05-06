# == Schema Information
#
# Table name: internal_tasks
#
#  id         :bigint           not null, primary key
#  task_name  :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
FactoryBot.define do
  factory :internal_task do
    task_name { Faker::Verb.base }
  end
end
