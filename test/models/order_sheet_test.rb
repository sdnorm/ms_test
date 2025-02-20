# == Schema Information
#
# Table name: order_sheets
#
#  id                   :bigint           not null, primary key
#  avod_budget          :boolean          default(FALSE)
#  base_budget          :boolean          default(FALSE)
#  budget_amount        :decimal(, )
#  budget_amount_type   :integer          default("net")
#  budget_assignment    :bigint
#  budget_type          :bigint
#  campaign_manager     :string
#  date_processed       :datetime
#  effective_end_date   :datetime
#  effective_start_date :datetime
#  external_budget_type :string
#  general_budget       :boolean          default(FALSE)
#  general_budget_type  :string
#  geo_target           :string
#  media_type           :string
#  name                 :string
#  notes                :text
#  progress             :string
#  request_type         :string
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
  # test "should duplicate order sheet for cloning" do
  #   original = create(:order_sheet,
  #     name: "Original",
  #     budget_type: "external",
  #     external_budget_type: "Auto Show",
  #     status: "approved",
  #     progress: "in_progress")

  #   cloned = original.dup_for_cloning

  #   assert cloned.new_record?
  #   assert_equal "Copy of Original", cloned.name
  #   assert_equal original.budget_type, cloned.budget_type
  #   assert_equal original.external_budget_type, cloned.external_budget_type
  #   assert_nil cloned.status
  #   assert_nil cloned.progress
  # end

  # test "should reset dates when cloning" do
  #   original = create(:order_sheet,
  #     effective_start_date: Date.new(2023, 1, 15),
  #     effective_end_date: Date.new(2023, 1, 31))

  #   Timecop.freeze(Date.new(2023, 2, 1)) do
  #     cloned = original.dup_for_cloning
  #     assert_equal Date.new(2023, 3, 1), cloned.effective_start_date
  #     assert_equal Date.new(2023, 3, 31), cloned.effective_end_date
  #   end
  # end

  # test "the truth" do
  #   assert true
  # end
end
