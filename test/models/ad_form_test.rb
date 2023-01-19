# == Schema Information
#
# Table name: ad_forms
#
#  id                       :bigint           not null, primary key
#  budget                   :decimal(9, 2)
#  fitted_budget            :decimal(9, 2)
#  fitted_budget_end_date   :datetime
#  fitted_budget_start_date :datetime
#  created_at               :datetime         not null
#  updated_at               :datetime         not null
#  account_id               :bigint           not null
#
# Indexes
#
#  index_ad_forms_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
require "test_helper"

class AdFormTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
