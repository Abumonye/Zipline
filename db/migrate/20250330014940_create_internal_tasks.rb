class CreateInternalTasks < ActiveRecord::Migration[7.0]
  def change
    create_table :internal_tasks do |t|
      t.string :task_name

      t.timestamps
    end
  end
end
