require "test_helper"

class ShoppingItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @user.products.destroy_all
    @user.shopping_items.destroy_all
    @user.purchase_logs.destroy_all
    sign_in_as @user
  end

  test "exige d'être connecté" do
    sign_out
    get shopping_items_path
    assert_redirected_to new_session_path
  end

  test "affiche les produits habituels manquants" do
    3.times { @user.purchase_logs.create!(name: "Lait") }
    get shopping_items_path
    assert_response :success
    assert_select ".habitual button", text: "+ Lait"
  end

  test "n'affiche pas la section sans habitude" do
    get shopping_items_path
    assert_select ".habitual", count: 0
  end

  test "ajouter une suggestion la met sur la liste, et elle disparaît des suggestions" do
    3.times { @user.purchase_logs.create!(name: "Lait") }
    assert_difference -> { @user.shopping_items.count }, 1 do
      post shopping_items_path, params: { shopping_item: { name: "Lait" } }
    end
    follow_redirect!
    assert_select ".habitual", count: 0
  end

  test "pas de doublon quand on ajoute deux fois le même article" do
    post shopping_items_path, params: { shopping_item: { name: "Pain" } }
    post shopping_items_path, params: { shopping_item: { name: "pain" } }
    assert_equal 1, @user.shopping_items.count
  end

  test "retirer le dernier exemplaire d'un produit l'ajoute à la liste sans doublon" do
    @user.shopping_items.create!(name: "Yaourt")
    product = @user.products.create!(name: "yaourt", expires_on: Date.current + 3, quantity: 1, location: "frigo")
    post decrement_product_path(product)
    assert_equal 1, @user.shopping_items.count
    assert_not Product.exists?(product.id)
  end
end
