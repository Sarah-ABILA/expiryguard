# Une ligne = un produit ajouté au frigo (donc, en pratique, un achat).
# Sert à repérer les produits que l'utilisateur rachète souvent.
class PurchaseLog < ApplicationRecord
  belongs_to :user

  before_validation { self.normalized_name = self.class.normalize(name) }
  validates :name, :normalized_name, presence: true

  def self.normalize(name)
    name.to_s.downcase.squish
  end
end
