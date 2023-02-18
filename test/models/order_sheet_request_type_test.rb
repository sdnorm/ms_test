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
require "test_helper"

class OrderSheetRequestTypeTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
