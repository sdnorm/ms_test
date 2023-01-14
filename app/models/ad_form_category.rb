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
class AdFormCategory < ApplicationRecord
  belongs_to :ad_form

  # Broadcast changes in realtime with Hotwire
  after_create_commit  -> { broadcast_prepend_later_to :ad_form_categories, partial: "ad_form_categories/index", locals: { ad_form_category: self } }
  after_update_commit  -> { broadcast_replace_later_to self }
  after_destroy_commit -> { broadcast_remove_to :ad_form_categories, target: dom_id(self, :index) }
end
