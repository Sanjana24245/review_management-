class Business < ApplicationRecord
  has_many :feedbacks, dependent: :restrict_with_error

  before_validation :normalize_fields

  validates :name, presence: true, length: { maximum: 120 }
  validates :city, presence: true, length: { maximum: 100 }
  validates :phone, presence: true, length: { minimum: 7, maximum: 25 }

  scope :alphabetical, -> { order(:name) }

  private

  def normalize_fields
    self.name = name.to_s.strip
    self.city = city.to_s.strip
    self.phone = phone.to_s.strip
  end
end
