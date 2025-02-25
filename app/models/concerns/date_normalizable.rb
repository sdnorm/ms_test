module DateNormalizable
  extend ActiveSupport::Concern

  included do
    before_validation :normalize_dates
    validate :validate_date_times
  end

  private

  def normalize_dates
    self.class.date_attributes.each do |attr|
      next unless self[attr].present?

      Rails.logger.info "NORMALIZE_DATES: Processing #{attr} with initial value: #{self[attr]}"

      # Get current value and parse as a date
      current_value = self[attr]

      # Ensure we're working with a date object
      date_value = if current_value.is_a?(String)
        begin
          Date.parse(current_value)
        rescue ArgumentError => e
          Rails.logger.error "NORMALIZE_DATES: Error parsing date: #{e.message} for value: #{current_value}"
          next
        end
      else
        current_value.to_date
      end

      Rails.logger.info "NORMALIZE_DATES: Date value: #{date_value}"

      # Create time in Eastern Time first
      eastern_time = if attr.to_s.end_with?("_end_date")
        # For end dates, set to 11:59:59 PM ET
        Time.use_zone("Eastern Time (US & Canada)") do
          Time.zone.local(date_value.year, date_value.month, date_value.day, 23, 59, 59)
        end
      else
        # For other dates, set to 12:00 AM ET (midnight)
        Time.use_zone("Eastern Time (US & Canada)") do
          Time.zone.local(date_value.year, date_value.month, date_value.day, 0, 0, 0)
        end
      end

      Rails.logger.info "NORMALIZE_DATES: Eastern time: #{eastern_time}"

      # Convert to UTC for storage
      normalized_time = eastern_time.utc
      Rails.logger.info "NORMALIZE_DATES: Normalized time in UTC: #{normalized_time} (hour: #{normalized_time.hour})"

      # Check if we're generating a 2:00 AM UTC pattern, which we want to avoid
      if normalized_time.hour == 2 && normalized_time.min == 0
        Rails.logger.warn "NORMALIZE_DATES: Detected 2:00 AM UTC pattern, adjusting to avoid timezone issues"

        # If this happens, use 5:00 AM UTC (midnight Eastern) directly to avoid the issue
        normalized_time = Time.utc(date_value.year, date_value.month, date_value.day, 5, 0, 0)
        Rails.logger.info "NORMALIZE_DATES: Adjusted to: #{normalized_time}"
      end

      # Store in UTC
      self[attr] = normalized_time
      Rails.logger.info "NORMALIZE_DATES: Final value stored: #{self[attr]}"
    end
  end

  def validate_date_times
    self.class.date_attributes.each do |attr|
      next unless self[attr].present?

      # Get the time value
      time_utc = self[attr].utc
      time_et = self[attr].in_time_zone("Eastern Time (US & Canada)")
      Rails.logger.info "VALIDATE_TIMES: Validating #{attr}"
      Rails.logger.info "  - UTC time: #{time_utc} (hour: #{time_utc.hour}, min: #{time_utc.min})"
      Rails.logger.info "  - Eastern time: #{time_et} (hour: #{time_et.hour}, min: #{time_et.min})"

      # For end dates, we expect either 11:59:59 PM Eastern, or the UTC equivalent
      if attr.to_s.end_with?("_end_date")
        # Expected: either 23:59:59 ET or the equivalent UTC
        if time_et.hour == 23 && time_et.min == 59
          # Valid end time in Eastern
          next
        elsif time_utc.hour == 4 && time_utc.min == 59 && time_utc.sec == 59
          # This is a special pattern that can happen when converting 11:59:59 PM ET to UTC
          next
        else
          Rails.logger.error "VALIDATE_TIMES: End date validation failed"
          Rails.logger.error "  - UTC hour: #{time_utc.hour}, min: #{time_utc.min}, sec: #{time_utc.sec}"
          Rails.logger.error "  - ET hour: #{time_et.hour}, min: #{time_et.min}, sec: #{time_et.sec}"
          errors.add(attr, "should be set to 11:59 PM Eastern Time")
        end
      # For start/process dates, we expect either midnight Eastern, or 5:00 AM UTC (our fixed pattern)
      elsif time_et.hour == 0 && time_et.min == 0
        next
      # Valid midnight in Eastern
      elsif time_utc.hour == 5 && time_utc.min == 0
        # This is our special adjusted pattern to avoid 2:00 AM UTC
        next
      elsif time_utc.hour == 0 && time_utc.min == 0
        # Midnight UTC (rare but also acceptable)
        next
      else
        Rails.logger.error "VALIDATE_TIMES: Start/process date validation failed"
        Rails.logger.error "  - UTC hour: #{time_utc.hour}, min: #{time_utc.min}"
        Rails.logger.error "  - ET hour: #{time_et.hour}, min: #{time_et.min}"
        errors.add(attr, "should be set to midnight Eastern Time")
      end
    end
  end

  module ClassMethods
    def normalizes_dates(*attrs)
      @date_attributes = attrs.map(&:to_s)
    end

    def date_attributes
      @date_attributes || []
    end
  end
end
