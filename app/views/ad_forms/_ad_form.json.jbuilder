json.extract! ad_form, :id, :media, :budget, :fitted_budget, :fitted_budget_start_date, :fitted_budget_end_date, :created_at, :updated_at
json.url ad_form_url(ad_form, format: :json)
json.media do
  json.array!(ad_form.media) do |medium|
    json.id medium.id
    json.url url_for(medium)
  end
end
