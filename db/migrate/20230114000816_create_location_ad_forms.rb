class CreateLocationAdForms < ActiveRecord::Migration[7.0]
  def change
    create_table :location_ad_forms do |t|
      t.references :location, null: false, foreign_key: true
      t.references :ad_form, null: false, foreign_key: true

      t.timestamps
    end
  end
end
