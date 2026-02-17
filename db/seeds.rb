# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end


# db/seeds.rb

puts "Cleaning database..."

Task.delete_all
User.delete_all

puts "Creating users..."

admin = User.create!(
  name: "Admin User",
  email: "admin@example.com",
  password: "password123",
  role: :admin
)

user1 = User.create!(
  name: "John Doe",
  email: "john@example.com",
  password: "password123",
  role: :user
)

user2 = User.create!(
  name: "Jane Smith",
  email: "jane@example.com",
  password: "password123",
  role: :user
)

user3 = User.create!(
  name: "Mike Ross",
  email: "mike@example.com",
  password: "password123",
  role: :user
)

puts "Generating tokens..."

# If you are storing auth_token in DB
[admin, user1, user2, user3].each do |user|
  token = JsonWebToken.encode(user_id: user.id)
  user.update!(auth_token: token)
end

puts "Creating tasks..."

def create_tasks_for(user)
  5.times do |i|
    Task.create!(
      title: "Task #{i + 1} for #{user.name}",
      description: "Sample task description",
      status: i.even? ? :pending : :completed,
      due_date: i.even? ? 2.days.from_now : 2.days.ago,
      user: user
    )
  end
end

create_tasks_for(user1)
create_tasks_for(user2)
create_tasks_for(user3)

puts "Seeding completed successfully!"

puts "--------------------------------"
puts "Admin login:"
puts "Email: admin@example.com"
puts "Password: password123"
puts "--------------------------------"
puts "User login:"
puts "Email: john@example.com"
puts "Password: password123"
puts "--------------------------------"
