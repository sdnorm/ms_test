# == Schema Information
#
# Table name: order_sheets
#
#  id                   :bigint           not null, primary key
#  date_processed       :datetime
#  effective_end_date   :datetime
#  effective_start_date :datetime
#  notes                :text
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#
require "test_helper"

class OrderSheetTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
