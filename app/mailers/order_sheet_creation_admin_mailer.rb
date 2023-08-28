class OrderSheetCreationAdminMailer < ApplicationMailer
  include ActionView::Helpers::NumberHelper

  def notify(order_sheet)
    @order_sheet = order_sheet
    @account = @order_sheet.account

    mail(
      to: manager_recipients, # @account.email,
      subject: "Order #{@order_sheet.name} Created: #{number_to_currency(@order_sheet.budget_amount)}"
    )
  end
end
