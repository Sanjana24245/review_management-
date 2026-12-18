class CreateBusinesses < ActiveRecord::Migration[7.2]
  def change
    create_table :businesses do |t|
      t.string :name, null: false
      t.string :city, null: false
      t.string :phone, null: false

      t.timestamps
    end

    add_index :businesses, :name
    add_index :businesses, :city
  end
end
