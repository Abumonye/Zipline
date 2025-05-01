class AddManagerNameToZiiplineProjects < ActiveRecord::Migration[7.0]
  def change
    add_column :ziipline_projects, :manager_name, :string
  end
end
