class CreateDesignations < ActiveRecord::Migration[8.1]
  def change
    create_table :designations do |t|
      t.string :title, null: false

      t.timestamps
    end
    add_index :designations, :title, unique: true
  end
end
