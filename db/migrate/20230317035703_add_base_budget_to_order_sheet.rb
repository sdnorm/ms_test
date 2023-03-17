class AddBaseBudgetToOrderSheet < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :base_budget, :boolean
  end
end
