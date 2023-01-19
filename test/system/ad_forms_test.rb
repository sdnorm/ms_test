require "application_system_test_case"

class AdFormsTest < ApplicationSystemTestCase
  setup do
    @ad_form = ad_forms(:one)
  end

  test "visiting the index" do
    visit ad_forms_url
    assert_selector "h1", text: "Ad Forms"
  end

  test "creating a Ad form" do
    visit ad_forms_url
    click_on "New Ad Form"

    fill_in "Budget", with: @ad_form.budget
    fill_in "Fitted budget", with: @ad_form.fitted_budget
    fill_in "Fitted budget end date", with: @ad_form.fitted_budget_end_date
    fill_in "Fitted budget start date", with: @ad_form.fitted_budget_start_date
    click_on "Create Ad form"

    assert_text "Ad form was successfully created"
    assert_selector "h1", text: "Ad Forms"
  end

  test "updating a Ad form" do
    visit ad_form_url(@ad_form)
    click_on "Edit", match: :first

    fill_in "Budget", with: @ad_form.budget
    fill_in "Fitted budget", with: @ad_form.fitted_budget
    fill_in "Fitted budget end date", with: @ad_form.fitted_budget_end_date
    fill_in "Fitted budget start date", with: @ad_form.fitted_budget_start_date
    click_on "Update Ad form"

    assert_text "Ad form was successfully updated"
    assert_selector "h1", text: "Ad Forms"
  end

  test "destroying a Ad form" do
    visit edit_ad_form_url(@ad_form)
    click_on "Delete", match: :first
    click_on "Confirm"

    assert_text "Ad form was successfully destroyed"
  end
end
