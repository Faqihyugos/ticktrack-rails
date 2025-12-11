class Ticket < ApplicationRecord
  belongs_to :user

  # Sebuah tiket memiliki banyak balasan
  has_many :ticket_replies, dependent: :destroy

  # --- Enum untuk Status dan Priority ---
  # Pastikan kolom 'status' dan 'priority' di database bertipe INTEGER
  enum :status, { open: 0, onprogress: 1, resolved: 2, rejected: 3 }
  enum :priority, { low: 0, medium: 1, high: 2 }

  # --- Validasi ---
  validates :code, presence: true, uniqueness: true
  validates :title, presence: true
  validates :description, presence: true
  validates :status, presence: true
  validates :priority, presence: true
end
