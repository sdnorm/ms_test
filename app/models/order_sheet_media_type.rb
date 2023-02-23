# == Schema Information
#
# Table name: order_sheet_media_types
#
#  id             :bigint           not null, primary key
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  media_type_id  :bigint           not null
#  order_sheet_id :bigint           not null
#
# Indexes
#
#  index_order_sheet_media_types_on_media_type_id   (media_type_id)
#  index_order_sheet_media_types_on_order_sheet_id  (order_sheet_id)
#
# Foreign Keys
#
#  fk_rails_...  (media_type_id => media_types.id)
#  fk_rails_...  (order_sheet_id => order_sheets.id)
#
class OrderSheetMediaType < ApplicationRecord
  # Broadcast changes in realtime with Hotwire
  # after_create_commit -> { broadcast_prepend_later_to :order_sheet_media_types, partial: "order_sheet_media_types/index", locals: {order_sheet_media_type: self} }
  # after_update_commit -> { broadcast_replace_later_to self }
  # after_destroy_commit -> { broadcast_remove_to :order_sheet_media_types, target: dom_id(self, :index) }

  belongs_to :order_sheet
  belongs_to :media_type

  validates_presence_of :order_sheet
  validates_presence_of :media_type

  accepts_nested_attributes_for :media_type
end
