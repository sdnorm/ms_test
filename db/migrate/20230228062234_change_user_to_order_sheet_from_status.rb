class ChangeUserToOrderSheetFromStatus < ActiveRecord::Migration[7.0]
  def change
    remove_reference :order_sheet_statuses, :user
    add_reference :order_sheets, :user, foreign_key: true, null: true
  end
end
