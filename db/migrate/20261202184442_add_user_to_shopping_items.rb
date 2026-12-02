class AddUserToShoppingItems < ActiveRecord::Migration[8.1]
  def change
    add_reference :shopping_items, :user, null: true, foreign_key: true
  end
end
