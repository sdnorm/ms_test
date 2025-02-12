require "test_helper"

class OrderSheetsControllerTest < ActionDispatch::IntegrationTest
  # include Devise::Test::IntegrationHelpers

  # setup do
  #   @user = create(:account_user, :admin)
  #   @order_sheet = create(:order_sheet,
  #     name: "Original Sheet",
  #     budget_type: "general",
  #     general_budget_type: "TDA Sales",
  #     budget_amount: 1000.00,
  #     campaign_manager: "John Doe",
  #     geo_target: "Baltimore",
  #     media_type: "SEM",
  #     effective_start_date: Date.current.prev_month,
  #     effective_end_date: Date.current.prev_month.end_of_month)
  #   sign_in @user
  # end

  # test "should clone order sheet attributes" do
  #   get new_order_sheet_path(clone_from: @order_sheet.id)

  #   assert_response :success
  #   cloned_sheet = assigns(:order_sheet)

  #   # Verify attributes are cloned
  #   assert_equal "Copy of Original Sheet", cloned_sheet.name
  #   assert_equal @order_sheet.budget_type, cloned_sheet.budget_type
  #   assert_equal @order_sheet.general_budget_type, cloned_sheet.general_budget_type
  #   assert_equal @order_sheet.budget_amount, cloned_sheet.budget_amount
  #   assert_equal @order_sheet.campaign_manager, cloned_sheet.campaign_manager
  #   assert_equal @order_sheet.geo_target, cloned_sheet.geo_target
  #   assert_equal @order_sheet.media_type, cloned_sheet.media_type

  #   # Verify dates are reset to next month
  #   assert_equal Date.current.next_month.beginning_of_month, cloned_sheet.effective_start_date
  #   assert_equal Date.current.next_month.end_of_month, cloned_sheet.effective_end_date
  # end

  # test "cloned form should contain original values" do
  #   get new_order_sheet_path(clone_from: @order_sheet.id)

  #   assert_select "input[name='order_sheet[name]'][value='Copy of Original Sheet']"
  #   assert_select "input[name='order_sheet[budget_type]'][value='general']:checked"
  #   assert_select "select[name='order_sheet[general_budget_type]']" do
  #     assert_select "option[selected]", text: "TDA Sales"
  #   end
  #   assert_select "input[name='order_sheet[budget_amount]'][value='1000.0']"
  #   assert_select "select[name='order_sheet[campaign_manager]']" do
  #     assert_select "option[selected]", text: "John Doe"
  #   end
  #   assert_select "select[name='order_sheet[geo_target]']" do
  #     assert_select "option[selected]", text: "Baltimore"
  #   end
  #   assert_select "select[name='order_sheet[media_type]']" do
  #     assert_select "option[selected]", text: "SEM"
  #   end
  # end
end
