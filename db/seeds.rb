# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: "Star Wars" }, { name: "Lord of the Rings" }])
#   Character.create(name: "Luke", movie: movies.first)

User.where(email: 'test@email.com').first_or_create(password: 'Password1234', password_confirmation: 'Password1234')

User.where(email: 'myles.swamy5@gmail.com').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234'
)

User.where(email: 'imahmood-qureshi1@sheffield.ac.uk').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234'
)

User.where(email: 'test@email.com').update!(roles_id: 3, first_name: 'First2', last_name: 'Last2', access: 'user', available_hours: 40)

User.where(email: 'imahmood-qureshi1@sheffield.ac.uk').update!(roles_id: 3, first_name: 'First1', last_name: 'Last1', access: 'user', available_hours: 40)

User.where(email: 'myles.swamy5@gmail.com').update!(roles_id: 3, first_name: 'Myles', last_name: 'Swamy', access: 'user', available_hours: 40)

User.where(email: 'cbarrier1@sheffield.ac.uk').first_or_create!(
    password: 'Password1234', 
    password_confirmation: 'Password1234'
)

User.where(email: 'cbarrier1@sheffield.ac.uk').update!(roles_id: 3, first_name: 'Christian', last_name: 'Barrier', access: 'user', available_hours: 40)

User.where(email: "test_role@placeholder.com").update!(roles_id: 3, available_hours: 10000)