# Refeição consumida por um estudante, registrada a partir de uma passagem
# liberada na catraca.
class Consumo < ApplicationRecord
  belongs_to :user

  validates :restaurante, :ocorrido_em, :referencia,
    presence: true

  validates :referencia, uniqueness: true

  validates :valor_debitado, numericality: {
    greater_than_or_equal_to: 0
  }

  # Ordena do consumo mais recente ao mais antigo.
  scope :mais_recentes, -> {
    order(ocorrido_em: :desc, id: :desc)
  }

  # Compara o consumo com os dados de uma nova passagem.
  #
  # Argumentos: +usuario+ (User), +restaurante+ (nome) e +valor+ (BigDecimal).
  # Retorno: +true+ se usuário, restaurante e valor debitado coincidem.
  # Efeitos: nenhum.
  def corresponde_a?(usuario:, restaurante:, valor:)
    user_id == usuario.id &&
      self.restaurante == restaurante &&
      valor_debitado == valor
  end
end
