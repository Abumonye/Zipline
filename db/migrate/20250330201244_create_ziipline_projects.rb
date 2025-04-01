class CreateZiiplineProjects < ActiveRecord::Migration[7.0]
  def change
    create_table :ziipline_projects do |t|
      t.string :project_name
      t.text :description
      t.date :start_date
      t.date :end_date
      t.integer :project_status
      t.decimal :budget_available
      t.decimal :budget_used
      t.integer :manager_id
      t.integer :client_id

      t.timestamps
    end
  end
end
