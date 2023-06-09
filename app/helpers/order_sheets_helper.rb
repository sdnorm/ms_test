module OrderSheetsHelper
  def status_helper(order_sheet_status)
    lower_care_order_sheet_status = order_sheet_status.downcase
    if lower_care_order_sheet_status == "approved"
      "text-white bg-secondary-500"
    elsif lower_care_order_sheet_status == "completed"
      "text-white bg-tertiary-500"
    elsif lower_care_order_sheet_status == "pending"
      "text-white bg-orange-400"
    elsif lower_care_order_sheet_status == "rejected"
      "text-white bg-red-400"
    else # submitted
      "text-white bg-primary-500"
    end
  end

  def is_duplicate? params
    return true if params.present? && params != ""

    false
  end

  def notes_indicator(order_sheet)
    return if order_sheet.notes.blank?

    tag.span(title: "Contains notes", data: {controller: "tooltip", "tippy-content": "This sheet contains notes.", "tippy-delay": "0", "tippy-arrow": "true", "tippy-size": "regular", "tippy-animation": "fade"}) do
      fa_icon("sticky-note", weight: "fa-solid", class: "text-yellow-400")
    end
  end
end
