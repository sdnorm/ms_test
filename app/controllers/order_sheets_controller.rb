class OrderSheetsController < ApplicationController
  before_action :set_order_sheet, only: [:show, :edit, :update, :destroy]

  # Uncomment to enforce Pundit authorization
  # after_action :verify_authorized
  # rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  # GET /order_sheets
  def index
    if current_account_user.admin?
      order_sheets = if params[:sort].present?
        current_account.order_sheets.sort_by_params(params[:sort], sort_direction)
      else
        current_account.order_sheets.order(name: :desc)
      end
    elsif current_account_user.member?
      order_sheets = current_user.order_sheets.sort_by_params(params[:sort], sort_direction)
    elsif current_user.admin?
      order_sheets = current_account.order_sheets.sort_by_params(params[:sort], sort_direction)
    end
    @order_sheet_total_budget = order_sheets.sum(:budget_amount)
    @pagy, @order_sheets = pagy(order_sheets)

    # Uncomment to authorize with Pundit
    # authorize @order_sheets
  end

  def base_budget_sheets
    if current_account_user.admin?
      order_sheets = if params[:sort].present?
        current_account.order_sheets.where(base_budget: true).sort_by_params(params[:sort], sort_direction)
      else
        current_account.order_sheets.where(base_budget: true).order(name: :desc)
      end
    elsif current_account_user.member?
      order_sheets = current_user.order_sheets.where(base_budget: true).sort_by_params(params[:sort], sort_direction)
    elsif current_user.admin?
      order_sheets = OrderSheet.where(base_budget: true).sort_by_params(params[:sort], sort_direction)
    end
    @order_sheet_total_budget = order_sheets.sum(:budget_amount)
    @pagy, @order_sheets = pagy(order_sheets)
  end

  def non_base_budget_sheets
    if current_account_user.admin?
      order_sheets = if params[:sort].present?
        current_account.order_sheets.where(base_budget: false).sort_by_params(params[:sort], sort_direction)
      else
        current_account.order_sheets.where(base_budget: false).order(name: :desc)
      end
    elsif current_account_user.member?
      order_sheets = current_user.order_sheets.where(base_budget: false).sort_by_params(params[:sort], sort_direction)
    elsif current_user.admin?
      order_sheets = OrderSheet.where(base_budget: false).sort_by_params(params[:sort], sort_direction)
    end
    @order_sheet_total_budget = order_sheets.sum(:budget_amount)
    @pagy, @order_sheets = pagy(order_sheets)
  end

  def avod_sheets
    if current_account_user.admin?
      order_sheets = if params[:sort].present?
        current_account.order_sheets.where(budget_type: "avod").sort_by_params(params[:sort], sort_direction)
      else
        current_account.order_sheets.where(budget_type: "avod").order(name: :desc)
      end
    elsif current_account_user.member?
      order_sheets = current_user.order_sheets.where(budget_type: "avod").sort_by_params(params[:sort], sort_direction)
    elsif current_user.admin?
      order_sheets = OrderSheet.where(budget_type: "avod").sort_by_params(params[:sort], sort_direction)
    end
    @order_sheet_total_budget = order_sheets.sum(:budget_amount)
    @pagy, @order_sheets = pagy(order_sheets)
  end

  # GET /order_sheets/1 or /order_sheets/1.json
  def show
  end

  # GET /order_sheets/new
  def new
    @order_sheet = OrderSheet.new
    @media_properties = MediaProperty.all
    @order_sheet.order_sheet_media_properties.build

    @general_budget_selected = true

    # Uncomment to authorize with Pundit
    # authorize @order_sheet
  end

  # GET /order_sheets/1/edit
  def edit
    # @request_types = RequestType.all
    # @media_types = MediaType.all
    @media_properties = MediaProperty.all

    @order_sheet.order_sheet_statuses.build
  end

  # POST /order_sheets or /order_sheets.json
  def create
    @order_sheet = OrderSheet.new(order_sheet_params)

    # Uncomment to authorize with Pundit
    # authorize @order_sheet

    @order_sheet.status = 0
    @order_sheet.user = current_user
    @order_sheet.account = current_account

    respond_to do |format|
      if @order_sheet.save
        format.html { redirect_to @order_sheet, notice: "Order sheet was successfully created." }
        format.json { render :show, status: :created, location: @order_sheet }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @order_sheet.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /order_sheets/1 or /order_sheets/1.json
  def update
    respond_to do |format|
      if @order_sheet.update(order_sheet_params)
        format.html { redirect_to @order_sheet, notice: "Order sheet was successfully updated." }
        format.json { render :show, status: :ok, location: @order_sheet }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @order_sheet.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /order_sheets/1 or /order_sheets/1.json
  def destroy
    @order_sheet.destroy
    respond_to do |format|
      format.html { redirect_to order_sheets_url, status: :see_other, notice: "Order sheet was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  def order_sheet_request_type_field
    @request_types = RequestType.all
  end

  # def order_sheet_media_type_field
  #   @media_types = MediaType.all
  # end

  def order_sheet_media_property_field
    @media_properties = MediaProperty.all
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_order_sheet
    @order_sheet = OrderSheet.find(params[:id])

    # Uncomment to authorize with Pundit
    # authorize @order_sheet
  rescue ActiveRecord::RecordNotFound
    redirect_to order_sheets_path
  end

  # Only allow a list of trusted parameters through.
  def order_sheet_params
    params.require(:order_sheet).permit(
      :effective_start_date,
      :effective_end_date,
      :date_processed,
      :notes,
      :base_budget,
      :budget_type,
      :budget_assignment,
      :media_type,
      :request_type,
      :general_budget_type,
      :budget_amount,
      :name,
      order_sheet_statuses_attributes: [
        :id,
        :name
      ],
      order_sheet_media_properties_attributes: [
        :id,
        :media_property_id,
        :budget
      ]
    )

    # Uncomment to use Pundit permitted attributes
    # params.require(:order_sheet).permit(policy(@order_sheet).permitted_attributes)
  end
end
