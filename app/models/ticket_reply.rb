class TicketReply < ApplicationRecord
  belongs_to :user
  belongs_to :ticket


  # --- Validasi ---
  validates :content, presence: true, length: { minimum: 1 }
end
