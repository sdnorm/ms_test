class DropOldTables < ActiveRecord::Migration[7.0]
  def change
    drop_table :media_types
    # drop_table :media_property_budgets
    drop_table :budget_groups
  end
end
