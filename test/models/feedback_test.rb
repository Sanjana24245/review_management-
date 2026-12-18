require "test_helper"

class FeedbackTest < ActiveSupport::TestCase
  test "valid feedback is accepted" do
    assert_predicate feedbacks(:positive_review), :valid?
  end

  test "feedback belongs to a business" do
    assert_equal businesses(:acme_studio), feedbacks(:positive_review).business
  end

  test "email is normalized" do
    feedback = feedbacks(:positive_review)
    feedback.customer_email = "  MORGAN.AVERY@example.test  "
    feedback.valid?

    assert_equal "morgan.avery@example.test", feedback.customer_email
  end

  test "invalid email is rejected" do
    feedback = feedbacks(:positive_review)
    feedback.customer_email = "not-an-email"

    refute_predicate feedback, :valid?
    assert_includes feedback.errors.attribute_names, :customer_email
  end

  test "rating must be from one through five" do
    [0, 6].each do |rating|
      feedback = feedbacks(:positive_review)
      feedback.rating = rating

      refute_predicate feedback, :valid?
      assert_includes feedback.errors.attribute_names, :rating
    end
  end

  test "marketing consent must be yes or no" do
    feedback = feedbacks(:positive_review)
    feedback.marketing_consent = nil

    refute_predicate feedback, :valid?
    assert_includes feedback.errors.attribute_names, :marketing_consent
  end

  test "only supported statuses are accepted" do
    feedback = feedbacks(:positive_review)
    feedback.status = "waiting"

    refute_predicate feedback, :valid?
    assert_includes feedback.errors.attribute_names, :status
  end

  test "comment and customer details are required" do
    feedback = feedbacks(:positive_review)
    feedback.customer_name = ""
    feedback.comment = ""

    refute_predicate feedback, :valid?
    assert_includes feedback.errors.attribute_names, :customer_name
    assert_includes feedback.errors.attribute_names, :comment
  end
end
