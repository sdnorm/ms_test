class CreateAdForms < ActiveRecord::Migration[7.0]
  def change
    create_table :ad_forms do |t|
      t.decimal :budget
      t.decimal :fitted_budget
      t.datetime :fitted_budget_start_date
      t.datetime :fitted_budget_end_date

      t.timestamps
    end
  end
end
