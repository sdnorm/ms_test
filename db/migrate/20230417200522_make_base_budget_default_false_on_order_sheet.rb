class MakeBaseBudgetDefaultFalseOnOrderSheet < ActiveRecord::Migration[7.0]
  def change
    change_column_default :order_sheets, :base_budget, from: nil, to: false
  end
end
