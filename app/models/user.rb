class User < ApplicationRecord
  has_many :products, dependent: :destroy
  has_many :shopping_items, dependent: :destroy
  has_secure_password
  validates :email_address, presence: true, uniqueness: true
  validates :password, length: { minimum: 8 }, allow_nil: true
  has_many :sessions, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }
end
