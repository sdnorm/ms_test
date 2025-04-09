class OrderSheetsController < ApplicationController
  include DateFormattable
  require "csv"
  before_action :set_session, only: :index
  before_action :set_order_sheet, only: [:show, :edit, :update, :destroy, :single_sheet_pdf, :show_pdf]
  before_action :set_media_properties, only: [:new, :create, :edit, :order_sheet_media_property_field]
  before_action :set_paper_trail_whodunnit

  # Uncomment to enforce Pundit authorization
  # after_action :verify_authorized
  # rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  # GET /order_sheets
  def index
    Rails.logger.info "Entering index method"
    reset_session_variables if params[:clear]

    flash.now[:alert] = params[:alert] if params[:alert].present?

    session[:start_date] = params[:start_date].presence || session[:start_date]
    session[:end_date] = params[:end_date].presence || session[:end_date]
    session[:type] = params[:type].presence || session[:type] || "non_base"
    @type = session[:type]

    @order_sheets = order_sheets_service
    @order_sheet_total_budget = @order_sheets.sum(:budget_amount)
    @pagy, @order_sheets = pagy(@order_sheets)

    respond_to do |format|
      format.html
      format.csv do
        if session[:selected_ids].blank?
          redirect_to order_sheets_path, alert: "Please select at least one order sheet to generate a CSV."
          return
        end
        csv_data = CSV.generate(headers: true) do |csv|
          csv << csv_headers
          order_sheets_for_csv.each do |row|
            csv << row
          end
        end
        send_data csv_data, filename: "order_sheets-#{date_time}.csv"
      end
      format.pdf do
        Rails.logger.info "Starting PDF generation for index"
        authorize OrderSheet, :generate_pdf?

        if session[:selected_ids].blank?
          redirect_to order_sheets_path, alert: "Please select at least one order sheet to generate a PDF."
          return
        end

        pdf = generate_index_pdf(@order_sheets)
        send_data pdf, filename: "OrderSheets-#{date_time}.pdf", type: "application/pdf", disposition: "inline"
      rescue => e
        Rails.logger.error "Error generating index PDF: #{e.class} - #{e.message}"
        Rails.logger.error e.backtrace.join("\n")
        redirect_to order_sheets_path, alert: "There was an error generating the PDF. Please try again."
      end
    end
  end

  # GET /order_sheets/1 or /order_sheets/1.json
  def show
    respond_to do |format|
      format.html
      format.pdf do
        authorize OrderSheet, :generate_pdf?
        pdf = @order_sheet.generate_pdf(current_user)
        send_data pdf, filename: "order_sheet_#{@order_sheet.id}.pdf", type: "application/pdf", disposition: "inline"
      end
    end
  end

  def single_sheet_pdf
    id = params[:id]
    Rails.logger.info "Received ID: #{id.inspect}"

    @order_sheet = OrderSheet.find(id)
    Rails.logger.info "Found OrderSheet: #{@order_sheet.inspect}"

    pdf = CombinePDF.new
    html = render_to_string(template: "order_sheets/show", layout: "layouts/pdf", formats: [:html], locals: {order_sheet: @order_sheet})
    Rails.logger.info "HTML rendered successfully"
    Rails.logger.info "HTML content (first 500 chars): #{html[0..500]}"

    grover_options = {format: "A4", timeout: 120000}
    Rails.logger.info "Grover options: #{grover_options.inspect}"

    grover_pdf = nil
    begin
      grover_pdf = Grover.new(html, **grover_options)
      Rails.logger.info "Grover instance created successfully"
    rescue => e
      Rails.logger.error "Error creating Grover instance: #{e.class} - #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      raise
    end

    pdf_content = grover_pdf.to_pdf
    Rails.logger.info "PDF generated successfully"

    pdf << CombinePDF.parse(pdf_content)

    respond_to do |format|
      format.pdf do
        send_data pdf.to_pdf, type: "application/pdf", disposition: "inline", filename: "OrderSheet-#{@order_sheet.id}.pdf"
      end
    end
  rescue ActiveRecord::RecordNotFound
    Rails.logger.error "Order sheet not found for ID: #{id.inspect}"
    render json: {error: "Order sheet not found"}, status: :not_found
  rescue ArgumentError => e
    Rails.logger.error "ArgumentError in single_sheet_pdf: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    render json: {error: "An error occurred while initializing PDF generation"}, status: :internal_server_error
  rescue => e
    Rails.logger.error "Error in single_sheet_pdf: #{e.class} - #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    render json: {error: "An error occurred while generating the PDF"}, status: :internal_server_error
  end

  # GET /order_sheets/new
  def new
    order_sheet = OrderSheet.find_by(id: params[:order_sheet])
    @order_sheet = order_sheet.present? ? order_sheet.dup : OrderSheet.new
    @general_budget_selected = true
    @external_budget_selected = true

    if order_sheet.present?
      # Clone associated order_sheet_media_properties
      @order_sheet.order_sheet_media_properties = order_sheet.order_sheet_media_properties.map do |osmp|
        new_osmp = osmp.dup
        new_osmp.order_sheet = @order_sheet
        new_osmp
      end

      flash.now[:alert] = "You are cloning #{order_sheet.name}."
    else
      @order_sheet.order_sheet_media_properties.build
    end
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

    normalize_date_params

    @order_sheet.status = 0
    @order_sheet.user = current_user
    @order_sheet.account = current_account

    respond_to do |format|
      if @order_sheet.save
        @order_sheet.after_create_actions
        format.html { redirect_to @order_sheet, notice: "Order sheet was successfully created." }
        format.json { render :show, status: :created, location: @order_sheet }
      else
        Rails.logger.error "Create failed: #{@order_sheet.errors.full_messages.join(", ")}"
        flash.now[:alert] = @order_sheet.errors.full_messages.join(", ")
        format.html { render :new, status: :unprocessable_entity, media_properties: @media_properties }
        format.json { render json: @order_sheet.errors, status: :unprocessable_entity, media_properties: @media_properties }
      end
    end
  end

  # PATCH/PUT /order_sheets/1 or /order_sheets/1.json
  def update
    @order_sheet = OrderSheet.find(params[:id])
    if @order_sheet.update!(order_sheet_params)
      respond_to do |format|
        flash.now[:notice] = "Order sheet was successfully updated."
        format.html { redirect_to @order_sheet, notice: "Order sheet was successfully updated." }
        # format.turbo_stream
      end
    else
      Rails.logger.error "Update failed: #{@order_sheet.errors.full_messages.join(", ")}"
      flash.now[:alert] = @order_sheet.errors.full_messages.join(", ")
      render :edit, status: :unprocessable_entity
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
    request.format = :pdf
    authorize OrderSheet, :generate_pdf?

    Rails.logger.info "Requested formats: #{request.formats}"

    if session[:selected_ids].blank?
      redirect_to order_sheets_path, alert: "Please select at least one order sheet to generate bulk PDFs."
      return
    end

    order_sheets = OrderSheet.where(id: session[:selected_ids])
    combined_pdf = CombinePDF.new

    order_sheets.each do |order_sheet|
      pdf_content = order_sheet.generate_pdf(current_user)

      order_sheet.attachments.map do |a|
        a.blob&.filename.to_s.encode("Windows-1252", invalid: :replace, undef: :replace, replace: "")
      end

      combined_pdf << CombinePDF.parse(pdf_content)
    end

    respond_to do |format|
      format.pdf do
        send_data combined_pdf.to_pdf,
          filename: "bulk_order_sheets.pdf",
          type: "application/pdf",
          disposition: "inline"
      end
    end
  rescue => e
    Rails.logger.error "Error in generate_pdfs: #{e.class} - #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    redirect_to order_sheets_path, alert: "There was an error generating the PDFs. Please try again."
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

  def update_status
    @order_sheet = OrderSheet.find(params[:id])
    if @order_sheet.update(order_sheet_params)
      flash.now[:notice] = "Status updated successfully"
    else
      flash.now[:alert] = "Failed to update status"
    end
    respond_to do |format|
      format.turbo_stream
    end
  end

  def update_progress
    @order_sheet = OrderSheet.find(params[:id])
    if @order_sheet.update(order_sheet_params)
      flash.now[:notice] = "Progress updated successfully"
    else
      flash.now[:alert] = "Failed to update progress"
    end
    respond_to do |format|
      format.turbo_stream
    end
  end

  def show_pdf
    authorize OrderSheet, :generate_pdf?
    pdf = @order_sheet.generate_pdf(current_user)
    send_data pdf, filename: "order_sheet_#{@order_sheet.id}.pdf", type: "application/pdf", disposition: "inline"
  rescue => e
    Rails.logger.error "Error generating PDF: #{e.class} - #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    redirect_to order_sheet_path(@order_sheet), alert: "There was an error generating the PDF. Please try again."
  end

  def dashboard_pdf
    Rails.logger.info "Starting dashboard PDF generation"
    authorize OrderSheet, :generate_pdf?

    # Get the same data as index
    @order_sheets = order_sheets_service
    @order_sheet_total_budget = @order_sheets.sum(:budget_amount)

    pdf = generate_index_pdf(@order_sheets)
    send_data pdf,
      filename: "OrderSheets-Dashboard-#{date_time}.pdf",
      type: "application/pdf",
      disposition: "inline"
  rescue => e
    Rails.logger.error "Error generating dashboard PDF: #{e.class} - #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    redirect_to order_sheets_path, alert: "There was an error generating the PDF. Please try again."
  end

  def check_selected
    # Make sure we're checking for actual selected IDs, not just the presence of the session key
    has_selected = session[:selected_ids].present? && session[:selected_ids].any?
    render json: {has_selected: has_selected}, status: :ok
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
    %i[type start_date end_date media_property campaign_manager geo_target selected_ids]
  end

  def csv_headers
    OrderSheet::CSV_HEADERS
  end

  def order_sheets_for_csv
    OrderSheet.where(id: session[:selected_ids]).order(id: :asc).map do |sheet|
      [
        sheet.id,                                                   # Sheet #
        sheet.name,                                                 # Name
        ActiveSupport::NumberHelper.number_to_currency(sheet.budget_amount), # Budget Amount
        sheet.progress,                                             # Progress
        format_date(sheet.date_processed),                          # Date Processed
        format_date(sheet.effective_start_date),                    # Start Date
        format_date(sheet.effective_end_date),                      # End Date
        sheet.campaign_manager,                                     # Campaign Manager
        sheet.geo_target,                                           # Geo Target
        if sheet.budget_type == "general"
          "General - #{sheet.general_budget_type}"
        elsif sheet.budget_type == "external"
          "External - #{sheet.external_budget_type}"
        else
          sheet.budget_type&.titleize
        end,                                                        # General/External Budget Type
        sheet.request_type&.titleize,                               # Request Type
        sheet.media_type&.titleize,                                 # Media Type
        sheet.order_sheet_media_properties.map(&:media_property).compact.map(&:name).join(", ") # Media Property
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

  def order_sheet_status_params
    params.require(:order_sheet).permit(order_sheet_statuses_attributes: [:id, :name])
  end

  def generate_index_pdf(order_sheets)
    Rails.logger.info "Starting PDF generation for index"
    pdf = Prawn::Document.new(page_size: "A4", page_layout: :landscape, margin: 20)
    pdf.font "Helvetica"
    pdf.font_size 7

    # Title and total budget
    pdf.text "Order Sheets Report", size: 14, style: :bold
    pdf.text "Total Budget: #{ActiveSupport::NumberHelper.number_to_currency(@order_sheet_total_budget)}", size: 10
    pdf.move_down 10

    # Filter information
    if session[:start_date].present? || session[:end_date].present? || session[:media_property].present? || session[:campaign_manager].present? || session[:geo_target].present?
      filters = []
      filters << "Date Range: #{session[:start_date]} - #{session[:end_date]}" if session[:start_date].present? || session[:end_date].present?
      filters << "Media Property: #{session[:media_property]}" if session[:media_property].present?
      filters << "Campaign Manager: #{session[:campaign_manager]}" if session[:campaign_manager].present?
      filters << "Geo Target: #{session[:geo_target]}" if session[:geo_target].present?
      pdf.text "Filters: #{filters.join(" | ")}", size: 8
      pdf.move_down 10
    end

    # Table headers
    headers = [
      "Sheet #",
      "Name",
      "Budget Amount",
      "Progress",
      "Date Processed",
      "Start Date",
      "End Date",
      "Campaign Manager",
      "Geo Target",
      "Budget Type",
      "Request Type",
      "Media Type",
      "Media Property"
    ]

    # Table data
    data = [headers]
    order_sheets.each do |sheet|
      data << [
        sheet.id,
        sheet.name,
        ActiveSupport::NumberHelper.number_to_currency(sheet.budget_amount),
        sheet.progress,
        format_date(sheet.date_processed),
        format_date(sheet.effective_start_date),
        format_date(sheet.effective_end_date),
        sheet.campaign_manager,
        sheet.geo_target,
        if sheet.budget_type == "general"
          "General - #{sheet.general_budget_type}"
        elsif sheet.budget_type == "external"
          "External - #{sheet.external_budget_type}"
        else
          sheet.budget_type&.titleize
        end,
        sheet.request_type&.titleize,
        sheet.media_type&.titleize,
        sheet.order_sheet_media_properties.map(&:media_property).compact.map(&:name).join(", ")
      ]
    end

    # Create table with adjusted column widths for landscape
    pdf.table(data, header: true, cell_style: {size: 7, padding: [2, 2]}) do |t|
      t.row(0).font_style = :bold
      t.row(0).background_color = "DDDDDD"
      t.cells.borders = [:bottom, :top]
      t.cells.border_width = 0.5
      t.cells.border_color = "AAAAAA"

      # Adjust column widths to fit within available space
      t.column(0).width = 40   # Sheet #
      t.column(1).width = 100  # Name
      t.column(2).width = 60   # Budget Amount
      t.column(3).width = 55   # Progress
      t.column(4).width = 55   # Date Processed
      t.column(5).width = 50   # Start Date
      t.column(6).width = 50   # End Date
      t.column(7).width = 65   # Campaign Manager
      t.column(8).width = 60   # Geo Target
      t.column(9).width = 60   # Budget Type
      t.column(12).width = 60  # Request Type
      t.column(13).width = 60  # Media Type
      t.column(14).width = 80  # Media Property
    end

    Rails.logger.info "PDF generation completed successfully"
    pdf.render
  rescue => e
    Rails.logger.error "Error in generate_index_pdf: #{e.class} - #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    raise "PDF generation failed: #{e.message}"
  end

  def normalize_date_params
    return unless params[:order_sheet].present?

    eastern_tz = ActiveSupport::TimeZone["Eastern Time (US & Canada)"]

    # Format the dates in params if they exist
    if params[:order_sheet][:effective_start_date].present?
      date = params[:order_sheet][:effective_start_date]
      # Parse the date and set the time to midnight Eastern
      date_obj = eastern_tz.parse(date.to_s)
      if date_obj
        params[:order_sheet][:effective_start_date] = date_obj.beginning_of_day
      end
    end

    if params[:order_sheet][:effective_end_date].present?
      date = params[:order_sheet][:effective_end_date]
      # Parse the date and set the time to 11:59 PM Eastern
      date_obj = eastern_tz.parse(date.to_s)
      if date_obj
        params[:order_sheet][:effective_end_date] = date_obj.end_of_day
      end
    end

    if params[:order_sheet][:date_processed].present?
      date = params[:order_sheet][:date_processed]
      # Parse the date and set the time to midnight Eastern
      date_obj = eastern_tz.parse(date.to_s)
      if date_obj
        params[:order_sheet][:date_processed] = date_obj.beginning_of_day
      end
    end
  end
end
