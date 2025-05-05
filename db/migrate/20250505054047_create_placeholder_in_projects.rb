class CreatePlaceholderInProjects < ActiveRecord::Migration[7.0]
  def change
    create_table :placeholder_in_projects do |t|
      t.belongs_to :role
      t.belongs_to :ziipline_project
      t.integer :assignment_hours

      t.timestamps
    end
  end
end
