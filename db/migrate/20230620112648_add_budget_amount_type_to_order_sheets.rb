class AddBudgetAmountTypeToOrderSheets < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :budget_amount_type, :integer, default: 0
  end
end
