# == Schema Information
#
# Table name: order_sheet_statuses
#
#  id             :bigint           not null, primary key
#  name           :integer          default("submitted")
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  order_sheet_id :bigint           not null
#
# Indexes
#
#  index_order_sheet_statuses_on_order_sheet_id  (order_sheet_id)
#
# Foreign Keys
#
#  fk_rails_...  (order_sheet_id => order_sheets.id)
#
class OrderSheetStatus < ApplicationRecord
  # Broadcast changes in realtime with Hotwire
  # after_create_commit -> { broadcast_prepend_later_to :order_sheet_statuses, partial: "order_sheet_statuses/index", locals: {order_sheet_status: self} }
  # after_update_commit -> { broadcast_replace_later_to self }
  # after_destroy_commit -> { broadcast_remove_to :order_sheet_statuses, target: dom_id(self, :index) }

  belongs_to :order_sheet

  enum name: {
    submitted: 0,
    approved: 1,
    expired: 2, # out of date
    archived: 3 # rejected
  }

  after_create :update_status_on_order_sheet, unless: :first_order_sheet_states?
  after_save :notify_user_of_status_change, :notify_qualifyed_user

  def first_order_sheet_states?
    order_sheet.order_sheet_statuses.count == 1
  end

  def update_status_on_order_sheet
    order_sheet.update(status: name)
  end

  def notify_user_of_status_change
    OrderSheetChangeMailer.update(order_sheet).deliver_later
  end

  def notify_qualifyed_user
    puts "name: #{name}"
    puts "number 1"
    if name == "approved"
      puts "number 2"
      NotifyQualifyedMailer.order_sheet_approved(order_sheet).deliver_later
    end
  end
end
