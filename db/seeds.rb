# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
# Uncomment the following to create an Admin user for Production in Jumpstart Pro
# User.create name: "name", email: "email", password: "password", password_confirmation: "password", admin: true, terms_of_service: true

User.create name: "Super Admin", email: "super@admin.com", password: "password", password_confirmation: "password", admin: true, terms_of_service: true

# RequestType.create([
#   {name: "Additional Media"},
#   {name: "Hyper Local"}
# ])

# MediaType.create([
#   {name: "SEM"},
#   {name: "Display Banner"},
#   {name: "Paid Social"},
#   {name: "CTV"}
# ])

# MediaProperty.create([
#   {name: "Youtube"},
#   {name: "Facebook"}
# ])

MediaPropertyBudget.create([
  {budget: 1000},
  {budget: 2000}
])
