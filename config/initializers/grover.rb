# Grover.configure do |config|
#   config.options = {
#     format: "A4",
#     margin: {
#       top: "10mm",
#       bottom: "10mm",
#       left: "10mm",
#       right: "10mm"
#     },
#     prefer_css_page_size: true,
#     emulate_media: "screen",
#     cache: false,
#     timeout: 30_000, # 30 seconds
#     wait_until: "networkidle0"
#   }

#   # Enable debugging in production
#   if Rails.env.production?
#     config.options.merge!(
#       debug: true,
#       logger: Rails.logger
#     )
#   end
# end
