class AddExternalBudgetTypeToOrderSheets < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :external_budget_type, :bigint
  end
end
