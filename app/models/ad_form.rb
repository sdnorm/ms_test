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
class AdForm < ApplicationRecord
  # Broadcast changes in realtime with Hotwire
  after_create_commit -> { broadcast_prepend_later_to :ad_forms, partial: "ad_forms/index", locals: {ad_form: self} }
  after_update_commit -> { broadcast_replace_later_to self }
  after_destroy_commit -> { broadcast_remove_to :ad_forms, target: dom_id(self, :index) }

  has_many_attached :media

  has_many :ad_form_categories
  has_many :categories, through: :ad_form_categories

  belongs_to :account
end
