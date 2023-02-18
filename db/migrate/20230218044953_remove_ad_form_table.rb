class RemoveAdFormTable < ActiveRecord::Migration[7.0]
  def change
    drop_table :ad_form_categories
    drop_table :ad_forms, force: :cascade
  end
end
