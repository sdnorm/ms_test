# A service object for searching/filtering Order Sheets
module Searchable
  class OrderSheets < Search
    def budgets
      # We are fetching all scope data from rails sessions and not from params
      @scope = scope_by_type
      @scope = scope_by_media_property
      @scope = scope_by_campaign_manager
      @scope = scope_by_date
      if params[:sort] == "" || params[:sort].nil?
        sorting_by = "date_processed"
        sort_direction = :desc
      else
        sort_direction = params[:direction]
        sorting_by = params[:sort]
      end
      @scope.sort_by_params(sorting_by, sort_direction)
    end

    private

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
      return @scope unless session[:start_date].present? && session[:end_date].present?

      start_date = Date.strptime(session[:start_date], "%m/%d/%Y")
      end_date = Date.strptime(session[:end_date], "%m/%d/%Y")
      return @scope if start_date > end_date

      start_date_beginning_of_day = start_date.noon.in_time_zone(account_user.time_zone).beginning_of_day
      end_date_end_of_day = end_date.noon.in_time_zone(account_user.time_zone).end_of_day

      @scope.overlapping_date_range(start_date_beginning_of_day.utc, end_date_end_of_day.utc)
    end

    def scope_by_type
      # Make non-base the default scope
      case session[:type]
      when "base"
        scope_by_current_account_user.base_budgets(true)
      when "non_base"
        # sheets = scope_by_current_account_user.base_budgets(false).where.not(budget_type: ["avod", "external"], id: [296, 297])
        # avod_and_externals = scope_by_current_account_user.where(avod_budget: true).or(budget_type: ["avod", "external"])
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
    end

    def scope_by_media_property
      return @scope if session[:media_property].blank?

      @scope.media_properties_by("id", session[:media_property])
    end

    def scope_by_campaign_manager
      return @scope if session[:campaign_manager].blank?

      @scope.by_campaign_manager(session[:campaign_manager])
    end
  end
end
