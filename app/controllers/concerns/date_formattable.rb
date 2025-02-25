module DateFormattable
  extend ActiveSupport::Concern

  included do
    # Only call helper_method if we're in a controller that responds to it
    if respond_to?(:helper_method)
      helper_method :format_date, :beginning_of_day_eastern, :end_of_day_eastern, :next_month_beginning_eastern, :next_month_end_eastern
    end
  end

  def format_date(date, format = :default)
    return nil if date.blank?

    # Get the UTC value first
    utc_date = date.utc

    # Check if this date has the 2:00 AM UTC pattern (which causes date shift issues)
    has_2am_pattern = utc_date.hour == 2 && utc_date.min == 0

    # If it has the pattern, use the UTC date directly, otherwise convert to Eastern
    if has_2am_pattern
      # Use the UTC date directly (ignoring time component)
      formatting_date = Date.new(utc_date.year, utc_date.month, utc_date.day)
    else
      # Convert to Eastern Time before formatting
      eastern_date = date.in_time_zone("Eastern Time (US & Canada)")
      formatting_date = eastern_date
    end

    case format
    when :default
      formatting_date.strftime("%-m/%-d/%y")
    when :form
      formatting_date.strftime("%Y-%m-%d")
    when :full
      formatting_date.strftime("%B %-d, %Y")
    when :with_time
      # Special case for with_time format - always show in Eastern Time
      if has_2am_pattern
        # Show midnight in Eastern Time
        "#{formatting_date.strftime("%-m/%-d/%y")} 12:00 AM ET"
      else
        eastern_date.strftime("%-m/%-d/%y %-I:%M %p ET")
      end
    else
      formatting_date.strftime("%-m/%-d/%y")
    end
  end

  def beginning_of_day_eastern
    Time.use_zone("Eastern Time (US & Canada)") do
      Time.zone.now.beginning_of_day
    end
  end

  def end_of_day_eastern
    Time.use_zone("Eastern Time (US & Canada)") do
      Time.zone.now.end_of_day
    end
  end

  def next_month_beginning_eastern
    Time.use_zone("Eastern Time (US & Canada)") do
      Time.zone.now.next_month.beginning_of_month
    end
  end

  def next_month_end_eastern
    Time.use_zone("Eastern Time (US & Canada)") do
      Time.zone.now.next_month.end_of_month
    end
  end
end
