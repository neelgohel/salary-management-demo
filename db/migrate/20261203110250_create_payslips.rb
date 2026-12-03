class CreatePayslips < ActiveRecord::Migration[8.1]
  def change
    create_table :payslips do |t|
      t.references :employee, null: false, foreign_key: true
      t.date :from_date, null: false
      t.date :to_date, null: false
      t.float :lop_days, null: false, default: 0

      t.timestamps
    end
  end
end
