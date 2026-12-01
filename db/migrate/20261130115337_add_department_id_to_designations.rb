class AddDepartmentIdToDesignations < ActiveRecord::Migration[8.1]
  def change
    add_reference :designations, :department, null: false, foreign_key: true
  end
end
