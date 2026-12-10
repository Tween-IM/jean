# frozen_string_literal: true

# A public puppet identity owned by exactly one private Tween user.
# The owning user id is never exposed by the aliases API.
class IncognitoAlias < ApplicationRecord
  HANDLE_FORMAT = /\A[a-z0-9_]{4,24}\z/

  belongs_to :user

  before_validation :normalize_handle

  validates :handle,
            presence: true,
            format: { with: HANDLE_FORMAT },
            uniqueness: { case_sensitive: false }
  validates :matrix_user_id, presence: true, uniqueness: true
  validates :user_id, uniqueness: true
  validates :status, inclusion: { in: %w[active disabled] }

  private

  def normalize_handle
    self.handle = handle.to_s.strip.downcase.delete_prefix("@")
  end
end