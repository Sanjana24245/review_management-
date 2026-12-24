require "test_helper"
require "minitest/mock"

class MailchimpSyncJobTest < ActiveSupport::TestCase
  test "passes consented feedback to Mailchimp service" do
    feedback = feedbacks(:positive_review)
    service = Minitest::Mock.new
    service.expect :sync, nil, [feedback]

    MailchimpService.stub :new, service do
      MailchimpSyncJob.perform_now(feedback.id)
    end

    assert service.verify
  end

  test "does not sync feedback without marketing consent" do
    feedback = feedbacks(:negative_review)

    MailchimpService.stub :new, -> { flunk("Mailchimp must not be called") } do
      MailchimpSyncJob.perform_now(feedback.id)
    end

    assert_equal "skipped", feedback.reload.mailchimp_sync_status
  end
end
