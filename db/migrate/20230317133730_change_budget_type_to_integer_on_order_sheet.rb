class ChangeBudgetTypeToIntegerOnOrderSheet < ActiveRecord::Migration[7.0]
  def change
    change_column :order_sheets, :budget_type, :bigint, using: "budget_assignment::bigint"
  end
end
