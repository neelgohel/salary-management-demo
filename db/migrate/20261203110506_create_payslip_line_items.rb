class CreatePayslipLineItems < ActiveRecord::Migration[8.1]
  def change
    create_table :payslip_line_items do |t|
      t.references :payslip, null: false, foreign_key: true
      t.float :amount, null: false
      t.references :line_item, polymorphic: true, null: false

      t.timestamps
    end
  end
end
