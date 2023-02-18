json.extract! order_sheet, :id, :effective_start_date, :effective_end_date, :date_processed, :notes, :created_at, :updated_at
json.url order_sheet_url(order_sheet, format: :json)
