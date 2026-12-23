class BusinessesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_business, only: %i[show edit update destroy remove_gallery_photo]

  def index
    @businesses = current_user.businesses.with_feedback_count.alphabetical
  end

  def show
  end

  def new
    @business = current_user.businesses.build
  end

  def create
    @business = current_user.businesses.build(business_params)

    if @business.save
      redirect_to @business, notice: "Business created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @business.update(business_params)
      redirect_to @business, notice: "Business updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @business.destroy
      redirect_to businesses_path, notice: "Business deleted."
    else
      redirect_to @business, alert: @business.errors.full_messages.to_sentence
    end
  end

  def remove_gallery_photo
    photo = @business.gallery_photos.find(params[:id])
    photo.purge
    redirect_to edit_business_path(@business), notice: "Gallery photo removed."
  end

  private

  def set_business
    @business = current_user.businesses.find(params[:id])
  end

  def business_params
    params.require(:business).permit(:name, :address, :city, :phone, :profile_photo, gallery_photos: [])
  end
end
