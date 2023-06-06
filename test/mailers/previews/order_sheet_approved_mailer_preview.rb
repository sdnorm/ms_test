# Preview all emails at http://localhost:3000/rails/mailers/order_sheet_approved_mailer
class OrderSheetApprovedMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/order_sheet_approved_mailer/notify
  def notify
    OrderSheetApprovedMailer.notify
  end
end
