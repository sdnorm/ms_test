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

    # Store dates in session
    session[:start_date] = params[:start_date].presence || session[:start_date]
    session[:end_date] = params[:end_date].presence || session[:end_date]
    
    # if params[:start_date].present?
    #   session[:start_date] = Time.zone.parse(params[:start_date]).beginning_of_day.in_time_zone("Pacific Time (US & Canada)").iso8601
    # end
    
    # if params[:end_date].present?
    #   session[:end_date] = Time.zone.parse(params[:end_date]).end_of_day.in_time_zone("Pacific Time (US & Canada)").iso8601
    # end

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
    begin
      id = params[:id]
      Rails.logger.info "Received ID: #{id.inspect}"
      
      @order_sheet = OrderSheet.find(id)
      Rails.logger.info "Found OrderSheet: #{@order_sheet.inspect}"
      
      pdf = CombinePDF.new
      html = render_to_string(template: "order_sheets/show", layout: "layouts/pdf", formats: [:html], locals: {order_sheet: @order_sheet})
      Rails.logger.info "HTML rendered successfully"
      Rails.logger.info "HTML content (first 500 chars): #{html[0..500]}"
      
      grover_options = { format: "A4", timeout: 120000 }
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
          send_data pdf.to_pdf, type: "application/pdf", disposition: "attachment", filename: "OrderSheet-#{@order_sheet.id}.pdf"
        end
      end
    rescue ActiveRecord::RecordNotFound
      Rails.logger.error "Order sheet not found for ID: #{id.inspect}"
      render json: { error: 'Order sheet not found' }, status: :not_found
    rescue ArgumentError => e
      Rails.logger.error "ArgumentError in single_sheet_pdf: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      render json: { error: 'An error occurred while initializing PDF generation' }, status: :internal_server_error
    rescue StandardError => e
      Rails.logger.error "Error in single_sheet_pdf: #{e.class} - #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      render json: { error: 'An error occurred while generating the PDF' }, status: :internal_server_error
    end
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
    @order_sheet = OrderSheet.find(params[:id])
    if @order_sheet.update(order_sheet_params)
      respond_to do |format|
        flash.now[:notice] = "Order sheet was successfully updated."
        format.html { redirect_to @order_sheet, notice: "Order sheet was successfully updated." }
        # format.turbo_stream
      end
    else
      render :edit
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

  def order_sheet_status_params
    params.require(:order_sheet).permit(order_sheet_statuses_attributes: [:id, :name])
  end
end