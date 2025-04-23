class AddTimestampsToTables < ActiveRecord::Migration[7.0]
  def change
    # The current timestamp thing shouldn't make a difference for us
    # since the database is practically empty, but its good practise
    add_timestamps :timesheets, null: false, default: -> { 'CURRENT_TIMESTAMP' }
    add_timestamps :employee_in_projects, null: false, default: -> { 'CURRENT_TIMESTAMP' }
    add_timestamps :internal_task_in_timesheets, null: false, default: -> { 'CURRENT_TIMESTAMP' }
  end
end
