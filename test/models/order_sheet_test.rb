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
  # test "the truth" do
  #   assert true
  # end
end
