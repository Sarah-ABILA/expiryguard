class User < ApplicationRecord
  has_many :products, dependent: :destroy
  has_many :shopping_items, dependent: :destroy
  has_secure_password
  has_many :sessions, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }
end
