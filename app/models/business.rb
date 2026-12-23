class Business < ApplicationRecord
  belongs_to :user, optional: true
  has_many :feedbacks, dependent: :restrict_with_error
  has_one_attached :profile_photo
  has_many_attached :gallery_photos

  before_validation :normalize_fields

  validates :name, presence: true, length: { maximum: 120 }
  validates :address, presence: true, length: { maximum: 500 }
  validates :city, presence: true, length: { maximum: 100 }
  validates :phone, presence: true, length: { minimum: 7, maximum: 25 }
  validates :user, presence: true, on: :create
  validate :validate_business_photos

  scope :alphabetical, -> { order(:name) }
  scope :with_feedback_count, -> {
    left_joins(:feedbacks)
      .select("businesses.*, COUNT(feedbacks.id) AS feedback_count")
      .group("businesses.id")
  }

  private

  def normalize_fields
    self.name = name.to_s.strip
    self.city = city.to_s.strip
    self.phone = phone.to_s.strip
    self.address = address.to_s.strip
  end

  def validate_business_photos
    photo_attachments = []
    photo_attachments << profile_photo if profile_photo.attached?
    photo_attachments.concat(gallery_photos_attachments)

    if gallery_photos_attachments.size > 8
      errors.add(:gallery_photos, "can include up to 8 photos")
    end

    photo_attachments.each do |attachment|
      blob = attachment.respond_to?(:blob) ? attachment.blob : attachment
      unless %w[image/jpeg image/png image/webp].include?(blob.content_type)
        errors.add(:base, "Business photos must be JPG, PNG, or WebP images")
      end
      if blob.byte_size > 10.megabytes
        errors.add(:base, "Each business photo must be 10 MB or smaller")
      end
    end
  end
end
