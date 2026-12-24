require "test_helper"

class LowRatingOwnerEmailJobTest < ActiveSupport::TestCase
  setup do
    @owner = User.create!(email: "owner@example.test", password: "password123")
    @business = businesses(:river_cafe)
    @business.update!(user: @owner)
    @feedback = feedbacks(:negative_review)
    ActionMailer::Base.deliveries.clear
  end

  test "emails the owner once even when the job runs twice" do
    LowRatingOwnerEmailJob.perform_now(@feedback.id)
    LowRatingOwnerEmailJob.perform_now(@feedback.id)

    assert_equal 1, ActionMailer::Base.deliveries.size
    assert @feedback.reload.owner_alert_sent_at.present?
    assert_equal @owner.email, ActionMailer::Base.deliveries.first.to.first
  end
end
