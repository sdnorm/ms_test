module Admin
  class OrderSheetsController < Admin::ApplicationController
    # Overwrite any of the RESTful controller actions to implement custom behavior
    # For example, you may want to send an email after a foo is updated.
    #
    # def update
    #   super
    #   send_foo_updated_email(requested_resource)
    # end

    # Override this method to specify custom lookup behavior.
    # This will be used to set the resource for the `show`, `edit`, and `update`
    # actions.
    #
    # def find_resource(param)
    #   Foo.find_by!(slug: param)
    # end

    # The result of this lookup will be available as `requested_resource`

    # Override this if you have certain roles that require a subset
    # this will be used to set the records shown on the `index` action.
    #
    # def scoped_resource
    #   if current_user.super_admin?
    #     resource_class
    #   else
    #     resource_class.with_less_stuff
    #   end
    # end

    # Override `resource_params` if you want to transform the submitted
    # data before it's persisted. For example, the following would turn all
    # empty values into nil values. It uses other APIs such as `resource_class`
    # and `dashboard`:
    #
    # def resource_params
    #   params.require(resource_class.model_name.param_key).
    #     permit(dashboard.permitted_attributes).
    #     transform_values { |value| value == "" ? nil : value }
    # end

    # See https://administrate-prototype.herokuapp.com/customizing_controller_actions
    # for more information

    def update_status
      @order_sheet = OrderSheet.find(params[:id])
      if @order_sheet.update(order_sheet_status_params)
        respond_to do |format|
          format.html { redirect_to admin_order_sheet_path(@order_sheet), notice: 'Order sheet status was successfully updated.' }
          format.turbo_stream
        end
      else
        respond_to do |format|
          format.html { render :edit }
          format.turbo_stream { render turbo_stream: turbo_stream.replace(@order_sheet, partial: "admin/order_sheets/status_update_form", locals: { order_sheet: @order_sheet }) }
        end
      end
    end

    private

    def order_sheet_status_params
      params.require(:order_sheet).permit(order_sheet_statuses_attributes: [:id, :name])
    end

    # ... other private methods ...
  end
end
