# frozen_string_literal: true

# Registers the alias puppet with Synapse and returns a scoped user token.
#
# The alias never receives the private user's password or token. The two
# identities are linked only in private account data, which the Synapse
# consent module uses to block cross-identity invitations.
class IncognitoAliasProvisioner
  class Error < StandardError; end

  LINK_EVENT = "m.tween.incognito_link"

  def initialize(record)
    @record = record
    @private_user = record.user
  end

  def provision
    register_as_user
    login = login_as_alias
    access_token = login["access_token"].to_s
    if access_token.empty?
      raise Error, "Synapse did not issue a public identity token."
    end
    set_display_name
    link_accounts
    {
      access_token: access_token,
      homeserver: public_homeserver
    }
  rescue Error
    raise
  rescue StandardError => e
    Rails.logger.error("[IncognitoAlias] provisioning error: #{e.class}: #{e.message}")
    raise Error, "The public identity could not be provisioned."
  end

  private

  def as_token
    ENV["MATRIX_AS_TOKEN"].to_s
  end

  def homeserver
    ENV["MATRIX_API_URL"] || "https://core.tween.im"
  end

  def public_homeserver
    ENV["MATRIX_PUBLIC_URL"].presence || homeserver
  end

  def http
    @http ||= MasClientService.new.send(:http_client)
  end

  def register_as_user
    result = MatrixService.register_as_user(@record.matrix_user_id)
    return if result[:success]

    raise Error, "Synapse could not create the public identity."
  end

  def login_as_alias
    raise Error, "The homeserver application service is not configured." if as_token.blank?

    response = http.post("#{homeserver}/_matrix/client/v3/login") do |req|
      req.headers["Authorization"] = "Bearer #{as_token}"
      req.headers["Content-Type"] = "application/json"
      req.body = {
        type: "m.login.application_service",
        user: @record.matrix_user_id,
        identifier: {
          type: "m.id.user",
          user: @record.matrix_user_id
        },
        initial_device_display_name: "Tween Public Alias"
      }.to_json
    end
    unless response.success?
      raise Error, "Synapse did not issue a public identity token."
    end
    JSON.parse(response.body)
  rescue JSON::ParserError
    raise Error, "Synapse returned an unreadable token response."
  end

  def set_display_name
    name = @record.display_name.presence || @record.handle
    response = http.put(
      "#{homeserver}/_matrix/client/v3/profile/#{CGI.escape(@record.matrix_user_id)}/displayname"
    ) do |req|
      req.params["user_id"] = @record.matrix_user_id
      req.headers["Authorization"] = "Bearer #{as_token}"
      req.headers["Content-Type"] = "application/json"
      req.body = { displayname: name }.to_json
    end
    unless response.success?
      Rails.logger.warn("[IncognitoAlias] display name update failed: #{response.status}")
    end
  end

  def link_accounts
    set_link(
      @record.matrix_user_id,
      { linked_user_id: @private_user.matrix_user_id, alias: @record.handle }
    )
    set_link(
      @private_user.matrix_user_id,
      { linked_user_id: @record.matrix_user_id }
    )
  end

  def set_link(user_id, content)
    response = http.put(
      "#{homeserver}/_matrix/client/v3/user/#{CGI.escape(user_id)}/account_data/#{CGI.escape(LINK_EVENT)}"
    ) do |req|
      req.params["user_id"] = user_id
      req.headers["Authorization"] = "Bearer #{as_token}"
      req.headers["Content-Type"] = "application/json"
      req.body = content.to_json
    end
    unless response.success?
      Rails.logger.warn("[IncognitoAlias] link update failed: #{response.status}")
    end
  end
end