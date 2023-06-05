class DropOldTables < ActiveRecord::Migration[7.0]
  def change
    drop_table :media_types, if_exists: true
    # drop_table :media_property_budgets, if_exists: true
    drop_table :budget_groups, if_exists: true
  end
end
