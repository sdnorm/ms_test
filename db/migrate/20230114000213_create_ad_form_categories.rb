class CreateAdFormCategories < ActiveRecord::Migration[7.0]
  def change
    create_table :ad_form_categories do |t|
      t.references :ad_form, null: false, foreign_key: true
      t.string :category_references

      t.timestamps
    end
  end
end
