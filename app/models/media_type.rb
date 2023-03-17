# == Schema Information
#
# Table name: media_types
#
#  id         :bigint           not null, primary key
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class MediaType < ApplicationRecord
  # Broadcast changes in realtime with Hotwire
  # after_create_commit -> { broadcast_prepend_later_to :media_types, partial: "media_types/index", locals: {media_type: self} }
  # after_update_commit -> { broadcast_replace_later_to self }
  # after_destroy_commit -> { broadcast_remove_to :media_types, target: dom_id(self, :index) }

  # has_many :order_sheet_media_types
  # has_many :order_sheets, through: :order_sheet_media_types
end
