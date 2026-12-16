require "test_helper"

class HabitualProductsTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @user.products.destroy_all
    @user.shopping_items.destroy_all
    @user.purchase_logs.destroy_all
  end

  def log(name, times, at: Time.current)
    times.times { @user.purchase_logs.create!(name: name, created_at: at) }
  end

  def suggestions = HabitualProducts.new(@user).suggestions

  test "propose un produit acheté au moins 3 fois et absent du frigo" do
    log("Lait", 3)
    assert_equal [ "Lait" ], suggestions.map(&:name)
  end

  test "ne propose pas un produit acheté moins de 3 fois" do
    log("Lait", 2)
    assert_empty suggestions
  end

  test "ne propose pas un produit déjà au frigo, quelle que soit la casse" do
    log("Lait", 3)
    @user.products.create!(name: "  lait ", expires_on: Date.current + 5, quantity: 1, location: "frigo")
    assert_empty suggestions
  end

  test "ne propose pas un produit déjà sur la liste de courses" do
    log("Lait", 3)
    @user.shopping_items.create!(name: "LAIT")
    assert_empty suggestions
  end

  test "ignore les achats trop anciens" do
    log("Lait", 3, at: 200.days.ago)
    assert_empty suggestions
  end

  test "regroupe les variantes d'écriture et trie par fréquence" do
    log("Beurre", 3)
    @user.purchase_logs.create!(name: "oeufs")
    @user.purchase_logs.create!(name: "Oeufs ")
    @user.purchase_logs.create!(name: "OEUFS")
    @user.purchase_logs.create!(name: "Oeufs")
    result = suggestions
    assert_equal %w[Oeufs Beurre], result.map(&:name)
    assert_equal [ 4, 3 ], result.map(&:count)
  end

  test "ne mélange pas les utilisateurs" do
    users(:two).purchase_logs.create!(name: "Lait")
    users(:two).purchase_logs.create!(name: "Lait")
    users(:two).purchase_logs.create!(name: "Lait")
    assert_empty suggestions
  end

  test "limite le nombre de suggestions" do
    10.times { |i| log("Produit #{i}", 3) }
    assert_equal HabitualProducts::MAX_SUGGESTIONS, suggestions.size
  end

  test "créer un produit enregistre un achat" do
    assert_difference -> { @user.purchase_logs.count }, 1 do
      @user.products.create!(name: "Yaourt", expires_on: Date.current + 5, quantity: 1, location: "frigo")
    end
    assert_equal "yaourt", @user.purchase_logs.last.normalized_name
  end

  test "la liste de courses refuse les doublons et les noms vides" do
    assert @user.add_to_shopping_list("Pain")
    assert_nil @user.add_to_shopping_list(" pain ")
    assert_nil @user.add_to_shopping_list("   ")
    assert_equal 1, @user.shopping_items.count
  end
end
