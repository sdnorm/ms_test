# Assign the from email address in all environments
Rails.application.reloader.to_prepare do
  ActionMailer::Base.default_options = {from: Jumpstart.config.default_from_email}
  ActionMailer::Base.default_url_options[:host] = "pivnet.localhost:3000" # Jumpstart.config.domain

  if Rails.env.production?
    ActionMailer::Base.default_url_options[:protocol] = "https"
    ActionMailer::Base.default_url_options[:host] = "pivnet.mediasheets.io" # Jumpstart.config.domain
    
    # Use Mailjet API instead of SMTP to avoid Digital Ocean restrictions
    if Jumpstart.config.mailjet?
      # Configure Mailjet API credentials
      Mailjet.configure do |config|
        config.api_key = Rails.application.credentials.dig(:mailjet, :username)
        config.secret_key = Rails.application.credentials.dig(:mailjet, :password)
        config.default_from = Jumpstart.config.default_from_email
      end
      
      # Use Mailjet API delivery method instead of SMTP
      ActionMailer::Base.delivery_method = :mailjet_api
    else
      # Fallback to SMTP for other providers
      ActionMailer::Base.smtp_settings.merge!(Jumpstart::Mailer.new(Jumpstart.config).settings)
    end
  end
end

# Custom Mailjet API delivery method
class MailjetApiDelivery
  def initialize(settings)
    @settings = settings
  end

  def deliver!(mail)
    # Convert ActionMailer message to Mailjet API format
    message = {
      'From' => {
        'Email' => extract_email(mail.from.first),
        'Name' => extract_name(mail.from.first)
      },
      'To' => mail.to.map { |email| { 'Email' => extract_email(email), 'Name' => extract_name(email) } },
      'Subject' => mail.subject
    }

    # Add text part if present
    if mail.text_part&.body&.decoded&.present?
      message['TextPart'] = mail.text_part.body.decoded
    end

    # Add HTML part if present
    if mail.html_part&.body&.decoded&.present?
      message['HTMLPart'] = mail.html_part.body.decoded
    end

    # If no multipart, use the main body
    if !mail.multipart? && mail.body.decoded.present?
      if mail.content_type&.include?('html')
        message['HTMLPart'] = mail.body.decoded
      else
        message['TextPart'] = mail.body.decoded
      end
    end

    mailjet_email = { 'Messages' => [message] }

    # Add CC if present
    if mail.cc.present?
      mailjet_email['Messages'][0]['Cc'] = mail.cc.map { |email| { 'Email' => extract_email(email), 'Name' => extract_name(email) } }
    end

    # Send via Mailjet API
    response = Mailjet::Send.create(mailjet_email)
    
    unless response.success?
      Rails.logger.error "Mailjet API Error: #{response.attributes}"
      raise "Mailjet delivery failed: #{response.attributes}"
    end

    Rails.logger.info "Email sent successfully via Mailjet API"
    response
  rescue => e
    Rails.logger.error "Mailjet API delivery error: #{e.message}"
    raise
  end

  private

  def extract_email(email_string)
    # Extract email from "Name <email@domain.com>" format
    email_string.to_s.match(/<(.+)>/) ? $1 : email_string.to_s
  end

  def extract_name(email_string)
    # Extract name from "Name <email@domain.com>" format
    match = email_string.to_s.match(/^(.+)\s+<.+>/)
    match ? match[1].strip : ''
  end
end

# Register the custom delivery method
ActionMailer::Base.add_delivery_method :mailjet_api, MailjetApiDelivery
