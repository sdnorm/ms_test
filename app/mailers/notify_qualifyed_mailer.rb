class NotifyQualifyedMailer < ApplicationMailer
  def order_sheet_approved(order_sheet)
    @order_sheet = order_sheet
    # @user = order_sheet.user

    mail(
      to: "max@qualifyed.ai",
      subject: "Order Sheet #{@order_sheet.name} has been approved"
    )
  end
end
