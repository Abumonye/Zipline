# == Schema Information
#
# Table name: timesheets
#
#  id         :bigint           not null, primary key
#  date       :date
#  time_spent :float
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  user_id    :bigint
#
class Timesheet < ApplicationRecord
  belongs_to :user
  has_one :internal_task_in_timesheet, dependent: :destroy
  has_one :internal_task, through: :internal_task_in_timesheet
  has_one :project_in_timesheet, dependent: :destroy
  has_one :ziipline_project, through: :project_in_timesheet
  accepts_nested_attributes_for :internal_task_in_timesheet, :allow_destroy => true
  accepts_nested_attributes_for :project_in_timesheet, :allow_destroy => true

  #TODO need to account for user
  def self.total_per_day(date, user)
    timesheets = Timesheet.where(date: date, user: user)
    timesheets.sum(:time_spent)
  end

  #TODO need to account for user
  def self.total_per_week(monday, user)
    sum = 0
    for i in 0..4 do
      sum += total_per_day(monday + i, user)
    end
    sum
  end

  #TODO need to account for user
  #Go through each timesheet, check its value. add name to hash, 
  def self.total_per_project_per_week(monday, user)

    per_project = Hash.new

    timesheets = Timesheet.where(user: user)
    timesheets = timesheets.where(date: monday..(monday+4))
    timesheets.each do |t|
      #TODO once back in main remove the inter_task_in_timesheet since you can access with the through keyword
      if (t.internal_task_in_timesheet.present?) && (t.internal_task_in_timesheet.internal_task != nil)
        if per_project[t.internal_task_in_timesheet.internal_task.task_name].present?
          per_project[t.internal_task_in_timesheet.internal_task.task_name] = per_project[t.internal_task_in_timesheet.internal_task.task_name] + t.time_spent
        else
          per_project[t.internal_task_in_timesheet.internal_task.task_name] = t.time_spent
        end
      elsif (t.project_in_timesheet.present?) && (t.project_in_timesheet.ziipline_project != nil)
        #TODO likewise remove the project in ...
        if per_project[t.project_in_timesheet.ziipline_project.project_name].present?
          per_project[t.project_in_timesheet.ziipline_project.project_name] = per_project[t.project_in_timesheet.ziipline_project.project_name] + t.time_spent
        else
          per_project[t.project_in_timesheet.ziipline_project.project_name] = t.time_spent
        end
      end
    end

    per_project

  end
end
