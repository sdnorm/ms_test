# A service object for searching/filtering Order Sheets
module Searchable
  class OrderSheets < Search
    # Cache expensive results
    @@cache_expiry = 5.minutes

    def budgets
      # Use Rails cache to store the results
      Rails.cache.fetch("order_sheets_#{cache_key}", expires_in: @@cache_expiry) do
        # Start with a base relation that eager loads associations to prevent N+1 queries
        @scope = base_relation

        # Apply scopes in sequence
        @scope = scope_by_type
        @scope = scope_by_media_property
        @scope = scope_by_campaign_manager
        @scope = scope_by_geo_target
        @scope = scope_by_date

        # Determine sorting
        if params[:sort].blank?
          sorting_by = "id"
          sort_direction = :desc
        else
          sort_direction = params[:direction]
          sorting_by = params[:sort]
        end

        # Return sorted results
        @scope.sort_by_params(sorting_by, sort_direction)
      end
    end

    private

    # Generate a cache key based on the current filter parameters
    def cache_key
      key_parts = []
      key_parts << "account_#{@account.id}"
      key_parts << "type_#{@session[:type]}"
      key_parts << "media_#{@session[:media_property]}" if @session[:media_property].present?
      key_parts << "manager_#{@session[:campaign_manager]}" if @session[:campaign_manager].present?
      key_parts << "geo_#{@session[:geo_target]}" if @session[:geo_target].present?
      key_parts << "start_#{@session[:start_date]}" if @session[:start_date].present?
      key_parts << "end_#{@session[:end_date]}" if @session[:end_date].present?
      key_parts << "sort_#{params[:sort]}_#{params[:direction]}" if params[:sort].present?
      key_parts.join("_")
    end

    # Start with a base relation that eager loads all necessary associations
    def base_relation
      # Use includes to eager load associations
      scope_by_current_account_user
        .includes(:media_properties)
        .includes(:order_sheet_media_properties)
        .includes(:order_sheet_statuses)
    end

    # To do: Need to implement record scoping by account_user in Pundit
    def scope_by_current_account_user
      if current_account_user.admin?
        account.order_sheets.all
      elsif account_user.member?
        account_user.order_sheets
      else
        OrderSheet.all
      end
    end

    def scope_by_date
      return @scope unless @session[:start_date].present? || @session[:end_date].present?

      begin
        if @session[:start_date].present? && @session[:end_date].present?
          start_date = Time.zone.strptime(@session[:start_date], "%m/%d/%Y").beginning_of_day
          end_date = Time.zone.strptime(@session[:end_date], "%m/%d/%Y").end_of_day

          # Instead of directly comparing dates, we'll use a custom SQL condition that accounts for the 2AM issue
          # For dates stored with 2:00 AM UTC pattern, we need to consider them as their UTC date
          @scope.where("
            (EXTRACT(HOUR FROM effective_start_date AT TIME ZONE 'UTC') = 2 AND
             EXTRACT(MINUTE FROM effective_start_date AT TIME ZONE 'UTC') = 0 AND
             DATE(effective_start_date AT TIME ZONE 'UTC') >= ? AND
             DATE(effective_start_date AT TIME ZONE 'UTC') <= ?)
            OR
            (NOT (EXTRACT(HOUR FROM effective_start_date AT TIME ZONE 'UTC') = 2 AND
                  EXTRACT(MINUTE FROM effective_start_date AT TIME ZONE 'UTC') = 0) AND
             effective_start_date >= ? AND
             effective_start_date <= ?)
          ", start_date.to_date, end_date.to_date, start_date, end_date)
        elsif @session[:start_date].present?
          start_date = Time.zone.strptime(@session[:start_date], "%m/%d/%Y").beginning_of_day

          # Handle single date (start date only)
          @scope.where("
            (EXTRACT(HOUR FROM effective_start_date AT TIME ZONE 'UTC') = 2 AND
             EXTRACT(MINUTE FROM effective_start_date AT TIME ZONE 'UTC') = 0 AND
             DATE(effective_start_date AT TIME ZONE 'UTC') >= ?)
            OR
            (NOT (EXTRACT(HOUR FROM effective_start_date AT TIME ZONE 'UTC') = 2 AND
                  EXTRACT(MINUTE FROM effective_start_date AT TIME ZONE 'UTC') = 0) AND
             effective_start_date >= ?)
          ", start_date.to_date, start_date)
        elsif @session[:end_date].present?
          end_date = Time.zone.strptime(@session[:end_date], "%m/%d/%Y").end_of_day

          # Handle single date (end date only)
          @scope.where("
            (EXTRACT(HOUR FROM effective_start_date AT TIME ZONE 'UTC') = 2 AND
             EXTRACT(MINUTE FROM effective_start_date AT TIME ZONE 'UTC') = 0 AND
             DATE(effective_start_date AT TIME ZONE 'UTC') <= ?)
            OR
            (NOT (EXTRACT(HOUR FROM effective_start_date AT TIME ZONE 'UTC') = 2 AND
                  EXTRACT(MINUTE FROM effective_start_date AT TIME ZONE 'UTC') = 0) AND
             effective_start_date <= ?)
          ", end_date.to_date, end_date)
        else
          @scope
        end
      rescue ArgumentError => e
        Rails.logger.error "Date parsing error in scope_by_date: #{e.message}"
        Rails.logger.error "start_date: #{@session[:start_date]}, end_date: #{@session[:end_date]}"
        @scope
      end
    end

    def scope_by_type
      # Make non-base the default scope
      case session[:type]
      when "base"
        scope_by_current_account_user.base_budgets(true)
      when "non_base"
        avods = scope_by_current_account_user.avods
        externals = scope_by_current_account_user.externals
        both_avods_and_externals = avods + externals
        scope_by_current_account_user.base_budgets(false).excluding(both_avods_and_externals)
      when "avod"
        scope_by_current_account_user.avods
      when "external"
        scope_by_current_account_user.externals
      when "all"
        scope_by_current_account_user
      else
        scope_by_current_account_user.base_budgets(false)
      end
      # return @scope unless @session[:type].present?

      # begin
      #   type = @session[:type]
      #   case type
      #   when "non_base"
      #     @scope.where.not(base_budget: true)
      #   when "base"
      #     @scope.where(base_budget: true)
      #   when "avod"
      #     @scope.where(budget_type: "avod")
      #   when "external"
      #     @scope.where(budget_type: "external")
      #   when "all"
      #     @scope
      #   else
      #     @scope
      #   end
      # rescue => e
      #   Rails.logger.error "Error in scope_by_type: #{e.message}"
      #   @scope
      # end
    end

    def scope_by_media_property
      return @scope if session[:media_property].blank?

      @scope.media_properties_by("id", session[:media_property])
    end

    def scope_by_campaign_manager
      return @scope if session[:campaign_manager].blank?

      @scope.by_campaign_manager(session[:campaign_manager])
    end

    def scope_by_geo_target
      return @scope if session[:geo_target].blank?

      @scope.where(geo_target: session[:geo_target])
    end
  end
end
