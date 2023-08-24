# == Schema Information
#
# Table name: order_sheets
#
#  id                   :bigint           not null, primary key
#  avod_budget          :boolean          default(FALSE)
#  base_budget          :boolean          default(FALSE)
#  budget_amount        :decimal(, )
#  budget_amount_type   :integer          default("net")
#  budget_assignment    :bigint
#  budget_type          :bigint
#  campaign_manager     :string
#  date_processed       :datetime
#  effective_end_date   :datetime
#  effective_start_date :datetime
#  external_budget_type :string
#  general_budget       :boolean          default(FALSE)
#  general_budget_type  :string
#  geo_target           :string
#  media_type           :string
#  name                 :string
#  notes                :text
#  request_type         :string
#  status               :integer          default("submitted")
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  account_id           :bigint           not null
#  user_id              :bigint
#
# Indexes
#
#  index_order_sheets_on_account_id  (account_id)
#  index_order_sheets_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (user_id => users.id)
#
class OrderSheet < ApplicationRecord
  # Broadcast changes in realtime with Hotwire
  # after_create_commit -> { broadcast_prepend_later_to :order_sheets, partial: "order_sheets/index_table_row", locals: {order_sheet: self} }
  # after_update_commit -> { broadcast_replace_later_to self }
  # after_destroy_commit -> { broadcast_remove_to :order_sheets, target: dom_id(self, :index_list_item) }

  CSV_HEADERS = [
    "Order Sheet #",
    "Name",
    "Budget",
    "Status",
    "Date Processed",
    "Start Date",
    "End Date",
    "Budget Type",
    "Media Type",
    "Request Type",
    "Budget Assignment",
    "Media Property"
  ]

  CAMPAIGN_MANAGERS = [
    "Max/Alex",
    "Matt/Kelly"
  ]

  # ActiveStorage Associations
  has_one_attached :attachment

  has_many :order_sheet_media_properties, dependent: :destroy, inverse_of: :order_sheet
  has_many :media_properties, through: :order_sheet_media_properties
  has_many :order_sheet_statuses, dependent: :destroy, inverse_of: :order_sheet

  belongs_to :user, optional: true
  belongs_to :account

  validates_presence_of :name, :budget_type, :budget_amount, :order_sheet_media_properties,
    :effective_start_date, :effective_end_date, :date_processed

  accepts_nested_attributes_for :order_sheet_media_properties
  accepts_nested_attributes_for :order_sheet_statuses

  # Scopes
  scope :base_budgets, ->(bool) { where(base_budget: bool) } # true = base budget sheets; false = non-base budget sheets
  scope :not_external, -> { where.not(budget_type: "external") }
  scope :not_avod, -> { where.not(budget_type: "avod") }
  scope :avods, -> { where(budget_type: "avod") }
  scope :externals, -> { where(budget_type: "external") }
  scope :created_between, ->(start_date, end_date) { where("effective_start_date >= ? AND effective_start_date <= ?", start_date, end_date) }
  # Search order sheets with media properties' columns
  scope :media_properties_by, ->(field, query) { joins(:media_properties).where("media_properties.#{field} = ?", query) }
  scope :by_campaign_manager, ->(query) { where("campaign_manager ILIKE ?", "%#{query}%") }
  # Retrieve records that have overlapping date ranges with the provided range
  scope :overlapping_date_range, ->(start_date, end_date) {
    where(
      "(effective_start_date, effective_end_date) OVERLAPS (?, ?)",
      start_date,
      end_date
    )
  }

  # enum status: {
  #   submitted: 0,
  #   approved: 1,
  #   completed: 2,
  #   pending: 3,
  #   rejected: 4
  # }

  enum status: {
    submitted: 0,
    approved: 1,
    expired: 2, # out of date
    archived: 3 # rejected
  }

  enum request_type: {
    additional_media: 0,
    net_new_media: 1
  }

  # enum media_type: {
  #   sem: 0,
  #   display_banner: 1,
  #   paid_social: 2,
  #   online_radio: 3,
  #   net_new_media: 4,
  #   "parts_&_service": 5,
  #   TCUV: 6,
  #   multicultural: 7
  # }, _prefix: :media_type

  # enum budget_assignment: {
  #   sem: 0,
  #   multicultural: 1,
  #   display: 2,
  #   video: 3,
  #   paid_social: 4,
  #   online_radio: 5
  # }, _prefix: :budget_assignment

  enum budget_type: {
    general: 0,
    avod: 1,
    external: 3
  }

  # enum general_budget_type: {
  #   tda_sales: 0,
  #   conquest: 1,
  #   net_new_media: 3,
  #   "parts_&_service": 4,
  #   TCUV: 5,
  #   hyperlocal: 6
  # }, _prefix: :general

  # enum external_budget_type: {
  #   MASN: 0,
  #   MD_State_Fair: 1,
  #   Auto_Show: 3,
  #   Dallas_Credit_Union: 5
  # }, _prefix: :external

  enum budget_amount_type: {
    net: 0,
    gross: 1
  }, _suffix: :budget_amount

  # after_create :after_create_actions
  # after_update :after_update_actions

  def after_create_actions
    create_order_sheet_status_record
    notify_admin_created
    notify_user_created
  end

  def after_update_actions
    if status == "approved"
      notify_user_approved_os
    else
      notify_admin_updated
      notify_user_updated
    end
  end

  def create_order_sheet_status_record
    order_sheet_statuses.create(name: status)
  end

  def notify_user_approved_os
    OrderSheetApprovedMailer.notify(self).deliver_later
  end

  def notify_user_created
    OrderSheetCreationUserMailer.notify(self).deliver_later
  end

  def notify_user_updated
    OrderSheetChangedUserMailer.notify(self).deliver_later
  end

  def notify_admin_created
    OrderSheetCreationAdminMailer.notify(self).deliver_later
  end

  def notify_admin_updated
    OrderSheetChangedAdminMailer.notify(self).deliver_later
  end
end
