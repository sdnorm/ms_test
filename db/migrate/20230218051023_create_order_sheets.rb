class CreateOrderSheets < ActiveRecord::Migration[7.0]
  def change
    create_table :order_sheets do |t|
      t.datetime :effective_start_date
      t.datetime :effective_end_date
      t.datetime :date_processed
      t.text :notes

      t.timestamps
    end
  end
end
