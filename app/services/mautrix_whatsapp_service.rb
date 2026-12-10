# frozen_string_literal: true

# Starts mautrix-whatsapp's phone pairing flow for one Tween user.
#
# Two deployment shapes are supported:
#   * a provisioning/admin API (`MAUTRIX_WHATSAPP_PROVISIONING_URL` and
#     `MAUTRIX_WHATSAPP_PROVISIONING_TOKEN`), or
#   * the bridge bot DM, driven with the homeserver application-service token.
#
# The phone number is never logged. Errors are deliberately generic so the
# controller cannot echo a number back into a log aggregator.
class MautrixWhatsAppService
  class Unavailable < StandardError; end
  class PairingFailed < StandardError; end

  PAIRING_CODE = /(?<![A-Z0-9])([A-Z0-9]{4})[\s-]([A-Z0-9]{4})(?![A-Z0-9])/
  CONNECTED_NOTICE = /connected|logged in|successfully linked|device linked/i

  def initialize(user)
    @user = user
  end

  def pair(phone)
    if provisioning_url.present? && provisioning_token.present?
      return provisioning_pair(phone)
    end
    if matrix_as_token.present?
      return bot_pair(phone)
    end
    raise Unavailable, "The WhatsApp bridge is not configured."
  end

  def status
    if provisioning_url.present? && provisioning_token.present?
      return provisioning_status
    end
    return bot_status if matrix_as_token.present?
    { connected: false }
  end

  private

  def provisioning_url
    ENV["MAUTRIX_WHATSAPP_PROVISIONING_URL"].to_s.strip.chomp("/")
  end

  def provisioning_token
    ENV["MAUTRIX_WHATSAPP_PROVISIONING_TOKEN"].to_s
  end

  def matrix_as_token
    ENV["MATRIX_AS_TOKEN"].to_s
  end

  def matrix_url
    ENV["MATRIX_API_URL"] || "https://core.tween.im"
  end

  def bot_id
    ENV.fetch("MAUTRIX_WHATSAPP_BOT_ID", "@whatsappbot:tween.im")
  end

  def provisioning_pair(phone)
    response = http.post("#{provisioning_url}/_matrix/provision/v3/login") do |req|
      req.headers["Authorization"] = "Bearer #{provisioning_token}"
      req.headers["Content-Type"] = "application/json"
      req.body = {
        user_id: @user.matrix_user_id,
        flow: "phone",
        phone: phone
      }.to_json
    end

    if response.status == 404 || response.status >= 500
      raise Unavailable, "The WhatsApp bridge is unavailable."
    end
    raise PairingFailed, "WhatsApp did not start a pairing session." unless response.success?

    data = parse_json(response)
    code = data["pairing_code"] || data["code"]
    if code.blank?
      raise PairingFailed, "WhatsApp did not return a pairing code."
    end
    {
      pairing_code: code.to_s,
      expires_in: (data["expires_in"] || 120).to_i.clamp(30, 300)
    }
  end

  def provisioning_status
    response = http.get("#{provisioning_url}/_matrix/provision/v3/status") do |req|
      req.headers["Authorization"] = "Bearer #{provisioning_token}"
      req.params["user_id"] = @user.matrix_user_id
    end
    return { connected: false } unless response.success?

    data = parse_json(response)
    connected = data["connected"] == true ||
                data["logged_in"] == true ||
                data["state"].to_s == "connected"
    { connected: connected }
  end

  def bot_pair(phone)
    room_id = existing_bot_room || create_bot_dm
    wait_for_bot(room_id)
    send_text(room_id, "login-phone #{phone}")
    code = poll_for_code(room_id)
    unless code
      raise PairingFailed, "WhatsApp did not return a pairing code."
    end
    { pairing_code: code, expires_in: 120 }
  end

  def bot_status
    room_id = existing_bot_room
    return { connected: false } unless room_id

    response = as_request(
      :get,
      "/_matrix/client/v3/rooms/#{CGI.escape(room_id)}/messages?dir=b&limit=1"
    )
    return { connected: false } unless response.success?

    body = latest_body(parse_json(response))
    body.match?(CONNECTED_NOTICE) ? { connected: true } : { connected: false }
  end

  def existing_bot_room
    response = as_request(
      :get,
      "/_matrix/client/v3/user/#{CGI.escape(@user.matrix_user_id)}/account_data/m.direct"
    )
    return nil unless response.success?

    Array(parse_json(response)[bot_id]).each do |room_id|
      return room_id if bot_member?(room_id)
    end
    nil
  end

  def create_bot_dm
    response = as_request(
      :post,
      "/_matrix/client/v3/createRoom",
      body: {
        invite: [bot_id],
        is_direct: true,
        preset: "trusted_private_chat"
      }
    )
    raise Unavailable, "Could not reach the WhatsApp bridge." unless response.success?

    room_id = parse_json(response)["room_id"]
    if room_id.blank?
      raise Unavailable, "Could not open a bridge conversation."
    end
    mark_direct(room_id)
    room_id
  end

  def mark_direct(room_id)
    path = "/_matrix/client/v3/user/#{CGI.escape(@user.matrix_user_id)}/account_data/m.direct"
    existing = as_request(:get, path)
    direct = existing.success? ? parse_json(existing) : {}
    direct[bot_id] = (Array(direct[bot_id]) | [room_id])
    as_request(:put, path, body: direct)
  end

  def wait_for_bot(room_id)
    deadline = Time.now + 5
    while Time.now < deadline
      return if bot_member?(room_id)
      sleep 0.4
    end
  end

  def bot_member?(room_id)
    response = as_request(
      :get,
      "/_matrix/client/v3/rooms/#{CGI.escape(room_id)}/state/m.room.member/#{CGI.escape(bot_id)}"
    )
    response.success? && parse_json(response)["membership"] == "join"
  end

  def send_text(room_id, text)
    txn_id = SecureRandom.hex(8)
    path = "/_matrix/client/v3/rooms/#{CGI.escape(room_id)}/send/m.room.message/#{txn_id}"
    response = as_request(
      :put,
      path,
      body: { msgtype: "m.text", body: text }
    )
    raise Unavailable, "Could not reach the WhatsApp bridge." unless response.success?
  end

  def poll_for_code(room_id)
    deadline = Time.now + 10
    while Time.now < deadline
      response = as_request(
        :get,
        "/_matrix/client/v3/rooms/#{CGI.escape(room_id)}/messages?dir=b&limit=20"
      )
      if response.success?
        code = extract_code(parse_json(response))
        return code if code
      end
      sleep 0.5
    end
    nil
  end

  def extract_code(data)
    Array(data["chunk"]).each do |event|
      next unless event["type"] == "m.room.message"
      match = event.dig("content", "body").to_s.match(PAIRING_CODE)
      next unless match
      candidate = "#{match[1]}-#{match[2]}"
      next if candidate.count("0-9") < 2
      return candidate
    end
    nil
  end

  def latest_body(data)
    event = Array(data["chunk"]).find { |item| item["type"] == "m.room.message" }
    event&.dig("content", "body").to_s
  end


  def as_request(method, path, body: nil)
    url = "#{matrix_url}#{path}"
    url += (url.include?("?") ? "&" : "?") + "user_id=#{CGI.escape(@user.matrix_user_id)}"
    http.run_request(
      method,
      url,
      body&.to_json,
      {
        "Authorization" => "Bearer #{matrix_as_token}",
        "Content-Type" => "application/json"
      }
    )
  end

  def http
    @http ||= MasClientService.new.send(:http_client)
  end

  def parse_json(response)
    JSON.parse(response.body)
  rescue JSON::ParserError
    {}
  end
end