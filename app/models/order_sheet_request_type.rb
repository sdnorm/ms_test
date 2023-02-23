# == Schema Information
#
# Table name: order_sheet_request_types
#
#  id              :bigint           not null, primary key
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  order_sheet_id  :bigint           not null
#  request_type_id :bigint           not null
#
# Indexes
#
#  index_order_sheet_request_types_on_order_sheet_id   (order_sheet_id)
#  index_order_sheet_request_types_on_request_type_id  (request_type_id)
#
# Foreign Keys
#
#  fk_rails_...  (order_sheet_id => order_sheets.id)
#  fk_rails_...  (request_type_id => request_types.id)
#
class OrderSheetRequestType < ApplicationRecord
  # Broadcast changes in realtime with Hotwire
  # after_create_commit -> { broadcast_prepend_later_to :order_sheet_request_types, partial: "order_sheet_request_types/index", locals: {order_sheet_request_type: self} }
  # after_update_commit -> { broadcast_replace_later_to self }
  # after_destroy_commit -> { broadcast_remove_to :order_sheet_request_types, target: dom_id(self, :index) }

  belongs_to :order_sheet
  belongs_to :request_type

  validates_presence_of :order_sheet
  validates_presence_of :request_type

  accepts_nested_attributes_for :request_type
end
