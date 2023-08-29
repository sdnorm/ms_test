class GeneralBudgetTypeToString < ActiveRecord::Migration[7.0]
  def change
    change_column :order_sheets, :general_budget_type, :string
  end
end
