class AddClientNameToZiiplineProjects < ActiveRecord::Migration[7.0]
  def change
    add_column :ziipline_projects, :client_name, :string
  end
end
