class AddIsFullAdminToEmployees < ActiveRecord::Migration[8.1]
  def change
    add_column :employees, :is_full_admin, :boolean, default: false
  end
end
