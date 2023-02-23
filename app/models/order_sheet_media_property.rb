# == Schema Information
#
# Table name: order_sheet_media_properties
#
#  id                :bigint           not null, primary key
#  budget            :decimal(, )
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  media_property_id :bigint           not null
#  order_sheet_id    :bigint           not null
#
# Indexes
#
#  index_order_sheet_media_properties_on_media_property_id  (media_property_id)
#  index_order_sheet_media_properties_on_order_sheet_id     (order_sheet_id)
#
# Foreign Keys
#
#  fk_rails_...  (media_property_id => media_properties.id)
#  fk_rails_...  (order_sheet_id => order_sheets.id)
#
class OrderSheetMediaProperty < ApplicationRecord
  # Broadcast changes in realtime with Hotwire
  # after_create_commit -> { broadcast_prepend_later_to :order_sheet_media_properties, partial: "order_sheet_media_properties/index", locals: {order_sheet_media_property: self} }
  # after_update_commit -> { broadcast_replace_later_to self }
  # after_destroy_commit -> { broadcast_remove_to :order_sheet_media_properties, target: dom_id(self, :index) }

  belongs_to :order_sheet
  belongs_to :media_property

  validates_presence_of :order_sheet
  validates_presence_of :media_property

  accepts_nested_attributes_for :media_property
end
