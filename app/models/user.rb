class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :tickets, dependent: :destroy
  has_many :ticket_replies, dependent: :destroy

  enum :user_role, { user: 0, admin: 1 }

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  # --- Validasi ---
  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
end
