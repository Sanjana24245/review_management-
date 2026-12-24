class FeedbacksController < ApplicationController
  before_action :authenticate_user!, only: %i[index all retry_mailchimp]
  before_action :set_owned_business, only: :index
  before_action :set_public_business, only: %i[new create]

  PER_PAGE = 10

  def index
    @businesses = [@business]
    load_feedbacks(@business.feedbacks)
  end

  def all
    @global_feedbacks = true
    @businesses = current_user.businesses.alphabetical
    feedbacks = Feedback.joins(:business).where(business_id: @businesses.select(:id))
    if params[:business_id].present?
      @business = @businesses.find_by(id: params[:business_id])
      feedbacks = feedbacks.where(business_id: @business.id) if @business
    end
    load_feedbacks(feedbacks)
    render :index
  end

  def retry_mailchimp
    feedback = Feedback.joins(:business).where(businesses: { user_id: current_user.id }).find(params[:id])
    feedback.update!(mailchimp_sync_status: "pending", mailchimp_sync_error: nil)
    MailchimpSyncJob.perform_later(feedback.id)
    redirect_to all_feedbacks_path, notice: "Mailchimp sync has been queued."
  end

  def new
    @feedback = @business.feedbacks.new(marketing_consent: false)
  end

  def create
    @feedback = @business.feedbacks.new(feedback_params)
    @feedback.status = "new"
    @feedback.source = "public_form"

    if @feedback.save
      if @feedback.marketing_consent?
        @feedback.update!(mailchimp_sync_status: "pending")
        MailchimpSyncJob.perform_later(@feedback.id)
      end
      LowRatingOwnerEmailJob.perform_later(@feedback.id) if @feedback.rating <= 2
      render :thank_you, status: :created
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_owned_business
    @business = current_user.businesses.find(params[:business_id])
  end

  def set_public_business
    @business = Business.find(params[:business_id])
  end

  def feedback_params
    params.require(:feedback).permit(
      :customer_name,
      :customer_email,
      :marketing_consent,
      :rating,
      :comment
    )
  end

  def load_feedbacks(scope)
    feedbacks = scope.with_business.newest_first
    feedbacks = feedbacks.where(rating: params[:rating].to_i) if (1..5).map(&:to_s).include?(params[:rating].to_s)
    feedbacks = feedbacks.where(status: params[:status]) if Feedback::STATUSES.include?(params[:status])

    @total_count = feedbacks.count
    @total_pages = [(@total_count.to_f / PER_PAGE).ceil, 1].max
    @page = [[params[:page].to_i, 1].max, @total_pages].min
    @feedbacks = feedbacks.limit(PER_PAGE).offset((@page - 1) * PER_PAGE)
    @filter_params = params.permit(:rating, :status, :business_id).to_h
  end
end
