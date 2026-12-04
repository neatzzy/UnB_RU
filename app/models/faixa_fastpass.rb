# Faixa de horário de um turno do FastPass (por exemplo, 11:00 às 11:30).
#
# O estudante se inscreve em uma faixa; se for sorteado, entra pela catraca
# FastPass somente dentro dela. Uma faixa precisa ter duração positiva, ficar
# dentro do horário do turno e não se sobrepor a outra faixa do mesmo turno.
# Intervalos do turno sem faixa ficam sem FastPass.
class FaixaFastpass < ApplicationRecord
  include HorarioEmMinutos

  self.table_name = "faixas_fastpass"

  belongs_to :turno_fastpass
  has_many :inscricoes_fastpass, class_name: "InscricaoFastpass", dependent: :restrict_with_exception

  validates :inicio, :fim, presence: true
  validate :duracao_positiva
  validate :dentro_do_horario_do_turno
  validate :sem_sobreposicao_no_turno

  private

  # Validação: o fim da faixa deve vir depois do início.
  #
  # Argumentos: nenhum.
  # Retorno: nenhum relevante.
  # Efeitos: adiciona "Faixa com horário inválido" a +errors+ se a duração
  # for zero ou negativa. Não faz nada se algum horário estiver vazio, pois a
  # validação de presença já trata esse caso.
  def duracao_positiva
    return if inicio.blank? || fim.blank?

    errors.add(:base, "Faixa com horário inválido") unless horario_crescente?
  end

  # Validação: a faixa deve caber no horário do turno.
  #
  # Argumentos: nenhum.
  # Retorno: nenhum relevante.
  # Efeitos: adiciona "Faixa fora do horário do turno" a +errors+ se a faixa
  # começar antes ou terminar depois do turno.
  def dentro_do_horario_do_turno
    return unless comparavel_com_turno?

    errors.add(:base, "Faixa fora do horário do turno") unless turno_fastpass.abrange?(self)
  end

  # Validação: a faixa não pode ter minutos em comum com outra do mesmo turno.
  #
  # Argumentos: nenhum.
  # Retorno: nenhum relevante.
  # Efeitos: consulta as outras faixas do turno no banco; adiciona
  # "Faixa recusada por sobreposição" a +errors+ se houver conflito.
  def sem_sobreposicao_no_turno
    return unless comparavel_com_turno?

    conflito = outras_faixas_do_turno.any? { |outra| sobrepoe?(outra) }
    errors.add(:base, "Faixa recusada por sobreposição") if conflito
  end

  # Indica se a faixa tem dados suficientes para ser comparada com o turno.
  #
  # Argumentos: nenhum.
  # Retorno: +true+ se há turno, os dois horários estão preenchidos e a
  # duração é positiva. Faixas com horário inválido já recebem erro em
  # +duracao_positiva+ e não são comparadas de novo.
  # Efeitos: nenhum.
  def comparavel_com_turno?
    turno_fastpass.present? && inicio.present? && fim.present? && horario_crescente?
  end

  # Faixas do mesmo turno, sem contar esta.
  #
  # Argumentos: nenhum.
  # Retorno: relação de +FaixaFastpass+ (ao editar, exclui o próprio registro).
  # Efeitos: nenhum; a consulta só é executada quando a relação é lida.
  def outras_faixas_do_turno
    turno_fastpass.faixas_fastpass.where.not(id: id)
  end
end
