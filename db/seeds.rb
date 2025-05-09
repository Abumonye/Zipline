# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: "Star Wars" }, { name: "Lord of the Rings" }])
#   Character.create(name: "Luke", movie: movies.first)

Role.where(name: 'QA', hourly_rate: 10).first_or_create!
Role.where(name: 'Developer', hourly_rate: 15).first_or_create!

User.where(email: 'imahmood-qureshi1@sheffield.ac.uk').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234',
    access: "employee",
    first_name: "Ibrahim",
    last_name: "Mahmood-Qureshi",
    available_hours: 40,
    roles_id: 1
)

User.where(email: 'employee1@test.com').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234',
    access: "employee",
    first_name: "Employee1",
    last_name: "Surname",
    available_hours: 40,
    roles_id: 1
)

User.where(email: 'employee2@test.com').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234',
    access: "employee",
    first_name: "Employee2",
    last_name: "Surname",
    available_hours: 30,
    roles_id: 1
)

User.where(email: 'employee3@test.com').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234',
    access: "employee",
    first_name: "Employee3",
    last_name: "Surname",
    available_hours: 40,
    roles_id: 2
)

User.where(email: 'manager1@test.com').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234',
    access: "manager",
    first_name: "Manager1",
    last_name: "Surname",
    available_hours: 0
)

User.where(email: 'manager2@test.com').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234',
    access: "manager",
    first_name: "Manager2",
    last_name: "Surname",
    available_hours: 10
)

User.where(email: 'admin@test.com').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234',
    access: "admin",
    first_name: "Admin",
    last_name: "Surname",
    available_hours: 10
)

User.where(email: 'finance@test.com').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234',
    access: "finance",
    first_name: "Finance",
    last_name: "Surname",
    available_hours: 11
)

User.where(email: 'HR@test.com').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234',
    access: "HR",
    first_name: "HR",
    last_name: "Surname",
    available_hours: 11
)

User.where(email: 'executive@test.com').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234',
    access: "executive",
    first_name: "executive",
    last_name: "Surname",
    available_hours: 11
)

# Clear existing data
Timesheet.delete_all
# Create a sample user if needed
user = User.where(email: 'employee1@test.com').first!
# Seed 3 months of timesheet entries
start_date = 1.year.ago.to_date
end_date = Date.today
(start_date..end_date).each do |date|
  # Only Monday to Friday
  next if date.saturday? || date.sunday?
  Timesheet.create!(
    user_id: User.where(email: 'employee1@test.com').first!.id,
    date: date,
    time_spent: rand(4.0..8.0).round(1) # Random hours between 4 and 8
  )
end
