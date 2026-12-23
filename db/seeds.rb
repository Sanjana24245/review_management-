owner = User.first
abort "Create an account in the app before loading sample businesses." unless owner

businesses = [
  { name: "Northstar Coffee", address: "410 West 2nd Street, Austin, TX 78701", city: "Austin", phone: "+1-512-555-0101" },
  { name: "Juniper Books", address: "82 Northwest 23rd Avenue, Portland, OR 97210", city: "Portland", phone: "+1-503-555-0102" },
  { name: "Harbor Bicycle Co.", address: "1501 Pike Place, Seattle, WA 98101", city: "Seattle", phone: "+1-206-555-0103" },
  { name: "Maple Street Dental", address: "730 Maple Street, Denver, CO 80220", city: "Denver", phone: "+1-303-555-0104" },
  { name: "Brightside Pet Care", address: "265 West Main Street, Madison, WI 53703", city: "Madison", phone: "+1-608-555-0105" }
]

business_records = businesses.map do |attributes|
  business = owner.businesses.find_or_initialize_by(name: attributes[:name])
  business.update!(attributes)
  business
end

first_names = %w[Alex Bailey Casey Devon Emerson Finley Gray Harper Jordan Kai]
last_names = %w[Avery Brooks Carter Diaz Ellis Foster Green Hayes Irwin James]
comments = [
  "The team was welcoming and helpful.",
  "Everything went smoothly from start to finish.",
  "The service was good, but the wait was longer than expected.",
  "I appreciated the clear communication.",
  "The final result met my expectations.",
  "I had trouble getting an update about my appointment.",
  "Friendly staff and a comfortable experience.",
  "The process could be easier to understand.",
  "Great value and attentive service.",
  "I would like a faster response next time."
]

Feedback.where(business: business_records, customer_email: (1..50).map { |number| "customer#{number}@example.test" }).delete_all
50.times do |index|
  business = business_records[index % business_records.length]
  customer_name = "#{first_names[index % first_names.length]} #{last_names[(index * 3) % last_names.length]}"

  business.feedbacks.create!(
    customer_name: customer_name,
    customer_email: "customer#{index + 1}@example.test",
    marketing_consent: index.even?,
    rating: (index % 5) + 1,
    comment: comments[index % comments.length],
    status: Feedback::STATUSES[index % Feedback::STATUSES.length]
  )
end

puts "Created sample businesses and feedback for #{owner.email}."
