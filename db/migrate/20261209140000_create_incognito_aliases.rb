# frozen_string_literal: true

class CreateIncognitoAliases < ActiveRecord::Migration[8.1]
  def change
    create_table :incognito_aliases do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.string :handle, null: false
      t.string :matrix_user_id, null: false
      t.string :display_name
      t.string :status, null: false, default: "active"
      t.timestamps
    end
    add_index :incognito_aliases, :handle, unique: true
    add_index :incognito_aliases, :matrix_user_id, unique: true
  end
end