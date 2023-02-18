# == Schema Information
#
# Table name: request_types
#
#  id         :bigint           not null, primary key
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class RequestType < ApplicationRecord
  # Broadcast changes in realtime with Hotwire
  after_create_commit -> { broadcast_prepend_later_to :request_types, partial: "request_types/index", locals: {request_type: self} }
  after_update_commit -> { broadcast_replace_later_to self }
  after_destroy_commit -> { broadcast_remove_to :request_types, target: dom_id(self, :index) }

  has_many :order_sheet_request_types
  has_many :order_sheets, through: :order_sheet_request_types
end
