# frozen_string_literal: true

class AddMetadataToSocialPosts < ActiveRecord::Migration[8.1]
  def change
    add_column :social_posts, :metadata, :jsonb, default: {}, null: false
  end
end