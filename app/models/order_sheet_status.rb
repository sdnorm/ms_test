# == Schema Information
#
# Table name: order_sheet_statuses
#
#  id              :bigint           not null, primary key
#  name            :integer          default("submitted")
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  order_sheet_id  :bigint           not null
#  submitted_by_id :bigint
#
# Indexes
#
#  index_order_sheet_statuses_on_order_sheet_id   (order_sheet_id)
#  index_order_sheet_statuses_on_submitted_by_id  (submitted_by_id)
#
# Foreign Keys
#
#  fk_rails_...  (order_sheet_id => order_sheets.id)
#  fk_rails_...  (submitted_by_id => users.id)
#
class OrderSheetStatus < ApplicationRecord
  # Broadcast changes in realtime with Hotwire
  # after_create_commit -> { broadcast_prepend_later_to :order_sheet_statuses, partial: "order_sheet_statuses/index", locals: {order_sheet_status: self} }
  # after_update_commit -> { broadcast_replace_later_to self }
  # after_destroy_commit -> { broadcast_remove_to :order_sheet_statuses, target: dom_id(self, :index) }

  belongs_to :order_sheet
  belongs_to :submitted_by, class_name: "User", optional: true

  alias_method :submittor, :submitted_by

  enum name: {
    submitted: 0,
    approved: 1,
    expired: 2, # out of date
    archived: 3, # rejected
    active: 4
  }

  after_create :update_status_on_order_sheet, unless: :first_order_sheet_states?
  after_create :record_submittor, if: proc { |s| s.name == "submitted" }

  def first_order_sheet_states?
    order_sheet.order_sheet_statuses.count == 1
  end

  def update_status_on_order_sheet
    order_sheet.update(status: name)
  end

  private

  def record_submittor
    return unless name == "submitted"

    update(submitted_by_id: order_sheet.user_id)
  end
end
