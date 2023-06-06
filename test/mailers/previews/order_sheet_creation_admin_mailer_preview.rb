# Preview all emails at http://localhost:3000/rails/mailers/order_sheet_creation_admin_mailer
class OrderSheetCreationAdminMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/order_sheet_creation_admin_mailer/notify
  def notify
    OrderSheetCreationAdminMailer.notify
  end
end
