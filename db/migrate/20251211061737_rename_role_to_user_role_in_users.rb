class RenameRoleToUserRoleInUsers < ActiveRecord::Migration[8.1]
  def change
    rename_column :users, :role, :user_role
  end
end
