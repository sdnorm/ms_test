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
require "test_helper"

class OrderSheetTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
