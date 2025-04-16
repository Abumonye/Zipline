class RenameProjectFieldToZiiplineProject < ActiveRecord::Migration[7.0]
  def change
    rename_column :employee_in_projects, :project_id, :ziipline_project_id
  end
end
