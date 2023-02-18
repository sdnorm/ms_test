require "application_system_test_case"

class OrderSheetsTest < ApplicationSystemTestCase
  # setup do
  #   @order_sheet = order_sheets(:one)
  # end

  # test "visiting the index" do
  #   visit order_sheets_url
  #   assert_selector "h1", text: "Order Sheets"
  # end

  # test "creating a Order sheet" do
  #   visit order_sheets_url
  #   click_on "New Order Sheet"

  #   fill_in "Date processed", with: @order_sheet.date_processed
  #   fill_in "Effective end date", with: @order_sheet.effective_end_date
  #   fill_in "Effective start date", with: @order_sheet.effective_start_date
  #   fill_in "Notes", with: @order_sheet.notes
  #   click_on "Create Order sheet"

  #   assert_text "Order sheet was successfully created"
  #   assert_selector "h1", text: "Order Sheets"
  # end

  # test "updating a Order sheet" do
  #   visit order_sheet_url(@order_sheet)
  #   click_on "Edit", match: :first

  #   fill_in "Date processed", with: @order_sheet.date_processed
  #   fill_in "Effective end date", with: @order_sheet.effective_end_date
  #   fill_in "Effective start date", with: @order_sheet.effective_start_date
  #   fill_in "Notes", with: @order_sheet.notes
  #   click_on "Update Order sheet"

  #   assert_text "Order sheet was successfully updated"
  #   assert_selector "h1", text: "Order Sheets"
  # end

  # test "destroying a Order sheet" do
  #   visit edit_order_sheet_url(@order_sheet)
  #   click_on "Delete", match: :first
  #   click_on "Confirm"

  #   assert_text "Order sheet was successfully destroyed"
  # end
end
