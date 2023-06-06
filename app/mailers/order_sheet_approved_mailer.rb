class OrderSheetApprovedMailer < ApplicationMailer
  include ActionView::Helpers::NumberHelper

  def notify(order_sheet)
    @order_sheet = order_sheet
    @account = @order_sheet.account

    mail(
      to: "#{@order_sheet.user.email}, #{@account.email}",
      bcc: "aherndon@pivnet.net, mfink@pivnet.net",
      subject: "Approved: Order Sheet #{@order_sheet.name} :: #{number_to_currency(@order_sheet.budget_amount)}"
    )
  end
end
