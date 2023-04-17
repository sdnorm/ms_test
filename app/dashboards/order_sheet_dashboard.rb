require "administrate/base_dashboard"

class OrderSheetDashboard < Administrate::BaseDashboard
  # ATTRIBUTE_TYPES
  # a hash that describes the type of each of the model's fields.
  #
  # Each different type represents an Administrate::Field object,
  # which determines how the attribute is displayed
  # on pages throughout the dashboard.
  ATTRIBUTE_TYPES = {
    id: Field::Number,
    account: Field::BelongsTo,
    avod_budget: Field::Boolean,
    base_budget: Field::Boolean,
    budget_amount: Field::String.with_options(searchable: false),
    budget_assignment: Field::Select.with_options(searchable: false, collection: ->(field) { field.resource.class.send(field.attribute.to_s.pluralize).keys }),
    budget_type: Field::Select.with_options(searchable: false, collection: ->(field) { field.resource.class.send(field.attribute.to_s.pluralize).keys }),
    date_processed: Field::DateTime,
    effective_end_date: Field::DateTime,
    effective_start_date: Field::DateTime,
    general_budget: Field::Boolean,
    general_budget_type: Field::Select.with_options(searchable: false, collection: ->(field) { field.resource.class.send(field.attribute.to_s.pluralize).keys }),
    media_properties: Field::HasMany,
    name: Field::String,
    notes: Field::Text,
    order_sheet_media_properties: Field::HasMany,
    order_sheet_statuses: Field::HasMany,
    request_type: Field::Select.with_options(searchable: false, collection: ->(field) { field.resource.class.send(field.attribute.to_s.pluralize).keys }),
    status: Field::Select.with_options(searchable: false, collection: ->(field) { field.resource.class.send(field.attribute.to_s.pluralize).keys }),
    user: Field::BelongsTo,
    created_at: Field::DateTime,
    updated_at: Field::DateTime
  }.freeze

  # COLLECTION_ATTRIBUTES
  # an array of attributes that will be displayed on the model's index page.
  #
  # By default, it's limited to four items to reduce clutter on index pages.
  # Feel free to add, remove, or rearrange items.
  COLLECTION_ATTRIBUTES = %i[
    id
    account
    avod_budget
    base_budget
  ].freeze

  # SHOW_PAGE_ATTRIBUTES
  # an array of attributes that will be displayed on the model's show page.
  SHOW_PAGE_ATTRIBUTES = %i[
    id
    account
    avod_budget
    base_budget
    budget_amount
    budget_assignment
    budget_type
    date_processed
    effective_end_date
    effective_start_date
    general_budget
    general_budget_type
    media_properties
    name
    notes
    order_sheet_media_properties
    order_sheet_statuses
    request_type
    status
    user
    created_at
    updated_at
  ].freeze

  # FORM_ATTRIBUTES
  # an array of attributes that will be displayed
  # on the model's form (`new` and `edit`) pages.
  FORM_ATTRIBUTES = %i[
    account
    avod_budget
    base_budget
    budget_amount
    budget_assignment
    budget_type
    date_processed
    effective_end_date
    effective_start_date
    general_budget
    general_budget_type
    media_properties
    name
    notes
    order_sheet_media_properties
    order_sheet_statuses
    request_type
    status
    user
  ].freeze

  # COLLECTION_FILTERS
  # a hash that defines filters that can be used while searching via the search
  # field of the dashboard.
  #
  # For example to add an option to search for open resources by typing "open:"
  # in the search field:
  #
  #   COLLECTION_FILTERS = {
  #     open: ->(resources) { resources.where(open: true) }
  #   }.freeze
  COLLECTION_FILTERS = {}.freeze

  # Overwrite this method to customize how order sheets are displayed
  # across all pages of the admin dashboard.
  #
  # def display_resource(order_sheet)
  #   "OrderSheet ##{order_sheet.id}"
  # end
end
