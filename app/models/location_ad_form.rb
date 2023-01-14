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
class LocationAdForm < ApplicationRecord
  belongs_to :location
  belongs_to :ad_form

  # Broadcast changes in realtime with Hotwire
  after_create_commit  -> { broadcast_prepend_later_to :location_ad_forms, partial: "location_ad_forms/index", locals: { location_ad_form: self } }
  after_update_commit  -> { broadcast_replace_later_to self }
  after_destroy_commit -> { broadcast_remove_to :location_ad_forms, target: dom_id(self, :index) }
end
