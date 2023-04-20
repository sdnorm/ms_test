class OrderSheetChangeMailer < ApplicationMailer
  def update(order_sheet)
    @order_sheet = order_sheet
    @user = order_sheet.user

    mail(
      to: @user.email,
      subject: "Order Sheet #{@order_sheet.name} has been updated"
    )
  end
end
