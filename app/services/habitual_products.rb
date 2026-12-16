# Propose de racheter les produits que l'utilisateur ajoute souvent à son frigo,
# quand il n'y en a plus au frigo ni sur la liste de courses.
class HabitualProducts
  MIN_PURCHASES = 3
  WINDOW = 120.days
  MAX_SUGGESTIONS = 8

  Suggestion = Struct.new(:name, :count, keyword_init: true)

  def initialize(user, today: Time.current)
    @user = user
    @today = today
  end

  def suggestions
    in_fridge = @user.products.pluck(:name).map { |name| PurchaseLog.normalize(name) }
    on_list = @user.shopping_items.pluck(:name).map { |name| PurchaseLog.normalize(name) }
    skipped = in_fridge + on_list

    logs = @user.purchase_logs.where(created_at: (@today - WINDOW)..@today).order(:created_at).to_a

    logs.group_by(&:normalized_name)
        .reject { |normalized, group| group.size < MIN_PURCHASES || skipped.include?(normalized) }
        .map { |_normalized, group| Suggestion.new(name: group.last.name, count: group.size) }
        .sort_by { |suggestion| [ -suggestion.count, suggestion.name.downcase ] }
        .first(MAX_SUGGESTIONS)
  end
end
