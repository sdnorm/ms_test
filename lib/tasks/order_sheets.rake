namespace :order_sheets do
  desc "Fix dates in all order sheets to ensure consistent timezone handling"
  task fix_dates: :environment do
    puts "Starting to fix dates for all OrderSheets..."
    fixed_count = OrderSheet.fix_all_dates!
    puts "Fixed dates for #{fixed_count} OrderSheets"
  end

  desc "Cautiously fix dates in order sheets, only adjusting records that need it"
  task cautious_fix_dates: :environment do
    simulation = ENV["SIMULATION"] == "true"
    mode_text = simulation ? "SIMULATION MODE (no changes will be saved)" : "LIVE MODE (changes will be saved)"

    puts "==== CAUTIOUS DATE FIX ===="
    puts mode_text
    puts "=========================="

    # Initialize counters
    total_count = 0
    needs_fix_count = 0
    fixed_count = 0
    skipped_count = 0

    # Process each order sheet
    OrderSheet.find_each do |sheet|
      total_count += 1

      changes = []
      safe_to_fix = true

      # Check effective_start_date
      if sheet.effective_start_date.present?
        eastern_date = sheet.effective_start_date.in_time_zone("Eastern Time (US & Canada)")

        # Only fix if not already at midnight (in Eastern Time)
        needs_fixing = eastern_date.hour != 0 || eastern_date.min != 0 || eastern_date.sec != 0

        if needs_fixing
          # Convert to date in Eastern Time
          date_only = eastern_date.to_date

          # Create a proper midnight time in Eastern Time
          proper_time = Time.use_zone("Eastern Time (US & Canada)") do
            Time.zone.local(date_only.year, date_only.month, date_only.day, 0, 0, 0)
          end

          # Convert to UTC for storage
          new_start_date = proper_time.utc

          # SAFETY CHECK: Ensure the date component in Eastern Time doesn't change
          new_eastern_date = new_start_date.in_time_zone("Eastern Time (US & Canada)")
          original_date_str = eastern_date.strftime("%Y-%m-%d")
          new_date_str = new_eastern_date.strftime("%Y-%m-%d")

          if original_date_str != new_date_str
            safe_to_fix = false
            puts "⚠️ UNSAFE FIX for OrderSheet ##{sheet.id}: effective_start_date would change from #{original_date_str} to #{new_date_str} - SKIPPING"
          else
            changes << {
              field: :effective_start_date,
              old_value: sheet.effective_start_date,
              new_value: new_start_date,
              old_eastern: eastern_date,
              new_eastern: new_eastern_date
            }
          end
        end
      end

      # Check effective_end_date
      if sheet.effective_end_date.present?
        eastern_date = sheet.effective_end_date.in_time_zone("Eastern Time (US & Canada)")

        # Only fix if not already at 11:59:59 PM (in Eastern Time)
        needs_fixing = eastern_date.hour != 23 || eastern_date.min != 59 || eastern_date.sec != 59

        if needs_fixing
          # Convert to date in Eastern Time
          date_only = eastern_date.to_date

          # Create a proper end of day time in Eastern Time
          proper_time = Time.use_zone("Eastern Time (US & Canada)") do
            Time.zone.local(date_only.year, date_only.month, date_only.day, 23, 59, 59)
          end

          # Convert to UTC for storage
          new_end_date = proper_time.utc

          # SAFETY CHECK: Ensure the date component in Eastern Time doesn't change
          new_eastern_date = new_end_date.in_time_zone("Eastern Time (US & Canada)")
          original_date_str = eastern_date.strftime("%Y-%m-%d")
          new_date_str = new_eastern_date.strftime("%Y-%m-%d")

          if original_date_str != new_date_str
            safe_to_fix = false
            puts "⚠️ UNSAFE FIX for OrderSheet ##{sheet.id}: effective_end_date would change from #{original_date_str} to #{new_date_str} - SKIPPING"
          else
            changes << {
              field: :effective_end_date,
              old_value: sheet.effective_end_date,
              new_value: new_end_date,
              old_eastern: eastern_date,
              new_eastern: new_eastern_date
            }
          end
        end
      end

      # Check date_processed
      if sheet.date_processed.present?
        eastern_date = sheet.date_processed.in_time_zone("Eastern Time (US & Canada)")

        # Only fix if not already at midnight (in Eastern Time)
        needs_fixing = eastern_date.hour != 0 || eastern_date.min != 0 || eastern_date.sec != 0

        if needs_fixing
          # Convert to date in Eastern Time
          date_only = eastern_date.to_date

          # Create a proper midnight time in Eastern Time
          proper_time = Time.use_zone("Eastern Time (US & Canada)") do
            Time.zone.local(date_only.year, date_only.month, date_only.day, 0, 0, 0)
          end

          # Convert to UTC for storage
          new_processed_date = proper_time.utc

          # SAFETY CHECK: Ensure the date component in Eastern Time doesn't change
          new_eastern_date = new_processed_date.in_time_zone("Eastern Time (US & Canada)")
          original_date_str = eastern_date.strftime("%Y-%m-%d")
          new_date_str = new_eastern_date.strftime("%Y-%m-%d")

          if original_date_str != new_date_str
            safe_to_fix = false
            puts "⚠️ UNSAFE FIX for OrderSheet ##{sheet.id}: date_processed would change from #{original_date_str} to #{new_date_str} - SKIPPING"
          else
            changes << {
              field: :date_processed,
              old_value: sheet.date_processed,
              new_value: new_processed_date,
              old_eastern: eastern_date,
              new_eastern: new_eastern_date
            }
          end
        end
      end

      # Track if any fields need fixing
      if changes.any?
        needs_fix_count += 1

        # Only apply changes if it's safe and not in simulation mode
        if safe_to_fix
          # Print changes
          puts "OrderSheet ##{sheet.id}:"
          changes.each do |change|
            field = change[:field]
            old_eastern = change[:old_eastern]
            new_eastern = change[:new_eastern]

            puts "  #{field}:"
            puts "    Before: #{change[:old_value]} (ET: #{old_eastern})"
            puts "    After:  #{change[:new_value]} (ET: #{new_eastern})"
          end

          # Apply changes if not in simulation mode
          if simulation
            puts "  🔍 Would fix (simulation mode)"
          else
            changes.each do |change|
              field = change[:field]
              sheet[field] = change[:new_value]
            end

            sheet.save(validate: false)
            fixed_count += 1
            puts "  ✅ FIXED"
          end
        else
          skipped_count += 1
        end
      end
    end

    puts "=========================="
    puts "Summary:"
    puts "  Total OrderSheets: #{total_count}"
    puts "  Need fixing: #{needs_fix_count}"
    if simulation
      puts "  Would fix: #{needs_fix_count - skipped_count}"
    else
      puts "  Fixed: #{fixed_count}"
    end
    puts "  Skipped (unsafe): #{skipped_count}"
    puts "=========================="

    unless simulation
      puts "💡 TIP: Run in simulation mode first to see what would change without making changes:"
      puts "    SIMULATION=true bundle exec rake order_sheets:cautious_fix_dates"
    end
  end
end
