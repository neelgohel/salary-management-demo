class CreateEmployeeCtcs < ActiveRecord::Migration[8.1]
  def change
    create_table :employee_ctcs do |t|
      t.references :employee, null: false, foreign_key: true
      t.references :designation, null: false, foreign_key: true
      t.float :ctc, null: false
      t.boolean :is_current, null: false, default: false

      t.timestamps
    end
  end
end
