# Unidade do RU, com o número de pisos e as catracas de cada piso (#8).
class Restaurante < ApplicationRecord
  # Opcional porque a unidade é cadastrada pelo administrador só com nome e pisos.
  belongs_to :campus, optional: true

  has_many :catracas, -> { order(:piso, :numero) }, dependent: :restrict_with_error
  has_many :refeicoes, dependent: :destroy
  has_many :transacoes, dependent: :nullify
  has_many :inscricoes_fastpass, class_name: "InscricaoFastpass", dependent: :destroy

  validates :nome, presence: true
  validates :numero_de_pisos, presence: true, numericality: { only_integer: true, greater_than: 0 }
  validates :campus_id, uniqueness: true, allow_nil: true
  validate :nome_unico
  validate :pisos_comportam_catracas, if: :numero_de_pisos_changed?

  # Catracas de um piso, filtradas em memória para a lista da gestão não fazer uma consulta por piso.
  #
  # Argumentos:: +piso+ (Integer).
  # Retorno:: Array de Catraca, em ordem de número.
  # Efeitos colaterais:: nenhum.
  def catracas_do_piso(piso)
    catracas.select { |catraca| catraca.piso == piso }
  end

  private

  # Validação: o nome não pode repetir o de outra unidade. O erro vai em +:base+ para a
  # mensagem não sair prefixada com "Nome da Unidade".
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: com nome repetido, adiciona +:nome_em_uso+ em <tt>errors[:base]</tt>.
  def nome_unico
    return if nome.blank?

    errors.add(:base, :nome_em_uso) if Restaurante.where.not(id: id).exists?(nome: nome)
  end

  # Validação: o número de pisos não pode ficar abaixo do piso mais alto com catraca.
  #
  # Argumentos:: nenhum.
  # Retorno:: nenhum.
  # Efeitos colaterais:: nesse caso, adiciona +:abaixo_das_catracas+ em <tt>errors[:numero_de_pisos]</tt>.
  def pisos_comportam_catracas
    return unless numero_de_pisos.is_a?(Integer) && persisted?

    piso_mais_alto = catracas.maximum(:piso)
    return if piso_mais_alto.nil? || numero_de_pisos >= piso_mais_alto

    errors.add(:numero_de_pisos, :abaixo_das_catracas, piso: piso_mais_alto)
  end
end
