# frozen_string_literal: true

# Public-alias availability and provisioning.
#
# The owner binding is write-only: no response includes the private user id,
# and the alias record itself is never exposed by any public API.
class Api::V1::IncognitoAliasesController < Api::V1::Social::BaseController
  rate_limit action: :check, limit: 60, window: 60, key: "incognito:check::user_id"
  rate_limit action: :create, limit: 5, window: 60, key: "incognito:create::user_id"

  HANDLE_FORMAT = /\A[a-z0-9_]{4,24}\z/

  def check
    handle = normalize_handle(params[:handle])
    return render json: { available: false, reason: "invalid" } unless handle
    return render json: { available: false, reason: "private_id" } if private_handle?(handle)

    own = IncognitoAlias.find_by(user_id: @current_user.id)
    return render json: { available: true, owned: true } if own&.handle == handle

    if IncognitoAlias.where(handle: handle).where.not(user_id: @current_user.id).exists? ||
       other_user_has_handle?(handle)
      return render json: { available: false, reason: "taken" }
    end

    render json: { available: true }
  end

  def create
    handle = normalize_handle(params[:handle])
    unless handle
      return render json: {
        error: "invalid_handle",
        message: "Use 4-24 lowercase letters, numbers or underscores."
      }, status: :unprocessable_entity
    end
    if private_handle?(handle)
      return render json: {
        error: "private_id",
        message: "Choose an alias that is different from your Tween ID."
      }, status: :unprocessable_entity
    end

    record = IncognitoAlias.find_or_initialize_by(user_id: @current_user.id)
    if record.persisted?
      if record.handle != handle && handle_taken?(handle)
        return render json: {
          error: "alias_taken",
          message: "That public alias is already in use."
        }, status: :unprocessable_entity
      end
      if record.handle != handle
        record.handle = handle
        record.matrix_user_id = "@#{handle}:#{matrix_domain}"
      end
    else
      if handle_taken?(handle)
        return render json: {
          error: "alias_taken",
          message: "That public alias is already in use."
        }, status: :unprocessable_entity
      end
      record.handle = handle
      record.matrix_user_id = "@#{handle}:#{matrix_domain}"
    end

    record.display_name = display_name_for(record, params[:display_name])
    record.status = "active"
    record.save!

    provisioned = IncognitoAliasProvisioner.new(record).provision

    render json: {
      alias: record.handle,
      user_id: record.matrix_user_id,
      display_name: record.display_name,
      access_token: provisioned[:access_token],
      homeserver: provisioned[:homeserver]
    }
  rescue ActiveRecord::RecordInvalid => e
    render json: {
      error: "invalid_alias",
      message: e.record.errors.full_messages.first
    }, status: :unprocessable_entity
  rescue IncognitoAliasProvisioner::Error => e
    Rails.logger.error("[IncognitoAlias] provisioning failed: #{e.message}")
    render json: {
      error: "provisioning_failed",
      message: "Could not create the public identity. Try again."
    }, status: :bad_gateway
  end

  private

  def normalize_handle(raw)
    value = raw.to_s.strip.downcase.delete_prefix("@")
    value.match?(HANDLE_FORMAT) ? value : nil
  end

  def private_handle?(handle)
    localpart = @current_user.matrix_user_id.to_s.split(":").first.to_s.delete_prefix("@").downcase
    localpart.present? && handle == localpart
  end

  def handle_taken?(handle)
    IncognitoAlias.where(handle: handle).where.not(user_id: @current_user.id).exists? ||
      other_user_has_handle?(handle)
  end

  def other_user_has_handle?(handle)
    escaped = ActiveRecord::Base.sanitize_sql_like(handle)
    User.where(
      "LOWER(matrix_username) LIKE :username OR LOWER(matrix_user_id) LIKE :matrix_id",
      username: "#{escaped}:%",
      matrix_id: "@#{escaped}:%"
    ).exists?
  end

  def display_name_for(record, raw)
    name = raw.to_s.strip
    return record.display_name if name.empty? && record.persisted?
    return name if name.present?

    record.handle.split("_").map(&:capitalize).join(" ")
  end

  def matrix_domain
    parts = @current_user.matrix_user_id.to_s.split(":", 2)
    return parts.last if parts.length == 2

    ENV.fetch("MATRIX_DOMAIN", "tween.im")
  end
end