class AddRequestTypeToOrderSheet < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :request_type, :bigint
  end
end
