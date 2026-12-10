# frozen_string_literal: true

# phone_e164 is written by the identity service when a number is verified and
# claimed. Lookups never consult phone-contact hashes: those prove a number
# appears in someone's address book, not that they own it.
class AddContactDiscoveryToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :phone_e164, :string
    add_column :users, :discoverable_by_phone, :boolean, default: false, null: false
    add_column :users, :discoverable_by_username, :boolean, default: true, null: false
    add_index :users, :phone_e164, unique: true, where: "phone_e164 IS NOT NULL"
  end
end