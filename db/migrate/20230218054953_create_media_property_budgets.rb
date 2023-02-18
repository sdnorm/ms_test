class CreateMediaPropertyBudgets < ActiveRecord::Migration[7.0]
  def change
    create_table :media_property_budgets do |t|
      t.decimal :budget
      t.references :media_property, null: false, foreign_key: true

      t.timestamps
    end
  end
end
