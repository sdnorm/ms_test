# Preview all emails at http://localhost:3000/rails/mailers/order_sheet_changed_user_mailer
class OrderSheetChangedUserMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/order_sheet_changed_user_mailer/notify
  def notify
    OrderSheetChangedUserMailer.notify
  end
end
