class HomeController < ApplicationController
  def index
    @businesses = Business.includes(:feedbacks).alphabetical
    @recent_feedback = Feedback.includes(:business).newest_first.limit(6)
    @feedback_count = Feedback.count
    @average_rating = Feedback.average(:rating)&.round(1) || 0
  end
end
