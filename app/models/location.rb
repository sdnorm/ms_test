# == Schema Information
#
# Table name: locations
#
#  id           :bigint           not null, primary key
#  contact_name :string
#  name         :string
#  created_at   :datetime         not null
#  updated_at   :datetime         not null
#  account_id   :bigint           not null
#
# Indexes
#
#  index_locations_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Location < ApplicationRecord
  # Broadcast changes in realtime with Hotwire
  after_create_commit  -> { broadcast_prepend_later_to :locations, partial: "locations/index", locals: { location: self } }
  after_update_commit  -> { broadcast_replace_later_to self }
  after_destroy_commit -> { broadcast_remove_to :locations, target: dom_id(self, :index) }

  has_one :shipping_address, -> { where(address_type: :shipping) }, class_name: "Address", as: :addressable
  has_one :billing_address, -> { where(address_type: :billing) }, class_name: "Address", as: :addressable
  has_one :physical_address, -> { where(address_type: :physical) }, class_name: "Address", as: :addressable
end
