# Inscrição de um estudante no sorteio do FastPass de uma janela. O status começa em "enrolled" e,
# depois do sorteio, vira "won" ou "lost".
class FastPassEnrollment < ApplicationRecord
  belongs_to :student, foreign_key: :student_id, primary_key: :user
  belongs_to :timeframe
  belongs_to :restaurant, optional: true
  has_one :notification, dependent: :destroy

  validates :student_id, uniqueness: { scope: :timeframe_id }
  validates :qr_code, uniqueness: true, allow_nil: true
end
