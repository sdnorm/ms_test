# frozen_string_literal: true

# Provides helper methods for order sheet views
module OrderSheetsHelper
  def status_helper(order_sheet_status)
    status_to_class = {
      "approved" => "text-white bg-secondary-500",
      "completed" => "text-white bg-tertiary-500",
      "pending" => "text-white bg-orange-400",
      "rejected" => "text-white bg-red-400",
      "submitted" => "text-white bg-primary-500"
    }
    status_to_class[order_sheet_status.downcase] || "text-white bg-primary-500"
  end

  def duplicate?(params)
    return true if params.present? && params != ""

    false
  end

  def notes_indicator(order_sheet)
    return if order_sheet.notes.blank?

    tag.span(notes_indicator_attributes) do
      fa_icon("sticky-note", weight: "fa-solid", class: "text-yellow-400")
    end
  end

  private

  # rubocop:disable Metrics/MethodLength
  def attachments_indicator(order_sheet)
    return if order_sheet.attachments.blank?

    tag.span(attachments_indicator_attributes) do
      fa_icon("paperclip", weight: "fa-solid", class: "text-blue-400")
    end
  end

  private

  def attachments_indicator_attributes
    {
      title: "Contains attachments",
      data: {
        controller: "tooltip",
        "tippy-content": "This sheet contains attachments.",
        "tippy-delay": "0",
        "tippy-arrow": "true",
        "tippy-size": "regular",
        "tippy-animation": "fade"
      }
    }
  end

  def notes_indicator_attributes
    {
      title: "Contains notes",
      data: {
        controller: "tooltip",
        "tippy-content": "This sheet contains notes.",
        "tippy-delay": "0",
        "tippy-arrow": "true",
        "tippy-size": "regular",
        "tippy-animation": "fade"
      }
    }
  end
  # rubocop:enable Metrics/MethodLength
end
