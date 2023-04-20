class OrderSheetCreationMailer < ApplicationMailer
  def notify(order_sheet)
    @order_sheet = order_sheet
    @account = @order_sheet.account

    mail(
      to: @account.owner.email,
      subject: "Order Sheet #{@order_sheet.name} has been created"
    )
  end
end
