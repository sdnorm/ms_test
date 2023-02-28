class ChangeStatusOnOrderSheet2 < ActiveRecord::Migration[7.0]
  def change
    change_column :order_sheets, :status, :integer, using: "status::integer", default: 0
    change_column :order_sheet_statuses, :name, :integer, default: 0
  end
end
