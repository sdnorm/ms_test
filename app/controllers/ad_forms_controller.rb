class AdFormsController < ApplicationController
  before_action :set_ad_form, only: [:show, :edit, :update, :destroy]

  # Uncomment to enforce Pundit authorization
  # after_action :verify_authorized
  # rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  # GET /ad_forms
  def index
    @pagy, @ad_forms = pagy(AdForm.sort_by_params(params[:sort], sort_direction))

    # Uncomment to authorize with Pundit
    # authorize @ad_forms
  end

  # GET /ad_forms/1 or /ad_forms/1.json
  def show
  end

  # GET /ad_forms/new
  def new
    @ad_form = AdForm.new

    # Uncomment to authorize with Pundit
    # authorize @ad_form
  end

  # GET /ad_forms/1/edit
  def edit
  end

  # POST /ad_forms or /ad_forms.json
  def create
    @ad_form = AdForm.new(ad_form_params)

    # Uncomment to authorize with Pundit
    # authorize @ad_form

    respond_to do |format|
      if @ad_form.save
        format.html { redirect_to @ad_form, notice: "Ad form was successfully created." }
        format.json { render :show, status: :created, location: @ad_form }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @ad_form.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /ad_forms/1 or /ad_forms/1.json
  def update
    respond_to do |format|
      if @ad_form.update(ad_form_params)
        format.html { redirect_to @ad_form, notice: "Ad form was successfully updated." }
        format.json { render :show, status: :ok, location: @ad_form }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @ad_form.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /ad_forms/1 or /ad_forms/1.json
  def destroy
    @ad_form.destroy
    respond_to do |format|
      format.html { redirect_to ad_forms_url, status: :see_other, notice: "Ad form was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_ad_form
    @ad_form = AdForm.find(params[:id])

    # Uncomment to authorize with Pundit
    # authorize @ad_form
  rescue ActiveRecord::RecordNotFound
    redirect_to ad_forms_path
  end

  # Only allow a list of trusted parameters through.
  def ad_form_params
    params
      .require(:ad_form)
      .permit(:budget, :fitted_budget, :fitted_budget_start_date, :fitted_budget_end_date, media: [])
      .merge(account: current_account)

    # Uncomment to use Pundit permitted attributes
    # params.require(:ad_form).permit(policy(@ad_form).permitted_attributes)
  end
end
