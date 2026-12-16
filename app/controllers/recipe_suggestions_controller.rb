class RecipeSuggestionsController < ApplicationController
  # Limite le coût de l'API : 5 demandes par heure et par utilisateur.
  rate_limit to: 5, within: 1.hour, only: :create, by: -> { Current.user.id },
             with: -> { redirect_to root_path, alert: "Trop de demandes de recettes, réessaie dans une heure." }

  def create
    unless AnthropicClient.configured?
      return redirect_to root_path, alert: "Les idées recettes ne sont pas activées pour le moment."
    end

    suggester = RecipeSuggester.new(Current.user)
    @products = suggester.products
    @result = suggester.call
  end
end
