require "test_helper"

class AdFormsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @ad_form = ad_forms(:one)
  end

  test "should get index" do
    get ad_forms_url
    assert_response :success
  end

  test "should get new" do
    get new_ad_form_url
    assert_response :success
  end

  test "should create ad_form" do
    assert_difference("AdForm.count") do
      post ad_forms_url, params: { ad_form: { budget: @ad_form.budget, fitted_budget: @ad_form.fitted_budget, fitted_budget_end_date: @ad_form.fitted_budget_end_date, fitted_budget_start_date: @ad_form.fitted_budget_start_date } }
    end

    assert_redirected_to ad_form_url(AdForm.last)
  end

  test "should show ad_form" do
    get ad_form_url(@ad_form)
    assert_response :success
  end

  test "should get edit" do
    get edit_ad_form_url(@ad_form)
    assert_response :success
  end

  test "should update ad_form" do
    patch ad_form_url(@ad_form), params: { ad_form: { budget: @ad_form.budget, fitted_budget: @ad_form.fitted_budget, fitted_budget_end_date: @ad_form.fitted_budget_end_date, fitted_budget_start_date: @ad_form.fitted_budget_start_date } }
    assert_redirected_to ad_form_url(@ad_form)
  end

  test "should destroy ad_form" do
    assert_difference("AdForm.count", -1) do
      delete ad_form_url(@ad_form)
    end

    assert_redirected_to ad_forms_url
  end
end
