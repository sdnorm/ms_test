class AddProgressToOrderSheets < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :progress, :string
  end
end
