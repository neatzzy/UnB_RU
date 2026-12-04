# Aviso do resultado do sorteio do FastPass, ligado a uma inscrição.
class Notification < ApplicationRecord
  belongs_to :fast_pass_enrollment

  validates :message, presence: true
end
