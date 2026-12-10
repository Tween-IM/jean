# frozen_string_literal: true

# Discovery flags consumed by the Add Contact lookup endpoint.
class Api::V1::PrivacySettingsController < Api::V1::Social::BaseController
  rate_limit action: :update, limit: 20, window: 60, key: "privacy:update::user_id"

  def show
    render json: payload
  end

  def update
    changes = {}
    unless params[:discoverable_by_username].nil?
      changes[:discoverable_by_username] =
        ActiveModel::Type::Boolean.new.cast(params[:discoverable_by_username])
    end
    unless params[:discoverable_by_phone].nil?
      changes[:discoverable_by_phone] =
        ActiveModel::Type::Boolean.new.cast(params[:discoverable_by_phone])
    end
    @current_user.update!(changes) if changes.any?
    render json: payload
  end

  private

  def payload
    {
      discoverable_by_username: @current_user.discoverable_by_username?,
      discoverable_by_phone: @current_user.discoverable_by_phone?,
      approval_required: true
    }
  end
end