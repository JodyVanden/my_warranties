class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.string :name, null: false
      t.string :category
      t.string :manufacturer
      t.decimal :price, precision: 10, scale: 2
      t.date :purchase_date, null: false
      t.date :warranty_expires_on
      t.integer :warranty_duration_months
      t.string :store
      t.string :serial_number
      t.boolean :is_archived, default: false, null: false
      t.text :notes
      t.references :household, null: false, foreign_key: true

      t.timestamps
    end
    
    add_index :items, [:household_id, :name]
    add_index :items, :category
    add_index :items, :warranty_expires_on
    add_index :items, :is_archived
  end
end
