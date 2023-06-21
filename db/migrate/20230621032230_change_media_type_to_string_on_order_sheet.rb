class ChangeMediaTypeToStringOnOrderSheet < ActiveRecord::Migration[7.0]
  def change
    change_column :order_sheets, :media_type, :string
  end
end
