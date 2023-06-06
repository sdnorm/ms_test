# Preview all emails at http://localhost:3000/rails/mailers/order_sheet_creation_user_mailer
class OrderSheetCreationUserMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/order_sheet_creation_user_mailer/notify
  def notify
    OrderSheetCreationUserMailer.notify
  end
end
