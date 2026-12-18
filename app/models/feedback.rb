class Feedback < ApplicationRecord
  STATUSES = %w[new replied closed].freeze

  belongs_to :business

  before_validation :normalize_customer_email

  validates :customer_name, presence: true, length: { maximum: 120 }
  validates :customer_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }, length: { maximum: 254 }
  validates :marketing_consent, inclusion: { in: [true, false] }
  validates :rating, inclusion: { in: 1..5 }
  validates :comment, presence: true, length: { maximum: 2_000 }
  validates :status, inclusion: { in: STATUSES }

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }
  scope :for_business, ->(business) { where(business: business) }

  private

  def normalize_customer_email
    self.customer_email = customer_email.to_s.strip.downcase
  end
end
