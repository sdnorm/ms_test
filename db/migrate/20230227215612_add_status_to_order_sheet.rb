class AddStatusToOrderSheet < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :status, :string
  end
end
