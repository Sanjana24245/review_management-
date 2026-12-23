class AddAddressToBusinesses < ActiveRecord::Migration[7.2]
  def up
    add_column :businesses, :address, :text, null: false, default: ""
    execute "UPDATE businesses SET address = city WHERE address = ''"
    change_column_default :businesses, :address, from: "", to: nil
  end

  def down
    remove_column :businesses, :address
  end
end
