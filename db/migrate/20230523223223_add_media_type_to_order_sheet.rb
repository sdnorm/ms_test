class AddMediaTypeToOrderSheet < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :media_type, :bigint
  end
end
