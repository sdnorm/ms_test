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
require "test_helper"

class OrderSheetMediaTypeTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
