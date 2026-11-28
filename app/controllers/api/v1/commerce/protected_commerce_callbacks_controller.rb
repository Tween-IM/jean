# frozen_string_literal: true

# Consumes Tween Pay's transactional-outbox callbacks for protected payments.
#
# - Signature is verified with a shared HMAC secret (constant-time compare).
# - Delivery is idempotent: receipts are recorded by event_id before applying.
# - Applies authoritative Tween Pay state to the CommerceOrder and publishes
#   Matrix events. Never uses a Matrix event as proof of a financial result.
class Api::V1::Commerce::ProtectedCommerceCallbacksController < Api::V1::Commerce::BaseController
  skip_before_action :authenticate_tep_token

  before_action :verify_signature
  before_action :dedupe_event

  def tween_pay
    event_type = params[:event_type].to_s
    data = params[:data].is_a?(ActionController::Parameters) ? params[:data].to_unsafe_h : {}
    data = (data || {}).deep_symbolize_keys

    # notification.dispatch doesn't need an order — handle immediately
    if event_type == "notification.dispatch"
      handle_notification_dispatch(data)
      return head :ok
    end

    payment_id = data[:protected_payment_id] || params[:protected_payment_id]
    order = ::CommerceOrder.find_by(protected_payment_id: payment_id)

    unless order
      Rails.logger.warn "[ProtectedCommerceCallback] no order for protected payment #{payment_id} (#{event_type})"
      return head :ok
    end

    apply_event!(order, event_type, data)
    head :ok
  end

  private

  def apply_event!(order, event_type, data)
    case event_type
    when "notification.dispatch"
      handle_notification_dispatch(data)
    when "protected_payment.funded"
      order.update!(status: "paid", protection_status: "active")
      publish_payment_event(order, "m.tween.commerce.payment.funded", data)
    when "protected_payment.release_scheduled"
      order.update!(metadata: order.metadata.merge("release_at" => data[:release_at]))
    when "protected_payment.top_up"
      order.update!(metadata: order.metadata.merge("last_top_up_at" => Time.current.iso8601))
    when "protected_payment.cancelled"
      order.update!(status: "cancelled", protection_status: "void",
                    metadata: order.metadata.merge("cancelled_reason" => "unfunded_expiry"))
      publish_payment_event(order, "m.tween.commerce.payment.cancelled", data)
    when "protected_payment.released"
      order.update!(status: "fulfilled", protection_status: "completed",
                    metadata: order.metadata.merge("released_at" => Time.current.iso8601))

      # Record the wallet credit as a payout for history tracking.
      seller_proceeds = data[:seller_proceeds_cents] || order.subtotal_cents
      if seller_proceeds > 0
        merchant = order.commerce_merchant
        merchant.commerce_payouts.create!(
          amount_cents: seller_proceeds,
          currency: order.currency,
          payout_method: "protected_release",
          status: "completed",
          order_id: order.order_id,
          completed_at: Time.current,
          metadata: {
            protected_payment_id: order.protected_payment_id,
            gross_amount_cents: order.total_cents,
            commission_cents: order.total_cents - seller_proceeds
          }
        )
      end

      CommerceNotifier.payment_releasing(order)
      publish_payment_event(order, "m.tween.commerce.payment.released", data)
    when "protected_payment.refunded"
      if data[:total_refunded_cents].to_i >= order.total_cents
        order.update!(status: "refunded", protection_status: "completed")
      else
        order.update!(status: "partially_refunded")
      end

      # Record refund as a reversal payout — use actual refunded amount, not order total
      refunded_amount = data[:total_refunded_cents].to_i
      if refunded_amount > 0
        merchant = order.commerce_merchant
        merchant.commerce_payouts.create!(
          amount_cents: refunded_amount,
          currency: order.currency,
          payout_method: "refund",
          status: "completed",
          order_id: order.order_id,
          completed_at: Time.current,
          metadata: {
            protected_payment_id: order.protected_payment_id,
            reason: data[:reason] || "buyer_refund"
          }
        )
      end

      CommerceNotifier.payment_refunded(order)
      publish_payment_event(order, "m.tween.commerce.payment.refunded", data)
    when "protected_payment.disputed"
      order.update!(metadata: order.metadata.merge("disputed_at" => Time.current.iso8601))
      CommerceNotifier.dispute_opened(order)
      publish_payment_event(order, "m.tween.commerce.dispute.opened", data)
    when "protected_payment.resolved"
      order.update!(protection_status: "completed")
    end
  rescue ActiveRecord::RecordInvalid => e
    Rails.logger.error "[ProtectedCommerceCallback] failed to apply #{event_type} to #{order.order_id}: #{e.message}"
  end

  def publish_payment_event(order, event_type, data)
    conversation = ::CommerceConversation.find_by(conversation_id: order.metadata["conversation_id"])
    MatrixEventService.publish_protected_payment_event(
      event_type,
      protected_payment_id: order.protected_payment_id,
      order_id: order.order_id,
      status: data[:status] || order.protection_status,
      currency: order.currency,
      gross_amount_cents: data[:gross_amount_cents] || order.total_cents,
      released_amount_cents: data[:released_amount_cents] || 0,
      refunded_amount_cents: data[:refunded_amount_cents] || 0,
      room_id: conversation&.matrix_room_id
    )
  end

  def handle_notification_dispatch(data)
    user_id = data[:user_id]
    return head :ok if user_id.blank?

    delivered = NotificationDispatcher.notify(
      user_id: user_id,
      source: (data[:source] || 'tweenpay').to_sym,
      notification_type: data[:notification_type] || 'system',
      title: data[:title] || 'Notification',
      body: data[:body] || '',
      deep_link: data[:deep_link],
      metadata: (data[:metadata] || {}).deep_symbolize_keys
    )

    if delivered
      Rails.logger.info "[ProtectedCommerceCallback] Notification dispatched to #{user_id}"
    else
      Rails.logger.warn "[ProtectedCommerceCallback] Notification dispatch incomplete for #{user_id}"
    end
  rescue StandardError => e
    Rails.logger.error "[ProtectedCommerceCallback] Notification dispatch failed: #{e.message}"
  end

  def verify_signature
    secret = ENV.fetch("JEAN_CALLBACK_SECRET", "")
    return render_invalid_signature unless secret.present?

    signature = request.headers["X-Tween-Signature"]
    return render_invalid_signature if signature.blank?

    body = request.body.read
    request.body.rewind
    expected = "sha256=" + OpenSSL::HMAC.hexdigest(OpenSSL::Digest.new("sha256"), secret, body)
    return if ActiveSupport::SecurityUtils.secure_compare(signature, expected)

    render_invalid_signature
  end

  def render_invalid_signature
    render json: { error: "unauthorized", message: "Invalid signature" }, status: :unauthorized
  end

  def dedupe_event
    event_id = params[:event_id] || request.headers["X-Tween-Event-ID"]
    return render json: { error: "missing_event_id" }, status: :bad_request if event_id.blank?

    @receipt = ::CommerceProtectedPaymentCallback.record!(
      event_id: event_id,
      event_type: params[:event_type].to_s,
      protected_payment_id: params.dig(:data, :protected_payment_id),
      payload: request.raw_post
    )
  end
end
