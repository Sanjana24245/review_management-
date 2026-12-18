businesses = [
  { name: "Northstar Coffee", city: "Austin", phone: "+1-512-555-0101" },
  { name: "Juniper Books", city: "Portland", phone: "+1-503-555-0102" },
  { name: "Harbor Bicycle Co.", city: "Seattle", phone: "+1-206-555-0103" },
  { name: "Maple Street Dental", city: "Denver", phone: "+1-303-555-0104" },
  { name: "Brightside Pet Care", city: "Madison", phone: "+1-608-555-0105" }
]

Feedback.delete_all
Business.delete_all

business_records = businesses.map { |attributes| Business.create!(attributes) }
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
statuses = Feedback::STATUSES

50.times do |index|
  business = business_records[index % business_records.length]
  customer_name = "#{first_names[index % first_names.length]} #{last_names[(index * 3) % last_names.length]}"

  Feedback.create!(
    business: business,
    customer_name: customer_name,
    customer_email: "customer#{index + 1}@example.test",
    marketing_consent: index.even?,
    rating: (index % 5) + 1,
    comment: comments[index % comments.length],
    status: statuses[index % statuses.length]
  )
end

puts "Created #{Business.count} businesses and #{Feedback.count} sample feedback entries."
