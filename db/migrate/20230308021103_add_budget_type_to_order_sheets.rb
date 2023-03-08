class AddBudgetTypeToOrderSheets < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :budget_type, :string, null: true
  end
end
