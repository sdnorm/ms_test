# == Schema Information
#
# Table name: order_sheets
#
#  id                   :bigint           not null, primary key
#  date_processed       :datetime
#  effective_end_date   :datetime
#  effective_start_date :datetime
#  notes                :text
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#
class OrderSheet < ApplicationRecord

  # Broadcast changes in realtime with Hotwire
  after_create_commit  -> { broadcast_prepend_later_to :order_sheets, partial: "order_sheets/index", locals: { order_sheet: self } }
  after_update_commit  -> { broadcast_replace_later_to self }
  after_destroy_commit -> { broadcast_remove_to :order_sheets, target: dom_id(self, :index) }
end
