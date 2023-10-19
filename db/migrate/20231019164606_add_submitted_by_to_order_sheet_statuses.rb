class AddSubmittedByToOrderSheetStatuses < ActiveRecord::Migration[7.0]
  def change
    add_reference :order_sheet_statuses, :submitted_by, foreign_key: {to_table: :users}, null: true
  end
end
