require "test_helper"

class DayTwoWorkflowTest < ActionDispatch::IntegrationTest
  test "public review directory is available without signing in" do
    get public_reviews_path

    assert_response :success
    assert_select "h1", "Choose a business to review"
    assert_select "a[href='#{public_feedback_path(businesses(:acme_studio))}']", text: /Write a review/
  end

  test "a user cannot open another user's business by changing the URL" do
    owner = User.create!(email: "owner@example.test", password: "password123", password_confirmation: "password123")
    other_user = User.create!(email: "other@example.test", password: "password123", password_confirmation: "password123")
    business = owner.businesses.create!(name: "Owner Business", address: "1 Congress Avenue, Austin, TX", city: "Austin", phone: "512-555-0199")
    sign_in other_user

    get business_path(business)

    assert_response :not_found
  end

  test "public feedback can be submitted without login and consent defaults to false" do
    business = businesses(:acme_studio)

    assert_difference("Feedback.count", 1) do
      post public_feedback_path(business), params: {
        feedback: {
          customer_name: "Casey Example",
          customer_email: "casey@example.test",
          rating: "4",
          comment: "A very good experience."
        }
      }
    end

    submitted = Feedback.order(:created_at, :id).last
    assert_response :created
    assert_equal false, submitted.marketing_consent
    assert_equal "new", submitted.status
  end

  test "feedback filters restrict results by rating and status" do
    user = User.create!(email: "reviewer@example.test", password: "password123", password_confirmation: "password123")
    business = user.businesses.create!(name: "My Business", address: "2 Congress Avenue, Austin, TX", city: "Austin", phone: "512-555-0100")
    business.feedbacks.create!(customer_name: "Five Star", customer_email: "five@example.test", marketing_consent: false, rating: 5, comment: "Excellent!", status: "new")
    business.feedbacks.create!(customer_name: "Two Star", customer_email: "two@example.test", marketing_consent: false, rating: 2, comment: "Could improve.", status: "replied")
    sign_in user

    get business_feedbacks_path(business, rating: 5, status: "new")

    assert_response :success
    assert_select "strong", "Five Star"
    assert_select "strong", { text: "Two Star", count: 0 }
  end

  test "feedback tab shows all reviews belonging to the signed-in user" do
    user = User.create!(email: "owner-feedback@example.test", password: "password123", password_confirmation: "password123")
    business = user.businesses.create!(name: "Feedback Cafe", address: "3 Main Street, Austin, TX", city: "Austin", phone: "512-555-0100")
    business.feedbacks.create!(customer_name: "Review Person", customer_email: "review@example.test", marketing_consent: false, rating: 5, comment: "Lovely place", status: "new")
    sign_in user

    get all_feedbacks_path

    assert_response :success
    assert_select "h1", "Feedback"
    assert_select ".review-business-name", text: "Feedback Cafe"
  end

  test "owner feedback page shows a wrong Mailchimp key failure without crashing" do
    old_key = ENV["MAILCHIMP_API_KEY"]
    old_audience = ENV["MAILCHIMP_AUDIENCE_ID"]
    ENV["MAILCHIMP_API_KEY"] = "invalid-test-key-us8"
    ENV["MAILCHIMP_AUDIENCE_ID"] = "audience-123"
    user = User.create!(email: "mailchimp-owner@example.test", password: "password123", password_confirmation: "password123")
    business = user.businesses.create!(name: "Mailchimp Cafe", address: "4 Main Street, Austin, TX", city: "Austin", phone: "512-555-0101")
    feedback = business.feedbacks.create!(customer_name: "Test Contact", customer_email: "test-contact@example.test", marketing_consent: true, rating: 5, comment: "Good visit", status: "new")
    stub_request(:get, "https://us8.api.mailchimp.com/3.0/lists/audience-123").to_return(status: 401, body: { title: "API Key Invalid" }.to_json)
    MailchimpService.new.sync(feedback)
    sign_in user

    get all_feedbacks_path

    assert_response :success
    assert_select ".mailchimp-failed", /Mailchimp: Failed/
    assert_match(/rejected the API key/i, response.body)
  ensure
    ENV["MAILCHIMP_API_KEY"] = old_key
    ENV["MAILCHIMP_AUDIENCE_ID"] = old_audience
  end
end
