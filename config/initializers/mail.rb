# Assign the from email address in all environments
Rails.application.reloader.to_prepare do
  ActionMailer::Base.default_options = {from: Jumpstart.config.default_from_email}
  ActionMailer::Base.default_url_options[:host] = "pivnet.localhost:3000" # Jumpstart.config.domain

  if Rails.env.production?
    ActionMailer::Base.default_url_options[:protocol] = "https"
    ActionMailer::Base.default_url_options[:host] = "pivnet.mediasheets.io" # Jumpstart.config.domain
    
    # Use Mailjet API instead of SMTP to avoid Digital Ocean restrictions
    if Jumpstart.config.mailjet?
      # Get and validate credentials first
      api_key = Rails.application.credentials.dig(:mailjet, :username)
      secret_key = Rails.application.credentials.dig(:mailjet, :password)
      
      Rails.logger.info "Mailjet API Key present: #{api_key.present?}"
      Rails.logger.info "Mailjet Secret Key present: #{secret_key.present?}"
      Rails.logger.info "Mailjet API Key (first 8 chars): #{api_key&.first(8)}..." if api_key.present?
      
      if api_key.blank? || secret_key.blank?
        Rails.logger.error "Mailjet credentials are missing! API Key: #{api_key.present?}, Secret: #{secret_key.present?}"
        raise "Mailjet credentials not configured properly"
      end
      
      # Don't configure the gem at all - we'll use direct HTTP
      # Mailjet.configure do |config|
      #   config.api_key = api_key
      #   config.secret_key = secret_key
      #   config.default_from = Jumpstart.config.default_from_email
      # end
      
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
    # Convert ActionMailer message to Mailjet API format according to v3.1 spec
    from_email = extract_email(mail.from.first)
    from_name = extract_name(mail.from.first)
    
    # Build the message according to Mailjet Send API v3.1 format
    message = {
      'From' => {
        'Email' => from_email
      },
      'To' => mail.to.map do |email_addr| 
        to_email = extract_email(email_addr)
        to_name = extract_name(email_addr)
        recipient = { 'Email' => to_email }
        recipient['Name'] = to_name if to_name.present? && !to_name.empty?
        recipient
      end,
      'Subject' => mail.subject || ''
    }
    
    # Add from name if present
    if from_name.present? && !from_name.empty?
      message['From']['Name'] = from_name
    end

    # Handle email content - Mailjet expects either TextPart, HTMLPart, or both
    if mail.multipart?
      # For multipart emails
      if mail.text_part&.body&.decoded&.present?
        message['TextPart'] = mail.text_part.body.decoded.strip
      end
      
      if mail.html_part&.body&.decoded&.present?
        message['HTMLPart'] = mail.html_part.body.decoded.strip
      end
    else
      # For single part emails
      body_content = mail.body.decoded&.strip
      if body_content.present?
        if mail.content_type&.include?('html')
          message['HTMLPart'] = body_content
        else
          message['TextPart'] = body_content
        end
      end
    end

    # Ensure we have at least some content
    unless message['TextPart'] || message['HTMLPart']
      message['TextPart'] = mail.subject || 'No content'
    end

    # Wrap in Messages array as required by Mailjet API
    mailjet_email = { 'Messages' => [message] }

    # Add CC if present
    if mail.cc.present?
      message['Cc'] = mail.cc.map do |email_addr|
        cc_email = extract_email(email_addr)
        cc_name = extract_name(email_addr)
        recipient = { 'Email' => cc_email }
        recipient['Name'] = cc_name if cc_name.present? && !cc_name.empty?
        recipient
      end
    end

    # Add BCC if present
    if mail.bcc.present?
      message['Bcc'] = mail.bcc.map do |email_addr|
        bcc_email = extract_email(email_addr)
        bcc_name = extract_name(email_addr)
        recipient = { 'Email' => bcc_email }
        recipient['Name'] = bcc_name if bcc_name.present? && !bcc_name.empty?
        recipient
      end
    end

    # Log the request for debugging
    Rails.logger.info "Mailjet API Request: #{mailjet_email.to_json}"

    # Send via Mailjet API using HTTP request
    require 'net/http'
    require 'uri'
    require 'json'
    
    uri = URI('https://api.mailjet.com/v3.1/send')
    
    # Get credentials
    api_key = Rails.application.credentials.dig(:mailjet, :username)
    secret_key = Rails.application.credentials.dig(:mailjet, :password)
    
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    
    request = Net::HTTP::Post.new(uri)
    request.basic_auth(api_key, secret_key)
    request['Content-Type'] = 'application/json'
    request.body = mailjet_email.to_json
    
    response = http.request(request)
    
    Rails.logger.info "Mailjet HTTP Response Status: #{response.code}"
    Rails.logger.info "Mailjet HTTP Response Body: #{response.body}"
    
    unless response.code.to_i == 200
      Rails.logger.error "Mailjet HTTP Error: #{response.code} - #{response.body}"
      raise "Mailjet delivery failed: #{response.code} - #{response.body}"
    end

    Rails.logger.info "Email sent successfully via Mailjet HTTP API"
    JSON.parse(response.body)
  rescue Net::HTTPError, Net::TimeoutError => e
    Rails.logger.error "HTTP Error sending email: #{e.class}: #{e.message}"
    Rails.logger.error "Request body was: #{mailjet_email.to_json}"
    raise "Mailjet HTTP delivery failed: #{e.message}"
  rescue JSON::ParserError => e
    Rails.logger.error "JSON parsing error: #{e.message}"
    Rails.logger.error "Response body: #{response&.body}"
    raise "Mailjet response parsing failed: #{e.message}"
  rescue => e
    Rails.logger.error "Mailjet API delivery error: #{e.class}: #{e.message}"
    Rails.logger.error "Request body was: #{mailjet_email.to_json}"
    Rails.logger.error "Backtrace: #{e.backtrace.join("\n")}"
    raise
  end

  private

  def extract_email(email_string)
    # Extract email from "Name <email@domain.com>" format or return as-is
    email_str = email_string.to_s.strip
    if email_str.match(/<(.+?)>/)
      $1.strip
    else
      email_str
    end
  end

  def extract_name(email_string)
    # Extract name from "Name <email@domain.com>" format
    email_str = email_string.to_s.strip
    match = email_str.match(/^(.+?)\s*<.+>/)
    if match
      name = match[1].strip
      # Remove quotes if present
      name.gsub(/^["']|["']$/, '')
    else
      ''
    end
  end
end

# Register the custom delivery method
ActionMailer::Base.add_delivery_method :mailjet_api, MailjetApiDelivery

# Test method for Mailjet API - call this from Rails console to test
def test_mailjet_api
  require 'net/http'
  require 'uri'
  require 'json'
  
  uri = URI('https://api.mailjet.com/v3.1/send')
  
  # Get credentials
  api_key = Rails.application.credentials.dig(:mailjet, :username)
  secret_key = Rails.application.credentials.dig(:mailjet, :password)
  
  puts "Testing Mailjet API with credentials:"
  puts "API Key present: #{api_key.present?}"
  puts "Secret Key present: #{secret_key.present?}"
  puts "API Key (first 8): #{api_key&.first(8)}..." if api_key.present?
  
  # Simple test payload
  test_payload = {
    'Messages' => [
      {
        'From' => {
          'Email' => 'support@mediasheets.io',
          'Name' => 'MediaSheets Support'
        },
        'To' => [
          {
            'Email' => 'pkirby@pivnet.net',
            'Name' => 'Test Recipient'
          }
        ],
        'Subject' => 'Mailjet API Test',
        'TextPart' => 'This is a test email from Mailjet API'
      }
    ]
  }
  
  puts "Test payload: #{test_payload.to_json}"
  
  http = Net::HTTP.new(uri.host, uri.port)
  http.use_ssl = true
  
  request = Net::HTTP::Post.new(uri)
  request.basic_auth(api_key, secret_key)
  request['Content-Type'] = 'application/json'
  request.body = test_payload.to_json
  
  response = http.request(request)
  
  puts "Response Status: #{response.code}"
  puts "Response Body: #{response.body}"
  
  response
rescue => e
  puts "Error: #{e.class}: #{e.message}"
  puts "Backtrace: #{e.backtrace.join("\n")}"
  nil
end
