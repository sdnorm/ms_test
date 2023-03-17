# == Schema Information
#
# Table name: order_sheets
#
#  id                   :bigint           not null, primary key
#  budget_assignment    :string
#  budget_type          :string
#  date_processed       :datetime
#  effective_end_date   :datetime
#  effective_start_date :datetime
#  notes                :text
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
  after_create_commit -> { broadcast_prepend_later_to :order_sheets, partial: "order_sheets/index_list_item", locals: {order_sheet: self} }
  after_update_commit -> { broadcast_replace_later_to self }
  after_destroy_commit -> { broadcast_remove_to :order_sheets, target: dom_id(self, :index_list_item) }

  has_many :order_sheet_media_properties, dependent: :destroy, inverse_of: :order_sheet
  has_many :media_properties, through: :order_sheet_media_properties
  has_many :order_sheet_request_types, dependent: :destroy, inverse_of: :order_sheet
  has_many :request_types, through: :order_sheet_request_types
  # has_many :order_sheet_media_types, dependent: :destroy, inverse_of: :order_sheet
  # has_many :media_types, through: :order_sheet_media_types
  has_many :order_sheet_statuses, dependent: :destroy, inverse_of: :order_sheet

  belongs_to :user, optional: true
  belongs_to :account

  accepts_nested_attributes_for :order_sheet_media_properties
  # accepts_nested_attributes_for :order_sheet_media_types
  accepts_nested_attributes_for :order_sheet_request_types
  accepts_nested_attributes_for :order_sheet_statuses

  enum status: {
    submitted: 0,
    approved: 1,
    completed: 2,
    pending: 3,
    rejected: 4
  }

  after_create :create_order_sheet_status_record

  after_update :notify_user # if :status_changed?

  def create_order_sheet_status_record
    order_sheet_statuses.create(name: status)
  end

  def notify_user
    OrderSheetStatusChange.with(account: account, order_sheet: self).deliver_later(user)
  end
end
