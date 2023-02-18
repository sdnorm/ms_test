# == Schema Information
#
# Table name: budget_groups
#
#  id         :bigint           not null, primary key
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
class BudgetGroup < ApplicationRecord

  # Broadcast changes in realtime with Hotwire
  after_create_commit  -> { broadcast_prepend_later_to :budget_groups, partial: "budget_groups/index", locals: { budget_group: self } }
  after_update_commit  -> { broadcast_replace_later_to self }
  after_destroy_commit -> { broadcast_remove_to :budget_groups, target: dom_id(self, :index) }
end
