class AddGeoTargetToOrderSheet < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :geo_target, :string
  end
end
