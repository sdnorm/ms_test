class OrderSheetCreationMailer < ApplicationMailer
  def notify(order_sheet)
    @order_sheet = order_sheet
    @account = @order_sheet.account

    mail(
      to: @account.owner.email,
      subject: "Order #{@order_sheet.name} Created: $#{@order_sheet.budget_amount}"
    )
  end
end
