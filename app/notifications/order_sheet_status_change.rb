# To deliver this notification:
#
# OrderSheetStatusChange.with(post: @post).deliver_later(current_user)
# OrderSheetStatusChange.with(post: @post).deliver(current_user)

class OrderSheetStatusChange < ApplicationNotification
  # Database delivery is already added in ApplicationNotification
  deliver_by :action_cable, format: :to_websocket, channel: "NotificationChannel"

  # Add your delivery methods
  #
  # deliver_by :email, mailer: "UserMailer"
  # deliver_by :slack
  # deliver_by :custom, class: "MyDeliveryMethod"

  # Add required params
  #
  # param :post

  param :account
  param :order_sheet

  # Define helper methods to make rendering easier.
  #
  # `message` and `url` are used for rendering in the navbar

  # to send directly to user/salesman
  # OrderSheetStatusChange.with(account: @order_sheet.account, order_sheet: @order_sheet).deliver_later(@order_sheet.user)

  def message
    t "notifications.status_changed", order_sheet_id: order_sheet.id, status: order_sheet.status
  end

  def url
    # You can use any URL helpers here such as:
    # post_path(params[:post])
    order_sheet_path(order_sheet)
  end

  # Include account_id to make sure notification only triggers if user is signed in to that account
  def to_websocket
    {
      account_id: record.account_id,
      html: ApplicationController.render(partial: "notifications/notification", locals: {notification: record})
    }
  end

  def account
    params[:account]
  end

  def order_sheet
    params[:order_sheet]
  end
end
