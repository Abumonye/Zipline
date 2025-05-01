# == Schema Information
#
# Table name: timesheets
#
#  id         :bigint           not null, primary key
#  date       :date
#  day        :date
#  time_spent :float
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :integer
#
FactoryBot.define do
  factory :timesheet do
    date { Date.current }
    time_spent { rand(0.25..12.0).round(2) }
    association :user
    association :internal_task

    # You can explicitly set a project
    transient do
      ziipline_project { nil }
    end

    after(:create) do |timesheet, evaluator|
      project = evaluator.ziipline_project || 
                timesheet.user.ziipline_projects.sample || 
                create(:ziipline_project, users: [timesheet.user])
      timesheet.ziipline_project = project
    end
  end
end
