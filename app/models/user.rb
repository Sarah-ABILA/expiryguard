class User < ApplicationRecord
  has_many :products, dependent: :destroy
  has_many :shopping_items, dependent: :destroy
  has_many :purchase_logs, dependent: :destroy
  has_secure_password
  validates :email_address, presence: true, uniqueness: true
  validates :password, length: { minimum: 8 }, allow_nil: true
  has_many :sessions, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  # Ajoute un article à la liste de courses, sauf s'il y est déjà.
  # Renvoie l'article ajouté, ou nil si c'était un doublon ou un nom vide.
  def add_to_shopping_list(name)
    normalized = PurchaseLog.normalize(name)
    return if normalized.blank?
    return if shopping_items.any? { |item| PurchaseLog.normalize(item.name) == normalized }

    shopping_items.create(name: name.to_s.squish)
  end
end
