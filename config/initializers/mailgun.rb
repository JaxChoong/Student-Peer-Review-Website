require Rails.root.join("lib/mailgun_api_delivery")

ActionMailer::Base.add_delivery_method :mailgun_api, MailgunApiDelivery
