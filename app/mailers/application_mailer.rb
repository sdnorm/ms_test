class ApplicationMailer < ActionMailer::Base
  default from: Jumpstart.config.support_email
  layout "mailer"

  # Include any view helpers from your main app to use in mailers here
  helper ApplicationHelper

  def manager_recipients
    if @order_sheet.campaign_manager == "Max/Alex"
      manager_recipients = "aherndon@pivnet.net, mfink@pivnet.net"
    elsif @order_sheet.campaign_manager == "Matt/Kelly"
      manager_recipients = "mgurreri@pivnet.net, kodonnell@pivnet.net"
    end
    "pkirby@pivnet.net, jpivec@pivnet.net, #{manager_recipients}"
  end
end
