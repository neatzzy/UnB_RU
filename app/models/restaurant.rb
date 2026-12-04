# Restaurante Universitário de um campus. O nome é único dentro do campus.
# Tem catracas e acessos; não pode ser apagado enquanto alguma catraca estiver em operação.
class Restaurant < ApplicationRecord
  has_many :accesses, dependent: :restrict_with_error
  has_many :turnstiles, dependent: :destroy
  validates :name, presence: { message: "Nome não pode ser vazio" }
  validates :campus, presence: { message: "Campus não pode ser vazio" }
  validates :name, uniqueness: { scope: :campus, message: "Restaurante já existente" }
  before_destroy :check_operating_turnstiles, prepend: true do
    throw(:abort) if errors.present?
  end

  ##
  # Callback de `before_destroy`: impede apagar o restaurante com catraca em operação.
  #
  # Não recebe argumentos. Não altera o banco.
  # Adiciona erro em `operating_turnstiles` se alguma catraca do restaurante estiver
  # "Operando" ou em "FastPass"; com erro, o `destroy` é abortado.
  def check_operating_turnstiles
    errors.add(:operating_turnstiles, "Há catracas em operação") unless
      (Turnstile.all.where(restaurant_id: id, operation: %w[ Operando FastPass ]).count) == 0
  end
end
