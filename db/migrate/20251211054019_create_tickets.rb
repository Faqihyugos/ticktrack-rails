class CreateTickets < ActiveRecord::Migration[8.1]
  def change
    create_table :tickets do |t|
      t.references :user, null: false, foreign_key: true
      t.string :code
      t.string :title
      t.text :description
      t.integer :status
      t.integer :priority
      t.timestamp :completed_at

      t.timestamps
    end
    add_index :tickets, :code, unique: true
  end
end
