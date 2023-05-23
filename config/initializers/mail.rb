# Assign the from email address in all environments
Rails.application.reloader.to_prepare do
  ActionMailer::Base.default_options = {from: Jumpstart.config.default_from_email}
  ActionMailer::Base.default_url_options[:host] = "pivnet.localhost:3000" # Jumpstart.config.domain

  if Rails.env.production?
    ActionMailer::Base.default_url_options[:protocol] = "https"
    ActionMailer::Base.default_url_options[:host] = "pivnet.mediasheets.io" # Jumpstart.config.domain
    ActionMailer::Base.smtp_settings.merge!(Jumpstart::Mailer.new(Jumpstart.config).settings)
  end
end
