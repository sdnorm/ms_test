class OrderSheetsController < ApplicationController
  require "csv"
  before_action :set_session, only: :index
  before_action :set_order_sheet, only: [:show, :edit, :update, :destroy, :single_sheet_pdf]
  before_action :set_media_properties, only: [:new, :create, :edit, :order_sheet_media_property_field]
  before_action :set_paper_trail_whodunnit

  # Uncomment to enforce Pundit authorization
  # after_action :verify_authorized
  # rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  # GET /order_sheets
  def index
    reset_session_variables if params[:clear]

    @order_sheets = OrderSheet.all
    @order_sheets = order_sheets_service
    @type = session[:type]
    @media_property = session[:media_property]
    @campaign_manager = session[:campaign_manager]

    @order_sheet_total_budget = @order_sheets.sum(:budget_amount)
    @pagy, @order_sheets = pagy(@order_sheets)

    respond_to do |format|
      format.html
      format.pdf do
        authorize OrderSheet, :generate_pdf?

        html = render_to_string(template: "order_sheets/index", layout: "layouts/pdf", formats: [:html], locals: {order_sheets: @order_sheets})
        # pdf = Grover.new(html, format: "A4")
        pdf = Grover.new(html, format: "A4", margin: {top: "0px", bottom: "0px", left: "0px", right: "0px"})
        send_data pdf.to_pdf, filename: format("OrderSheets-%s.pdf", date_time), type: "application/pdf", disposition: "attachment"
      end
      format.csv do
        # Set up headers and data
        headers = csv_headers
        data = order_sheets_for_csv
        csv_data = CsvGenerator.new(headers, data).generate

        # Send CSV as a downloadable file
        render csv: csv_data, :filename => "OrderSheets-#{date_time}.csv", layout: false
      end
    end
  end

  # GET /order_sheets/1 or /order_sheets/1.json
  def show
    respond_to do |format|
      format.html
      format.pdf do
        authorize OrderSheet, :generate_pdf?

        html = render_to_string(template: "order_sheets/show", layout: "layouts/pdf", formats: [:html], locals: {order_sheet: @order_sheet})
        pdf = Grover.new(html, format: "A4")

        send_data pdf.to_pdf, type: "application/pdf", disposition: "attachment"

        # html = render_to_string(template: "order_sheets/show", layout: "layouts/pdf", formats: [:html], locals: {order_sheet: @order_sheet})
        # pdf = Grover.new(html, format: "A4", margin: {top: "0px", bottom: "0px", left: "0px", right: "0px"})
        # send_data pdf.to_pdf, filename: format("OrderSheet-%s-%s.pdf", @order_sheet.name, date_time), type: "application/pdf", disposition: "attachment"
      end
    end
  end

  def single_sheet_pdf
    pdf = CombinePDF.new
    begin
      html = render_to_string(template: "order_sheets/show", layout: "layouts/pdf", formats: [:html], locals: {order_sheet: @order_sheet})
      Rails.logger.info "HTML rendered successfully for order sheet #{@order_sheet.id}"

      grover_pdf = Grover.new(html, format: "A4")
      Rails.logger.info "Grover instance created for order sheet #{@order_sheet.id}"

      pdf_content = grover_pdf.to_pdf
      Rails.logger.info "PDF generated successfully for order sheet #{@order_sheet.id}"

      pdf << CombinePDF.parse(pdf_content)
      Rails.logger.info "PDF added to CombinePDF for order sheet #{@order_sheet.id}"

      respond_to do |format|
        format.pdf do
          send_data pdf.to_pdf,
            type: "application/pdf",
            disposition: "attachment"
        end
      end
    rescue => e
      Rails.logger.error "PDF generation failed for order sheet #{@order_sheet.id}: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      render plain: "PDF generation failed. Please try again later.", status: :internal_server_error
    end
  end

  # GET /order_sheets/new
  def new
    order_sheet = OrderSheet.find_by(id: params[:order_sheet])
    @order_sheet ||= order_sheet.dup
    @order_sheet ||= OrderSheet.new
    @general_budget_selected = true
    @external_budget_selected = true

    if order_sheet.present?
      # This returns a collection of duped order_sheet_media_properties but with
      # id: nil and order_sheet_id: nil
      @order_sheet.order_sheet_media_properties =
        order_sheet.order_sheet_media_properties.each_with_object([]) do |osmp, arr|
          # osmp = order_sheet_media_property
          arr << osmp.dup
        end.each { |os| os.order_sheet_id = nil }
    else
      @order_sheet.order_sheet_media_properties.build
    end

    flash.now[:alert] = "You are cloning #{order_sheet.name}." if order_sheet.present?
    # Uncomment to authorize with Pundit
    # authorize @order_sheet
  end

  # GET /order_sheets/1/edit
  def edit
    # @request_types = RequestType.all
    # @media_types = MediaType.all

    @order_sheet.order_sheet_statuses.build
  end

  # POST /order_sheets or /order_sheets.json
  def create
    @order_sheet = OrderSheet.new(order_sheet_params)

    # Uncomment to authorize with Pundit
    # authorize @order_sheet

    # @order_sheet.effective_start_date = Date.strptime(params[:order_sheet][:effective_start_date].to_s, "%m/%d/%Y")
    # @order_sheet.effective_end_date = Date.strptime(params[:order_sheet][:effective_end_date].to_s, "%m/%d/%Y")

    @order_sheet.status = 0
    @order_sheet.user = current_user
    @order_sheet.account = current_account

    respond_to do |format|
      if @order_sheet.save
        @order_sheet.after_create_actions
        format.html { redirect_to @order_sheet, notice: "Order sheet was successfully created." }
        format.json { render :show, status: :created, location: @order_sheet }
      else
        format.html { render :new, status: :unprocessable_entity, media_properties: @media_properties }
        format.json { render json: @order_sheet.errors, status: :unprocessable_entity, media_properties: @media_properties }
      end
    end
  end

  # PATCH/PUT /order_sheets/1 or /order_sheets/1.json
  def update
    # if params[:order_sheet][:attachments]
    #   params[:order_sheet][:attachments].each do |attachment|
    #     @order_sheet.attachments.attach(attachment)
    #   end
    # end
    @order_sheet = OrderSheet.find(params[:id])

    # Only attach new files if they are present
    if params[:order_sheet][:attachments]
      @order_sheet.attachments.attach(params[:order_sheet][:attachments])
    end
    respond_to do |format|
      if @order_sheet.update(order_sheet_params.except(:attachments))
        @order_sheet.after_update_actions
        format.html { redirect_to @order_sheet, notice: "Order sheet was successfully updated." }
        format.json { render :show, status: :ok, location: @order_sheet }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @order_sheet.errors, status: :unprocessable_entity }
      end
    end
  end

  def delete_attachment
    @order_sheet = OrderSheet.find(params[:order_sheet_id])
    # Assuming attachments are stored using Active Storage
    attachment = @order_sheet.attachments.find(params[:id])
    attachment.purge
    redirect_to edit_order_sheet_path(@order_sheet), notice: "Attachment was successfully deleted."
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
  end

  def generate_pdfs
    authorize OrderSheet, :generate_pdf?

    order_sheets = OrderSheet.where(id: session[:selected_ids])

    pdf = CombinePDF.new
    order_sheets.each do |order_sheet|
      @order_sheet = order_sheet
      html = render_to_string(template: "order_sheets/show", layout: "layouts/pdf", formats: [:html], locals: {order_sheet: @order_sheet})
      grover_pdf = Grover.new(html, format: "A4")
      pdf << CombinePDF.parse(grover_pdf.to_pdf)
    end

    respond_to do |format|
      format.pdf do
        send_data pdf.to_pdf, type: "application/pdf", disposition: "attachment"
      end
    end
  end

  # This persists all of the un/selected checkboxes by saving it in session
  def selected_checkboxes
    selected_ids = params[:selected_ids].split(",").present? ? params[:selected_ids].split(",").map!(&:to_i) : session[:selected_ids]
    deselected_ids = params[:deselected_ids].split(",").map!(&:to_i) || []
    ids = selected_ids - deselected_ids
    session[:selected_ids] ||= []

    if deselected_ids.present?
      session[:selected_ids] -= deselected_ids
    else
      session[:selected_ids] << ids
    end
    session[:selected_ids] = session[:selected_ids].flatten.uniq.map!(&:to_i)

    render json: {}, status: :ok
  end

  private

  def reset_session_variables
    session_variables.each do |variable|
      session.send(:delete, variable) && params.send(:delete, variable)
    end
  end

  # To dynamically store filters in session,
  # add the filter variable/params to the session_variables array
  def set_session
    session_variables.each do |variable|
      session[variable] = params[variable] || session[variable]
    end
  end

  def session_variables
    %i[type start_date end_date media_property campaign_manager selected_ids]
  end

  def csv_headers
    OrderSheet::CSV_HEADERS
  end

  def order_sheets_for_csv
    OrderSheet.where(id: session[:selected_ids]).order(id: :asc).map do |sheet|
      [
        sheet.id, # Matches "Order Sheet #"
        sheet.name, # Matches "Name"
        sheet.budget_amount, # Matches "Budget"
        sheet.status, # Matches "Status"
        sheet.progress, # "Progress" is missing in the provided array
        sheet.date_processed, # Matches "Date Processed"
        sheet.effective_start_date, # Matches "Start Date"
        sheet.effective_end_date, # Matches "End Date"
        sheet.budget_type, # Matches "Budget Type"
        sheet.general_budget_type, # Matches "General Budget Type", assuming it's the correct field for "Budget Type"
        sheet.media_type, # Matches "Media Type"
        sheet.request_type, # Matches "Request Type"
        sheet.budget_assignment, # Matches "Budget Assignment"
        sheet.order_sheet_media_properties.first&.media_property&.name, # Matches "Media Property"
        sheet.geo_target # Matches "Geo Target"
      ]
    end
  end

  def date_time
    DateTime.now.strftime("%b%m%Y%I%M%p")
  end

  def order_sheets_service
    Searchable::OrderSheets.new(current_user, current_account, params, @order_sheets, current_account_user, session).budgets
  end

  def set_media_properties
    @media_properties = MediaProperty.all.order(:name)
  end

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
      :external_budget_type,
      :budget_amount,
      :name,
      :budget_amount_type,
      :campaign_manager,
      :geo_target,
      :media_type,
      :progress,
      attachments: [],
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
