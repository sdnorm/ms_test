class CreateOrderSheetRequestTypes < ActiveRecord::Migration[7.0]
  def change
    create_table :order_sheet_request_types do |t|
      t.references :order_sheet, null: false, foreign_key: true
      t.references :request_type, null: false, foreign_key: true

      t.timestamps
    end
  end
end
