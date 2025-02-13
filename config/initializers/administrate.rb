# Administrate::Engine.add_javascript "administrate/application"
# Administrate::Engine.add_stylesheet "administrate/application"

# # Configure time formats
# Time::DATE_FORMATS[:admin] = "%B %d, %Y at %I:%M %p"
# Date::DATE_FORMATS[:admin] = "%B %d, %Y"

# Administrate::ApplicationController.class_eval do
#   # Use the admin time format for all datetime fields
#   def display_resource(resource)
#     resource.try(:name) || resource.try(:title) || resource.try(:email) || "#{resource.class.name} ##{resource.id}"
#   end

#   def default_sorting_attribute
#     :created_at
#   end

#   def default_sorting_direction
#     :desc
#   end

#   def records_per_page
#     params[:per_page] || 20
#   end
# end 