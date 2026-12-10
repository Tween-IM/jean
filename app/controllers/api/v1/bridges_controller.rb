# frozen_string_literal: true

# Orchestrates the mautrix-whatsapp bridge for the signed-in Tween user.
#
# The app never receives bridge credentials. Pairing codes and connection
# state are the only values that cross this boundary.
class Api::V1::BridgesController < Api::V1::Social::BaseController
  rate_limit action: :pair_whatsapp, limit: 5, window: 60, key: "bridges:whatsapp:pair::user_id"
  rate_limit action: :whatsapp_status, limit: 30, window: 60, key: "bridges:whatsapp:status::user_id"

  PHONE_FORMAT = /\A\+[1-9]\d{7,14}\z/

  def pair_whatsapp
    phone = normalize_phone(params[:phone])
    unless phone
      return render json: {
        error: "invalid_phone",
        message: "Enter a valid WhatsApp phone number."
      }, status: :unprocessable_entity
    end

    pairing = MautrixWhatsAppService.new(@current_user).pair(phone)
    render json: pairing
  rescue MautrixWhatsAppService::Unavailable => e
    render json: { error: "bridge_unavailable", message: e.message },
           status: :service_unavailable
  rescue MautrixWhatsAppService::PairingFailed => e
    render json: { error: "pairing_failed", message: e.message },
           status: :unprocessable_entity
  rescue StandardError => e
    Rails.logger.error("[WhatsAppBridge] pair failed: #{e.class}: #{e.message}")
    render json: {
      error: "bridge_error",
      message: "Could not start WhatsApp pairing. Try again."
    }, status: :bad_gateway
  end

  def whatsapp_status
    render json: MautrixWhatsAppService.new(@current_user).status
  rescue StandardError => e
    Rails.logger.warn("[WhatsAppBridge] status failed: #{e.class}: #{e.message}")
    render json: { connected: false }
  end

  private

  def normalize_phone(raw)
    value = raw.to_s.gsub(/[^\d+]/, "")
    value.match?(PHONE_FORMAT) ? value : nil
  end
end