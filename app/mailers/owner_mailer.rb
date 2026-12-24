class OwnerMailer < ApplicationMailer
  def low_rating(feedback)
    @feedback = feedback
    @business = feedback.business

    mail(
      to: @business.user.email,
      subject: "New low rating for #{@business.name}"
    )
  end
end
