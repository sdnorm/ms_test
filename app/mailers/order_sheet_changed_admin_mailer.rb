class OrderSheetChangedAdminMailer < ApplicationMailer
  def notify(order_sheet)
    @order_sheet = order_sheet
    @account = @order_sheet.account

    mail(
      to: manager_recipients,
      subject: "Order #{@order_sheet.name} has been UPDATED"
    )
  end
end
