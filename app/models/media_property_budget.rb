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
class MediaPropertyBudget < ApplicationRecord
  # Broadcast changes in realtime with Hotwire
  # after_create_commit -> { broadcast_prepend_later_to :media_property_budgets, partial: "media_property_budgets/index", locals: {media_property_budget: self} }
  # after_update_commit -> { broadcast_replace_later_to self }
  # after_destroy_commit -> { broadcast_remove_to :media_property_budgets, target: dom_id(self, :index) }

  belongs_to :media_property
end
