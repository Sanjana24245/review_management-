require "digest"
require "json"
require "net/http"
require "uri"

class MailchimpService
  Result = Struct.new(:status, :message, keyword_init: true)
  API_ROOT = "/3.0".freeze

  def ping
    return failure("Set MAILCHIMP_API_KEY to an active key ending in its Mailchimp data-center code, such as -us8.") unless configured_key && data_center

    response = request(:get, "/ping")
    return success("Mailchimp connection is working.") if response.is_a?(Net::HTTPSuccess) && JSON.parse(response.body)["health_status"].present?

    failure(message_for(response))
  rescue Net::OpenTimeout, Net::ReadTimeout, SocketError, IOError
    failure("Mailchimp timed out or could not be reached. Check your connection and try again.")
  rescue JSON::ParserError
    failure("Mailchimp returned an unreadable response. Try again.")
  end

  def sync(feedback)
    return persist(feedback, "skipped", "Customer did not consent to marketing email.") unless feedback.marketing_consent?

    return persist(feedback, "failed", "Set a valid MAILCHIMP_API_KEY and MAILCHIMP_AUDIENCE_ID before syncing.") unless configured_key && data_center && configured_audience

    audience_response = request(:get, "/lists/#{escape(configured_audience)}")
    return persist(feedback, "failed", message_for(audience_response, stage: :audience)) unless audience_response.is_a?(Net::HTTPSuccess)

    member_hash = Digest::MD5.hexdigest(feedback.customer_email.to_s.strip.downcase)
    member_path = "/lists/#{escape(configured_audience)}/members/#{member_hash}"
    member_response = request(:put, member_path, {
      email_address: feedback.customer_email.to_s.strip.downcase,
      status_if_new: "subscribed"
    })
    return persist(feedback, "failed", message_for(member_response, stage: :member)) unless member_response.is_a?(Net::HTTPSuccess)

    tag_response = request(:post, "#{member_path}/tags", {
      tags: [{ name: feedback.business.name, status: "active" }]
    })
    return persist(feedback, "failed", message_for(tag_response, stage: :tag)) unless tag_response.is_a?(Net::HTTPSuccess) || tag_response.code.to_i == 204

    persist(feedback, "synced", "Contact synced to Mailchimp with the #{feedback.business.name} tag.", synced_at: Time.current)
  rescue Net::OpenTimeout, Net::ReadTimeout, SocketError, IOError
    persist(feedback, "failed", "Mailchimp timed out or could not be reached. Try again.")
  rescue StandardError => error
    Rails.logger.warn("Mailchimp sync failed: #{error.class}")
    persist(feedback, "failed", "Mailchimp sync failed unexpectedly. Try again.")
  end

  private

  def configured_key
    ENV["MAILCHIMP_API_KEY"].presence
  end

  def configured_audience
    ENV["MAILCHIMP_AUDIENCE_ID"].presence
  end

  def data_center
    configured_key.to_s[/-(us\d+)\z/, 1]
  end

  def request(method, path, body = nil)
    raise ArgumentError, "API key must include its data-center suffix." unless data_center

    uri = URI("https://#{data_center}.api.mailchimp.com#{API_ROOT}#{path}")
    http_request = { get: Net::HTTP::Get, put: Net::HTTP::Put, post: Net::HTTP::Post }.fetch(method).new(uri)
    http_request.basic_auth("review_desk", configured_key)
    http_request["Content-Type"] = "application/json"
    http_request.body = JSON.generate(body) if body
    Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 10) do |http|
      http.request(http_request)
    end
  end

  def message_for(response, stage: nil)
    case response.code.to_i
    when 401, 403
      "Mailchimp rejected the API key. Check that it is active and copied correctly."
    when 404
      stage == :audience ? "Mailchimp could not find this audience. Check MAILCHIMP_AUDIENCE_ID." : "Mailchimp could not find the audience contact. Check the audience and try again."
    when 400
      stage == :member ? "Mailchimp rejected this email or contact data. Check the address and audience fields." : "Mailchimp rejected the request. Check the audience settings and try again."
    else
      "Mailchimp returned an error (HTTP #{response.code}). Try again later."
    end
  end

  def persist(feedback, status, message, synced_at: nil)
    feedback.update!(mailchimp_sync_status: status, mailchimp_sync_error: status == "failed" ? message : nil, mailchimp_synced_at: synced_at)
    Result.new(status: status, message: message)
  end

  def success(message)
    Result.new(status: "synced", message: message)
  end

  def failure(message)
    Result.new(status: "failed", message: message)
  end

  def escape(value)
    URI.encode_www_form_component(value.to_s)
  end
end
