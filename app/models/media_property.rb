# == Schema Information
#
# Table name: media_properties
#
#  id         :bigint           not null, primary key
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class MediaProperty < ApplicationRecord
  # Broadcast changes in realtime with Hotwire
  after_create_commit -> { broadcast_prepend_later_to :media_properties, partial: "media_properties/index", locals: {media_property: self} }
  after_update_commit -> { broadcast_replace_later_to self }
  after_destroy_commit -> { broadcast_remove_to :media_properties, target: dom_id(self, :index) }

  has_many :media_property_budgets

  has_many :order_sheet_media_properties
  has_many :order_sheets, through: :order_sheet_media_properties

  accepts_nested_attributes_for :media_property_budgets
end
