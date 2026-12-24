class Feedback < ApplicationRecord
  STATUSES = %w[new replied closed].freeze
  MAILCHIMP_SYNC_STATUSES = %w[pending skipped synced failed].freeze

  belongs_to :business

  before_validation :normalize_customer_email

  validates :customer_name, presence: true, length: { maximum: 120 }
  validates :customer_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }, length: { maximum: 254 }
  validates :marketing_consent, inclusion: { in: [true, false] }
  validates :rating, inclusion: { in: 1..5 }
  validates :comment, presence: true, length: { maximum: 2_000 }
  validates :source, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :mailchimp_sync_status, inclusion: { in: MAILCHIMP_SYNC_STATUSES }

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }
  scope :for_business, ->(business) { where(business: business) }
  scope :with_business, -> { includes(business: { profile_photo_attachment: :blob }) }

  private

  def normalize_customer_email
    self.customer_email = customer_email.to_s.strip.downcase
  end
end
