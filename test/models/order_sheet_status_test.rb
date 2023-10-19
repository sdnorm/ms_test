# == Schema Information
#
# Table name: order_sheet_statuses
#
#  id              :bigint           not null, primary key
#  name            :integer          default("submitted")
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  order_sheet_id  :bigint           not null
#  submitted_by_id :bigint
#
# Indexes
#
#  index_order_sheet_statuses_on_order_sheet_id   (order_sheet_id)
#  index_order_sheet_statuses_on_submitted_by_id  (submitted_by_id)
#
# Foreign Keys
#
#  fk_rails_...  (order_sheet_id => order_sheets.id)
#  fk_rails_...  (submitted_by_id => users.id)
#
require "test_helper"

class OrderSheetStatusTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
