class AddGeneralBudgetTypeToOrderSheet < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :general_budget_type, :bigint
  end
end
