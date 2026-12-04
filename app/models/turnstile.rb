# Catraca de um restaurante. O nome é único dentro do restaurante.
# O modo de operação (`operation`) é "Inativa", "Ativa", "Operando" ou "FastPass";
# nos dois últimos, um operador (Account) está atuando nela.
class Turnstile < ApplicationRecord
  has_many :accesses, dependent: :restrict_with_error
  belongs_to :restaurant, foreign_key: :restaurant_id, optional: false

  scope :for_restaurant, ->(id) { id.present? ? where(restaurant_id: id) : all }

  validates :name, presence: { message: "Nome não pode ser vazio" }
  validates :operation, presence: { message: "Operação não pode ser vazio" }
  validates :restaurant_id, presence: { message: "Catraca tem que estar associada a um restaurante" }
  validates :name, uniqueness: { scope: :restaurant_id, message: "Catraca já existente" }
  belongs_to :operator, class_name: "Account", optional: true
  validate :operation_valid_values
  validate :inactive_active_while_operator
  before_destroy :check_operating, prepend: true do
    throw(:abort) if errors.present?
  end

  ##
  # Validação: o modo de operação precisa ser "Inativa", "Ativa", "Operando" ou "FastPass".
  #
  # Não recebe argumentos. Não altera o banco. Adiciona erro em `operation` se o valor for outro.
  def operation_valid_values
    unless %w[Inativa Ativa Operando FastPass].include?(operation)
      errors.add(:operation, "Modo de operação inválido")
    end
  end

  ##
  # Callback de `before_destroy`: impede apagar a catraca enquanto um operador atua nela.
  #
  # Não recebe argumentos. Não altera o banco.
  # Adiciona erro em `operating` se houver `operator_id`; com erro, o `destroy` é abortado.
  def check_operating
    errors.add(:operating, "Um operador está atuando na catraca") unless
      operator_id == nil
  end

  ##
  # Validação: catraca "Inativa" ou "Ativa" não pode ter operador associado.
  #
  # Não recebe argumentos. Não altera o banco.
  # Adiciona erro em `operating` se o modo for "Inativa" ou "Ativa" e houver `operator_id`.
  def inactive_active_while_operator
    if %w[ Inativa Ativa ].include?(operation)
      errors.add(:operating, "Um operador está atuando na catraca") unless
        operator_id == nil
    end
  end
end
