class ShoppingItemsController < ApplicationController
  def index
    @shopping_items = Current.user.shopping_items.order(:created_at)
    @shopping_item = Current.user.shopping_items.new
  end

  def create
    Current.user.shopping_items.create(params.expect(shopping_item: [ :name ]))
    redirect_to shopping_items_path
  end

  def destroy
    Current.user.shopping_items.find(params[:id]).destroy!
    redirect_to shopping_items_path, status: :see_other
  end

  def finish_product
    product = Current.user.products.find(params[:id])
    Current.user.shopping_items.create(name: product.name)
    product.destroy!
    redirect_to products_path, notice: "#{product.name} ajouté à la liste de courses 🛒", status: :see_other
  end
end
