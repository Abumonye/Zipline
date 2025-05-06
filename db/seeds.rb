# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: "Star Wars" }, { name: "Lord of the Rings" }])
#   Character.create(name: "Luke", movie: movies.first)
admin_role = Role.where(name: 'admin').first_or_create!(hourly_rate: 50.00)

# Create the admin user
User.where(email: 'michael@email.com').first_or_create!(
  password: 'Password1234',
  password_confirmation: 'Password1234'
)

# Update admin user with full details
User.where(email: 'michael@email.com').update!(
  roles_id: admin_role.id,
  first_name: 'Michael',
  last_name: 'Udo',
  access: 'admin',
  available_hours: 40
)

Role.where(name: 'QA', hourly_rate: 1).first_or_create!

User.where(email: 'test@email.com').first_or_create(password: 'Password1234', password_confirmation: 'Password1234')

User.where(email: 'myles.swamy5@gmail.com').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234',
    access: 'manager' 
)

User.where(email: 'imahmood-qureshi1@sheffield.ac.uk').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234'
)

User.where(email: 'test@email.com').update!(roles_id: 1, first_name: 'First2', last_name: 'Last2', access: 'user', available_hours: 40)

User.where(email: 'imahmood-qureshi1@sheffield.ac.uk').update!(roles_id: 1, first_name: 'First1', last_name: 'Last1', access: 'user', available_hours: 40)

User.where(email: 'myles.swamy5@gmail.com').update!(roles_id: 1, first_name: 'Myles', last_name: 'Swamy', access: 'user', available_hours: 40)

User.where(email: 'cbarrier1@sheffield.ac.uk').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234'
)

User.where(email: 'cbarrier1@sheffield.ac.uk').update!(roles_id: 1, first_name: 'Christian', last_name: 'Barrier', access: 'manager', available_hours: 40)

User.where(email: "test_role@placeholder.com").update!(roles_id: 1, available_hours: 10000)

# Clear existing data
Timesheet.delete_all
# Create a sample user if needed
user = User.where(email: 'myles.swamy5@gmail.com').first!
# Seed 3 months of timesheet entries
start_date = 1.year.ago.to_date
end_date = Date.today
(start_date..end_date).each do |date|
  # Only Monday to Friday
  next if date.saturday? || date.sunday?
  Timesheet.create!(
    user_id: User.where(email: 'myles.swamy5@gmail.com').first!.id,
    date: date,
    time_spent: rand(4.0..8.0).round(1) # Random hours between 4 and 8
  )
end
