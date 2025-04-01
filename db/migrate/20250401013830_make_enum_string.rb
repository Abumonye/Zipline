class MakeEnumString < ActiveRecord::Migration[7.0]
  def change
    change_column :ziipline_projects, :project_status, :string
  end
end
