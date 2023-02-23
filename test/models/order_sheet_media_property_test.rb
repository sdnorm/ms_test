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
require "test_helper"

class OrderSheetMediaPropertyTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
