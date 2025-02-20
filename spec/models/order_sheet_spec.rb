require "rails_helper"

RSpec.describe OrderSheet, type: :model do
  describe "#generate_pdf" do
    let(:user) { create(:user, admin: true) }
    let(:account) { create(:account) }
    let(:media_property) { create(:media_property) }
    
    it "formats dates consistently across timezones" do
      # Create an order sheet with a date that could be affected by timezone conversion
      order_sheet = create(:order_sheet,
        effective_start_date: Time.zone.parse("2024-03-01 00:00:00"),
        effective_end_date: Time.zone.parse("2024-03-31 23:59:59"),
        date_processed: Time.zone.parse("2024-03-01 00:00:00"),
        account: account
      )
      
      create(:order_sheet_media_property, order_sheet: order_sheet, media_property: media_property)
      
      # Generate PDF content
      pdf_content = order_sheet.generate_pdf(user)
      
      # Convert PDF content to text for easier inspection
      pdf_text = PDF::Reader.new(StringIO.new(pdf_content)).pages.first.text
      
      # The dates in the PDF should match our expected format
      expect(pdf_text).to include("Effective Start Date: 3/1/24")
      expect(pdf_text).to include("Effective End Date: 3/31/24")
      expect(pdf_text).to include("Date Processed: 3/1/24")
      
      # Also verify that these match what would be shown on the show page
      formatted_start_date = order_sheet.effective_start_date.in_time_zone("UTC").strftime("%m/%d/%y")
      formatted_end_date = order_sheet.effective_end_date.in_time_zone("UTC").strftime("%m/%d/%y")
      formatted_processed_date = order_sheet.date_processed.in_time_zone("UTC").strftime("%m/%d/%y")
      
      expect(formatted_start_date).to eq("03/01/24")
      expect(formatted_end_date).to eq("03/31/24")
      expect(formatted_processed_date).to eq("03/01/24")
    end
    
    it "handles dates around DST changes correctly" do
      # Test with dates around Daylight Saving Time changes
      dst_date = Time.zone.parse("2024-03-10 00:00:00") # DST start in 2024
      
      order_sheet = create(:order_sheet,
        effective_start_date: dst_date,
        effective_end_date: dst_date + 1.day,
        date_processed: dst_date,
        account: account
      )
      
      create(:order_sheet_media_property, order_sheet: order_sheet, media_property: media_property)
      
      pdf_content = order_sheet.generate_pdf(user)
      pdf_text = PDF::Reader.new(StringIO.new(pdf_content)).pages.first.text
      
      # Verify dates remain consistent even around DST changes
      expect(pdf_text).to include("Effective Start Date: 3/10/24")
      expect(pdf_text).to include("Effective End Date: 3/11/24")
      expect(pdf_text).to include("Date Processed: 3/10/24")
    end
  end
  
  describe "#generate_index_pdf" do
    let(:user) { create(:user, admin: true) }
    let(:account) { create(:account) }
    let(:media_property) { create(:media_property) }
    let(:controller) { OrderSheetsController.new }
    
    it "formats dates consistently in index PDF" do
      order_sheet = create(:order_sheet,
        effective_start_date: Time.zone.parse("2024-03-01 00:00:00"),
        effective_end_date: Time.zone.parse("2024-03-31 23:59:59"),
        date_processed: Time.zone.parse("2024-03-01 00:00:00"),
        account: account
      )
      
      create(:order_sheet_media_property, order_sheet: order_sheet, media_property: media_property)
      
      # Generate index PDF
      pdf_content = controller.send(:generate_index_pdf, [order_sheet])
      pdf_text = PDF::Reader.new(StringIO.new(pdf_content)).pages.first.text
      
      # Verify dates in the index PDF
      expect(pdf_text).to include("3/1/24")  # Start date
      expect(pdf_text).to include("3/31/24") # End date
      expect(pdf_text).to include("3/1/24")  # Processed date
    end
  end
end 