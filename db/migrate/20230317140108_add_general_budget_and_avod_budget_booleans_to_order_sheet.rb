class AddGeneralBudgetAndAvodBudgetBooleansToOrderSheet < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :general_budget, :boolean, default: false
    add_column :order_sheets, :avod_budget, :boolean, default: false
  end
end
