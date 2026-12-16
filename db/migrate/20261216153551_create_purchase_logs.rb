class CreatePurchaseLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :purchase_logs do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :normalized_name, null: false

      t.timestamps
    end

    add_index :purchase_logs, [ :user_id, :normalized_name ]
  end
end
