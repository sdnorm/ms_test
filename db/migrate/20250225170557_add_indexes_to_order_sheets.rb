class AddIndexesToOrderSheets < ActiveRecord::Migration[7.2]
  def change
    # Add indexes for columns used in filtering
    add_index :order_sheets, :budget_type
    add_index :order_sheets, :base_budget
    add_index :order_sheets, :avod_budget
    add_index :order_sheets, :general_budget
    add_index :order_sheets, :geo_target
    add_index :order_sheets, :campaign_manager

    # Add indexes for date columns used in range queries
    add_index :order_sheets, :effective_start_date
    add_index :order_sheets, :effective_end_date
    add_index :order_sheets, :date_processed

    # Add indexes for status and sorting
    add_index :order_sheets, :status
    add_index :order_sheets, :progress

    # Add composite indexes for common filter combinations
    add_index :order_sheets, [:budget_type, :status]
    add_index :order_sheets, [:base_budget, :status]
    add_index :order_sheets, [:effective_start_date, :effective_end_date]

    # Index for order_sheet_media_properties association
    add_index :order_sheet_media_properties, [:order_sheet_id, :media_property_id],
      name: "index_osmp_on_order_sheet_id_and_media_property_id"
  end
end
