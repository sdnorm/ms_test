class CreateOrderSheetStatuses < ActiveRecord::Migration[7.0]
  def change
    create_table :order_sheet_statuses do |t|
      t.references :order_sheet, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.bigint :name

      t.timestamps
    end
  end
end
