class EmplyeeInProjectJoinTable < ActiveRecord::Migration[7.0]
  def change
    create_table :employee_in_project do |t|
      t.belongs_to :user
      t.belongs_to :project
      t.string :assignment_level
    end
  end
end
