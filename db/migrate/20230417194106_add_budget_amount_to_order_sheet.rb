class AddBudgetAmountToOrderSheet < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :budget_amount, :decimal
  end
end
