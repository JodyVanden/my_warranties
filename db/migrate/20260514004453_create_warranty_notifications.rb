class CreateWarrantyNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :warranty_notifications do |t|
      t.references :item, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :days_before_expiry, null: false
      t.datetime :sent_at, null: false

      t.timestamps
    end
    
    add_index :warranty_notifications, [:item_id, :user_id, :days_before_expiry], 
              unique: true, name: 'index_warranty_notifications_uniqueness'
  end
end
