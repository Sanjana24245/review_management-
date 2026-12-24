class LowRatingOwnerEmailJob < ApplicationJob
  queue_as :mailers

  def perform(feedback_id)
    feedback = Feedback.find_by(id: feedback_id)
    return unless feedback && feedback.rating <= 2

    feedback.with_lock do
      return if feedback.owner_alert_sent_at.present?

      owner = feedback.business.user
      return unless owner&.email.present?

      OwnerMailer.low_rating(feedback).deliver_now
      feedback.update!(owner_alert_sent_at: Time.current)
    end
  end
end
