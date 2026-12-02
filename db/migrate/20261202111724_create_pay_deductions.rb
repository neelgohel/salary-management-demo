class CreatePayDeductions < ActiveRecord::Migration[8.1]
  def change
    create_table :pay_deductions do |t|
      t.string :name, null: false
      t.string :calculation_type, null: false
      t.float :value, null: false
      t.references :country, null: false, foreign_key: true

      t.timestamps
    end
  end
end
