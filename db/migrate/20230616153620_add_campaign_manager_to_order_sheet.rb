class AddCampaignManagerToOrderSheet < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :campaign_manager, :string
  end
end
