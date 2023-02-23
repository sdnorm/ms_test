class AddBudgetToOrderSheetMediaProperty < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheet_media_properties, :budget, :decimal
  end
end
