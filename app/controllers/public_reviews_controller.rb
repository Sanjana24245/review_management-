class PublicReviewsController < ApplicationController
  def index
    @businesses = Business.with_attached_profile_photo.with_attached_gallery_photos.alphabetical
  end
end
