# Base dos e-mails. O sistema ainda não envia e-mails.
class ApplicationMailer < ActionMailer::Base
  default from: "from@example.com"
  layout "mailer"
end
