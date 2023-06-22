class ChangeExernalBudgetTypeToString < ActiveRecord::Migration[7.0]
  def change
    change_column :order_sheets, :external_budget_type, :string
  end
end
