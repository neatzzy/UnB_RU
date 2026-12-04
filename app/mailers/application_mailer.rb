# Classe base dos mailers da aplicação. O projeto ainda não envia e-mails.
class ApplicationMailer < ActionMailer::Base
  default from: "from@example.com"
  layout "mailer"
end
