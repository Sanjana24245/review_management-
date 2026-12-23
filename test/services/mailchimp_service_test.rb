require "test_helper"

class MailchimpServiceTest < ActiveSupport::TestCase
  API_KEY = "test-key-us8"
  AUDIENCE_ID = "audience-123"

  setup do
    @previous_api_key = ENV["MAILCHIMP_API_KEY"]
    @previous_audience_id = ENV["MAILCHIMP_AUDIENCE_ID"]
    ENV["MAILCHIMP_API_KEY"] = API_KEY
    ENV["MAILCHIMP_AUDIENCE_ID"] = AUDIENCE_ID
    WebMock.reset!
  end

  teardown do
    ENV["MAILCHIMP_API_KEY"] = @previous_api_key
    ENV["MAILCHIMP_AUDIENCE_ID"] = @previous_audience_id
  end

  test "ping uses the key data center and returns a useful result" do
    stub_request(:get, "https://us8.api.mailchimp.com/3.0/ping")
      .to_return(status: 200, body: { health_status: "Everything's Chimpy!" }.to_json)

    result = MailchimpService.new.ping

    assert_equal "synced", result.status
    assert_requested :get, "https://us8.api.mailchimp.com/3.0/ping"
  end

  test "sync upserts consented contact without changing existing status and adds business tag" do
    feedback = feedbacks(:positive_review)
    member_hash = Digest::MD5.hexdigest(feedback.customer_email.downcase)
    stub_request(:get, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}")
      .to_return(status: 200, body: { id: AUDIENCE_ID }.to_json)
    stub_request(:put, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}/members/#{member_hash}")
      .to_return(status: 200, body: { status: "subscribed" }.to_json)
    stub_request(:post, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}/members/#{member_hash}/tags")
      .to_return(status: 204)

    result = MailchimpService.new.sync(feedback)

    assert_equal "synced", result.status
    assert_equal "synced", feedback.reload.mailchimp_sync_status
    assert_requested(:put, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}/members/#{member_hash}") do |request|
      body = JSON.parse(request.body)
      body["status_if_new"] == "subscribed" && !body.key?("status")
    end
    assert_requested(:post, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}/members/#{member_hash}/tags") do |request|
      JSON.parse(request.body).dig("tags", 0, "name") == feedback.business.name
    end
  end

  test "skips without consent and sends no request" do
    feedback = feedbacks(:negative_review)

    result = MailchimpService.new.sync(feedback)

    assert_equal "skipped", result.status
    assert_equal "skipped", feedback.reload.mailchimp_sync_status
    assert_not_requested :any, /mailchimp\.com/
  end

  test "wrong key is shown as a failure rather than raised" do
    feedback = feedbacks(:positive_review)
    stub_request(:get, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}")
      .to_return(status: 401, body: { title: "API Key Invalid" }.to_json)

    result = MailchimpService.new.sync(feedback)

    assert_equal "failed", result.status
    assert_match(/rejected the API key/i, result.message)
    assert_equal "failed", feedback.reload.mailchimp_sync_status
  end

  test "wrong audience is explained" do
    feedback = feedbacks(:positive_review)
    stub_request(:get, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}")
      .to_return(status: 404, body: { title: "Resource Not Found" }.to_json)

    result = MailchimpService.new.sync(feedback)

    assert_equal "failed", result.status
    assert_match(/could not find this audience/i, result.message)
  end

  test "rejected email gets a helpful result" do
    feedback = feedbacks(:positive_review)
    member_hash = Digest::MD5.hexdigest(feedback.customer_email.downcase)
    stub_request(:get, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}")
      .to_return(status: 200, body: { id: AUDIENCE_ID }.to_json)
    stub_request(:put, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}/members/#{member_hash}")
      .to_return(status: 400, body: { title: "Invalid Resource" }.to_json)

    result = MailchimpService.new.sync(feedback)

    assert_equal "failed", result.status
    assert_match(/rejected this email/i, result.message)
  end

  test "timeout is saved as a failure without raising" do
    feedback = feedbacks(:positive_review)
    stub_request(:get, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}").to_timeout

    result = MailchimpService.new.sync(feedback)

    assert_equal "failed", result.status
    assert_match(/timed out/i, result.message)
    assert_equal "failed", feedback.reload.mailchimp_sync_status
  end
end
