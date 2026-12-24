require "test_helper"

class MailchimpSyncJobTest < ActiveSupport::TestCase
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

  test "syncs consented feedback through the background job" do
    feedback = feedbacks(:positive_review)
    member_hash = Digest::MD5.hexdigest(feedback.customer_email.downcase)

    stub_request(:get, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}")
      .to_return(status: 200, body: { id: AUDIENCE_ID }.to_json)
    stub_request(:put, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}/members/#{member_hash}")
      .to_return(status: 200, body: { status: "subscribed" }.to_json)
    stub_request(:post, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}/members/#{member_hash}/tags")
      .to_return(status: 204)

    MailchimpSyncJob.perform_now(feedback.id)

    assert_equal "synced", feedback.reload.mailchimp_sync_status
    assert_requested :put, "https://us8.api.mailchimp.com/3.0/lists/#{AUDIENCE_ID}/members/#{member_hash}"
  end

  test "skips feedback without marketing consent" do
    feedback = feedbacks(:negative_review)

    MailchimpSyncJob.perform_now(feedback.id)

    assert_equal "skipped", feedback.reload.mailchimp_sync_status
    assert_not_requested :any, /mailchimp\.com/
  end
end