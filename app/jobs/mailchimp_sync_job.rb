class MailchimpSyncJob < ApplicationJob
  queue_as :default

  def perform(feedback_id)
    feedback = Feedback.find_by(id: feedback_id)
    return unless feedback&.marketing_consent?

    MailchimpService.new.sync(feedback)
  end
end
