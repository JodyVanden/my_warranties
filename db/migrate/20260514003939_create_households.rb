class CreateHouseholds < ActiveRecord::Migration[8.1]
  def change
    create_table :households do |t|
      t.string :name, null: false
      t.string :invite_token
      t.datetime :invite_token_expires_at
      t.jsonb :reminder_thresholds, default: [30, 7, 1]

      t.timestamps
    end
    add_index :households, :invite_token, unique: true
  end
end
