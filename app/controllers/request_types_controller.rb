class RequestTypesController < ApplicationController
  before_action :set_request_type, only: [:show, :edit, :update, :destroy]

  # Uncomment to enforce Pundit authorization
  # after_action :verify_authorized
  # rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  # GET /request_types
  def index
    @pagy, @request_types = pagy(RequestType.sort_by_params(params[:sort], sort_direction))

    # Uncomment to authorize with Pundit
    # authorize @request_types
  end

  # GET /request_types/1 or /request_types/1.json
  def show
  end

  # GET /request_types/new
  def new
    @request_type = RequestType.new

    # Uncomment to authorize with Pundit
    # authorize @request_type
  end

  # GET /request_types/1/edit
  def edit
  end

  # POST /request_types or /request_types.json
  def create
    @request_type = RequestType.new(request_type_params)

    # Uncomment to authorize with Pundit
    # authorize @request_type

    respond_to do |format|
      if @request_type.save
        format.html { redirect_to @request_type, notice: "Request type was successfully created." }
        format.json { render :show, status: :created, location: @request_type }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @request_type.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /request_types/1 or /request_types/1.json
  def update
    respond_to do |format|
      if @request_type.update(request_type_params)
        format.html { redirect_to @request_type, notice: "Request type was successfully updated." }
        format.json { render :show, status: :ok, location: @request_type }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @request_type.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /request_types/1 or /request_types/1.json
  def destroy
    @request_type.destroy
    respond_to do |format|
      format.html { redirect_to request_types_url, status: :see_other, notice: "Request type was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_request_type
    @request_type = RequestType.find(params[:id])

    # Uncomment to authorize with Pundit
    # authorize @request_type
  rescue ActiveRecord::RecordNotFound
    redirect_to request_types_path
  end

  # Only allow a list of trusted parameters through.
  def request_type_params
    params.require(:request_type).permit(:name)

    # Uncomment to use Pundit permitted attributes
    # params.require(:request_type).permit(policy(@request_type).permitted_attributes)
  end
end
