class AddActiveToZiiplineProjects < ActiveRecord::Migration[7.0]
  def change
    add_column :ziipline_projects, :active, :boolean, default: true
  end
end
