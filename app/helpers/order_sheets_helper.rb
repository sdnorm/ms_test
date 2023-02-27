module OrderSheetsHelper
  def status_helper(order_sheet_status)
    if order_sheet_status == "Approved"
      "text-white bg-secondary-500"
    elsif order_sheet_status == "Completed"
      "text-white bg-tertiary-500"
    elsif order_sheet_status == "Pending"
      "text-white bg-orange-400"
    elsif order_sheet_status == "Rejected"
      "text-white bg-red-400"
    else # submitted
      "text-white bg-primary-500"
    end
  end
end
