# == Schema Information
#
# Table name: ad_form_categories
#
#  id                  :bigint           not null, primary key
#  category_references :string
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  ad_form_id          :bigint           not null
#
# Indexes
#
#  index_ad_form_categories_on_ad_form_id  (ad_form_id)
#
# Foreign Keys
#
#  fk_rails_...  (ad_form_id => ad_forms.id)
#
require "test_helper"

class AdFormCategoryTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
