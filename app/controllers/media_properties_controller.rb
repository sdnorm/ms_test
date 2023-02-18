class MediaPropertiesController < ApplicationController
  before_action :set_media_property, only: [:show, :edit, :update, :destroy]

  # Uncomment to enforce Pundit authorization
  # after_action :verify_authorized
  # rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  # GET /media_properties
  def index
    @pagy, @media_properties = pagy(MediaProperty.sort_by_params(params[:sort], sort_direction))

    # Uncomment to authorize with Pundit
    # authorize @media_properties
  end

  # GET /media_properties/1 or /media_properties/1.json
  def show
  end

  # GET /media_properties/new
  def new
    @media_property = MediaProperty.new

    # Uncomment to authorize with Pundit
    # authorize @media_property
  end

  # GET /media_properties/1/edit
  def edit
  end

  # POST /media_properties or /media_properties.json
  def create
    @media_property = MediaProperty.new(media_property_params)

    # Uncomment to authorize with Pundit
    # authorize @media_property

    respond_to do |format|
      if @media_property.save
        format.html { redirect_to @media_property, notice: "Media property was successfully created." }
        format.json { render :show, status: :created, location: @media_property }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @media_property.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /media_properties/1 or /media_properties/1.json
  def update
    respond_to do |format|
      if @media_property.update(media_property_params)
        format.html { redirect_to @media_property, notice: "Media property was successfully updated." }
        format.json { render :show, status: :ok, location: @media_property }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @media_property.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /media_properties/1 or /media_properties/1.json
  def destroy
    @media_property.destroy
    respond_to do |format|
      format.html { redirect_to media_properties_url, status: :see_other, notice: "Media property was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_media_property
    @media_property = MediaProperty.find(params[:id])

    # Uncomment to authorize with Pundit
    # authorize @media_property
  rescue ActiveRecord::RecordNotFound
    redirect_to media_properties_path
  end

  # Only allow a list of trusted parameters through.
  def media_property_params
    params.require(:media_property).permit(:name)

    # Uncomment to use Pundit permitted attributes
    # params.require(:media_property).permit(policy(@media_property).permitted_attributes)
  end
end
