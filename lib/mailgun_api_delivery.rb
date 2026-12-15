require "net/http"
require "uri"

class MailgunApiDelivery
  def initialize(_options = {})
  end

  def deliver!(mail)
    credentials = Rails.application.credentials
    api_key = credentials.dig(:mailgun, :api_key)
    domain = credentials.dig(:mailgun, :domain)
    from = credentials.dig(:mailgun, :from_email)

    raise "Mailgun credentials are incomplete" if [api_key, domain, from].any?(&:blank?)

    uri = URI("https://api.mailgun.net/v3/#{domain}/messages")
    request = Net::HTTP::Post.new(uri)
    request.basic_auth("api", api_key)
    request.set_form_data(
      "from" => from,
      "to" => Array(mail.to).join(","),
      "subject" => mail.subject.to_s,
      "text" => text_body(mail),
      "html" => html_body(mail)
    )

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    return response if response.is_a?(Net::HTTPSuccess)

    raise "Mailgun API delivery failed (#{response.code}): #{response.body}"
  end

  private

  def text_body(mail)
    return mail.text_part.body.decoded if mail.multipart? && mail.text_part

    mail.body.decoded
  end

  def html_body(mail)
    return mail.html_part.body.decoded if mail.multipart? && mail.html_part

    mail.body.decoded if mail.content_type.to_s.include?("html")
  end
end
