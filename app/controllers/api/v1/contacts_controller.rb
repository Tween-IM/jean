# frozen_string_literal: true

require "timeout"

# Zero-leak contact discovery for the Add Contact screen.
#
# Every negative outcome (unknown address, discovery disabled, blocked in
# either direction) renders the same 404 body and the same response timing.
# The client must never be able to tell those cases apart.
class Api::V1::ContactsController < Api::V1::Social::BaseController
  rate_limit action: :lookup, limit: 10, window: 60, key: "contacts:lookup::user_id::ip"

  RESPONSE_BUDGET_SECONDS = 0.30
  PHONE_FORMAT = /\A\+[1-9]\d{7,14}\z/
  USER_ID_FORMAT = /\A@[a-z0-9._=\-]+:[a-z0-9.\-]+\z/

  def lookup
    started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    medium = params[:medium].to_s
    address = params[:address].to_s

    user = resolve_user(medium, address)
    if user && discovery_enabled?(user, medium) && !blocked_between?(@current_user, user)
      render json: { found: true, user: profile_json(user) }
    else
      render json: { found: false }, status: :not_found
    end
  ensure
    pad_response(started_at)
  end

  private

  def resolve_user(medium, address)
    case medium
    when "phone"
      # phone_e164 mirrors a verified number, so a contact-book hash can
      # never be mistaken for ownership.
      phone = normalize_phone(address)
      phone && User.find_by(phone_e164: phone)
    when "username"
      user_id = normalize_user_id(address)
      return nil unless user_id

      User.find_by("LOWER(matrix_user_id) = :id", id: user_id) ||
        User.find_by("LOWER(matrix_username) = :username", username: user_id.delete_prefix("@"))
    end
  end

  def discovery_enabled?(user, medium)
    case medium
    when "phone" then user.discoverable_by_phone?
    when "username" then user.discoverable_by_username?
    else false
    end
  end

  def profile_json(user)
    profile = SocialCreatorProfile.find_by(user_id: user.matrix_user_id)
    localpart = user.matrix_user_id.to_s.split(":").first.to_s.delete_prefix("@")
    display_name = profile&.display_name.presence || localpart

    {
      user_id: user.matrix_user_id,
      display_name: display_name,
      avatar_url: profile&.avatar_url
    }
  end

  def normalize_phone(raw)
    value = raw.gsub(/[^+\d]/, "")
    value.match?(PHONE_FORMAT) ? value : nil
  end

  def normalize_user_id(raw)
    value = raw.strip.downcase
    return nil if value.empty? || value.length > 255

    domain = ENV.fetch("MATRIX_DOMAIN", "tween.im")
    value = "@#{value}" unless value.start_with?("@")
    value = "#{value}:#{domain}" unless value.include?(":")
    value.match?(USER_ID_FORMAT) ? value : nil
  end

  # Rejection in Matrix is a local account-data list. Ask the homeserver for
  # both sides with the application-service token. If the lookup itself fails
  # we fail closed: a network error must not reveal an account.
  def blocked_between?(current_user, candidate)
    return true if current_user.nil? || candidate.nil?
    return true if current_user.matrix_user_id == candidate.matrix_user_id

    ignored = Timeout.timeout(0.25) do
      ignored_users(current_user.matrix_user_id) +
        ignored_users(candidate.matrix_user_id)
    end
    ignored.include?(candidate.matrix_user_id) ||
      ignored.include?(current_user.matrix_user_id)
  rescue StandardError => e
    Rails.logger.warn("[ContactsLookup] block check failed: #{e.class}: #{e.message}")
    true
  end

  def ignored_users(matrix_user_id)
    mas_client = MasClientService.new
    token = MatrixService.get_as_access_token(mas_client)
    raise "no application-service token" if token.blank?

    base = ENV["MATRIX_API_URL"] || "https://core.tween.im"
    response = mas_client.send(:http_client).get(
      "#{base}/_matrix/client/v3/user/#{CGI.escape(matrix_user_id)}/account_data/m.ignored_user_list",
      params: { user_id: matrix_user_id }
    ) do |req|
      req.headers["Authorization"] = "Bearer #{token}"
    end
    return [] if response.status == 404
    raise "homeserver responded #{response.status}" unless response.success?

    body = JSON.parse(response.body)
    (body["ignored_users"] || {}).keys
  rescue StandardError => e
    Rails.logger.warn("[ContactsLookup] ignored users fetch failed: #{e.class}: #{e.message}")
    raise
  end

  # Keep the positive and negative paths indistinguishable by wall clock.
  def pad_response(started_at)
    return unless started_at

    elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at
    remaining = RESPONSE_BUDGET_SECONDS - elapsed
    sleep(remaining) if remaining.positive?
  end
end