# Cartão de pagamento do aluno, entidade 6 do modelo ER (+docs/entity-relationship-model.md+).
# Nenhuma tela usa este model ainda.
class Cartao < ApplicationRecord
  belongs_to :aluno, class_name: "User", inverse_of: :cartoes

  validates :numero, presence: true, uniqueness: { scope: :aluno_id }
  validates :bandeira, :nome, :validade, :codigo_verificacao, presence: true
  validates :saldo, numericality: { greater_than_or_equal_to: 0 }
end
