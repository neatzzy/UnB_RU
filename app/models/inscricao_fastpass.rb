# Inscrição de um aluno no sorteio do FastPass numa janela (time-frame) de um turno (#13).
class InscricaoFastpass < ApplicationRecord
  self.table_name = "inscricoes_fastpass"

  # Resultado do sorteio: preenchido pela #14 e conferido na catraca pela #15.
  enum :status, { inscrito: "inscrito", contemplado: "contemplado", nao_contemplado: "nao_contemplado" },
       default: :inscrito

  belongs_to :aluno, class_name: "User", inverse_of: :inscricoes_fastpass
  belongs_to :time_frame
  # Opcionais desde a #13: a inscrição é feita por janela, sem depender do cardápio do dia.
  belongs_to :restaurante, optional: true
  belongs_to :refeicao, optional: true

  validates :data, presence: true
  # Regra do ER original, para quando refeicao_id voltar a ser preenchido. No fluxo
  # da #13 a coluna fica nula, e o índice (aluno_id, refeicao_id) não barra nada:
  # quem garante a unicidade hoje é uma_por_turno_no_dia.
  validates :aluno_id, uniqueness: { scope: :refeicao_id }, if: :refeicao_id?
  validate :uma_por_turno_no_dia, if: -> { aluno && time_frame && data }

  # O resultado do sorteio sai 1 hora antes do início do turno (#14).
  ANTECEDENCIA_DO_RESULTADO = 1.hour

  # Início do turno na data. A coluna +hora_inicio+ guarda só o horário (com a data 2000-01-01),
  # por isso a hora e o minuto vão para a data pedida.
  #
  # Argumentos:: +turno+ (TipoRefeicao) e +data+ (Date).
  # Retorno:: ActiveSupport::TimeWithZone.
  # Efeitos colaterais:: nenhum.
  def self.inicio_do_turno(turno, data)
    hora = turno.hora_inicio
    data.in_time_zone.change(hour: hora.hour, min: hora.min)
  end

  # Diz se o resultado do turno na data já foi divulgado. Vale também para quem não se inscreveu:
  # a partir desse horário o turno não aceita novas inscrições.
  #
  # Argumentos:: +turno+ (TipoRefeicao) e +data+ (Date).
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def self.resultado_liberado?(turno, data)
    Time.current >= inicio_do_turno(turno, data) - ANTECEDENCIA_DO_RESULTADO
  end

  # Início do turno desta inscrição, na data dela.
  #
  # Argumentos:: nenhum.
  # Retorno:: ActiveSupport::TimeWithZone.
  # Efeitos colaterais:: nenhum.
  def inicio_do_turno
    self.class.inicio_do_turno(time_frame.tipo_refeicao, data)
  end

  # Diz se o resultado desta inscrição já foi divulgado.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def resultado_liberado?
    self.class.resultado_liberado?(time_frame.tipo_refeicao, data)
  end

  # O aluno só cancela antes do sorteio e antes de o resultado ser divulgado. A view e o controller
  # usam a mesma regra.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def cancelavel?
    inscrito? && !resultado_liberado?
  end

  private

  # Validação: uma inscrição por turno no dia, e não por janela. O banco só garante a mesma janela
  # (índice +aluno_id+, +data+, +time_frame_id+): dois envios simultâneos em janelas diferentes do
  # mesmo turno ainda passariam.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: com outra inscrição no turno, adiciona +:ja_inscrito_no_turno+ em <tt>errors[:base]</tt>.
  def uma_por_turno_no_dia
    turno = time_frame.tipo_refeicao
    errors.add(:base, :ja_inscrito_no_turno, turno: turno.nome) if outras_inscricoes_no_turno(turno).exists?
  end

  # Outras inscrições do mesmo aluno, na mesma data e no mesmo turno.
  #
  # Argumentos:: +turno+ (TipoRefeicao).
  # Retorno:: relação de InscricaoFastpass.
  # Efeitos colaterais:: nenhum.
  def outras_inscricoes_no_turno(turno)
    InscricaoFastpass.joins(:time_frame).where(aluno: aluno, data: data, time_frames: { tipo_refeicao_id: turno.id })
                     .where.not(id: id)
  end
end
