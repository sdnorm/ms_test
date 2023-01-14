# == Schema Information
#
# Table name: location_ad_forms
#
#  id          :bigint           not null, primary key
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  ad_form_id  :bigint           not null
#  location_id :bigint           not null
#
# Indexes
#
#  index_location_ad_forms_on_ad_form_id   (ad_form_id)
#  index_location_ad_forms_on_location_id  (location_id)
#
# Foreign Keys
#
#  fk_rails_...  (ad_form_id => ad_forms.id)
#  fk_rails_...  (location_id => locations.id)
#
require "test_helper"

class LocationAdFormTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
