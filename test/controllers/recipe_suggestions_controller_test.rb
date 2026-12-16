require "test_helper"

class RecipeSuggestionsControllerTest < ActionDispatch::IntegrationTest
  class FakeClient
    def message(**)
      { recettes: [ { titre: "Soupe express", produits_utilises: [ "Carottes" ], ingredients_en_plus: [],
                      etapes: [ "Couper", "Cuire" ], duree_minutes: 15 } ] }.to_json
    end
  end

  setup do
    @user = users(:one)
    @user.products.create!(name: "Carottes", expires_on: Date.current + 1, quantity: 1, location: "frigo")
  end

  test "exige d'être connecté" do
    post recipe_suggestions_path
    assert_redirected_to new_session_path
  end

  test "désactivé sans clé API" do
    sign_in_as @user
    with_env("ANTHROPIC_API_KEY" => nil) do
      post recipe_suggestions_path
    end
    assert_redirected_to root_path
    assert_match(/pas activées/, flash[:alert])
  end

  test "affiche les recettes proposées" do
    sign_in_as @user
    with_env("ANTHROPIC_API_KEY" => "cle-de-test") do
      with_fake_client { post recipe_suggestions_path }
    end
    assert_response :success
    assert_select "article.recipe h2", "Soupe express"
    assert_select ".recipe-warning"
  end

  test "le bouton n'apparaît qu'avec une clé API et un produit proche" do
    sign_in_as @user
    with_env("ANTHROPIC_API_KEY" => "cle-de-test") { get root_path }
    assert_select "form[action=?]", recipe_suggestions_path

    with_env("ANTHROPIC_API_KEY" => nil) { get root_path }
    assert_select "form[action=?]", recipe_suggestions_path, count: 0
  end

  private

  # Minitest 6 n'a plus `stub` : on remplace temporairement AnthropicClient.new.
  def with_fake_client
    original = AnthropicClient.method(:new)
    AnthropicClient.define_singleton_method(:new) { |*| FakeClient.new }
    yield
  ensure
    AnthropicClient.define_singleton_method(:new, original)
  end

  def with_env(vars)
    old = vars.keys.to_h { |key| [ key, ENV[key] ] }
    vars.each { |key, value| ENV[key] = value }
    yield
  ensure
    old.each { |key, value| ENV[key] = value }
  end
end
