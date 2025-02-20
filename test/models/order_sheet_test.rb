# == Schema Information
#
# Table name: order_sheets
#
#  id                   :bigint           not null, primary key
#  avod_budget          :boolean          default(FALSE)
#  base_budget          :boolean          default(FALSE)
#  budget_amount        :decimal(, )
#  budget_amount_type   :integer          default("net")
#  budget_assignment    :bigint
#  budget_type          :bigint
#  campaign_manager     :string
#  date_processed       :datetime
#  effective_end_date   :datetime
#  effective_start_date :datetime
#  external_budget_type :string
#  general_budget       :boolean          default(FALSE)
#  general_budget_type  :string
#  geo_target           :string
#  media_type           :string
#  name                 :string
#  notes                :text
#  progress             :string
#  request_type         :string
#  status               :integer          default("submitted")
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  account_id           :bigint           not null
#  user_id              :bigint
#
# Indexes
#
#  index_order_sheets_on_account_id  (account_id)
#  index_order_sheets_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (user_id => users.id)
#
require "test_helper"

class OrderSheetTest < ActiveSupport::TestCase
  def setup
    @user = users(:admin)
    @account = accounts(:one)
    @media_property = media_properties(:one)
  end

  test "formats dates consistently across timezones in PDF" do
    # Create an order sheet with a date that could be affected by timezone conversion
    order_sheet = order_sheets(:one)
    order_sheet.update!(
      effective_start_date: Time.zone.parse("2024-03-01 00:00:00"),
      effective_end_date: Time.zone.parse("2024-03-31 23:59:59"),
      date_processed: Time.zone.parse("2024-03-01 00:00:00")
    )

    # Generate PDF content
    pdf_content = order_sheet.generate_pdf(@user)
    
    # The dates in the PDF should match our expected format
    assert_match "Effective Start Date: 3/1/24", pdf_content
    assert_match "Effective End Date: 3/31/24", pdf_content
    assert_match "Date Processed: 3/1/24", pdf_content
    
    # Also verify that these match what would be shown on the show page
    formatted_start_date = order_sheet.effective_start_date.in_time_zone("UTC").strftime("%m/%d/%y")
    formatted_end_date = order_sheet.effective_end_date.in_time_zone("UTC").strftime("%m/%d/%y")
    formatted_processed_date = order_sheet.date_processed.in_time_zone("UTC").strftime("%m/%d/%y")
    
    assert_equal "03/01/24", formatted_start_date
    assert_equal "03/31/24", formatted_end_date
    assert_equal "03/01/24", formatted_processed_date
  end
  
  test "handles dates around DST changes correctly in PDF" do
    # Test with dates around Daylight Saving Time changes
    dst_date = Time.zone.parse("2024-03-10 00:00:00") # DST start in 2024
    
    order_sheet = order_sheets(:one)
    order_sheet.update!(
      effective_start_date: dst_date,
      effective_end_date: dst_date + 1.day,
      date_processed: dst_date
    )
    
    pdf_content = order_sheet.generate_pdf(@user)
    
    # Verify dates remain consistent even around DST changes
    assert_match "Effective Start Date: 3/10/24", pdf_content
    assert_match "Effective End Date: 3/11/24", pdf_content
    assert_match "Date Processed: 3/10/24", pdf_content
  end

  test "cloned order sheet preserves dates correctly" do
    # Create original order sheet with specific dates
    original = order_sheets(:one)
    original.update!(
      name: "Original Sheet",
      effective_start_date: Time.zone.parse("2024-03-01 00:00:00"),
      effective_end_date: Time.zone.parse("2024-03-31 23:59:59"),
      date_processed: Time.zone.now
    )

    # Clone the order sheet
    travel_to Time.zone.parse("2024-02-15") do
      cloned = original.dup_for_cloning

      # Verify the dates are set correctly for the clone
      assert_equal Time.zone.parse("2024-03-01").beginning_of_day, cloned.effective_start_date
      assert_equal Time.zone.parse("2024-03-31").end_of_day, cloned.effective_end_date
      assert_equal Time.zone.today, cloned.date_processed.to_date

      # Save the cloned order sheet
      cloned.account = @account
      cloned.save!

      # Generate PDF from cloned sheet and verify dates
      pdf_content = cloned.generate_pdf(@user)

      # The dates in the cloned sheet's PDF should be correct
      assert_match "Effective Start Date: 3/1/24", pdf_content
      assert_match "Effective End Date: 3/31/24", pdf_content
      assert_match "Date Processed: 2/15/24", pdf_content

      # Verify the dates match what would be shown on the show page
      formatted_start_date = cloned.effective_start_date.in_time_zone("UTC").strftime("%m/%d/%y")
      formatted_end_date = cloned.effective_end_date.in_time_zone("UTC").strftime("%m/%d/%y")
      formatted_processed_date = cloned.date_processed.in_time_zone("UTC").strftime("%m/%d/%y")

      assert_equal "03/01/24", formatted_start_date
      assert_equal "03/31/24", formatted_end_date
      assert_equal "02/15/24", formatted_processed_date
    end
  end

  test "cloned order sheet handles DST dates correctly" do
    # Create original order sheet with dates around DST
    original = order_sheets(:one)
    original.update!(
      name: "DST Original Sheet",
      effective_start_date: Time.zone.parse("2024-03-10 00:00:00"), # DST starts
      effective_end_date: Time.zone.parse("2024-03-11 23:59:59"),
      date_processed: Time.zone.now
    )

    # Clone during DST period
    travel_to Time.zone.parse("2024-03-15") do
      cloned = original.dup_for_cloning

      # Verify the dates are set correctly for the clone
      assert_equal Time.zone.parse("2024-04-01").beginning_of_day, cloned.effective_start_date
      assert_equal Time.zone.parse("2024-04-30").end_of_day, cloned.effective_end_date
      assert_equal Time.zone.today, cloned.date_processed.to_date

      # Save the cloned order sheet
      cloned.account = @account
      cloned.save!

      # Generate PDF from cloned sheet and verify dates
      pdf_content = cloned.generate_pdf(@user)

      # The dates in the cloned sheet's PDF should be correct
      assert_match "Effective Start Date: 4/1/24", pdf_content
      assert_match "Effective End Date: 4/30/24", pdf_content
      assert_match "Date Processed: 3/15/24", pdf_content

      # Verify the dates match what would be shown on the show page
      formatted_start_date = cloned.effective_start_date.in_time_zone("UTC").strftime("%m/%d/%y")
      formatted_end_date = cloned.effective_end_date.in_time_zone("UTC").strftime("%m/%d/%y")
      formatted_processed_date = cloned.date_processed.in_time_zone("UTC").strftime("%m/%d/%y")

      assert_equal "04/01/24", formatted_start_date
      assert_equal "04/30/24", formatted_end_date
      assert_equal "03/15/24", formatted_processed_date
    end
  end

  # test "should duplicate order sheet for cloning" do
  #   original = create(:order_sheet,
  #     name: "Original",
  #     budget_type: "external",
  #     external_budget_type: "Auto Show",
  #     status: "approved",
  #     progress: "in_progress")

  #   cloned = original.dup_for_cloning

  #   assert cloned.new_record?
  #   assert_equal "Copy of Original", cloned.name
  #   assert_equal original.budget_type, cloned.budget_type
  #   assert_equal original.external_budget_type, cloned.external_budget_type
  #   assert_nil cloned.status
  #   assert_nil cloned.progress
  # end

  # test "should reset dates when cloning" do
  #   original = create(:order_sheet,
  #     effective_start_date: Date.new(2023, 1, 15),
  #     effective_end_date: Date.new(2023, 1, 31))

  #   Timecop.freeze(Date.new(2023, 2, 1)) do
  #     cloned = original.dup_for_cloning
  #     assert_equal Date.new(2023, 3, 1), cloned.effective_start_date
  #     assert_equal Date.new(2023, 3, 31), cloned.effective_end_date
  #   end
  # end

  # test "the truth" do
  #   assert true
  # end
end
