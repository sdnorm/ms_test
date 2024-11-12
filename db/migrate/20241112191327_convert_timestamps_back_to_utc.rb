class ConvertTimestampsBackToUtc < ActiveRecord::Migration[7.0]
  def up
    # Set time zone to Central to read the current values
    ActiveRecord::Base.connection.execute("SET TIME ZONE 'US/Central'")
    
    OrderSheet.find_each do |order_sheet|
      # Convert each timestamp from Central back to UTC
      if order_sheet.effective_start_date
        utc_start = order_sheet.effective_start_date.in_time_zone("UTC")
        order_sheet.update_column(:effective_start_date, utc_start)
      end
      
      if order_sheet.effective_end_date
        utc_end = order_sheet.effective_end_date.in_time_zone("UTC")
        order_sheet.update_column(:effective_end_date, utc_end)
      end
      
      if order_sheet.date_processed
        utc_processed = order_sheet.date_processed.in_time_zone("UTC")
        order_sheet.update_column(:date_processed, utc_processed)
      end
    end
    
    # Set time zone back to UTC
    ActiveRecord::Base.connection.execute("SET TIME ZONE 'UTC'")
  end

  def down
    # Convert back to Central if needed
    ActiveRecord::Base.connection.execute("SET TIME ZONE 'UTC'")
    
    OrderSheet.find_each do |order_sheet|
      if order_sheet.effective_start_date
        central_start = order_sheet.effective_start_date.in_time_zone("Central Time (US & Canada)")
        order_sheet.update_column(:effective_start_date, central_start)
      end
      
      if order_sheet.effective_end_date
        central_end = order_sheet.effective_end_date.in_time_zone("Central Time (US & Canada)")
        order_sheet.update_column(:effective_end_date, central_end)
      end
      
      if order_sheet.date_processed
        central_processed = order_sheet.date_processed.in_time_zone("Central Time (US & Canada)")
        order_sheet.update_column(:date_processed, central_processed)
      end
    end
    
    ActiveRecord::Base.connection.execute("SET TIME ZONE 'US/Central'")
  end
end
