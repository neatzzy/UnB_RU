# Catraca física de uma unidade, identificada pelo número dentro do restaurante (#8).
class Catraca < ApplicationRecord
  belongs_to :restaurante
  belongs_to :funcionario, class_name: "User", optional: true, inverse_of: :catraca

  # Sem dependent: os acessos são o registro de auditoria do relatório global (#9) e
  # impedem a remoção da catraca (ver impedir_remocao_com_acessos).
  has_many :historicos_catraca, class_name: "HistoricoCatraca"
  has_many :processamentos_acesso, class_name: "ProcessamentoAcesso"
  has_many :transacoes, dependent: :nullify

  validates :numero, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :piso, presence: true, numericality: { only_integer: true }
  validates :funcionario_id, uniqueness: true, allow_nil: true
  validate :numero_unico_no_restaurante
  validate :piso_existe_no_restaurante

  # prepend: roda antes do nullify das transações, para não alterar nada quando a remoção é recusada.
  before_destroy :impedir_remocao_com_acessos, prepend: true

  # Nome mostrado nas telas e nos PDFs.
  #
  # Argumentos:: nenhum.
  # Retorno:: String como "Catraca 04".
  # Efeitos colaterais:: nenhum.
  def identificacao = format("Catraca %02d", numero)

  private

  # Callback +before_destroy+: impede remover catraca que já registrou acessos, porque eles
  # são a base do relatório global.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: nesse caso, adiciona +:possui_acessos+ em <tt>errors[:base]</tt> e
  #                      cancela a remoção.
  def impedir_remocao_com_acessos
    return unless historicos_catraca.exists? || processamentos_acesso.exists?

    errors.add(:base, :possui_acessos)
    throw :abort
  end

  # Validação: o número não pode repetir no mesmo restaurante.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: com número repetido, adiciona +:numero_em_uso+ em <tt>errors[:base]</tt>.
  def numero_unico_no_restaurante
    return unless restaurante_id && numero

    errors.add(:base, :numero_em_uso) if outra_com_o_mesmo_numero?
  end

  # Diz se outra catraca do restaurante já usa este número.
  #
  # Argumentos:: nenhum.
  # Retorno:: +true+ ou +false+.
  # Efeitos colaterais:: nenhum.
  def outra_com_o_mesmo_numero?
    Catraca.where(restaurante_id: restaurante_id, numero: numero).where.not(id: id).exists?
  end

  # Validação: o piso tem de estar entre 1 e o número de pisos do restaurante.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: fora disso, adiciona +:fora_do_restaurante+ em <tt>errors[:piso]</tt>.
  def piso_existe_no_restaurante
    return unless restaurante && piso.is_a?(Integer)
    return if piso.between?(1, restaurante.numero_de_pisos)

    errors.add(:piso, :fora_do_restaurante, maximo: restaurante.numero_de_pisos)
  end
end
