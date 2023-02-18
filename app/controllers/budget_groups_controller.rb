class BudgetGroupsController < ApplicationController
  before_action :set_budget_group, only: [:show, :edit, :update, :destroy]

  # Uncomment to enforce Pundit authorization
  # after_action :verify_authorized
  # rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  # GET /budget_groups
  def index
    @pagy, @budget_groups = pagy(BudgetGroup.sort_by_params(params[:sort], sort_direction))

    # Uncomment to authorize with Pundit
    # authorize @budget_groups
  end

  # GET /budget_groups/1 or /budget_groups/1.json
  def show
  end

  # GET /budget_groups/new
  def new
    @budget_group = BudgetGroup.new

    # Uncomment to authorize with Pundit
    # authorize @budget_group
  end

  # GET /budget_groups/1/edit
  def edit
  end

  # POST /budget_groups or /budget_groups.json
  def create
    @budget_group = BudgetGroup.new(budget_group_params)

    # Uncomment to authorize with Pundit
    # authorize @budget_group

    respond_to do |format|
      if @budget_group.save
        format.html { redirect_to @budget_group, notice: "Budget group was successfully created." }
        format.json { render :show, status: :created, location: @budget_group }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @budget_group.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /budget_groups/1 or /budget_groups/1.json
  def update
    respond_to do |format|
      if @budget_group.update(budget_group_params)
        format.html { redirect_to @budget_group, notice: "Budget group was successfully updated." }
        format.json { render :show, status: :ok, location: @budget_group }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @budget_group.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /budget_groups/1 or /budget_groups/1.json
  def destroy
    @budget_group.destroy
    respond_to do |format|
      format.html { redirect_to budget_groups_url, status: :see_other, notice: "Budget group was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_budget_group
    @budget_group = BudgetGroup.find(params[:id])

    # Uncomment to authorize with Pundit
    # authorize @budget_group
  rescue ActiveRecord::RecordNotFound
    redirect_to budget_groups_path
  end

  # Only allow a list of trusted parameters through.
  def budget_group_params
    params.require(:budget_group).permit(:name)

    # Uncomment to use Pundit permitted attributes
    # params.require(:budget_group).permit(policy(@budget_group).permitted_attributes)
  end
end
