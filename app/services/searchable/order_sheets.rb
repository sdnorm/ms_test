# A service object for searching/filtering Order Sheets
module Searchable
  class OrderSheets < Search
    def budgets
      # We are fetching all scope data from rails sessions and not from params
      @scope = scope_by_type
      @scope = scope_by_media_property
      @scope = scope_by_campaign_manager
      @scope = scope_by_geo_target
      @scope = scope_by_date
      if params[:sort] == "" || params[:sort].nil?
        sorting_by = "id"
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
      return @scope unless @session[:start_date].present? || @session[:end_date].present?

      begin
        if @session[:start_date].present? && @session[:end_date].present?
          start_date = Time.zone.strptime(@session[:start_date], "%m/%d/%Y").beginning_of_day
          end_date = Time.zone.strptime(@session[:end_date], "%m/%d/%Y").end_of_day

          @scope.where(
            "effective_start_date BETWEEN ? AND ? OR effective_end_date BETWEEN ? AND ? OR (effective_start_date <= ? AND effective_end_date >= ?)",
            start_date, end_date,
            start_date, end_date,
            start_date, end_date
          )
        elsif @session[:start_date].present?
          start_date = Time.zone.strptime(@session[:start_date], "%m/%d/%Y").beginning_of_day
          @scope.where("effective_start_date >= ?", start_date)
        elsif @session[:end_date].present?
          end_date = Time.zone.strptime(@session[:end_date], "%m/%d/%Y").end_of_day
          @scope.where("effective_end_date <= ?", end_date)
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
