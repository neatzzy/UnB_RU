# Turno de uma refeição com FastPass em uma data (por exemplo, almoço de
# 20/10/2026, das 11:00 às 14:00).
#
# O administrador cria o turno e o divide em faixas (+FaixaFastpass+). Cada
# tipo de refeição só pode ser configurado uma vez por data. As inscrições dos
# estudantes ficam ligadas ao turno, e o resultado do sorteio é registrado em
# +sorteio_concluido_em+.
class TurnoFastpass < ApplicationRecord
  include HorarioEmMinutos

  self.table_name = "turnos_fastpass"

  has_many :faixas_fastpass, class_name: "FaixaFastpass", dependent: :destroy
  has_many :inscricoes_fastpass, class_name: "InscricaoFastpass", dependent: :restrict_with_exception

  validates :data, presence: true
  validates :tipo_refeicao, presence: true, uniqueness: { scope: :data, message: "já configurado para esta data" }
  validates :inicio, :fim, presence: true
  validate :duracao_positiva

  # Momento em que o turno começa, no fuso horário da aplicação.
  #
  # Usado para agendar a notificação do resultado uma hora antes do turno.
  # Argumentos: nenhum; usa +data+ e +inicio+.
  # Retorno: +ActiveSupport::TimeWithZone+.
  # Efeitos: nenhum.
  def inicio_em
    horas, minutos = inicio.split(":").map(&:to_i)
    Time.zone.local(data.year, data.month, data.day, horas, minutos)
  end

  private

  # Validação: o fim do turno deve vir depois do início.
  #
  # Argumentos: nenhum.
  # Retorno: nenhum relevante.
  # Efeitos: adiciona "Turno com horário inválido" a +errors+ se a duração
  # for zero ou negativa. Não faz nada se algum horário estiver vazio.
  def duracao_positiva
    return if inicio.blank? || fim.blank?

    errors.add(:base, "Turno com horário inválido") unless horario_crescente?
  end
end
