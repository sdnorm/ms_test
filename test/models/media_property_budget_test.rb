# == Schema Information
#
# Table name: media_property_budgets
#
#  id                :bigint           not null, primary key
#  budget            :decimal(, )
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  media_property_id :bigint           not null
#
# Indexes
#
#  index_media_property_budgets_on_media_property_id  (media_property_id)
#
# Foreign Keys
#
#  fk_rails_...  (media_property_id => media_properties.id)
#
require "test_helper"

class MediaPropertyBudgetTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
