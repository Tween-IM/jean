# frozen_string_literal: true

class AddMetadataToSocialStories < ActiveRecord::Migration[8.1]
  def change
    add_column :social_stories, :metadata, :jsonb, default: {}, null: false
  end
end