class AddAccountReferenceToAdForm < ActiveRecord::Migration[7.0]
  def change
    add_reference :ad_forms, :account, null: false, foreign_key: true
  end
end
