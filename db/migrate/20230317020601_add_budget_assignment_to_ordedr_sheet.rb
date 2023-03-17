class AddBudgetAssignmentToOrdedrSheet < ActiveRecord::Migration[7.0]
  def change
    add_column :order_sheets, :budget_assignment, :string, default: nil
  end
end
