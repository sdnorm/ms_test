class UpdateDecimalColumnsOnAdForm < ActiveRecord::Migration[7.0]
  def change
    change_column :ad_forms, :budget, :decimal, precision: 9, scale: 2
    change_column :ad_forms, :fitted_budget, :decimal, precision: 9, scale: 2
  end
end
