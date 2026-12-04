# Ponto de acesso (catraca) de um restaurante, comum ou FastPass.
class PontoAcesso < ApplicationRecord
  self.table_name = "pontos_acessos"

  # Situações de funcionamento da catraca.
  STATUS = %w[Ativo Inativo].freeze
  # Modalidades de entrada aceitas.
  MODALIDADES = %w[Comum FastPass].freeze

  belongs_to :restaurante
  has_many :acessos, dependent: :restrict_with_exception

  validates :identificador, :nome, :campus, :status, presence: true
  validates :identificador, uniqueness: true
  validates :status, inclusion: { in: STATUS }
  validates :modalidade, inclusion: { in: MODALIDADES }
  validates :campus, inclusion: { in: Restaurante::CAMPI }
  validate :campus_deve_corresponder_ao_restaurante

  # Apenas pontos com status "Ativo".
  scope :ativos, -> { where(status: "Ativo") }

  # Indica se a catraca está em funcionamento.
  #
  # Argumentos: nenhum.
  # Retorno: +true+ se o status é "Ativo".
  # Efeitos: nenhum.
  def ativo?
    status == "Ativo"
  end

  # Indica se a catraca é exclusiva do FastPass.
  #
  # Argumentos: nenhum.
  # Retorno: +true+ se a modalidade é "FastPass".
  # Efeitos: nenhum.
  def fastpass?
    modalidade == "FastPass"
  end

  # Verifica se a catraca pode liberar entradas para um restaurante.
  #
  # Argumento: +restaurante_informado+ (padrão: o restaurante do ponto).
  # Retorno: +true+ se o ponto e o restaurante estão ativos e o restaurante
  # informado é o do ponto.
  # Efeitos: nenhum.
  def autoriza_entrada?(restaurante_informado = restaurante)
    ativo? && restaurante_informado == restaurante && restaurante.ativo?
  end

  private

  # Validação: o campus do ponto e o do restaurante devem ser campi conhecidos.
  #
  # Argumentos: nenhum.
  # Retorno: +nil+.
  # Efeitos: adiciona erro em +campus+ quando inválido.
  def campus_deve_corresponder_ao_restaurante
    return if restaurante.blank? || campus.blank?
    return if Restaurante::CAMPI.include?(campus) &&
      Restaurante::CAMPI.include?(restaurante.campus)

    errors.add(:campus, "deve corresponder ao restaurante selecionado")
  end
end
