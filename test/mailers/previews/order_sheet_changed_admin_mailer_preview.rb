# Preview all emails at http://localhost:3000/rails/mailers/order_sheet_changed_admin_mailer
class OrderSheetChangedAdminMailerPreview < ActionMailer::Preview
  # Preview this email at http://localhost:3000/rails/mailers/order_sheet_changed_admin_mailer/notify
  def notify
    OrderSheetChangedAdminMailer.notify
  end
end
