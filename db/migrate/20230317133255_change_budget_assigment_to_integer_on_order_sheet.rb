class ChangeBudgetAssigmentToIntegerOnOrderSheet < ActiveRecord::Migration[7.0]
  def change
    change_column :order_sheets, :budget_assignment, :bigint, using: "budget_assignment::bigint"
  end
end
