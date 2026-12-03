class CreateEmployeeDesignations < ActiveRecord::Migration[8.1]
  def change
    create_table :employee_designations do |t|
      t.references :employee, null: false, foreign_key: true
      t.references :designation, null: false, foreign_key: true
      t.float :ctc, null: false
      t.boolean :is_current, null: false, default: false
      t.date :from_date
      t.date :to_date

      t.timestamps
    end
    add_index :employee_designations, [:employee_id, :designation_id, :from_date, :to_date], unique: true
  end
end
