class CreateTicketReplies < ActiveRecord::Migration[8.1]
  def change
    create_table :ticket_replies do |t|
      t.references :ticket, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :content

      t.timestamps
    end
  end
end
