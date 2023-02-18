class MediaTypesController < ApplicationController
  before_action :set_media_type, only: [:show, :edit, :update, :destroy]

  # Uncomment to enforce Pundit authorization
  # after_action :verify_authorized
  # rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  # GET /media_types
  def index
    @pagy, @media_types = pagy(MediaType.sort_by_params(params[:sort], sort_direction))

    # Uncomment to authorize with Pundit
    # authorize @media_types
  end

  # GET /media_types/1 or /media_types/1.json
  def show
  end

  # GET /media_types/new
  def new
    @media_type = MediaType.new

    # Uncomment to authorize with Pundit
    # authorize @media_type
  end

  # GET /media_types/1/edit
  def edit
  end

  # POST /media_types or /media_types.json
  def create
    @media_type = MediaType.new(media_type_params)

    # Uncomment to authorize with Pundit
    # authorize @media_type

    respond_to do |format|
      if @media_type.save
        format.html { redirect_to @media_type, notice: "Media type was successfully created." }
        format.json { render :show, status: :created, location: @media_type }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @media_type.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /media_types/1 or /media_types/1.json
  def update
    respond_to do |format|
      if @media_type.update(media_type_params)
        format.html { redirect_to @media_type, notice: "Media type was successfully updated." }
        format.json { render :show, status: :ok, location: @media_type }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @media_type.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /media_types/1 or /media_types/1.json
  def destroy
    @media_type.destroy
    respond_to do |format|
      format.html { redirect_to media_types_url, status: :see_other, notice: "Media type was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_media_type
    @media_type = MediaType.find(params[:id])

    # Uncomment to authorize with Pundit
    # authorize @media_type
  rescue ActiveRecord::RecordNotFound
    redirect_to media_types_path
  end

  # Only allow a list of trusted parameters through.
  def media_type_params
    params.require(:media_type).permit(:name)

    # Uncomment to use Pundit permitted attributes
    # params.require(:media_type).permit(policy(@media_type).permitted_attributes)
  end
end
