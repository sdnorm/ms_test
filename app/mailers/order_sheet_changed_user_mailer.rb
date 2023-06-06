class OrderSheetChangedUserMailer < ApplicationMailer
  def notify(order_sheet)
    @order_sheet = order_sheet
    @account = @order_sheet.account

    mail(
      to: @order_sheet.user.email,
      subject: "Order #{@order_sheet.name} has been UPDATED"
    )
  end
end
