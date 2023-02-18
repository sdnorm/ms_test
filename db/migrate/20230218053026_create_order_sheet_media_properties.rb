class CreateOrderSheetMediaProperties < ActiveRecord::Migration[7.0]
  def change
    create_table :order_sheet_media_properties do |t|
      t.references :order_sheet, null: false, foreign_key: true
      t.references :media_property, null: false, foreign_key: true

      t.timestamps
    end
  end
end
