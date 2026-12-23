require "test_helper"

class BusinessTest < ActiveSupport::TestCase
  test "valid business is accepted" do
    user = User.create!(email: "business-owner@example.test", password: "password123", password_confirmation: "password123")
    business = user.businesses.build(name: "Northwind Books", address: "12 Main Street, Denver, CO 80202", city: "Denver", phone: "+1-303-555-0171")

    assert_predicate business, :valid?
  end

  test "name city and phone are required" do
    business = Business.new

    refute_predicate business, :valid?
    assert_includes business.errors.attribute_names, :name
    assert_includes business.errors.attribute_names, :city
    assert_includes business.errors.attribute_names, :phone
    assert_includes business.errors.attribute_names, :address
  end

  test "business fields are trimmed before validation" do
    business = Business.new(name: "  Northwind Books  ", address: "  12 Main Street  ", city: "  Denver  ", phone: "  303-555-0171  ")
    business.valid?

    assert_equal "Northwind Books", business.name
    assert_equal "Denver", business.city
    assert_equal "12 Main Street", business.address
    assert_equal "303-555-0171", business.phone
  end

  test "business has many feedback entries" do
    assert_includes businesses(:acme_studio).feedbacks, feedbacks(:positive_review)
  end

  test "business with feedback cannot be deleted" do
    business = businesses(:acme_studio)

    assert_no_difference "Business.count" do
      business.destroy
    end
    assert_predicate business.errors[:base], :any?
  end
end
