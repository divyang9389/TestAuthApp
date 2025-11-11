class CreateUsers < ActiveRecord::Migration[7.2]
  def change
    create_table :users do |t|
      t.string :user_id
      t.string :password
      t.string :nickname
      t.text :comment

      t.timestamps
    end
  end
end
