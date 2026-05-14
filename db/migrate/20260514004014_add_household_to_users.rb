class AddHouseholdToUsers < ActiveRecord::Migration[8.1]
  def change
    add_reference :users, :household, null: false, foreign_key: true
    add_column :users, :invited_by_user_id, :integer
    add_column :users, :name, :string, null: false
    add_index :users, :invited_by_user_id
  end
end
